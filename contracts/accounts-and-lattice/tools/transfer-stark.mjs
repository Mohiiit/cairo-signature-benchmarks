import fs from 'node:fs';
import {stark,hash,Signer,Account,ec} from 'starknet';
import {expectedChain,provider,funder,dst,token,calls} from './common.mjs';
const save=(p,d)=>fs.writeFileSync(p,JSON.stringify(d,(_,v)=>typeof v==='bigint'?'0x'+v.toString(16):v,2));
const state=fs.existsSync('work.json')?JSON.parse(fs.readFileSync('work.json')):{}, store=()=>save('work.json',state);
const read=p=>JSON.parse(fs.readFileSync(p));
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
async function receipt(h){for(let i=0;i<240;i++){let r;try{r=await provider.getTransactionReceipt(h)}catch(e){if(!/not found|not received|29:|not exist/i.test(e.message))throw e}
 if(r?.block_number!=null&&r.block_hash&&(await provider.getBlockNumber())>=r.block_number){if(r.execution_status!=='SUCCEEDED')throw Error('tx failed');return r}await sleep(300)}throw Error('receipt timeout')}
function safe(e){return String(e.message??e).replace(/0x[0-9a-f]{18,}/ig,'[hex]').slice(-1300)}
async function run(){
 if(BigInt(await provider.getChainId())!==BigInt(expectedChain))throw Error('unexpected chain id');
 const contract=read(read('account-id.json').base+'.contract_class.json'),casm=read(read('account-id.json').base+'.compiled_contract_class.json');
 const classHash=hash.computeContractClassHash(contract),compiledClassHash=hash.computeCompiledClassHash(casm,'0.14.2'),known='0x073414441639dcd11d1846f287650a00c60c416b9d3ba45d31c651672125b2c2';
 if(BigInt(classHash)!==BigInt(known))throw Error('release class mismatch');
 if(!state.declare){console.log('declare',classHash,compiledClassHash);const t=await funder.declareIfNot({contract,classHash,compiledClassHash},{tip:0n});state.declare=t.transaction_hash?(await receipt(t.transaction_hash)).block_number:'known';state.compiledClassHash=compiledClassHash;store()}
 if(!fs.existsSync('owner.tmp'))fs.writeFileSync('owner.tmp',stark.randomAddress(),{mode:0o600});const sk=fs.readFileSync('owner.tmp','utf8'),pk=ec.starkCurve.getStarkKey(sk),signer=new Signer(sk);
 state.constructor=[0,pk,1];
 if(!state.address){console.log('deploy');const t=await funder.deploy({classHash,constructorCalldata:[0,pk,1],unique:false,salt:stark.randomAddress()},{tip:0n});state.address=t.contract_address[0];state.deployment=(await receipt(t.transaction_hash)).block_number;store()}
 const address=state.address;if(BigInt(await provider.getClassHashAt(address))!==BigInt(known))throw Error('wrong class');
 const view=async(entrypoint)=>provider.callContract({contractAddress:address,entrypoint,calldata:[]});
 const [ot,pub]=await Promise.all([view('get_owner_type'),view('get_owner')]);if(BigInt(ot[0])!==0n||BigInt(pub[0])!==BigInt(pk))throw Error('wrong owner');
 if(!state.fund){console.log('fund');const t=await funder.execute([{contractAddress:token,entrypoint:'transfer',calldata:[address,String(30n*10n**18n),'0']}]);state.fund=(await receipt(t.transaction_hash)).block_number;store()}
 // Allow the ten-block hash buffer to fill before measuring transfers.
 while ((await provider.getBlockNumber()) < 11) await sleep(400);
 const owner=new Account({address,signer,provider});state.rows??=[];
 for(let i=state.rows.length;i<3;i++){
 console.log('invoke',i);const q=await owner.execute(calls,{tip:0n,skipValidate:false}),r=await receipt(q.transaction_hash),tx=await provider.getTransactionByHash(q.transaction_hash);
 const tr=await provider.getTransactionTrace(q.transaction_hash),vi=tr.validate_invocation;
 if(!vi||BigInt(vi.contract_address)!==BigInt(address)||BigInt(vi.class_hash)!==BigInt(known)||tx.signature.length!==2)throw Error('wrong invocation');
 if(BigInt(vi.result[0])!==0x56414c4944n)throw Error('invalid validator result');
 const legacy = null;
 const included=await provider.getBlockWithTxHashes(r.block_number);
 if(included.transactions.length!==1 || BigInt(included.transactions[0])!==BigInt(q.transaction_hash))throw Error('mixed benchmark block');
 const row={seq:i+1,block:r.block_number,tx:q.transaction_hash,signatureFelts:tx.signature.length,ownerType:Number(ot[0]),ownerMatches:true,accepted:r.execution_status,validate:vi.execution_resources,legacy,receipt:r.execution_resources,childValidations:vi.calls?.length??null};state.rows.push(row);store();console.log('success',JSON.stringify(row));
 }
 const original=signer.signTransaction.bind(signer);
 try{
 signer.signTransaction=async(...args)=>{const s=await original(...args);const a=Array.isArray(s)?[...s]:[s.r,s.s];return ['0x'+(BigInt(a[0])^1n).toString(16),'0x'+BigInt(a[1]).toString(16)]};
 const before=await owner.getNonce();
 const est=await owner.estimateInvokeFee(calls,{skipValidate:false,tip:0n});
 let rejected=false;
 try{const x=await owner.execute(calls,{resourceBounds:est.resourceBounds,skipValidate:false,tip:0n});console.log('unexpected submission hash',x.transaction_hash)}
 catch(e){const reason=safe(e);if(!/55:|41:|validation fail|INVALID_SIG|invalid.signature|argent.invalid/i.test(reason))throw e;state.invalid={queryEstimateAccepted:true,realBroadcastRejected:true,reason};rejected=true}
 if(!rejected)throw Error('unexpected positive broadcast on wrong signature');
 if(BigInt(before)!==BigInt(await owner.getNonce()))throw Error('changed nonce');state.invalid.nonceUnchanged=true;store();
 } finally {signer.signTransaction=original}
 console.log('negative',state.invalid)
}
run().catch(e=>{console.error(safe(e));process.exitCode=1});
