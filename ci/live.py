"""Benchmark fresh signed transfers on one isolated Madara devnet (Linux/AMD64)."""
import argparse
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
from statistics import mean
import subprocess
import sys
import tempfile
import time
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
TOOLS = ROOT / "contracts/accounts-and-lattice/tools"
HASH = ROOT / "contracts/hash"
IMAGE = "ghcr.io/madara-alliance/madara:manual-945c3f7@sha256:c482cfa5a4fc5d15c21e33deea6a94178700fa162b2d9159a35d5aef65768729"
CHAIN = "PQ_BENCH"
RPC = "http://127.0.0.1:19086/rpc/v0_10_2"
PROFILES = {
    "argent": ("Stark ECDSA (Argent)", "stark"),
    "falcon-stored": ("Falcon-512 SHAKE (stored key)", "falcon-stored"),
    "sp": ("leanSPHINCS Poseidon", "hash-fast"),
    "slhb": ("SPHINCS+ BLAKE2s-128s", "hash"),
    "slh128": ("SLH-DSA-SHAKE-128s", "hash"),
}
SIGNERS = {
    "sp": (HASH/"lean-sphincs-alternate", "lean-poseidon", 252),
    "slhb": (HASH/"s2morrow-blake/signer", "slhb", 256),
    "slh128": (HASH/"slh-dsa-shake-128s", "128", 256),
}

def read(p):
    return json.loads(p.read_text())

def write(p, data):
    p.write_text(json.dumps(data, indent=2) + "\n")

def rpc(method, params=None):
    call = {"jsonrpc":"2.0","id":1,"method":"starknet_"+method,"params":[] if params is None else params}
    req = urllib.request.Request(RPC, json.dumps(call).encode(), {"Content-Type":"application/json"})
    with urllib.request.urlopen(req,timeout=30) as res:
        body = json.load(res)
    if "error" in body:
        raise ValueError(f"{method}: {body['error']}")
    return body["result"]

def start(container):
    settings = ",".join([f"chain_id={CHAIN}", "block_time=4s",
        "bouncer_config.block_max_capacity.receipt_l2_gas=10800000000",
        "bouncer_config.block_max_capacity.sierra_gas=6000000000",
        "bouncer_config.block_max_capacity.proving_gas=6000000000",
        "bouncer_config.block_max_capacity.n_txs=500"])
    subprocess.run(["docker","run","-d","--name",container,"--network","host",
        "--cpus=3","--memory=6g","-e","MADARA_ENABLE_NATIVE_EXECUTION=false",
        IMAGE,"--devnet","--base-path","/tmp/benchmark","--no-l1-sync","--rpc-port","19086",
        "--rpc-storage-proof-max-distance","2000","--db-max-saved-trie-logs","2500",
        "--db-max-kept-snapshots","2000","--db-snapshot-interval","1",
        "--l1-gas-price","1","--blob-gas-price","1","--chain-config-override",settings],
        check=True,stdout=subprocess.DEVNULL)
    for _ in range(150):
        state=subprocess.check_output(["docker","inspect","-f","{{.State.Running}}",container],text=True).strip()
        if state!="true":
            raise RuntimeError("Devnet stopped during startup")
        try:
            chain=rpc("chainId")
        except (OSError,ValueError):
            time.sleep(2)
            continue
        if int(chain,16)!=int.from_bytes(CHAIN.encode(),"big"):
            raise ValueError("Unexpected devnet chain ID")
        # Read the disposable genesis signer from this isolated container only.
        logs = subprocess.check_output(["docker","logs",container],stderr=subprocess.STDOUT,text=True)
        logs = re.sub(r"\x1b\[[0-9;]*m","",logs)
        match = re.search(r"Address:\s*(0x[\da-fA-F]+)\s+Private key:\s*(0x[\da-fA-F]+)", logs)
        if not match:
            raise RuntimeError("Devnet did not expose the disposable genesis account")
        address,key = match.groups()
        return dict(os.environ,BENCH_RPC_URL=RPC,BENCH_CHAIN_ID_HEX=chain,BENCH_FUNDER_ADDRESS=address,
                    BENCH_FUNDER_PRIVATE_KEY=key,BENCH_STRK_ADDRESS="0x4718f5a0fc34cc1af16a1cdee98ffb20c31f5cd61d6ab07201858f4287c938d",
                    BENCH_UDC_ADDRESS="0x041a78e741e5af2fec34b695679bc6891742439f7afb8484ecd7766661ad02bf")
    raise TimeoutError("Devnet RPC startup timed out")

