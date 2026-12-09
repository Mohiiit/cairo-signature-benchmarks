"""Fresh HSS with one in-memory H5 key used to certify all 32 independent H10 children."""
import argparse,fcntl,json,os,secrets
from pathlib import Path
import standard as lms

def pkbytes(pk):
    t,o,i,r=pk
    return lms.u32(t)+lms.u32(o)+i.to_bytes(16,'little')+r.to_bytes(24,'little')

def keygen(base):
    base.mkdir(mode=0o700,exist_ok=False)
    lms.SUITES['parent']=(24,20,14,101)
    parent=lms.Lms('parent',secrets.token_bytes(40))
    nodes=[None]*64
    for q in range(32):
        value=parent.h(parent.identifier+lms.u32(q)+b'\x80\x80'+parent.lmots(q,[3]*101))
        nodes[32+q]=parent.h(parent.identifier+lms.u32(32+q)+b'\x82\x82'+value)
    for r in range(31,0,-1):
        nodes[r]=parent.parent(r,nodes[2*r],nodes[2*r+1])
    pk=[2,*parent.public(nodes[1])]
    children=[]
    for q in range(32):
        child=lms.generate('shake24',base/str(q))
        r=q+32
        auth=[]
        while r>1:
            auth.append(nodes[r^1])
            r//=2
        cert=parent.sign(q,nodes[1],pkbytes(child),b''.join(auth))
        assert len(cert)==110 and cert[0]==q
        children.append(dict(pk=child,cert=cert))
    # No parent secret is serialized. A crash during generation requires a fresh directory.
    lms.save(base/'manifest',json.dumps(dict(pk=pk,children=children)).encode())
    lms.flush_directory(base)
    lms.flush_directory(base.parent)
    return pk

def sign(base,value):
    with (base/'manifest').open('rb') as f:
        fcntl.flock(f,fcntl.LOCK_EX)
        m=json.load(f)
        assert len(m['children'])==32 and len(m['pk'])==5
        for q,child in enumerate(m['children']):
            directory=base/str(q)
            counter=(directory/'next').read_bytes()
            if len(counter)!=4 or int.from_bytes(counter,'big')>1024:
                raise ValueError('corrupt state')
            if int.from_bytes(counter,'big')==1024:
                continue
            signed=lms.sign('shake24',directory,value)
            if signed[:4]!=child['pk'] or child['cert'][0]!=q:
                raise ValueError('child mismatch')
            return m['pk']+[1]+child['cert']+signed
    raise ValueError('HSS exhausted')

if __name__=='__main__':
    os.umask(0o077)
    p=argparse.ArgumentParser()
    p.add_argument('scheme',choices=['hss24'])
    p.add_argument('op',choices=['keygen','sign'])
    p.add_argument('directory',type=Path)
    p.add_argument('hash',nargs='?',type=lambda v:int(v,0))
    args=p.parse_args()
    if (args.op=='sign')!=(args.hash is not None):
        p.error('hash required only for sign')
    result=keygen(args.directory) if args.op=='keygen' else sign(args.directory,args.hash)
    print(json.dumps([hex(x) for x in result]))
