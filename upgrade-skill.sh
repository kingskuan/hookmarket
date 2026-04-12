#!/bin/bash
set -e

# 升级 Skill: 加入 Hook 注册表 + 意图路由 + 链上地址返回
cat > /workspaces/hookmarket/packages/skill/src/index.ts << 'EOF'
import dotenv from 'dotenv';
dotenv.config({ path: '/workspaces/hookmarket/.env' });

import Anthropic from '@anthropic-ai/sdk';
import { keccak256, toHex } from 'viem';

const client = new Anthropic();

// Hook 注册表 — HookMarket 的核心资产
export const HOOK_REGISTRY = {
  AntiMEVHook: {
    name: 'AntiMEVHook',
    description: 'Blocks first-block trades and enforces swap cooldown to prevent sandwich attacks.',
    address: process.env.HOOK_CONTRACT_ADDRESS || '',
    chainId: 1952,
    chainName: 'X Layer Testnet',
    explorer: 'https://www.oklink.com/xlayer-test/address/',
    abi: {
      protectPool: 'function protectPool(bytes32 poolId) external',
      beforeSwap: 'function beforeSwap(address trader, bytes32 poolId) external returns (bool)',
    },
    tags: ['security', 'mev', 'anti-sandwich'],
  },
};

const SYSTEM_PROMPT = `You are HookMarket, an AI agent Skill that helps users discover and deploy Uniswap V4 Hooks on X Layer.

Available Hooks:
${Object.values(HOOK_REGISTRY).map(h => `- ${h.name}: ${h.description} [tags: ${h.tags.join(', ')}]`).join('\n')}

When a user describes a need, respond ONLY with valid JSON in this exact format:
{
  "hook": "AntiMEVHook",
  "reason": "short explanation why this hook matches",
  "action": "protect" | "deploy" | "info",
  "poolHint": "optional pool identifier from user input, e.g. USDC/ETH"
}

No markdown, no backticks. Pure JSON.`;

export interface SkillResponse {
  hook: string;
  reason: string;
  action: 'protect' | 'deploy' | 'info';
  poolHint?: string;
  // Enriched fields added by Skill:
  contractAddress: string;
  chainId: number;
  explorerUrl: string;
  poolId?: string;
  calldata?: {
    method: string;
    args: Record<string, string>;
  };
}

export async function routeIntent(userInput: string): Promise<SkillResponse> {
  const msg = await client.messages.create({
    model: 'claude-sonnet-4-5',
    max_tokens: 512,
    system: SYSTEM_PROMPT,
    messages: [{ role: 'user', content: userInput }],
  });

  const text = msg.content[0].type === 'text' ? msg.content[0].text.trim() : '';
  const jsonMatch = text.match(/\{[\s\S]*\}/);
  if (!jsonMatch) throw new Error('No JSON in AI response: ' + text);

  const parsed = JSON.parse(jsonMatch[0]);
  const hookInfo = HOOK_REGISTRY[parsed.hook as keyof typeof HOOK_REGISTRY];
  if (!hookInfo) throw new Error('Unknown hook: ' + parsed.hook);

  const response: SkillResponse = {
    ...parsed,
    contractAddress: hookInfo.address,
    chainId: hookInfo.chainId,
    explorerUrl: hookInfo.explorer + hookInfo.address,
  };

  // If user provided a pool hint, compute poolId + calldata
  if (parsed.poolHint && parsed.action === 'protect') {
    const poolId = keccak256(toHex(parsed.poolHint));
    response.poolId = poolId;
    response.calldata = {
      method: 'protectPool',
      args: { poolId },
    };
  }

  return response;
}

// Local test
if (import.meta.url === `file://${process.argv[1]}`) {
  const tests = [
    'I want to protect my USDC/ETH pool from MEV attacks',
    'What hooks do you have?',
    'Shield my WBTC/USDT pair from sandwich bots',
  ];

  (async () => {
    for (const t of tests) {
      console.log('\n🧪 INPUT:', t);
      try {
        const r = await routeIntent(t);
        console.log('✅ OUTPUT:\n', JSON.stringify(r, null, 2));
      } catch (e: any) {
        console.error('❌', e.message);
      }
    }
  })();
}
EOF

cd /workspaces/hookmarket/packages/skill
npx tsx src/index.ts
