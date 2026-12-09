import fs from 'node:fs';
import {hash} from 'starknet';
const stem=process.argv[2];
const json=s=>JSON.parse(fs.readFileSync(stem+s+'.json'));
const contract=json('.contract_class'), casm=json('.compiled_contract_class');
console.log(JSON.stringify({classHash:hash.computeContractClassHash(contract),compiledClassHash:hash.computeCompiledClassHash(casm,'0.14.2'),casmWords:casm.bytecode.length,sierraWords:contract.sierra_program.length},null,2));