def prepare(label, d):
    template=read(ROOT/"offline/fixtures/dec09"/label/"1.json")
    d.mkdir()
    (d/"public").mkdir()
    for kind in ["account","library"]:
        ident=template[kind+"_class"]
        if not ident:
            continue
        original=ROOT/"offline/classes"/ident
        for suffix in ["contract_class","compiled_contract_class"]:
            (d/f"{kind}.{suffix}.json").symlink_to(original/(suffix+".json"))
        write(d/(kind+"-id.json"),dict(read(original/"identity.json"),base=str(d/kind)))
    if label in SIGNERS:
        signer,scheme,length=SIGNERS[label]
        config=dict(python=sys.executable,dir=str(signer),scheme=scheme,length=length,key=str(d/"key-material"))
        write(d/"config.json",config)
        pub=subprocess.check_output([sys.executable,signer/"sign.py",scheme,"keygen",config["key"]])
        write(d/"pubkey.json",json.loads(pub))
    if label=="falcon-stored":
        for name in ["sign.py","falcon_signer.py"]:
            shutil.copyfile(TOOLS.parent/"signers/falcon"/name,d/name)
        subprocess.run(["git","clone","--quiet","https://github.com/tprest/falcon.py.git",str(d/"falcon")],check=True)
        subprocess.run(["git","-C",d/"falcon","checkout","--quiet","--detach","5145a818c9512b4a443507d3375e75dae3076af6"],check=True)
        subprocess.run([sys.executable,d/"falcon_signer.py","keygen","--key",d/"private.json","--falcon-py",d/"falcon"],cwd=d,stdout=subprocess.DEVNULL,check=True)
    return template

