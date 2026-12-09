#!/bin/sh
set -eu
git clone https://github.com/eyalr0/sphincsplusc.git plusc
git -C plusc checkout --detach f36a76b208f872aa498ae1e542047276bd7139ec
curl -fsSL https://csrc.nist.gov/csrc/media/Projects/pqc-dig-sig/documents/round-1/submission-pkg/SPHINCS-ALPHA-submission.zip -o alpha.zip
python3 - <<'PY'
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile
from shutil import copyfileobj
path=Path('alpha.zip')
assert sha256(path.read_bytes()).hexdigest() == '36de951e68b9f4c702f8cb07d15da4a1b5118eae60aeed8c54f62ea6354cf38c'
with ZipFile(path) as src:
    for f in src.infolist():
        parts=Path(f.filename).parts
        if len(parts)==4 and parts[:3]==('SPHINCS-ALPHA','Reference_Implementation','sphincs-a-shake-128s') and not f.is_dir() and parts[-1] not in ('.','..'):
            out=Path('alpha')/parts[-1]
            out.parent.mkdir(exist_ok=True)
            with src.open(f) as handle,out.open('wb') as target: copyfileobj(handle,target)
    # Some builds reference shared headers from nested parameter folders.
    for f in src.infolist():
        parts=Path(f.filename).parts
        if len(parts)>4 and parts[:3]==('SPHINCS-ALPHA','Reference_Implementation','sphincs-a-shake-128s') and not f.is_dir() and '..' not in parts[3:]:
            out=Path('alpha').joinpath(*parts[3:])
            out.parent.mkdir(parents=True,exist_ok=True)
            with src.open(f) as handle,out.open('wb') as target: copyfileobj(handle,target)
PY
for project in sphincs-c-published sphincs-c-blake sphincs-c-poseidon; do (cd "$project" && sh build.sh); done
