"use client";
import React from 'react';
import { useRouter, useParams } from 'next/navigation';
import ResetPassword from '../../../../components/auth/ResetPassword';

export default function Page() {
  const router = useRouter();
  const params = useParams() as { locale?: string } | undefined;
  const locale = params?.locale ?? 'en';

  return (
    <main className="min-h-screen bg-slate-50 text-slate-900 p-8 flex items-center justify-center">
      <ResetPassword onBack={() => router.push(`/${locale}/auth/login`)} />
    </main>
  );
}
