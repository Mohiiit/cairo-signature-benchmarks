import hashlib
import json
from pathlib import Path
from Crypto.Cipher import AES

def challenge(m,sig):
    d=hashlib.shake_256(m).digest(32)
    z=hashlib.shake_256(d+sig[-24:]).digest(64)
    key,iv=z[32:48],z[48:]
    cipher=AES.new(key,AES.MODE_ECB)
    lambda_bytes=cipher.encrypt(b''.join((int.from_bytes(iv,'big')^i).to_bytes(16,'big') for i in range(172)))
    return z,lambda_bytes

from hashlib import sha256

def vec(x):return int.from_bytes(x,'little')
def split(data):return [vec(data[i:i+32]) for i in range(0,len(data),32)]
def xtime(v):
    return ((v&int('7'*64,16))<<1)^(((v&int('8'*64,16))>>3)*3)
def mul(v,c):
    out=0
    for i in range(4):
        if (c>>i)&1:out ^= v
        v=xtime(v)
    return out
order=[(1,1),(3,2),(4,1),(2,0),(3,0),(4,2),(4,0),(4,4),(2,2),(4,3),(3,1),(0,0),(3,3),(1,0),(2,1)]
def rows(epk):
    a,b,c=split(epk[:86432]),split(epk[86432:116800]),split(epk[116800:])
    out=[]
    for i in range(73):
        out.append(a[:73-i]+b[:13])
        a=a[73-i:];b=b[13:]
    for i in range(13):
        out.append(c[:13-i]);c=c[13-i:]
    assert not a and not b and not c and len(out)==86
    return out
def run(msg,sig,epk):
    z,lam=challenge(msg,sig)
    l=split(lam);p=rows(epk)
    u=[(n>>e)&15 for n in sig[:215] for e in (0,4)]
    s=[u[i:i+86] for i in range(0,430,86)]
    ps=[[0]*86 for _ in range(5)]
    for k in range(5):
        for i,row in enumerate(p):
            ps[k][i]=l[i] if k==0 else 0
            for j,v in enumerate(row,i):
                ps[k][i]^=mul(v,s[k][j])
    sym=[[0]*5 for _ in range(5)]
    for i in range(5):
        for j in range(5):
            for k in range(86):sym[i][j]^=mul(ps[j][k],s[i][k])
    r=0
    for i,j in reversed(order):
        r=((r<<4)&(2**256-1))^mul(0x8208,r>>252)^sym[i][j]^(sym[j][i] if i!=j else 0)
    return r==vec(z[:32])
if __name__=='__main__':
    epk=Path('kits/mayo.epk').read_bytes()
    pk=Path('kits/mayo.pk').read_bytes()
    assert len(pk) == 2928 and len(epk) == 119712 and epk[116800:] == pk[16:]
    assert epk[:116800] == AES.new(pk[:16],AES.MODE_CTR,nonce=b'',initial_value=0).encrypt(bytes(116800))
    for item in json.loads(Path('kits/mayo-vectors.json').read_text()):
        m=bytes.fromhex(item['msg']);sig=bytes.fromhex(item['sig'])
        assert run(m,sig,epk)
        assert not run(m,bytes([sig[0]^1])+sig[1:],epk)
        print('Independent GF(16) matrix and SHAKE/AES accepted original, rejected changed signature')
