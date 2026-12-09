import fs from "node:fs";
import assert from "node:assert/strict";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { ec, hash } from "starknet";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const read = (...parts) => JSON.parse(fs.readFileSync(path.join(root, ...parts), "utf8"));
const encode = name => BigInt("0x" + Buffer.from(name).toString("hex"));
const H = data => ec.starkCurve.poseidonHashMany(data.map(BigInt));
const rows = read("..", "results", "samples.json");
for (const name of fs.readdirSync(path.join(root, "classes"))) {
    const identity = read("classes",name,"identity.json");
    assert.equal(hash.computeContractClassHash(read("classes",name,"contract_class.json")), identity.classHash);
    assert.equal(hash.computeCompiledClassHash(read("classes",name,"compiled_contract_class.json"),"0.14.2"), identity.compiledClassHash);
}
for (const r of rows) {
    const input = read("fixtures",r.campaign,r.scheme,r.sample+".json");
    const day8 = r.campaign === "dec08";
    const chain = encode(day8 ? "PQ_FRESH_1208" : "PQ_SLHB_1209");
    let t = input.signed_invoke;
    if (!t) {
        // Admission failures retain signed validation inputs. Reconstruct the
        // common unsigned invoke envelope and check against the stored tx hash.
        t = structuredClone(read("fixtures",r.campaign,day8 ? "xp" : "sp","1.json").signed_invoke);
        Object.assign(t,{nonce:"0x0",sender_address:input.sender,signature:input.signature,transaction_hash:input.tx_hash});
        t.resource_bounds.l2_gas.max_amount = "0x" + (120000000+(r.sample===1?0:r.sample)).toString(16);
    }
    const res = ([id,b]) => (encode(id)<<192n)+(BigInt(b.max_amount)<<128n)+BigInt(b.max_price_per_unit);
    const b = t.resource_bounds;
    const fees = H([t.tip,...[["L1_GAS",b.l1_gas],["L2_GAS",b.l2_gas],["L1_DATA",b.l1_data_gas]].map(res)]);
    assert.equal(t.type,"INVOKE"); assert.equal(BigInt(t.version),3n);
    assert.equal(t.nonce_data_availability_mode,"L1"); assert.equal(t.fee_data_availability_mode,"L1");
    assert.deepEqual(t.signature.map(BigInt),input.signature.map(BigInt));
    assert.equal(BigInt(t.sender_address),BigInt(input.sender));
    assert.deepEqual(t.calldata.map(BigInt),input.calldata.map(BigInt));
    const digest = H([encode("invoke"),3n,t.sender_address,fees,H(t.paymaster_data),chain,t.nonce,0n,H(t.account_deployment_data),H(t.calldata)]);
    assert.equal(digest,BigInt(input.tx_hash));
}
console.log(`Verified ${rows.length} INVOKE v3 hashes and all Sierra/CASM class identities.`);
