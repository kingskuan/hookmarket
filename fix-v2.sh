#!/bin/bash
set -e

# 彻底重写 API route,不再引用外部文件
cat > /workspaces/hookmarket/packages/web/app/api/skill/route.ts << 'EOF'
import { NextRequest, NextResponse } from 'next/server';
import Anthropic from '@anthropic-ai/sdk';
import { keccak256, toHex } from 'viem';

export const runtime = 'nodejs';

const HOOK_REGISTRY = {
  AntiMEVHook: {
    name: 'AntiMEVHook',
    description: 'Blocks first-block trades and enforces swap cooldown to prevent sandwich attacks.',
    address: process.env.HOOK_CONTRACT_ADDRESS || '0xbcf805ad11e546c0777d730606726b5127f2c4df',
    chainId: 1952,
    explorer: 'https://www.oklink.com/xlayer-test/address/',
    tags: ['security', 'mev', 'anti-sandwich'],
  },
};

const SYSTEM_PROMPT = `You are HookMarket, an AI agent that helps users discover and deploy Uniswap V4 Hooks on X Layer.

Available Hooks:
${Object.values(HOOK_REGISTRY).map(h => `- ${h.name}: ${h.description} [tags: ${h.tags.join(', ')}]`).join('\n')}

Respond ONLY with valid JSON:
{
  "hook": "AntiMEVHook",
  "reason": "short explanation",
  "action": "protect" | "deploy" | "info",
  "poolHint": "optional pool identifier like USDC/ETH"
}
No markdown. No backticks. Pure JSON.`;

export async function POST(req: NextRequest) {
  try {
    const { input } = await req.json();
    if (!input || typeof input !== 'string') {
      return NextResponse.json({ error: 'input required' }, { status: 400 });
    }

    const client = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY });
    const msg = await client.messages.create({
      model: 'claude-sonnet-4-5',
      max_tokens: 512,
      system: SYSTEM_PROMPT,
      messages: [{ role: 'user', content: input }],
    });

    const text = msg.content[0].type === 'text' ? msg.content[0].text.trim() : '';
    const jsonMatch = text.match(/\{[\s\S]*\}/);
    if (!jsonMatch) throw new Error('No JSON in AI response');

    const parsed = JSON.parse(jsonMatch[0]);
    const hookInfo = HOOK_REGISTRY[parsed.hook as keyof typeof HOOK_REGISTRY];
    if (!hookInfo) throw new Error('Unknown hook: ' + parsed.hook);

    const response: any = {
      ...parsed,
      contractAddress: hookInfo.address,
      chainId: hookInfo.chainId,
      explorerUrl: hookInfo.explorer + hookInfo.address,
    };

    if (parsed.poolHint && parsed.action === 'protect') {
      const poolId = keccak256(toHex(parsed.poolHint));
      response.poolId = poolId;
      response.calldata = {
        method: 'protectPool',
        args: { poolId },
      };
    }

    return NextResponse.json(response);
  } catch (e: any) {
    console.error('Skill error:', e);
    return NextResponse.json({ error: e.message }, { status: 500 });
  }
}
EOF

# 确保依赖在 web 包
cd /workspaces/hookmarket/packages/web
npm install @anthropic-ai/sdk@^0.30.1 viem@^2.21.0

# 推送
cd /workspaces/hookmarket
git add .
git commit -m "fix(v2): fully inline Skill logic in route.ts for Vercel"
git push

echo ""
echo "✅ V2 修复完成,已推送"
echo "👉 去 Vercel Deployments 标签等自动触发新 build"
