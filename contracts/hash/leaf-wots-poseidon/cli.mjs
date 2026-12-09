import {openSigner} from './sign.mjs';
const s=openSigner(process.argv[2]);
try {
 const sig=s.sign(process.argv[3]);
 console.log(JSON.stringify([s.ctor[0],s.ctor[2],...sig].map(x=>'0x'+BigInt(x).toString(16))));
} finally {s.close()}
