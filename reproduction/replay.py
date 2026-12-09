"""Replay the synthetic block-51 PIE or independently verify its saved proof."""
import argparse
import datetime
import gzip
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time
import zipfile

HERE = Path(__file__).resolve().parent
FIXTURE = HERE / "fixture"
PIE = FIXTURE / "block-51.pie.zip"
ARCHIVED = FIXTURE / "block-51.stwo.json.gz"
CASE = json.loads((FIXTURE / "block-51.json").read_text())
TOOL = "crates/cairo-program-runner-lib/resources/compiled_programs/bootloaders/simple_bootloader_compiled.json"

def require(condition, message):
    if not condition:
        raise ValueError(message)

def digest(data):
    return hashlib.sha256(data).hexdigest()

def number(word):
    return int(word, 0) if isinstance(word, str) else word

def words(pairs):
    return [sum(limb << (32*i) for i, limb in enumerate(limbs)) for _, limbs in pairs]

def check_binding(proof, boot=None, case=CASE):
    require(proof["preprocessed_trace_variant"] == case["preprocessed"], "preprocessed trace variant differs")
    require(proof["stark_proof"]["config"] == case["proof_parameters"], "proof parameters differ")
    public = proof["claim"]["public_data"]["public_memory"]
    out = case["pie_output"]
    expected = [1, len(out) + 2, int(case["os_program_hash"], 16), *out]
    require(words(public["output"]) == expected, "public output differs")
    require(out[:6] == [
        int(case["previous_root"], 16), int(case["new_root"], 16), case["block"]-1, case["block"],
        int(case["previous_block_hash"], 16), int(case["block_hash"], 16)], "header binding differs")
    if boot is not None:
        require(digest(boot.read_bytes()) == case["sha256"]["bootloader"], "wrong bootloader")
        require(words(public["program"]) == list(map(number,json.loads(boot.read_text())["data"])),
                "bootloader words differ")

def check_files(boot=None):
    tx_file = FIXTURE / "block-51.invoke.json"
    require(digest(tx_file.read_bytes()) == CASE["sha256"]["transaction_file"], "transaction file digest differs")
    tx = json.loads(tx_file.read_text())
    require(tx["transaction_hash"] == CASE["transaction_hash"] and len(tx["signature"]) == CASE["resources"]["signature_felts"], "unexpected signed transaction")
    require(digest(PIE.read_bytes()) == CASE["sha256"]["pie"], "PIE digest differs")
    with zipfile.ZipFile(PIE) as z:
        require(z.testzip() is None, "PIE ZIP check failed")
        program = json.loads(z.read("metadata.json"))["program"]
        require(digest(json.dumps(program, sort_keys=True).encode()) ==
                CASE["sha256"]["os_pie_program_sorted_python_json"], "OS PIE program digest differs")
    compressed = ARCHIVED.read_bytes()
    require(digest(compressed) == CASE["sha256"]["proof_gzip"], "compressed proof digest differs")
    raw = gzip.decompress(compressed)
    require(digest(raw) == CASE["sha256"]["stwo_proof_json"], "proof digest differs")
    check_binding(json.loads(raw), boot)
    return raw

def prove(repo, dest, pie=PIE, case=CASE):
    dest.mkdir(parents=True, exist_ok=False)
    boot = repo / TOOL
    input_file = dest / "program-input.json"
    input_file.write_text(json.dumps({"single_page": True, "tasks": [
        {"type": "CairoPiePath", "path": str(pie), "program_hash_function": "pedersen"}]}))
    cmd = [str(repo/"target/release/stwo-run-and-prove"), "--program", str(boot), "--program_input",
           str(input_file), "--proof_path", str(dest/"proof.json"), "--proof-format", "json", "--verify",
           "--program_output", str(dest/"output.json")]
    env = dict(os.environ, RAYON_NUM_THREADS="6")
    start = time.monotonic()
    with (dest/"prover.log").open("w") as log:
        subprocess.run(cmd, env=env, stdout=log, stderr=subprocess.STDOUT, check=True)
    wall = time.monotonic()-start
    proof = json.loads((dest/"proof.json").read_text())
    check_binding(proof, boot, case)
    require(words(proof["claim"]["public_data"]["public_memory"]["output"]) ==
            list(map(number,json.loads((dest/"output.json").read_text()))), "program output differs")
    times = []
    for line in (dest/"prover.log").read_text().splitlines():
        if "prove_cairo: " in line and (" enter" in line or " close" in line):
            tail = line.split("prove_cairo: ",1)[-1]
            if tail.startswith("stwo_cairo_prover::prover: enter") or tail.startswith("stwo_cairo_prover::prover: close"):
                times.append(datetime.datetime.fromisoformat(line.split()[0].replace("Z","+00:00")))
    print("Verified generated proof and bound output. Total process wall time:", round(wall,3),"s")
    if len(times)==2:
        print("prove_cairo span:",(times[-1]-times[0]).total_seconds(),"s")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=["check","verify","prove"])
    parser.add_argument("--proving-src", type=Path)
    parser.add_argument("--output", type=Path)
    opt = parser.parse_args()
    if opt.mode != "check" and not opt.proving_src:
        parser.error("verify and prove require --proving-src")
    repo = opt.proving_src.resolve() if opt.proving_src else None
    raw = check_files(repo / TOOL if repo else None)
    if opt.mode == "prove":
        if not opt.output:
            parser.error("choose an unused directory with --output")
        prove(repo, opt.output.resolve())
    elif opt.mode == "verify":
        exe = repo / "target/release/verify-bench-proof"
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "proof.json"
            path.write_bytes(raw)
            subprocess.run([exe,path],check=True)
            altered = json.loads(raw)
            altered["claim"]["public_data"]["public_memory"]["output"][3][1][0] ^= 1
            path.write_text(json.dumps(altered))
            bad = subprocess.run([exe,path],capture_output=True,text=True)
            require(bad.returncode == 1 and "proof verification failed" in bad.stderr, "altered public root control failed")
        print("Verified serialized STWO proof, exact public program and output; verified rejection of changed root.")
    else:
        print("Confirmed fixture digests, public output, parameters and old/new header bindings.")

if __name__ == "__main__":
    main()
