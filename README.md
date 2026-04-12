# 🪝 HookMarket

**The App Store for Uniswap V4 Hooks — powered by AI, deployed on X Layer.**

> Describe what you want in plain English. HookMarket's AI Skill finds the right Hook, generates the calldata, and deploys it to your Uniswap V4 pool — in 30 seconds.

🌍 **Live Demo**: https://hookmarket-web-so58.vercel.app
🎬 **Video**: https://youtube.com/shorts/7KRp-H3yXVc
📦 **GitHub**: https://github.com/kingskuan/hookmarket

---

## 🏆 Built for OKX Build X Hackathon 2026

Submitted to **both arenas**:
- **Skills Arena** → `@hookmarket/skill` — a reusable AI Agent Skill for Hook discovery & deployment
- **X Layer Arena** → Full-stack dApp with live on-chain integration

---

## 🔗 Live On-Chain Proof

| Asset | Address / Hash |
|---|---|
| AntiMEVHook Contract | [`0xbcf805ad11e546c0777d730606726b5127f2c4df`](https://www.oklink.com/xlayer-test/address/0xbcf805ad11e546c0777d730606726b5127f2c4df) |
| First `protectPool()` tx | [`0xc258698a...e1c3c`](https://www.oklink.com/xlayer-test/tx/0xc258698a68dc31b280286e9033bd4fbcc6d09f9c23d63fa13899a9d5690e1c3c) |
| Network | X Layer Testnet (chainId `1952`) |

---

## ⚙️ How It Works

User input (natural language)
↓
HookMarket Skill (Claude Sonnet 4.5 intent routing)
↓
Hook Registry match + calldata generation
↓
Next.js frontend renders deploy card
↓
viem signs → broadcasts to X Layer
↓
Pool protected on-chain ✅

**Example**
Input:  “Protect my USDC/ETH pool from MEV”
Output: {
“hook”: “AntiMEVHook”,
“action”: “protect”,
“contractAddress”: “0xbcf805ad…”,
“poolId”: “0x0a40ad267d43bd1a8c…”,
“calldata”: { “method”: “protectPool”, “args”: { “poolId”: “0x…” } }
}

---

## 🧠 Why HookMarket Matters

Uniswap V4 just launched Hooks — but **deploying one today requires writing Solidity, auditing it, deploying, and wiring it into a pool**.

HookMarket turns that into a sentence.

- **For LPs**: protect pools from MEV in 30 seconds, no code
- **For Hook authors**: a distribution channel for your Hook (V2: revenue share)
- **For AI Agents**: a composable Skill — call it, get executable calldata back

---

## 🪝 Shipped Hooks (V1)

### AntiMEVHook

Blocks first-block trades and enforces a cooldown between swaps from the same address — the simplest possible defense against sandwich attacks.

- [Source](./packages/contracts/src/AntiMEVHook.sol)
- Deployed: `0xbcf805ad11e546c0777d730606726b5127f2c4df`
- Tests: 3/3 passing (`forge test`)

---

## 📦 Tech Stack

| Layer | Choice | Why |
|---|---|---|
| Smart contracts | Solidity 0.8.26 + Foundry | Industry-standard, gas-efficient |
| On-chain SDK | viem 2.21 | Modern, typed, lightweight |
| AI | Claude Sonnet 4.5 | Best-in-class reasoning for intent routing |
| Frontend | Next.js 14 + Tailwind | Vercel-native, fast |
| Chain | X Layer Testnet | OKX's ZK L2, chainId 1952 |

---

## 🗂️ Repo Structure

hookmarket/
├── packages/
│   ├── contracts/     # Foundry project — AntiMEVHook.sol
│   ├── skill/         # @hookmarket/skill — reusable AI Skill
│   └── web/           # Next.js frontend (deployed on Vercel)
└── README.md


---

## 🚀 Run Locally

```bash
git clone https://github.com/kingskuan/hookmarket
cd hookmarket

# Skill
cd packages/skill && npm install
# Set ANTHROPIC_API_KEY in .env
npx tsx src/index.ts

# Contracts
cd ../contracts
forge install && forge test

# Web
cd ../web && npm install && npm run dev

🛣️ Roadmap
V1 (this submission) ✅
	•	AntiMEVHook deployed on X Layer
	•	AI Skill routing natural language → calldata
	•	Live Vercel dApp with real on-chain integration
V2
	•	3rd-party Hook upload + on-chain registry
	•	Revenue share for Hook authors (0.1% protocol fee)
	•	Mainnet deployment
	•	Dynamic Fee Hook, Limit Order Hook, TWAP Hook
V3
	•	Full Uniswap V4 PoolManager integration
	•	Agent-to-Agent Hook composition (“stack 3 hooks”)
	•	Auditor marketplace

📝 License
MIT — fork it, build on it, ship your own Hook.

