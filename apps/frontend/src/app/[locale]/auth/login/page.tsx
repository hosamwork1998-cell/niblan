'use client';

import React, { useState } from 'react';
import { useRouter, useParams, useSearchParams } from 'next/navigation';
import LoginForm from '../../../../components/auth/LoginForm';
import { login } from '../../../../services/auth.service';

export default function Page() {
  const router = useRouter();
  const params = useParams() as { locale?: string } | undefined;
  const locale = params?.locale ?? 'en';
  const searchParams = useSearchParams();
  const oauthError = searchParams?.get('oauthError') ?? null;
  const [authError, setAuthError] = useState<string | null>(oauthError);
  const [isLoading, setIsLoading] = useState(false);

  const handleSubmit = async (data: { email: string; password: string; remember: boolean }) => {
    setAuthError(null);
    setIsLoading(true);

    try {
      const result = await login(data);
      localStorage.setItem('niblan_token', result.token);
      router.push(`/${locale}/dashboard`);
    } catch (error) {
      setAuthError(error instanceof Error ? error.message : 'حدث خطأ أثناء تسجيل الدخول');
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <main className="min-h-screen bg-[#0f172a] text-white flex relative overflow-hidden">
      {/* Animated Background Orbs */}
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        <div className="absolute -top-40 -left-40 w-[500px] h-[500px] bg-[#f43f5e]/10 rounded-full blur-[120px] animate-pulse" />
        <div className="absolute -bottom-40 -right-40 w-[600px] h-[600px] bg-[#0ea5e9]/8 rounded-full blur-[150px] animate-pulse" style={{ animationDelay: '1s' }} />
        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[300px] h-[300px] bg-[#f43f5e]/5 rounded-full blur-[100px] animate-pulse" style={{ animationDelay: '2s' }} />
      </div>

      {/* Grid Pattern Overlay */}
      <div className="absolute inset-0 opacity-[0.03] pointer-events-none"
        style={{
          backgroundImage: `linear-gradient(rgba(255,255,255,0.1) 1px, transparent 1px), linear-gradient(90deg, rgba(255,255,255,0.1) 1px, transparent 1px)`,
          backgroundSize: '60px 60px'
        }}
      />

      {/* ===== LEFT PANEL - Branding ===== */}
      <div className="hidden lg:flex lg:w-1/2 relative flex-col justify-between p-12 xl:p-16">
        {/* Logo */}
        <div className="flex items-center gap-3 relative z-10">
          <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#f43f5e] to-[#e11d48] flex items-center justify-center shadow-lg shadow-[#f43f5e]/20">
            <span className="text-white font-bold text-lg">N</span>
          </div>
          <span className="text-xl font-semibold tracking-tight">NIBLAN</span>
        </div>

        {/* Center Content */}
        <div className="relative z-10 max-w-md">
          <div className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-white/5 border border-white/10 mb-8">
            <span className="w-1.5 h-1.5 rounded-full bg-[#22c55e] animate-pulse" />
            <span className="text-xs font-medium text-slate-400 tracking-wide">منصة آمنة وموثوقة</span>
          </div>

          <h1 className="text-4xl xl:text-5xl font-semibold leading-[1.1] tracking-tight mb-6">
            مرحباً بك في
            <br />
            <span className="bg-gradient-to-r from-[#f43f5e] to-[#fb7185] bg-clip-text text-transparent">
              عالم niblan
            </span>
          </h1>

          <p className="text-slate-400 text-lg leading-relaxed mb-10">
            ادخل إلى حسابك واستمتع بتجربة مميزة مصممة خصيصاً لتلبية احتياجاتك بأعلى معايير الأمان والجودة.
          </p>

          {/* Stats */}
          <div className="flex gap-8">
            {[
              { num: '+12K', label: 'مستخدم نشط' },
              { num: '99.9%', label: 'وقت التشغيل' },
              { num: '24/7', label: 'دعم فني' },
            ].map((stat, i) => (
              <div key={i}>
                <div className="text-2xl font-semibold text-white">{stat.num}</div>
                <div className="text-sm text-slate-500 mt-1">{stat.label}</div>
              </div>
            ))}
          </div>
        </div>

        {/* Bottom Testimonial */}
        <div className="relative z-10">
          <div className="p-6 rounded-2xl bg-white/[0.03] border border-white/[0.06] backdrop-blur-sm">
            <div className="flex items-center gap-3 mb-3">
              <div className="w-10 h-10 rounded-full bg-gradient-to-br from-slate-600 to-slate-700 flex items-center justify-center text-sm font-medium">
                أ.م
              </div>
              <div>
                <div className="text-sm font-medium">أحمد محمد</div>
                <div className="text-xs text-slate-500">مدير تقنية المعلومات</div>
              </div>
              <div className="flex gap-0.5 mr-auto">
                {[...Array(5)].map((_, i) => (
                  <svg key={i} className="w-3.5 h-3.5 text-[#f43f5e]" fill="currentColor" viewBox="0 0 20 20">
                    <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z" />
                  </svg>
                ))}
              </div>
            </div>
            <p className="text-sm text-slate-400 leading-relaxed">
              &quot;Niblan غيّرت طريقة عملنا بالكامل. واجهة سهلة وأداء استثنائي.&quot;
            </p>
          </div>
        </div>
      </div>

      {/* ===== RIGHT PANEL - Form ===== */}
      <div className="w-full lg:w-1/2 flex items-center justify-center p-6 sm:p-8 relative z-10">
        <LoginForm
          onSubmit={handleSubmit}
          onForgotPassword={() => router.push(`/${locale}/auth/reset-password`)}
          onRegister={() => router.push(`/${locale}/auth/register`)}
          errorMessage={authError}
          isLoading={isLoading}
        />
      </div>

      {/* Mobile Bottom Gradient Fade */}
      <div className="lg:hidden absolute bottom-0 left-0 right-0 h-32 bg-gradient-to-t from-[#0f172a] to-transparent pointer-events-none" />
    </main>
  );
}