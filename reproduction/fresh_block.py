"""Collect a fresh one-transaction block from your own JSON-RPC node and prove it."""
import argparse
import json
import os
from pathlib import Path
import re
import struct
import subprocess
import sys
import urllib.request
import zipfile

from replay import CASE, digest, prove, require

def rpc(url, method, params):
    body = json.dumps({"jsonrpc":"2.0","id":1,"method":"starknet_"+method,"params":params}).encode()
    request = urllib.request.Request(url, body, {"Content-Type":"application/json"})
    with urllib.request.urlopen(request, timeout=60) as response:
        result = json.load(response)
    if "error" in result:
        raise RuntimeError(f"{method}: {result['error']}")
    return result["result"]

def os_output(pie):
    with zipfile.ZipFile(pie) as z:
        meta = json.loads(z.read("metadata.json"))
        layout = meta["builtin_segments"]["output"]
        start = (1 << 63) + (layout["index"] << 47)
        words = [None] * layout["size"]
        with z.open("memory.bin") as memory:
            while rows := memory.read(40 * 65536):
                for address, value in struct.iter_unpack("<Q32s", rows):
                    if start <= address < start + len(words):
                        i = address - start
                        require(words[i] is None, "duplicate public output cell")
                        words[i] = int.from_bytes(value, "little")
        require(None not in words, "missing public output cell")
        return words, digest(json.dumps(meta["program"],sort_keys=True).encode())

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rpc",required=True)
    parser.add_argument("--chain",required=True,help="ASCII chain ID configured on your node")
    parser.add_argument("--block",required=True,type=int)
    parser.add_argument("--generate-pie",required=True,type=Path)
    parser.add_argument("--proving-src",required=True,type=Path)
    parser.add_argument("--out",required=True,type=Path)
    opt=parser.parse_args()
    require(opt.block>0,"need both a block and its parent")
    require(int(rpc(opt.rpc,"chainId",[]),16)==int.from_bytes(opt.chain.encode("ascii"),"big"),"unexpected chain")
    old, new=[rpc(opt.rpc,"getBlockWithTxHashes",[{"block_number":n}]) for n in (opt.block-1,opt.block)]
    require(old["block_hash"]==new["parent_hash"] and new["starknet_version"]=="0.14.2","wrong headers or protocol version")
    require(len(new["transactions"])==1,"select a one-transaction block")
    tx_hash=new["transactions"][0]
    tx=rpc(opt.rpc,"getTransactionByHash",[tx_hash])
    receipt=rpc(opt.rpc,"getTransactionReceipt",[tx_hash])
    trace=rpc(opt.rpc,"traceTransaction",[tx_hash])
    require(tx["type"]=="INVOKE" and int(tx["version"],16)==3 and receipt["execution_status"]=="SUCCEEDED","expected a successful INVOKE v3")
    require(tx["calldata"]==[
        "0x1","0x4718f5a0fc34cc1af16a1cdee98ffb20c31f5cd61d6ab07201858f4287c938d",
        "0x83afd3f4caedc6eebf44246fe54e38c95e3179a5ec9ea81740eca5b482d12e",
        "0x3",tx["calldata"][4],"0x1","0x0"], "expected one STRK transfer of one base unit")
    val=trace["validate_invocation"]
    require(val["result"]==[hex(int.from_bytes(b"VALID","big"))],"account returned unexpected value")
    d=opt.out.resolve()
    d.mkdir(parents=True,exist_ok=False)
    pie=d/"execution.zip"
    env=dict(os.environ,RAYON_NUM_THREADS="1",SNOS_MAX_PARALLEL_BLOCKS="1",TOKIO_WORKER_THREADS="2",
             RUST_LOG="info,cairo_vm=warn,rpc_client::state_reader=error,rpc_client::utils=error,starknet_os::hint_processor::os_logger=debug")
    with (d/"snos.log").open("w") as output:
        subprocess.run([opt.generate_pie.resolve(),"--rpc-url",opt.rpc,"--chain",opt.chain,"--blocks",str(opt.block),
                        "--layout","all_cairo","--output",pie],env=env,stdout=output,stderr=subprocess.STDOUT,check=True)
    words,prog=os_output(pie)
    require(prog==CASE["sha256"]["os_pie_program_sorted_python_json"],"OS program differs from benchmark")
    require(words[:6]==[int(old["new_root"],16),int(new["new_root"],16),opt.block-1,opt.block,int(old["block_hash"],16),int(new["block_hash"],16)],"PIE differs from RPC headers")
    log=(d/"snos.log").read_text()
    match=re.findall(r"Exiting Transaction: (\w+)\s+Hash: (0x\w+)\s+Steps: (\d+)",log)
    require(len(match)==1 and int(match[0][1],16)==int(tx_hash,16),"SNOS transaction attribution failed")
    elapsed=re.search(r"SNOS processing timing summary for blocks .*?total_elapsed=([0-9.]+)s",log)
    require(elapsed is not None,"missing SNOS timing span")
    evidence={"transaction":tx_hash,"signature_felts":len(tx["signature"]),"account_gas":val["execution_resources"]["l2_gas"],
              "receipt_l2_gas":receipt["execution_resources"]["l2_gas"],"snos_transaction_steps":int(match[0][2]),"snos_seconds":float(elapsed[1])}
    (d/"account-metrics.json").write_text(json.dumps(evidence,indent=2)+"\n")
    for name,document in [("transaction",tx),("receipt",receipt),("trace",trace),("headers",[old,new])]:
        (d/(name+".json")).write_text(json.dumps(document,indent=2)+"\n")
    case=dict(CASE,block=opt.block,pie_output=words,previous_root=old["new_root"],new_root=new["new_root"],previous_block_hash=old["block_hash"],block_hash=new["block_hash"])
    prove(opt.proving_src.resolve(),d/"proof",pie,case)
    print(json.dumps(evidence,indent=2))

if __name__=="__main__":
    main()
