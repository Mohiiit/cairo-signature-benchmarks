#!/usr/bin/env python3
"""Recompile packaged Cairo contracts and compare each measured bytecode with the archive."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('projects', nargs='*', help='Optional project directory names')
args = parser.parse_args()
rows = json.loads((root/'class-map.json').read_text())
rows += json.loads((root/'earlier-class-map.json').read_text())
known = {p.parent.name for p in root.glob('*/Scarb.toml') if p.parent.name != 'slh'}
projects = args.projects or sorted(known)
if not set(projects) <= known:
    parser.error('Unknown project. Available: '+', '.join(sorted(known)))
if not subprocess.check_output(['scarb','--version'],text=True).startswith('scarb 2.18.0 '):
    raise SystemExit('Use Scarb 2.18.0 to reproduce the benchmark artifact identities.')
for name in projects:
    work = root/name
    if name == 'capss-piop':
        subprocess.run(['snforge','test','--max-n-steps','150000000'],cwd=work,check=True)
        continue
    subprocess.run(['scarb','build'],cwd=work,check=True)
    for r in rows:
        for project,stem in r['sources']:
            if project != name: continue
            for suffix,digest in r['artifact_sha256'].items():
                f = work/'target/dev'/(stem+'.'+suffix+'.json')
                if hashlib.sha256(f.read_bytes()).hexdigest() != digest:
                    raise SystemExit(f'Artifact bytes differ for {name}/{f.name}')
            print(f"{r['run']} {r['scheme']} {r['class_hash']} verified",flush=True)
