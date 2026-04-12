# === HookMarket 项目骨架自动生成脚本 ===
set -e
echo "🏗️  初始化 HookMarket..."

# 创建项目结构
mkdir -p packages/skill/src packages/contracts/src packages/web/app packages/web/public
cd /workspaces/hookmarket

# 根 package.json
cat > package.json << 'EOF'
{
  "name": "hookmarket",
  "version": "0.1.0",
  "private": true,
  "workspaces": ["packages/*"],
  "scripts": {
    "dev:web": "cd packages/web && npm run dev",
    "skill:test": "cd packages/skill && npx tsx src/index.ts"
  }
}
EOF

# Skill 包骨架
cat > packages/skill/package.json << 'EOF'
{
  "name": "@hookmarket/skill",
  "version": "0.1.0",
  "type": "module",
  "dependencies": {
    "@anthropic-ai/sdk": "^0.30.1",
    "viem": "^2.21.0",
    "dotenv": "^16.4.5"
  },
  "devDependencies": {
    "tsx": "^4.19.0",
    "typescript": "^5.6.0",
    "@types/node": "^22.0.0"
  }
}
EOF

cat > packages/skill/src/index.ts << 'EOF'
import 'dotenv/config';
import Anthropic from '@anthropic-ai/sdk';

const client = new Anthropic();

const SYSTEM_PROMPT = `You are HookMarket, an AI agent that helps users discover and deploy Uniswap V4 Hooks on X Layer.
Available hooks:
- AntiMEVHook: protects pools from sandwich attacks by restricting first-block trades.
When a user describes their need, respond with JSON: {"hook":"AntiMEVHook","reason":"...","action":"deploy"}`;

export async function routeIntent(userInput: string) {
  const msg = await client.messages.create({
    model: 'claude-sonnet-4-5',
    max_tokens: 512,
    system: SYSTEM_PROMPT,
    messages: [{ role: 'user', content: userInput }],
  });
  const text = msg.content[0].type === 'text' ? msg.content[0].text : '';
  return text;
}

// Local test
if (import.meta.url === `file://${process.argv[1]}`) {
  routeIntent('I want to protect my USDC/ETH pool from MEV attacks')
    .then(r => console.log('✅ Skill response:\n', r))
    .catch(e => console.error('❌', e.message));
}
EOF

# 环境变量模板
cat > .env.example << 'EOF'
ANTHROPIC_API_KEY=sk-ant-xxxxx
DEPLOYER_PRIVATE_KEY=0xxxxxx
XLAYER_TESTNET_RPC=https://testrpc.xlayer.tech
EOF

# gitignore
cat > .gitignore << 'EOF'
node_modules
.env
dist
.next
out
*.log
EOF

# 写一个占位 README
cat > README.md << 'EOF'
# 🪝 HookMarket

**The App Store for Uniswap V4 Hooks — powered by AI, deployed on X Layer.**

Describe what you want in plain English. HookMarket's AI Skill finds the right Hook and deploys it to your Uniswap V4 pool — in 30 seconds.

## Built for OKX Build X Hackathon 2026
- **Skills Arena**: `@hookmarket/skill` — reusable AI Skill for Hook discovery & deployment
- **X Layer Arena**: Full-stack dApp at hookmarket.vercel.app

## Stack
- Uniswap V4 Hooks (Solidity)
- X Layer Testnet
- Claude Sonnet 4.5 (intent routing)
- viem + Next.js + wagmi
EOF

echo "✅ 项目骨架生成完毕"
echo "📂 结构："
ls -la
echo ""
echo "👉 下一步：在终端输入 'cd packages/skill && npm install' 安装 Skill 依赖"
