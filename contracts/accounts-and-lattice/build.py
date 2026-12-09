"""Build account packages from source and check the frozen class identity and/or file hashes."""
from pathlib import Path
import concurrent.futures
import hashlib
import json
import os
import subprocess
import sys

base = Path(__file__).resolve().parent
cases = json.loads((base/'classes.json').read_text())
wanted = sys.argv[1:] or list(cases)
groups = {}
for name in wanted:
    row = cases[name]
    groups.setdefault(row['directory'], []).append(name)

def build(item):
    path, names = item
    row = cases[names[0]]
    root = base/path
    version = row['scarb']
    compiler = os.environ.get('SCARB210' if version=='2.10.1' else 'SCARB218', 'scarb')
    env = dict(os.environ, ASDF_SCARB_VERSION=version, RAYON_NUM_THREADS='2', TOKIO_WORKER_THREADS='1')
    assert subprocess.check_output([compiler,'--version'],env=env,text=True).split()[:2]==['scarb',version]
    args = [compiler,'--manifest-path',str(root/'Scarb.toml'),'--profile',row['profile'],'build']
    if (root/'pq-accounts/contracts').is_dir():
        args += ['-p','pq_accounts']
    r = subprocess.run(args,env=env,cwd=root,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    if r.returncode: raise RuntimeError(path+'\n'+r.stdout[-3500:])
    outputs={}
    for name in names:
        case=cases[name];stem=root/'target'/case['profile']/case['stem']
        actual = json.loads(subprocess.check_output(['node',base/'tools/id.mjs',stem],text=True))
        if case.get('identity'):
            assert all(actual.get(k)==v for k,v in case['identity'].items()),(name,actual,case['identity'])
        for suffix,digest in case.get('sha256',{}).items():
            file=Path(str(stem)+'.'+suffix)
            assert hashlib.sha256(file.read_bytes()).hexdigest()==digest,(name,file.name)
        outputs[name]=actual
    print(path,', '.join(outputs),flush=True)
    return outputs
if __name__=='__main__':
    result={}
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get('BUILD_JOBS','1'))) as pool:
        for values in pool.map(build,groups.items()):
            result.update(values)
    (base/'rebuilt-identities.json').write_text(json.dumps(result,indent=2)+'\n')

