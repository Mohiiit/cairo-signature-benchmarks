#!/usr/bin/env python3
"""Regenerate the per-campaign Markdown comparison using only the exported measurement rows."""
import argparse
import csv
import json
from collections import defaultdict
from pathlib import Path
from statistics import mean, median

root = Path(__file__).resolve().parent
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--campaign",choices=["dec08","dec09"],required=True)
args=parser.parse_args()
rows=json.loads((root/"samples.json").read_text())
groups=defaultdict(list)
for r in rows:
    if r["campaign"]==args.campaign:
        groups[r["scheme"]].append(r)
print("| Scheme | Admitted | Validation gas | Raw Cairo steps | Signature felts | SNOS tx steps | SNOS s | STWO s |")
print("| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
for group in groups.values():
    assert len(group)==3 and len({r["tx_hash"] for r in group})==3
    accepted=sum(r["admission"]=="accepted" for r in group)
    cells=[group[0]["display_name"],f"{accepted}/3"]
    for k in ["validation_sierra_gas","validation_vm_steps","signature_felts","snos_transaction_steps","snos_seconds","stwo_prove_seconds"]:
        values=[r[k] for r in group if k in r]
        cells.append("—" if not values else f"{median(values):.2f}" if k.endswith("seconds") else f"{mean(values):,.0f}")
    print("| "+" | ".join(cells)+" |")
