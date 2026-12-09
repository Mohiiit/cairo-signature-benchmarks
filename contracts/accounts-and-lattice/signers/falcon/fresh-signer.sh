#!/bin/bash
set -euo pipefail
umask 077
test ! -e private.json
python3 -m venv py
py/bin/python3 -m pip install 'numpy==2.0.2' 'pycryptodome==3.23.0' 'beartype==0.23.1'
py/bin/python3 falcon_signer.py keygen --key "$PWD/private.json" --falcon-py "$PWD/falcon"
