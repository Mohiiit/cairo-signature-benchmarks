from pathlib import Path
import struct,sys,json
def words(b):return [x for x, in struct.iter_unpack('<Q',b)]
def encode(pk,sig):
 q=sig[516:-704]
 data=[int.from_bytes(sig[:4],'little')]+words(sig[4:516])+[int.from_bytes(q[816:820],'little')]+words(q[:816]+q[820:]+sig[-704:])
 assert len(data)==len(sig)//8+1 and len(data)<=1553
 n=len(data);data.extend([0]*(1554-n))
 return words(pk)+[n]+[sum(x<<(64*j) for j,x in enumerate(data[i:i+3])) for i in range(0,len(data),3)]
if __name__=='__main__':
 d=Path('../capss/samples')
 for i in range(3):
  v=encode((d/f'1-{i}.pk').read_bytes(),(d/f'1-{i}.sig').read_bytes())
  h=int.from_bytes((d/f'{i}.msg').read_bytes(),'big')
  Path(f'fixtures/full{i}.txt').write_text('\n'.join(map(str,[h,*v]))+'\n')
