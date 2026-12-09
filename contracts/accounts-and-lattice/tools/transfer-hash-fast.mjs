import fs from 'node:fs';
import {execFileSync} from 'node:child_process';
import {Account,ec,hash,stark,transaction} from 'starknet';
import {expectedChain,provider,funder,url,calls,token} from './common.mjs';
const load=p=>JSON.parse(fs.readFileSync(p));
const write=(p,x)=>fs.writeFileSync(p,JSON.stringify(x,(_,v)=>typeof v==='bigint'?'0x'+v.toString(16):v,2)+'\n');
const state=fs.existsSync('state.json')?load('state.json'):{rows:[]},save=()=>write('state.json',state);
const sleep=ms=>new Promise(resolve=>setTimeout(resolve,ms));
const safe=e=>String(e.message??e).replace(/0x[0-9a-f]{15,}/ig,'[hex]').slice(-1500);
const config=load('config.json');
const pk=load('pubkey.json');
const sign=h=>JSON.parse(execFileSync(config.python,[config.dir+'/sign.py',config.scheme,'sign',config.key,h],{cwd:config.dir,timeout:400000}));
const guid=ec.starkCurve.poseidonHash(BigInt('0x'+Buffer.from('Argent Hash Owner').toString('hex')),ec.starkCurve.poseidonHashMany(pk.map(BigInt)));
const keyHash='0x'+ec.starkCurve.poseidonHashMany(pk.map(BigInt)).toString(16);
const ids={library:load('library-id.json'),account:load('account-id.json')};
const constructor=['5',keyHash,'1',ids.library.classHash];
const stems={library:ids.library.base,account:ids.account.base};
const same=(x,y)=>BigInt(x)===BigInt(y);
const resourceBounds={
  l1_gas:{max_amount:0n,max_price_per_unit:1n},
  l1_data_gas:{max_amount:512n,max_price_per_unit:1n},
  l2_gas:{max_amount:120000000n,max_price_per_unit:150000n}
};
async function rpc(method,params){
 const response=await fetch(url,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({jsonrpc:'2.0',id:1,method:'starknet_'+method,params})});
 const r=await response.json();
 if(r.error)throw Error(JSON.stringify(r.error));
 return r.result;
}
async function receipt(tx){
 for(let i=0;i<160;i++){
  let r;
  try{r=await provider.getTransactionReceipt(tx)}
  catch(e){if(!/not found|not received|29:|not exist/i.test(e.message))throw e}
  if(r?.block_hash&&r.block_number!=null&&await provider.getBlockNumber()>=r.block_number){
   if(r.execution_status!=='SUCCEEDED')throw Error('receipt failed at '+r.block_number);
   const block=await rpc('getBlockWithTxHashes',[{block_number:r.block_number}]);
   if(block.transactions.length!==1||!same(block.transactions[0],tx))throw Error('mixed block');
   const raw=await rpc('getTransactionReceipt',[tx]);
   write('public/receipt-'+r.block_number+'.json',raw);
   return {hash:tx,block:r.block_number,status:r.execution_status,resources:raw.execution_resources};
  }
  await sleep(500);
 }
 throw Error('unconfirmed '+tx);
}
async function declare(key){
 const id=ids[key],stem=stems[key];
 const contract=load(stem+'.contract_class.json');
 const casm=load(stem+'.compiled_contract_class.json');
 if(hash.computeContractClassHash(contract)!==id.classHash||hash.computeCompiledClassHash(casm,'0.14.2')!==id.compiledClassHash)throw Error('artifact identity changed');
 if(!state[key]){
  const t=await funder.declareIfNot({contract,classHash:id.classHash,compiledClassHash:id.compiledClassHash},{tip:0n});
  state[key]={...id,declare:t.transaction_hash?await receipt(t.transaction_hash):'known'};save();console.log(key,'declared',JSON.stringify(state[key]));
 }
 const compiled=await rpc('getCompiledCasm',[id.classHash]);
 if(!same(hash.computeCompiledClassHash(compiled,'0.14.2'),id.compiledClassHash))throw Error('different RPC executable');
 write('public/'+key+'-rpc-casm.json',compiled);
}
async function run(){
 if(!same(await provider.getChainId(),expectedChain))throw Error('wrong isolated node');
 fs.mkdirSync('public',{recursive:true});
 await declare('library');await declare('account');
 if(!state.address){
  const t=await funder.deploy({classHash:ids.account.classHash,constructorCalldata:constructor,salt:stark.randomAddress(),unique:false},{tip:0n});
  state.deployment=await receipt(t.transaction_hash);state.address=t.contract_address[0];save();
 }
 const address=state.address;
 const view=async(entrypoint,calldata=[])=>provider.callContract({contractAddress:address,entrypoint,calldata});
 if(!same(await provider.getClassHashAt(address),ids.account.classHash))throw Error('unexpected class');
 const [ot,og,gg,ons,accountName,version]=await Promise.all(['get_owner_type','get_owner_guid','get_guardian','get_owners_guids','get_name','get_version'].map(n=>view(n)));
 if(Number(ot[0])!==5||!same(og[0],guid)||BigInt(gg[0])!==0n||BigInt(ons[0])!==1n||!same(ons[1],guid))throw Error('unexpected owner or guardian');
 state.identity={ot,og,gg,ons,accountName,version,constructor};save();
 if(!state.funding){
  const t=await funder.execute([{contractAddress:token,entrypoint:'transfer',calldata:[address,String(20n*10n**18n),'0']}],{tip:0n});
  state.funding=await receipt(t.transaction_hash);save();console.log('funded',state.funding.block);
 }
 let mode='valid';
 const signer={async signTransaction(call,d){
  const h=hash.calculateInvokeTransactionHash({...d,senderAddress:d.walletAddress,compiledCalldata:transaction.getExecuteCalldata(call,d.cairoVersion),nonceDataAvailabilityMode:stark.intDAM(d.nonceDataAvailabilityMode),feeDataAvailabilityMode:stark.intDAM(d.feeDataAvailabilityMode)});
  if(mode==='legacy')return ['0x1','0x2'];
  if(mode==='bad-binding'||mode==='bad-length'){
    const replay=load('last-signed.json').signature.slice();
    replay[5]=h;
    replay[mode==='bad-binding'?4:6]='0x0';
    return replay;
  }
  if(mode==='invalid')return load('last-signed.json').signature;
  const payload=sign(h);
  if(payload.length!==config.length || !pk.every((x,i)=>same(x,payload[i]))) throw Error('wire length or public key mismatch');
  const signature=['1','5',keyHash,String(payload.length+3),keyHash,h,String(payload.length),...payload];
  write('last-signed.json',{hash:h,signature});
  write('public/signed-input-'+h+'.json',{hash:h,signature});
  return signature;
 }};
 const owner=new Account({address,signer,provider,cairoVersion:'1'});
 for(let i=state.rows.length;i<3;i++){
  let t;
  try{t=await owner.execute(calls,{resourceBounds,tip:0n,skipValidate:false})}
  catch(e){
   const reason=safe(e);
   if(!/55:|41:|out of gas|validation failed|validation failure/i.test(reason))throw e;
   state.failed={reason,nonce:await owner.getNonce()};save();
   console.log('validation rejected',reason);
   process.exitCode=2;return;
  }
  const r=await receipt(t.transaction_hash),h=t.transaction_hash;
  const [tx,trace,block]=await Promise.all([rpc('getTransactionByHash',[h]),rpc('traceTransaction',[h]),rpc('getBlockWithTxHashes',[{block_number:r.block}])]);
  const vi=trace.validate_invocation;
  write('public/signed-'+r.block+'.json',{tx,block,trace,ownerGuid:og[0],constructor});
  const inner=vi.calls?.find(v=>v.class_hash&&same(v.class_hash,ids.library.classHash));
  if(tx.signature.length!==config.length+7||!same(h,load("last-signed.json").hash)||!same(vi.class_hash,ids.account.classHash)||!same(vi.contract_address,address)||BigInt(vi.result[0])!==0x56414c4944n||!inner||BigInt(inner.result[0])!==1n)throw Error('wrong validation path');
  const row={...r,signatureFelts:tx.signature.length,validation:vi.execution_resources,verifier:inner.execution_resources,execution:trace.execute_invocation.execution_resources};
  state.rows.push(row);save();console.log('accepted',JSON.stringify(row));
 }

 write('blocks.json',state.rows.map(r=>r.block));
 for(const variant of ['invalid','legacy','bad-binding','bad-length']){
  if(state[variant])continue;
  const before=await owner.getNonce();mode=variant;
  let reason;
  try{await owner.execute(calls,{resourceBounds,tip:0n,skipValidate:false})}
  catch(e){reason=safe(e);if(!/55:|41:|validation fail|argent[/.]|invalid.signature/i.test(reason))throw e}
  if(!reason||!same(before,await owner.getNonce()))throw Error('negative control did not reject or consumed nonce');
  state[variant]={rejected:true,nonceUnchanged:true,reason};save();console.log('negative',variant,reason);
 }
}
run().catch(e=>{console.error(safe(e));process.exitCode=1});
