import {Account, Deployer, RpcProvider} from 'starknet';

function required(name) {
  const value = process.env[name];
  if (!value) throw new Error('Set '+name+' for the disposable devnet');
  return value;
}

process.umask(0o077);
export const url = required('BENCH_RPC_URL');
export const expectedChain = required('BENCH_CHAIN_ID_HEX');
export const provider = new RpcProvider({nodeUrl: url});
const address = required('BENCH_FUNDER_ADDRESS');
export const dst = process.env.BENCH_RECIPIENT || address;
export const token = required('BENCH_STRK_ADDRESS');
export const funder = new Account({
  provider,
  address,
  signer: required('BENCH_FUNDER_PRIVATE_KEY'),
  deployer: new Deployer(required('BENCH_UDC_ADDRESS'), 'deployContract'),
});
export const calls = [{contractAddress: token, entrypoint: 'transfer', calldata: [dst, '1', '0']}];
