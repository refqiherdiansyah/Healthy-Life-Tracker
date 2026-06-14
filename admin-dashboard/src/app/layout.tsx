import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: 'Healthy Life Tracker — Admin',
  description: 'Admin monitoring dashboard for Healthy Life Tracker',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className="antialiased">{children}</body>
    </html>
  );
}
