import fs from 'node:fs';
import { DatabaseSync } from 'node:sqlite';
import {resolve} from 'node:path';
import {LeafKeys,LeafLedger,treeFromJson,rootOf,pubSeedOf,verify,txLeaves,felt} from './leaf/signer/dist/index.js';
export function openSigner(name='lab') {
 
 const dir=resolve(name)+'/';
 const seed=fs.readFileSync(dir+'seed.bin'), tree=treeFromJson(fs.readFileSync(dir+'tree.json','utf8'));
 const ctor=JSON.parse(fs.readFileSync(dir+'ctor.json','utf8'));
 if(tree.epoch!==0||tree.height!==9||rootOf(tree)!==BigInt(ctor[0])||tree.pubSeed!==pubSeedOf(seed)||BigInt(ctor[2])!==tree.pubSeed||BigInt(ctor[1])!==9n)throw Error('key/tree mismatch');
 const path=dir+'ledger.sqlite';
 if(!fs.statSync(path).isFile())throw Error('ledger unavailable');
 const db=new DatabaseSync(path,{timeout:10000});
 db.exec('PRAGMA synchronous=FULL;PRAGMA busy_timeout=10000;');
 const read=()=>db.prepare('SELECT next FROM keystate WHERE id=1 AND root=?').get(ctor[0])?.next;
 const max=txLeaves(tree.height);
 function reserve(floor=0,skipOnly=false) {
   if(!Number.isSafeInteger(floor)||floor<0||floor>max)throw Error('invalid floor');
   db.exec('BEGIN IMMEDIATE');
   try {
     const next=read();
     if(!Number.isSafeInteger(next)||next<0)throw Error('missing ledger record');
     const idx=Math.max(next,floor);
     if(!skipOnly && idx>=max)throw Error('leaf exhausted');
     const result=db.prepare('UPDATE keystate SET next=? WHERE id=1 AND next=? AND root=?').run(idx+(skipOnly?0:1),next,ctor[0]);
     if(result.changes!==1)throw Error('ledger conflict');
     db.exec('COMMIT');
     return idx;
   } catch(e){db.exec('ROLLBACK');throw e}
 }
 const keys=new LeafKeys(seed,tree,new LeafLedger({epoch:0,nextTx:0,nextMsg:0}));
 function sign(hash) {
   if(typeof hash==='number')throw Error('use bigint or canonical string for a transaction hash');
   const msg=felt(hash);
   const idx=reserve();
   const sig=keys.signWithLeaf(msg,idx);
   if(sig.length!==76||sig[0]!==BigInt(idx)||!verify(sig.slice(1,67),msg,idx,sig.slice(67),keys.root,tree.pubSeed,tree.epoch))throw Error('local verification failed');
   return sig.map(x=>'0x'+x.toString(16));
 }
 return {sign, read, ctor, advance:floor=>reserve(floor,true),close:()=>db.close()};
}
let lab;
export function sign(hash){return (lab??=openSigner()).sign(hash)}
