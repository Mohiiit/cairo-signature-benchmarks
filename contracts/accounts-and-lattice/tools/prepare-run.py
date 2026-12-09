"""Prepare a fresh local work directory for one benchmark account."""
import argparse
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

tools = Path(__file__).resolve().parent
root = tools.parent
classes = json.loads((root/'classes.json').read_text())
modes = {'stark':'argent-stark', 'hash':'argent-hash','hash-fast':'argent-hash-fast', 'falcon':'argent-falcon-inline','falcon-stored':'argent-falcon-stored','ml44':'argent-ml44'}
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('mode',choices=modes)
parser.add_argument('directory',type=Path)
parser.add_argument('--library-stem',type=Path,help='Hash verifier artifact path without .contract_class.json')
parser.add_argument('--signer',type=Path,help='Hash signer sign.py with SCHEME keygen DIR and SCHEME sign DIR HASH')
parser.add_argument('--scheme',help='Hash signer scheme name')
parser.add_argument('--payload-felts',type=int,help='Hash signer payload length before account framing')
parser.add_argument('--python',default=sys.executable,help='Interpreter with the hash signer dependencies installed')
args=parser.parse_args()
if args.mode in {'hash','hash-fast'} and not all((args.library_stem,args.signer,args.scheme,args.payload_felts)):
    parser.error('hash modes require --library-stem, --signer, --scheme and --payload-felts')
os.umask(0o077)
d=args.directory.resolve()
d.mkdir(parents=True,exist_ok=False)
def artifact(name):
    row=classes[name]
    return root/row['directory']/'target'/row['profile']/row['stem']
def record(label,stem,expected=None):
    actual=json.loads(subprocess.check_output(['node',tools/'id.mjs',stem]))
    if expected is not None:
        assert actual['classHash']==expected['classHash'] and actual['compiledClassHash']==expected['compiledClassHash']
    actual['base']=str(stem)
    (d/(label+'-id.json')).write_text(json.dumps(actual,indent=2)+'\n')
account=modes[args.mode]
record('account',artifact(account),classes[account]['identity'])
if args.mode in {'falcon','falcon-stored','ml44'}:
    name=args.mode+'-library'
    record('library',artifact(name),classes[name]['identity'])
if args.mode in {'falcon','falcon-stored'}:
    for f in ('sign.py','falcon_signer.py','fresh-signer.sh'):
        shutil.copy2(root/'signers/falcon'/f,d/f)
elif args.mode=='ml44':
    shutil.copy2(root/'signers/ml-dsa/sign.py',d/'sign.py')
    for f in ('transactions','traces','receipts'):
        (d/f).mkdir()
elif args.mode in {'hash','hash-fast'}:
    record('library',args.library_stem.resolve())
    signer=args.signer.resolve()
    config={'python':args.python,'dir':str(signer.parent),'scheme':args.scheme,'key':str(d/'key-material'),'length':args.payload_felts}
    if signer.name!='sign.py': parser.error('hash signer interface expects file named sign.py')
    key=json.loads(subprocess.check_output([args.python,signer,args.scheme,'keygen',config['key']],cwd=signer.parent))
    (d/'config.json').write_text(json.dumps(config,indent=2)+'\n')
    (d/'pubkey.json').write_text(json.dumps(key)+'\n')
print('Prepared', d)
print('Driver:',tools/('transfer-'+args.mode+'.mjs'))
