"""Bijective felt encoding for RFC 9858 LMS-SHAKE H10 W2. No changes to the signing algorithm."""
import argparse, json, os
from pathlib import Path
from standard import generate, sign, SUITES
U128=(1<<128)-1
U192=(1<<192)-1
U251=(1<<251)-1

def validate(yes):
    if not yes:
        raise ValueError('noncanonical LMS input')

def pack(scheme,words):
    small=scheme=='shake24'
    validate(scheme in SUITES)
    v=[int(str(x),0) for x in words]
    pk,offset,total=(4,108,119) if small else (5,275,296)
    validate(len(v)==total and all(x>=0 for x in v))
    validate(v[:2]==([21,14] if small else [16,10]) and v[2]<=U128)
    q,ots=v[pk:pk+2]
    typ=v[offset]
    validate(q<1024 and [typ,ots]==v[:2])
    values=v[pk+2:offset]+v[offset+1:]
    validate(all(x<=(U192 if small else U128) for x in v[3:pk]+values))
    if not small:
        full=[a+(b<<128) for a,b in zip(values[0::2],values[1::2])]
        lows=[x & U251 for x in full]
        extra=[]
        for g,meta in enumerate([q,ots,typ]):
            chunk=full[48*g:48*g+48]
            strip=[sum((x>>251)<<(5*i) for i,x in enumerate(row)) for row in [chunk[:24],chunk[24:]]]
            extra.append(strip[0]+((meta&255)<<120)+(strip[1]<<128)+((meta>>8)<<248))
        return v[:pk]+lows+extra
    tail=[(x>>shift)&((1<<64)-1) for x in values[86:] for shift in (0,64,128)]
    packed=[x+((a&((1<<59)-1))<<192) for x,a in zip(values[:78],tail)]
    for g,x in enumerate(values[78:86]):
        parts=tail[10*g:10*g+10]
        side=sum((a>>59)<<(5*i) for i,a in enumerate(parts))
        side+={0:ots<<50,1:typ<<50,7:q<<40}.get(g,0)
        packed.append(x+(side<<192))
    return v[:pk]+packed

def unpack(scheme,words):
    small=scheme=='shake24'
    v=[int(str(x),0) for x in words]
    validate(len(v)==(90 if small else 152) and all(0<=x<=U251 for x in v))
    if not small:
        values=[]; metadata=[]
        for g,side in enumerate(v[149:]):
            metadata.append(((side>>120)&255)+((side>>248)<<8))
            for j,body in enumerate(v[5+48*g:5+48*g+48]):
                h=(side>>(128*(j//24)+5*(j%24)))&31
                full=body+(h<<251)
                values.extend([full&U128,full>>128])
        q,ots,typ=metadata
        out=v[:5]+[q,ots]+values[:268]+[typ]+values[268:]
    else:
        side=[x>>192 for x in v[82:]]
        ots,typ,q=side[0]>>50,side[1]>>50,side[7]>>40
        values=[x&U192 for x in v[4:]]
        tail=[(x>>192)+(((side[i//10]>>(5*(i%10)))&31)<<59) for i,x in enumerate(v[4:82])]
        for i in range(0,78,3):
            values.append(tail[i]+(tail[i+1]<<64)+(tail[i+2]<<128))
        out=v[:4]+[q,ots]+values[:102]+[typ]+values[102:]
    validate(pack(scheme,out)==v)
    return out

if __name__=='__main__':
    os.umask(0o077)
    p=argparse.ArgumentParser()
    p.add_argument('scheme',choices=list(SUITES))
    p.add_argument('op',choices=['keygen','sign'])
    p.add_argument('directory',type=Path)
    p.add_argument('hash',nargs='?',type=lambda x:int(x,0))
    args=p.parse_args()
    if (args.op=='sign')!=(args.hash is not None):
        p.error('supply exactly one transaction hash for sign')
    if args.op=='keygen':
        result=generate(args.scheme,args.directory)
    else:
        raw=sign(args.scheme,args.directory,args.hash)
        result=pack(args.scheme,raw)
        validate(unpack(args.scheme,result)==raw)
    print(json.dumps(list(map(hex,result))))
