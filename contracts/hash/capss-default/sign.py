from pack import *
import os,subprocess as sp
os.umask(0o077)
_,scheme,action,path,*argv=sys.argv
msg=int(argv[0],16).to_bytes(32,'big') if argv else b''
r=sp.check_output([str(Path(__file__).resolve().parent/'signer-reference/sign-public'),action,path],input=msg)
print(json.dumps(list(map(hex,words(r) if action=='keygen' else encode(r[:64],r[64:])))))
