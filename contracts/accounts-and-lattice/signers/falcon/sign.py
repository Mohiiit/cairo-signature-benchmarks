from pathlib import Path
import sys,json
p=Path(__file__).resolve().parent

import falcon_signer as x
key=x.load_key(p/'private.json')
if sys.argv[1]=='constructor':
 print(json.dumps([len(key['public_key']),*key['public_key']]))
else:
 _,_,mul,_=x.load_falcon_modules(p/'falcon')
 print(json.dumps(x.as_hex(x.sign_hash(int(sys.argv[2],0),key,mul,x.H2P_BY_SCHEME[sys.argv[1]]))))
