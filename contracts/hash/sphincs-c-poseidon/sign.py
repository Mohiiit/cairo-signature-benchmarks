"""Custom Hades replacement in a reference-derived C signer. No seed material is logged."""
from pathlib import Path
from ctypes import CDLL, create_string_buffer, c_size_t, c_ulonglong, byref
import json,sys,os
profiles = {'pluscp':(14904,190,21,35)}

def lib(name):
    size = profiles[name][0]
    c=CDLL(str(Path(__file__).resolve().parent/(name+'.so')))
    import ctypes
    from poseidon_py.c_bindings import LOADER
    LOADER.load_c_lib()
    c.install_permutation.argtypes=[ctypes.c_void_p]
    c.install_permutation.restype=None
    c.install_permutation(ctypes.cast(LOADER.c_lib.permutation_3,ctypes.c_void_p))
    c.crypto_sign_bytes.restype=c_ulonglong
    assert c.crypto_sign_bytes()==size
    assert c.crypto_sign_secretkeybytes()==64 and c.crypto_sign_publickeybytes()==32
    return c

def little(b):return int.from_bytes(b,'little')
def pkwords(pk):return [little(pk[:16]),little(pk[16:])]
def pack(name,sig):
    size,fors,d,layer=profiles[name]
    assert len(sig)==size
    if name=='pluscp':
        cs=sig[16:20]
        pos=20+fors*16
        ordered=sig[:16]+sig[20:pos]
        for _ in range(d):
            ordered+=sig[pos:pos+16*layer]
            pos+=16*layer
            cs+=sig[pos:pos+4]
            pos+=4
        assert pos==len(sig)
        sig=ordered+cs
    words=[]
    while len(sig)>=32:
        group=min(31,len(sig)//32)
        pairs=[sig[32*i:32*i+32] for i in range(group)]
        words.append(little(bytes(p[16] for p in pairs)))
        words.extend(little(p[:16]+p[17:]) for p in pairs)
        sig=sig[group*32:]
    if sig: words.append(little(sig))
    assert len(words)==(size+30)//31
    return words

def gen(name):
    c=lib(name)
    pk,sk=create_string_buffer(32),create_string_buffer(64)
    assert c.crypto_sign_keypair(pk,sk)==0 and sk.raw[32:]==pk.raw
    return pk.raw,sk.raw

def sign(name,sk,msg):
    c=lib(name)
    sig=create_string_buffer(profiles[name][0])
    n=c_size_t()
    assert c.crypto_sign_signature(sig,byref(n),msg,len(msg),sk)==0 and n.value==len(sig)
    assert c.crypto_sign_verify(sig,n.value,msg,len(msg),sk[32:])==0
    bad=msg[:-1]+bytes([msg[-1]^1])
    assert c.crypto_sign_verify(sig,n.value,bad,len(msg),sk[32:])!=0
    return sig.raw

if __name__=='__main__':
    os.umask(0o077)
    name,cmd,filename,*args=sys.argv[1:]
    if cmd=='keygen' and not args:
        pk,sk=gen(name)
        with open(filename,'xb') as f:f.write(name.encode()+b'\n'+sk)
        out=pkwords(pk)
    elif cmd=='sign' and len(args)==1:
        label,sk=Path(filename).read_bytes().split(b'\n',1)
        assert label==name.encode() and len(sk)==64
        h=int(args[0],0)
        assert 0<=h<2**251+17*2**192+1
        out=pkwords(sk[32:])+pack(name,sign(name,sk,h.to_bytes(32,'big')))
    else:raise ValueError('use SCHEME keygen FILE or SCHEME sign FILE 0xHASH')
    print(json.dumps(list(map(hex,out))))
