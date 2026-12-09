import fs from 'node:fs';
import {execFileSync} from 'node:child_process';
import {Account,hash,stark,transaction} from 'starknet';
import {expectedChain,provider,funder,dst,token,calls,url} from './common.mjs';

const out = 'confirmed.json';
const load = p => JSON.parse(fs.readFileSync(p));
const state = fs.existsSync(out) ? load(out) : {transfers:[]};
const dump = (p, x) => fs.writeFileSync(p,JSON.stringify(x, (_,y)=>typeof y==='bigint'?'0x'+y.toString(16):y,2)+'\n');
const checkpoint = ()=>dump(out,state);
const sleep = ms => new Promise(resolve=>setTimeout(resolve,ms));
const signing = (...args) => JSON.parse(execFileSync('python3',['sign.py','44',...args]));
async function receipt(h){
  for(let i=0;i<200;i++){
    let r;
    try{ r=await provider.getTransactionReceipt(h); }
    catch(e){ if(!/not found|not received|29:|not exist/i.test(String(e)))throw e; }
    if(r?.block_hash && r.block_number<=await provider.getBlockNumber()){
      if(r.execution_status!=='SUCCEEDED')throw Error('Unsuccessful transaction '+h);
      return r;
    }
    await sleep(350);
  }
  throw Error('Receipt timeout '+h);
}
const rpc = async (method,params) => {
 const result=await fetch(url,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({method:'starknet_'+method,params,id:1,jsonrpc:'2.0'})}).then(r=>r.json());
 if(result.error)throw Error(JSON.stringify(result.error)); return result.result;
};
async function accepted(kind,h){
  const r=await receipt(h);
  dump('receipts/'+kind+'.json',await rpc('getTransactionReceipt',[h]));
  console.log(kind,r.block_number,h);
  return {hash:h,block:r.block_number,block_hash:r.block_hash,gas:r.execution_resources.l2_gas};
}
async function run(){
  state.chainId=await provider.getChainId();
  if(BigInt(state.chainId)!==BigInt(expectedChain))throw Error('Wrong isolated chain ID');
  const lib=load('library-id.json'), acct=load('account-id.json');
  const lc=load(lib.base+'.contract_class.json');
  if (hash.computeContractClassHash(lc)!==lib.classHash)throw Error('library mismatch');
  state.library=lib;
  if(!state.declareLibrary){
    const t=await funder.declareIfNot({contract:lc,classHash:lib.classHash,compiledClassHash:lib.compiledClassHash},{tip:0n});
    state.declareLibrary=t.transaction_hash?await accepted('declare-library',t.transaction_hash):'Previously declared';checkpoint();
  }
  const base=acct.base;
  const publicKey=signing('constructor'),keyHash=hash.computePoseidonHashOnElements(publicKey.slice(1));
  if(state.keyHash&&state.keyHash!==keyHash)throw Error('different signer key');
  state.keyHash=keyHash;
  const constructorCalldata=['0x5',keyHash,'0x1',...publicKey];
  dump('constructor.json',constructorCalldata);
  const c=load(base+'.contract_class.json'),casm=load(base+'.compiled_contract_class.json');
  const classHash=hash.computeContractClassHash(c), compiledClassHash=hash.computeCompiledClassHash(casm,'0.14.2');
  Object.assign(state,{classHash,compiledClassHash,scheme:'ML-DSA-44',account:'ArgentAccount v0.5.0 + ML-DSA-44 signer'});
  if(!state.declare){const t=await funder.declareIfNot({contract:c,classHash,compiledClassHash},{tip:0n});state.declare=t.transaction_hash?await accepted('declare',t.transaction_hash):'Previously declared';checkpoint();}
  if(!state.deployment){
    const t=await funder.deploy({classHash,constructorCalldata,salt:stark.randomAddress(),unique:false},{tip:0n});
    state.address=t.contract_address[0];state.deployment=await accepted('deployment',t.transaction_hash);checkpoint();
  }
  const address=state.address;
  if(BigInt(await provider.getClassHashAt(address))!==BigInt(classHash))throw Error('Declared/deployed class mismatch');
  const view=(entrypoint,calldata=[])=>provider.callContract({contractAddress:address,entrypoint,calldata});
  const [kind,guid,guardian,membership]=await Promise.all([view('get_owner_type'),view('get_owner_guid'),view('get_guardian'),view('is_owner',['5',keyHash])]);
  const expected=hash.computePoseidonHash('0x'+Buffer.from('Argent ML-DSA-44').toString('hex'),keyHash);
  if(BigInt(kind[0])!==5n || BigInt(guid[0])!==BigInt(expected) || BigInt(guardian[0])!==0n || BigInt(membership[0])!==1n)throw Error('Incorrect account signer');
  state.owner={kind:kind[0],guid:guid[0],guardian:guardian[0],membership:membership[0]};checkpoint();
  if(!state.fund){const t=await funder.execute([{contractAddress:token,entrypoint:'transfer',calldata:[address,String(20n*10n**18n),'0']}],{tip:0n});state.fund=await accepted('fund',t.transaction_hash);checkpoint();}
  let corrupt=false;
  const signer={async signTransaction(call,d){
    const msg=hash.calculateInvokeTransactionHash({...d,senderAddress:d.walletAddress,compiledCalldata:transaction.getExecuteCalldata(call,d.cairoVersion),nonceDataAvailabilityMode:stark.intDAM(d.nonceDataAvailabilityMode),feeDataAvailabilityMode:stark.intDAM(d.feeDataAvailabilityMode)});
    const sig=signing('sign',msg);
    if(sig.length!==79)throw Error('Wrong signature size');
    if(corrupt)sig[0]='0x'+(BigInt(sig[0])^1n).toString(16);
    return ['0x1','0x5',keyHash,'0x4f',...sig];
  }};
  const wallet=new Account({provider,address,signer,cairoVersion:'1'});
  const bounds={l1_gas:{max_amount:0n,max_price_per_unit:1n},l1_data_gas:{max_amount:1000n,max_price_per_unit:1000000n},l2_gas:{max_amount:150000000n,max_price_per_unit:1000000n}};
  for(let i=state.transfers.length;i<3;i++){
    if(!state.pending){
      const t=await wallet.execute(calls,{tip:0n,skipValidate:false});
      state.pending=t.transaction_hash;checkpoint();
    }
    const h=state.pending,row=await accepted('transfer-'+(i+1),h);
    const [tr,tx]=await Promise.all([rpc('traceTransaction',[h]),rpc('getTransactionByHash',[h])]);
    const vi=tr.validate_invocation;
    if(tx.signature.length!==83 || BigInt(vi.class_hash)!==BigInt(classHash) || BigInt(vi.contract_address)!==BigInt(address) || BigInt(vi.result[0])!==0x56414c4944n || vi.is_reverted)throw Error('Incorrect ML-DSA validation');
    if(!tr.execute_invocation?.calls?.some(s=>BigInt(s.contract_address)===BigInt(token)&&BigInt(s.entry_point_selector)===BigInt(hash.getSelectorFromName('transfer'))))throw Error('Missing token transfer');
    const block=await rpc('getBlockWithTxHashes',[{block_number:row.block}]);
    if(block.transactions.length!==1 || BigInt(block.transactions[0])!==BigInt(h))throw Error('mixed block');
    const child=vi.calls[0];
    if(vi.calls.length!==1 || BigInt(child.class_hash)!==BigInt(lib.classHash) || BigInt(child.contract_address)!==BigInt(address) || BigInt(child.entry_point_selector)!==BigInt(hash.getSelectorFromName('verify_ml44')) || BigInt(child.result[0])!==1n || child.call_type!=='DELEGATE')throw Error('Incorrect library validation');
    dump('traces/transfer-'+(i+1)+'.json',tr);
    dump('transactions/transfer-'+(i+1)+'.json',tx);
    dump('transactions/block-'+(i+1)+'.json',block);
    state.transfers.push({...row,nonce:tx.nonce,signatureFelts:tx.signature.length,validation:vi.execution_resources.l2_gas,validationChildren:vi.calls?.length||0,libraryGas:child.execution_resources.l2_gas});
    delete state.pending;checkpoint();
    console.log(i+1,row.block,vi.execution_resources.l2_gas,row.gas);
  }
  if(!state.negative){
    corrupt=true;
    const before=await wallet.getNonce();
    let failure;
    try{const x=await wallet.execute(calls,{nonce:before,tip:0n,skipValidate:false,resourceBounds:bounds});throw Error('Invalid signature unexpectedly submitted '+x.transaction_hash);}
    catch(e){const raw=String(e.message??e);if(!/55:|validation fail/i.test(raw)||!/invalid-owner-sig/i.test(raw))throw e;failure={code:55,reason:'argent/invalid-owner-sig',rpc:raw.slice(-1200)};}
    const after=await wallet.getNonce();
    if(BigInt(before)!==BigInt(after))throw Error('Invalid signature consumed nonce');
    state.negative={...failure,broadcastRejected:true,nonceBefore:before,nonceAfter:after,corruption:'bit 0 of packed signature felt 0'};checkpoint();
  }
  const v=state.transfers.map(x=>x.validation);state.stats={min:Math.min(...v),max:Math.max(...v),mean:v.reduce((a,b)=>a+b,0)/v.length}; checkpoint();
  console.log(JSON.stringify(state.stats));
}
run().catch(e=>{console.error(String(e.message??e).replace(/0x[0-9a-f]{12,}/gi,'[hex]').slice(-1500));process.exitCode=1});
