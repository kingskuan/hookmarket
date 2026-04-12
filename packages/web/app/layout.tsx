import './globals.css';
export const metadata = {
  title: 'HookMarket — App Store for Uniswap V4 Hooks',
  description: 'Describe what you want. AI deploys the right Hook on X Layer in 30 seconds.',
};
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="en"><body>{children}</body></html>;
}
