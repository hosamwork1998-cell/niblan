import type { ReactNode } from 'react';
import './globals.css';

export const metadata = {
  title: 'NIBLAN',
  description: 'NIBLAN frontend application',
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return <html lang="en"><body>{children}</body></html>;
}
