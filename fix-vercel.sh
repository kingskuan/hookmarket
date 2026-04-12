#!/bin/bash
set -e

# 1. 把 Skill 代码复制进 web 包 lib/
mkdir -p /workspaces/hookmarket/packages/web/lib
cp /workspaces/hookmarket/packages/skill/src/index.ts /workspaces/hookmarket/packages/web/lib/skill.ts

# 2. 修正 skill.ts 里的 dotenv 路径(Vercel 不需要 .env 文件,用 process.env)
sed -i "s|import dotenv from 'dotenv';||" /workspaces/hookmarket/packages/web/lib/skill.ts
sed -i "s|dotenv.config.*||" /workspaces/hookmarket/packages/web/lib/skill.ts

# 3. 更新 web 的 API route 引用本地 lib
cat > /workspaces/hookmarket/packages/web/app/api/skill/route.ts << 'EOF'
import { NextRequest, NextResponse } from 'next/server';
import { routeIntent } from '../../../lib/skill';

export const runtime = 'nodejs';

export async function POST(req: NextRequest) {
  try {
    const { input } = await req.json();
    if (!input || typeof input !== 'string') {
      return NextResponse.json({ error: 'input required' }, { status: 400 });
    }
    const result = await routeIntent(input);
    return NextResponse.json(result);
  } catch (e: any) {
    console.error('Skill error:', e);
    return NextResponse.json({ error: e.message }, { status: 500 });
  }
}
EOF

# 4. 加 @anthropic-ai/sdk 和 viem 到 web 包(确保 Vercel 能装)
cd /workspaces/hookmarket/packages/web
npm install @anthropic-ai/sdk@^0.30.1 viem@^2.21.0 dotenv

# 5. 推送
cd /workspaces/hookmarket
git add .
git commit -m "fix: inline skill into web package for Vercel deploy"
git push

echo ""
echo "✅ 修复完成,已推送到 GitHub"
echo "👉 回 Vercel Dashboard,它会自动触发新一次 build"
