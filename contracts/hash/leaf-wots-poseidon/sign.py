"""Isolated lab only. keygen creates a fresh private directory, sign atomically reserves a leaf."""
from pathlib import Path
import os,sys,subprocess
os.umask(0o077)
_,scheme,action,key,*args=sys.argv
if scheme!='leaf' or action not in ('keygen','sign'):
    raise ValueError('Expected leaf keygen PATH or leaf sign PATH HASH')
p=Path(key).absolute()
base=Path(__file__).resolve().parent
if action=='keygen':
    if args or p.exists() or p.is_symlink():raise ValueError('Use an unused path')
    cmd=['node','--no-warnings',str(base/'gen.mjs'),str(p)]
else:
    if len(args)!=1 or not 0<=int(args[0],0)<2**251+17*2**192+1:raise ValueError('Invalid hash')
    if p.is_symlink() or not p.is_dir() or p.stat().st_mode & 0o077:raise ValueError('Expected private key directory')
    for name in ('ledger.sqlite','seed.bin','tree.json','ctor.json'):
        f=p/name
        if f.is_symlink() or not f.is_file() or f.stat().st_nlink!=1 or f.stat().st_mode&0o077:raise ValueError('Unsafe key file')
    cmd=['node','--no-warnings',str(base/'cli.mjs'),str(p),hex(int(args[0],0))]
subprocess.run(cmd,check=True)
