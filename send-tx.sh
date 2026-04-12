#!/bin/bash
set -e

cat > /workspaces/hookmarket/packages/skill/src/sendTx.ts << 'EOF'
import dotenv from 'dotenv';
dotenv.config({ path: '/workspaces/hookmarket/.env' });

import { createWalletClient, createPublicClient, http, keccak256, toHex } from 'viem';
import { privateKeyToAccount } from 'viem/accounts';

const XLAYER_TESTNET = {
  id: 1952,
  name: 'X Layer Testnet',
  nativeCurrency: { name: 'OKB', symbol: 'OKB', decimals: 18 },
  rpcUrls: { default: { http: ['https://testrpc.xlayer.tech'] } },
} as const;

const HOOK_ABI = [
  {
    type: 'function',
    name: 'protectPool',
    inputs: [{ name: 'poolId', type: 'bytes32' }],
    outputs: [],
    stateMutability: 'nonpayable',
  },
] as const;

async function main() {
  const pk = process.env.DEPLOYER_PRIVATE_KEY as `0x${string}`;
  const contract = process.env.HOOK_CONTRACT_ADDRESS as `0x${string}`;
  if (!pk || !contract) throw new Error('Missing env vars');

  const account = privateKeyToAccount(pk);
  const publicClient = createPublicClient({ chain: XLAYER_TESTNET, transport: http() });
  const walletClient = createWalletClient({ account, chain: XLAYER_TESTNET, transport: http() });

  const poolName = process.argv[2] || 'USDC/ETH';
  const poolId = keccak256(toHex(poolName));

  console.log('🪝 HookMarket — Sending protectPool tx');
  console.log('  Pool:    ', poolName);
  console.log('  Pool ID: ', poolId);
  console.log('  Contract:', contract);
  console.log('  Signer:  ', account.address);

  const hash = await walletClient.writeContract({
    address: contract,
    abi: HOOK_ABI,
    functionName: 'protectPool',
    args: [poolId],
  });

  console.log('\n⏳ Tx submitted:', hash);
  console.log('   Waiting for confirmation...');

  const receipt = await publicClient.waitForTransactionReceipt({ hash });
  console.log('\n✅ CONFIRMED in block', receipt.blockNumber);
  console.log('   Gas used:', receipt.gasUsed.toString());
  console.log('   Explorer: https://www.oklink.com/xlayer-test/tx/' + hash);
}

main().catch(e => { console.error('❌', e.message); process.exit(1); });
EOF

cd /workspaces/hookmarket/packages/skill
npx tsx src/sendTx.ts "USDC/ETH"
