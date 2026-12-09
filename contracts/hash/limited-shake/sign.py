"""Ephemeral research signer for the NIST SP 800-230 initial draft SHAKE-128-24."""
from pathlib import Path
from hashlib import shake_256
import sys,os,struct,json,subprocess,tempfile,fcntl
os.umask(0o077)
base=Path(__file__).resolve().parent
scheme,action,location=sys.argv[1:4]
assert scheme=='draft'
p=Path(location)
def shake(data,n=16):
    return shake_256(data).digest(n)
def build(output,*args):
    subprocess.run([str(base/'tree'),str(output),*map(str,args)],input=secret+seed,check=True)
if action=='keygen' and not p.exists():
    p.mkdir(mode=0o700)
    (p/'seed').write_bytes(os.urandom(48))
data=(p/'seed').read_bytes()
secret,seed,prf=data[:16],data[16:32],data[32:]
if action=='keygen' and not (p/'tree').exists():
    build(p/'tree.part')
    (p/'tree.part').rename(p/'tree')
tree=(p/'tree').open('rb')
def at(i):
    tree.seek(i*16)
    node=tree.read(16)
    assert len(node)==16
    return node
root=at(1)
def output(data):
    print(json.dumps([hex(int.from_bytes(data[i:i+16],'little')) for i in range(0,len(data),16)]))
if action=='keygen':
    output(seed+root)
    sys.exit(0)
assert action=='sign'
with (p/'count').open('a+') as f:
    fcntl.flock(f,fcntl.LOCK_EX)
    f.seek(0)
    count=len(f.read())
    assert count<2**24
    f.write('1')
    f.flush()
    os.fsync(f.fileno())
msg=bytes(2)+int(sys.argv[4],0).to_bytes(32,'big')
r=shake(prf+os.urandom(16)+msg)
digest=shake(r+seed+root+msg,21)
idx=int.from_bytes(digest[18:],'big') % (1<<22)
def h(t,k,a,b,payload):
    return shake(seed+bytes(16)+struct.pack('>4I',t,k,a,b)+payload)
def climb(node,start,siblings,t,k):
    for z in range(1,len(siblings)//16+1):
        sib=siblings[16*(z-1):16*z]
        node=h(t,k,z,start>>1,sib+node if start&1 else node+sib)
        start>>=1
    return node
signature=r
roots=b''
with tempfile.TemporaryDirectory(dir=p) as tmp:
    for i in range(6):
        pos=int.from_bytes(digest[i*3:i*3+3],'big')
        absolute=(i<<24)+pos
        path=Path(tmp)/'path'
        build(path,idx,i,pos)
        auth=path.read_bytes()
        sk=h(6,idx,0,absolute,secret)
        node=climb(h(3,idx,0,absolute,sk),absolute,auth[:-16],3,idx)
        assert node==auth[-16:]
        roots+=node
        signature+=sk+auth[:-16]
message=h(4,idx,0,0,roots)
digits=[(b>>s)&3 for b in message for s in [6,4,2,0]]
checksum=sum(3-v for v in digits)
digits.extend((checksum>>s)&3 for s in [6,4,2,0])
tips=b''
for i,digit in enumerate(digits):
    node=h(5,idx,i,0,secret)
    for j in range(4):
        if j==digit:signature+=node
        if j<3:node=h(0,idx,i,j,node)
    tips+=node
auth=b''.join(at((((1<<22)+idx)>>z)^1) for z in range(22))
assert climb(h(1,idx,0,0,tips),idx,auth,2,0)==root
signature+=auth
assert len(signature)==3856
words=[int.from_bytes(signature[i:i+16],'little') for i in range(0,3856,16)]
packed=[int.from_bytes(seed,'little'),int.from_bytes(root,'little')]
for start in range(0,120,31):
    pairs=[words[2*i]+(words[2*i+1]<<128) for i in range(start,min(start+31,120))]
    packed.append(sum((v>>248)<<(8*i) for i,v in enumerate(pairs)))
    packed.extend(v%2**248 for v in pairs)
packed.append(words[-1])
assert len(packed)==127
print(json.dumps(list(map(hex,packed))))
