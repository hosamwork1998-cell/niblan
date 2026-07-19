import React from 'react';
import OAuthCallback from '../../../../../../components/auth/OAuthCallback';

export default function Page() {
  return (
    <main className="min-h-screen bg-slate-50 text-slate-900 p-8">
      <OAuthCallback />
    </main>
  );
}
