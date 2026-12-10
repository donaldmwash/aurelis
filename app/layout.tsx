import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata = { title: 'AURELIS — Private Office Intelligence', description: 'A secure command centre for private wealth, assets and operations.' };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) { return <html lang="en"><body>{children}</body></html>; }
