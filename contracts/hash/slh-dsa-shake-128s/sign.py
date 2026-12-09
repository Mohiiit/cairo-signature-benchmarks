"""Ephemeral test signer for SLH-DSA-SHAKE-128s. Use only on a disposable chain."""
from pathlib import Path
import os,subprocess,tempfile,json,sys

def openssl(*args):
    return subprocess.check_output(['openssl',*args])

def pack(data):
    return [hex(int.from_bytes(data[i:i+31], 'little')) for i in range(0,len(data),31)]

def main():
    os.umask(0o077)
    version, action, location, *args = sys.argv[1:]
    plen,slen = {'128':(32,7856)}[version]
    keys=Path(location)
    keys.mkdir(exist_ok=True,mode=0o700)
    key=keys/f'key-{version}.pem'
    if not key.exists():
        if action != 'keygen':
            raise SystemExit('Call constructor before signing.')
        with key.open('xb') as f:
            f.write(openssl('genpkey','-algorithm','SLH-DSA-SHAKE-128s'))
    der=openssl('pkey','-in',key,'-pubout','-outform','DER')
    assert der[:-plen].endswith(bytes([3,33,0]))
    pk=pack(der[-plen:])
    if action == 'keygen':
        print(json.dumps(pk))
        return
    if action != 'sign' or len(args)!=1:
        raise SystemExit('Use 128 followed by constructor or sign 0xHASH')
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
        m.write_bytes((message^1).to_bytes(32,'big'))
        assert subprocess.run(['openssl','pkeyutl','-verify','-rawin','-pubin','-inkey',p,'-keyform','DER','-in',m,'-sigfile',s],capture_output=True).returncode==1
        print(json.dumps(pk+pack(sig)))

if __name__=='__main__':
    main()
