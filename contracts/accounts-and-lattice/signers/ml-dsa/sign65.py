"""Ephemeral test signer for ML-DSA-44/87. Use only on a disposable chain."""
from pathlib import Path
import os,subprocess,tempfile,json,sys

def openssl(*args):
    return subprocess.check_output(['openssl',*args])

def pack(data):
    return [hex(int.from_bytes(data[i:i+31], 'little')) for i in range(0,len(data),31)]

def main():
    os.umask(0o077)
    version, action, *args = sys.argv[1:]
    plen,slen = {'44':(1312,2420),'87':(2592,4627),'65':(1952,3309)}[version]
    keys=Path(__file__).resolve().parent/'ephemeral'
    keys.mkdir(exist_ok=True,mode=0o700)
    key=keys/f'key-{version}.pem'
    if not key.exists():
        if action != 'constructor':
            raise SystemExit('Call constructor before signing.')
        with key.open('xb') as f:
            f.write(openssl('genpkey','-algorithm',f'ML-DSA-{version}'))
    der=openssl('pkey','-in',key,'-pubout','-outform','DER')
    assert der[:-plen].endswith(b'\x03\x82'+(plen+1).to_bytes(2,'big')+b'\x00')
    pk=pack(der[-plen:])
    if action == 'constructor':
        print(json.dumps([hex(len(pk)),*pk]))
        return
    if action != 'sign' or len(args)!=1:
        raise SystemExit('Use 44 or 87 followed by constructor or sign 0xHASH')
    message=int(args[0],0)
    assert 0 <= message < 2**251+17*2**192+1
    with tempfile.TemporaryDirectory(dir=keys) as tmp:
        m,s,p=(Path(tmp)/n for n in ['message','signature','public'])
        m.write_bytes(message.to_bytes(32,'big'))
        p.write_bytes(der)
        sig=openssl('pkeyutl','-sign','-rawin','-inkey',key,'-in',m)
        assert len(sig)==slen
        s.write_bytes(sig)
        openssl('pkeyutl','-verify','-rawin','-pubin','-inkey',p,'-keyform','DER','-in',m,'-sigfile',s)
        print(json.dumps(pack(sig)))

if __name__=='__main__':
    main()