def submit(label, d, env):
    mode=PROFILES[label][1]
    cmd=["node",TOOLS/("transfer-"+mode+".mjs")]
    failures=[]
    for i in range(3 if label=="slh128" else 1):
        current=dict(env,SIGNER_PYTHON=sys.executable,BENCH_L2_BOUND=str(120000000 + (i+1 if i else 0)))
        # Driver diagnostics can include filesystem paths and generated key material.
        completed=subprocess.run(cmd,cwd=d,env=current,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        expected=2 if label=="slh128" else 0
        if completed.returncode!=expected:
            diagnostic=completed.stdout.replace(env["BENCH_FUNDER_PRIVATE_KEY"],"[redacted]").replace(str(d),"[work]").replace(str(ROOT),"[source]")
            raise RuntimeError(f"{label}: driver exit {completed.returncode}: "+diagnostic[-1600:])
        if label=="slh128":
            state=read(d/"state.json")
            if int(state["failed"]["nonce"],16)!=0 or state["rows"] or not re.search("validation|55:",state["failed"]["reason"],re.I):
                raise ValueError("Expected unchanged nonce and validation rejection")
            failures.append(read(d/"last-signed.json"))
    return failures

def observations(label,d,template,failures,recipient):
    baseline=label=="argent"
    state=read(d/("work.json" if baseline else "state.json"))
    ctor=state["constructor"] if baseline else state["identity"]["constructor"]
    calldata=list(template["calldata"])
    calldata[4]=recipient
    rows=[]
    seen=set()
    for i,entry in enumerate(failures or state["rows"],1):
        if failures:
            h=entry["hash"];sig=entry["signature"];nonce="0x0";block=None;receipt_gas=gas=None
        else:
            h=entry["tx"] if baseline else entry["hash"]
            block=entry["block"]
            tx=rpc("getTransactionByHash",[h])
            receipt=rpc("getTransactionReceipt",[h])
            header=rpc("getBlockWithTxHashes",[{"block_number":block}])
            val=rpc("traceTransaction",[h])["validate_invocation"]
            if header["transactions"]!=[h] or receipt["execution_status"]!="SUCCEEDED" or int(val["class_hash"],16)!=int(template["account_class"],16):
                raise ValueError("Unexpected transaction or class")
            if int(tx["nonce"],16)!=i-1 or [int(x,0) for x in tx["calldata"]]!=[int(x,0) for x in calldata]:
                raise ValueError("Unexpected nonce or STRK amount")
            sig,nonce=tx["signature"],tx["nonce"]
            gas=val["execution_resources"]["l2_gas"]
            receipt_gas=receipt["execution_resources"]["l2_gas"]
        if h in seen:
            raise ValueError("Duplicate signed input")
        seen.add(h)
        case=dict(account_class=template["account_class"],library_class=template["library_class"],
                  constructor=ctor,sender=state["address"],nonce=nonce,tx_hash=h,signature=sig,
                  calldata=calldata,initial_storage=[],gas=gas,steps=None)
        measured=replay.measure([case],("sierra-gas","cairo-steps"))[0]
        if failures and measured["sierra-gas"]<=100000000:
            raise ValueError("Rejected signed input unexpectedly fits the validation limit")
        rows.append(dict(block=block,hash=h,gas=measured["sierra-gas"],steps=measured["cairo-steps"],
                         felts=len(sig),receipt=receipt_gas))
    if len(rows)!=3:
        raise ValueError("Expected three independent inputs")
    return rows

def report(series, destination):
    lines=["# Signature validation benchmark","","Madara `manual-945c3f7` · Starknet 0.14.2 · VM execution",
           "",f"Image digest: `{IMAGE.split('@')[1]}`", "",
           "Each row covers three fresh signatures authorizing the same one-base-unit STRK transfer. Gas and steps are means. Admitted account gas was cross-checked against the live validation trace. Rejected signatures were replayed with a higher gas allowance to measure their full cost.",
           "", "| Account | Included | Validation Sierra gas | Raw validation steps | Signature felts | Receipt L2 gas |",
           "|---|---:|---:|---:|---:|---:|"]
    for label,rs in series.items():
        accepted=sum(r["block"] is not None for r in rs)
        vals=[f"{mean(r[k] for r in rs):,.0f}" for k in ("gas","steps","felts")]
        receipt=f"{mean(r['receipt'] for r in rs):,.0f}" if accepted else "—"
        lines.append("| "+" | ".join([PROFILES[label][0],f"{accepted}/3",*vals,receipt])+" |")
    lines+=["","## Signed inputs","","| Scheme | Block | Transaction hash | Validation gas | Steps |","|---|---:|---|---:|---:|"]
    for label,rs in series.items():
        for r in rs:
            lines.append(f"| {label} | {r['block'] or 'Rejected'} | `{r['hash']}` | {r['gas']:,} | {r['steps']:,} |")
    lines+=["","This run measures transaction validation. The [reference campaign](../../RESULTS.md) includes separately measured SNOS and STWO timings.",""]
    destination.write_text("\n".join(lines))

if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output",required=True,type=Path)
    args=parser.parse_args()
    spec=importlib.util.spec_from_file_location("replay",ROOT/"offline/replay.py")
    replay=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(replay)
    with tempfile.TemporaryDirectory(prefix="cairo-benchmark-") as workspace:
        work=Path(workspace)
        container="cairo-signatures-"+work.name.rsplit("-",1)[-1]
        try:
            env=start(container)
            series={}
            for label in PROFILES:
                print(f"Benchmarking {PROFILES[label][0]}",flush=True)
                d=work/label
                template=prepare(label,d)
                failures=submit(label,d,env)
                series[label]=observations(label,d,template,failures,env["BENCH_FUNDER_ADDRESS"])
            report(series,args.output)
        finally:
            subprocess.run(["docker","rm","-f",container],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
