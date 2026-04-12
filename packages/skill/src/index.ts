import dotenv from 'dotenv';
dotenv.config({ path: '/workspaces/hookmarket/.env' });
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
