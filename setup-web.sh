#!/bin/bash
set -e

cd /workspaces/hookmarket/packages/web

# 初始化 Next.js 项目
cat > package.json << 'EOF'
{
  "name": "@hookmarket/web",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "next dev -p 3000",
    "build": "next build",
    "start": "next start"
  },
  "dependencies": {
    "next": "14.2.15",
    "react": "18.3.1",
    "react-dom": "18.3.1",
    "@anthropic-ai/sdk": "^0.30.1",
    "viem": "^2.21.0"
  },
  "devDependencies": {
    "@types/node": "22.7.5",
    "@types/react": "18.3.11",
    "@types/react-dom": "18.3.0",
    "typescript": "5.6.3",
    "tailwindcss": "3.4.14",
    "autoprefixer": "10.4.20",
    "postcss": "8.4.47"
  }
}
EOF

cat > tsconfig.json << 'EOF'
{
  "compilerOptions": {
    "target": "ES2022",
    "lib": ["dom", "dom.iterable", "esnext"],
    "allowJs": true,
    "skipLibCheck": true,
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "incremental": true,
    "plugins": [{ "name": "next" }],
    "paths": { "@/*": ["./*"] }
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx"],
  "exclude": ["node_modules"]
}
EOF

cat > next.config.js << 'EOF'
module.exports = { reactStrictMode: true };
EOF

cat > tailwind.config.js << 'EOF'
module.exports = {
  content: ['./app/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        hookgold: '#FFB800',
        hookdark: '#0A0A0B',
        hookgray: '#1A1A1D',
      },
    },
  },
  plugins: [],
};
EOF

cat > postcss.config.js << 'EOF'
module.exports = { plugins: { tailwindcss: {}, autoprefixer: {} } };
EOF

mkdir -p app/api/skill

cat > app/globals.css << 'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

body { background: #0A0A0B; color: #fff; font-family: system-ui, sans-serif; }
EOF

cat > app/layout.tsx << 'EOF'
import './globals.css';
export const metadata = {
  title: 'HookMarket — App Store for Uniswap V4 Hooks',
  description: 'Describe what you want. AI deploys the right Hook on X Layer in 30 seconds.',
};
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="en"><body>{children}</body></html>;
}
EOF

cat > app/page.tsx << 'EOF'
'use client';
import { useState } from 'react';

type SkillResponse = {
  hook: string;
  reason: string;
  action: string;
  poolHint?: string;
  contractAddress: string;
  explorerUrl: string;
  poolId?: string;
  calldata?: { method: string; args: Record<string, string> };
};

export default function Home() {
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const [result, setResult] = useState<SkillResponse | null>(null);
  const [error, setError] = useState('');

  async function handleSubmit() {
    if (!input.trim()) return;
    setLoading(true); setError(''); setResult(null);
    try {
      const r = await fetch('/api/skill', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ input }),
      });
      const data = await r.json();
      if (!r.ok) throw new Error(data.error || 'Request failed');
      setResult(data);
    } catch (e: any) {
      setError(e.message);
    } finally {
      setLoading(false);
    }
  }

  return (
    <main className="min-h-screen flex flex-col items-center px-4 py-10">
      <div className="w-full max-w-2xl">
        <header className="mb-10 text-center">
          <div className="inline-block px-3 py-1 mb-4 text-xs border border-hookgold text-hookgold rounded-full">
            🪝 Powered by X Layer · Uniswap V4
          </div>
          <h1 className="text-4xl md:text-5xl font-bold mb-3">
            Hook<span className="text-hookgold">Market</span>
          </h1>
          <p className="text-gray-400 text-lg">
            The App Store for Uniswap V4 Hooks.
          </p>
          <p className="text-gray-500 text-sm mt-1">
            Describe what you want. AI deploys the right Hook in 30 seconds.
          </p>
        </header>

        <div className="bg-hookgray border border-gray-800 rounded-2xl p-6 shadow-xl">
          <label className="block text-sm text-gray-400 mb-2">What do you need?</label>
          <textarea
            value={input}
            onChange={(e) => setInput(e.target.value)}
            placeholder="e.g. Protect my USDC/ETH pool from MEV sandwich attacks"
            rows={3}
            className="w-full bg-hookdark border border-gray-800 rounded-lg p-3 text-white focus:border-hookgold focus:outline-none resize-none"
          />
          <button
            onClick={handleSubmit}
            disabled={loading || !input.trim()}
            className="mt-4 w-full bg-hookgold text-black font-semibold py-3 rounded-lg hover:bg-yellow-400 transition disabled:opacity-50 disabled:cursor-not-allowed"
          >
            {loading ? 'Thinking…' : 'Find My Hook →'}
          </button>
        </div>

        {error && (
          <div className="mt-6 bg-red-950 border border-red-800 text-red-300 p-4 rounded-lg text-sm">
            ⚠️ {error}
          </div>
        )}

        {result && (
          <div className="mt-6 bg-hookgray border border-hookgold/40 rounded-2xl p-6">
            <div className="flex items-center justify-between mb-3">
              <h2 className="text-xl font-semibold">
                🪝 {result.hook}
              </h2>
              <span className="text-xs px-2 py-1 bg-hookgold/10 text-hookgold rounded">
                {result.action.toUpperCase()}
              </span>
            </div>
            <p className="text-gray-300 text-sm mb-4">{result.reason}</p>

            <div className="space-y-2 text-sm">
              <Row label="Contract" value={result.contractAddress} mono />
              {result.poolHint && <Row label="Pool" value={result.poolHint} />}
              {result.poolId && <Row label="Pool ID" value={result.poolId.slice(0, 20) + '…'} mono />}
              {result.calldata && (
                <Row label="Method" value={`${result.calldata.method}(bytes32)`} mono />
              )}
            </div>

            <div className="mt-5 flex flex-col sm:flex-row gap-2">
              <a
                href={result.explorerUrl}
                target="_blank"
                rel="noreferrer"
                className="flex-1 text-center border border-gray-700 py-2 rounded-lg text-sm hover:border-hookgold"
              >
                View on Explorer ↗
              </a>
              <button
                className="flex-1 bg-hookgold text-black font-semibold py-2 rounded-lg text-sm opacity-50 cursor-not-allowed"
                disabled
              >
                Deploy (wallet — Day 3)
              </button>
            </div>
          </div>
        )}

        <footer className="mt-16 text-center text-xs text-gray-600">
          Built for OKX Build X Hackathon 2026 · X Layer Arena + Skills Arena
        </footer>
      </div>
    </main>
  );
}

function Row({ label, value, mono }: { label: string; value: string; mono?: boolean }) {
  return (
    <div className="flex justify-between items-center border-b border-gray-800 pb-2">
      <span className="text-gray-500">{label}</span>
      <span className={mono ? 'font-mono text-xs' : ''}>{value}</span>
    </div>
  );
}
EOF

cat > app/api/skill/route.ts << 'EOF'
import { NextRequest, NextResponse } from 'next/server';
import { routeIntent } from '../../../../skill/src/index';

export async function POST(req: NextRequest) {
  try {
    const { input } = await req.json();
    if (!input || typeof input !== 'string') {
      return NextResponse.json({ error: 'input required' }, { status: 400 });
    }
    const result = await routeIntent(input);
    return NextResponse.json(result);
  } catch (e: any) {
    return NextResponse.json({ error: e.message }, { status: 500 });
  }
}
EOF

echo "✅ 前端骨架生成完毕，开始安装依赖..."
npm install
echo ""
echo "✅ 依赖安装完毕"
echo "👉 下一步：npm run dev 启动前端"
