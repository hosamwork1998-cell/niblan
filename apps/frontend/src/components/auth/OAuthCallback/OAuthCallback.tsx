"use client";
import React, { useEffect } from 'react';
import { useSearchParams, useRouter, useParams } from 'next/navigation';

export default function OAuthCallback() {
  const searchParams = useSearchParams();
  const router = useRouter();
  const params = useParams() as { locale?: string; provider?: string } | undefined;
  const provider = params?.provider ?? 'provider';
  const locale = params?.locale ?? 'en';
  const code = searchParams.get('code');
  const error = searchParams.get('error');

  useEffect(() => {
    // Simple placeholder flow: redirect back to localized login with status
    if (error) {
      router.replace(`/${locale}/auth/login?oauthError=${encodeURIComponent(error)}`);
      return;
    }

    if (code) {
      router.replace(`/${locale}/auth/login?oauth=${provider}&code=${encodeURIComponent(code)}`);
      return;
    }

    // No params, just go to login
    router.replace(`/${locale}/auth/login`);
  }, [code, error, provider, locale, router]);

  return (
    <div className="min-h-screen flex items-center justify-center p-8">
      <div className="text-center">
        <h2 className="text-xl font-medium">Processing OAuth callback...</h2>
        <p className="text-sm text-slate-500 mt-2">Provider: {provider}</p>
      </div>
    </div>
  );
}
