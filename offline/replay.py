#!/usr/bin/env python3
"""Replay published Argent validation inputs in pinned Sierra/CASM with Starknet Foundry."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent

def load(path):
    return json.loads(path.read_text())

def array(values):
    return "array![" + ", ".join(hex(int(str(x), 0)) for x in values) + "]"

def source(case):
    lib = case["library_class"]
    library = "" if lib is None else f"""
    let lib = declare("Verifier").unwrap().contract_class();
    let library_hash: felt252 = (*lib.class_hash).into();
    assert(library_hash == {lib}, 'verifier class mismatch');
"""
    storage = "\n".join(f"    snforge_std::store(a, {k}, array![{v}].span());" for k,v in case["initial_storage"])
    return f"""
use snforge_std::{{declare, ContractClassTrait, DeclareResultTrait, start_cheat_signature,
    start_cheat_nonce, start_cheat_transaction_hash, start_cheat_caller_address, start_cheat_transaction_version}};
use starknet::SyscallResultTrait;

#[test]
#[available_gas(l2_gas: 100000000000)]
fn archived_validation() {{
    let acct = declare("Account").unwrap().contract_class();
    let pinned: felt252 = (*acct.class_hash).into();
    assert(pinned == {case['account_class']}, 'account class mismatch');
    {library}
    let (a, _) = acct.deploy_at(@{array(case['constructor'])}, {case['sender']}.try_into().unwrap()).unwrap();
    {storage}
    start_cheat_signature(a, {array(case['signature'])}.span());
    start_cheat_nonce(a, {case['nonce']});
    start_cheat_transaction_version(a, 3);
    start_cheat_caller_address(a, 0.try_into().unwrap());
    start_cheat_transaction_hash(a, {case['tx_hash']});
    let calls: Array<felt252> = {array(case['calldata'])};
    let before = core::testing::get_available_gas();
    let response = starknet::syscalls::call_contract_syscall(a, selector!("__validate__"), calls.span()).unwrap_syscall();
    let after = core::testing::get_available_gas();
    println!("meter {{}}", before-after);
    assert(response.len() == 1 && *response.at(0) == 'VALID', 'validation failed');
}}
"""

def run(work, case, modes, env):
    classes = {"Account":case["account_class"]}
    if case["library_class"]:
        classes["Verifier"] = case["library_class"]
    for name,key in classes.items():
        for suffix in ("contract_class.json","compiled_contract_class.json"):
            shutil.copyfile(ROOT/"classes"/key/suffix,work/"inputs"/f"{name}.{suffix}")
    (work/"src/lib.cairo").write_text("\n".join(
        f"#[starknet::contract]\nmod {n} {{ #[storage] struct Storage {{}} }}" for n in classes))
    # Keep before/after measurements observable. The 81,560 caller charge was
    # calibrated against both direct gas deltas and live __validate__ RPC traces.
    (work/"tests/trace.cairo").write_text(source(case))
    metrics = {}
    for mode in modes:
        cmd=["snforge","test","archived_validation","--tracked-resource",mode,
             "--max-n-steps","150000000","--color","never"]
        if mode=="cairo-steps":
            cmd.append("--save-trace-data")
        result=subprocess.run(cmd,cwd=work,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        if result.returncode or "1 passed, 0 failed" not in result.stdout:
            raise RuntimeError(result.stdout)
        if mode=="sierra-gas":
            delta,=re.findall(r"^meter (\d+)$",result.stdout,re.M)
            actual=int(delta)-81560
            expected=case["gas"]
        else:
            path,=(work/"snfoundry_trace").glob("*.json")
            trace=load(path)
            validation,=[c["EntryPointCall"] for c in trace["nested_calls"]
                         if c["EntryPointCall"]["entry_point"]["function_name"]=="__validate__"]
            assert int(validation["entry_point"]["class_hash"],0)==int(case["account_class"],0)
            actual=validation["used_execution_resources"]["vm_resources"]["n_steps"]
            expected=case["steps"]
            path.unlink()
        metrics[mode] = actual
        if expected is not None and actual!=expected:
            raise ValueError(f"{mode}: measured {actual:,}, archive {expected:,}")
        print(f"  {mode}: {actual:,}",flush=True)

    return metrics

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("campaign",choices=["dec08","dec09"])
    parser.add_argument("scheme",help="Use --list to see IDs",nargs="?")
    parser.add_argument("--list",action="store_true")
    parser.add_argument("--sample",type=int,choices=[1,2,3])
    parser.add_argument("--mode",choices=["both","sierra-gas","cairo-steps"],default="both")
    args=parser.parse_args()
    parent=ROOT/"fixtures"/args.campaign
    if args.list:
        print("\n".join(sorted(p.name for p in parent.iterdir() if p.is_dir())))
        return
    if not args.scheme or args.scheme not in {p.name for p in parent.iterdir() if p.is_dir()}:
        parser.error("select a scheme from --list")
    samples = [args.sample] if args.sample else [1,2,3]
    cases = [load(parent / args.scheme / f"{n}.json") for n in samples]
    modes = ("sierra-gas", "cairo-steps") if args.mode == "both" else (args.mode,)
    for n, case in zip(samples, cases):
        print(f"{args.campaign} {args.scheme} sample {n}", flush=True)
        measure([case], modes)

def measure(cases, modes):
    env=os.environ.copy()
    env.update(RAYON_NUM_THREADS="1",TOKIO_WORKER_THREADS="1")
    for cmd,version in [("scarb","2.18.0"),("snforge","0.59.0")]:
        output=subprocess.check_output([cmd,"--version"],env=env,text=True)
        if version not in output.splitlines()[0]:
            raise SystemExit(f"Expected {cmd} {version}, found {output}")
    for cmd,var in [("scarb","REAL_SCARB"),("universal-sierra-compiler","REAL_USC")]:
        path=shutil.which(cmd,path=env["PATH"])
        if not path:raise SystemExit(f"Missing {cmd} on PATH")
        env[var]=path
    with tempfile.TemporaryDirectory(prefix="signature-replay-") as tmp:
        work=Path(tmp)
        shutil.copytree(ROOT/"template",work,dirs_exist_ok=True)
        for sub in ("inputs","src","tests"):
            (work/sub).mkdir()
        env.update(PROFILE_LAB=str(work),UNIVERSAL_SIERRA_COMPILER=str(work/"bin/usc"),PATH=str(work/"bin")+os.pathsep+env["PATH"])
        return [run(work, case, modes, env) for case in cases]

if __name__=="__main__":
    main()
