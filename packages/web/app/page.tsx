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
