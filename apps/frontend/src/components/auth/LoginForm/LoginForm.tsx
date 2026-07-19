"use client";
import React, { useState } from 'react';
import OAuthButton from '../OAuthButton';
import { login, saveToken } from '../../../services/auth.service';

interface LoginFormProps {
  onSubmit?: (data: { email: string; password: string; remember: boolean }) => void;
  onSuccess?: () => void;
  onForgotPassword?: () => void;
  onRegister?: () => void;
  isLoading?: boolean;
  errorMessage?: string | null;
}

export default function LoginForm({ onSubmit, onSuccess, onForgotPassword, onRegister, isLoading: externalLoading, errorMessage }: LoginFormProps) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [focusedField, setFocusedField] = useState<string | null>(null);
  const [internalLoading, setInternalLoading] = useState(false);
  const [internalError, setInternalError] = useState<string | null>(null);
  const [remember, setRemember] = useState(false);

  const isLoading = externalLoading ?? internalLoading;
  const displayError = errorMessage ?? internalError;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    onSubmit?.({ email, password, remember });

    setInternalError(null);
    setInternalLoading(true);
    try {
      const result = await login({ email, password, remember });
      saveToken(result.token);
      onSuccess?.();
    } catch (err) {
      setInternalError(err instanceof Error ? err.message : 'فشل تسجيل الدخول');
    } finally {
      setInternalLoading(false);
    }
  };

  return (
    <div className="w-full max-w-md">
      {/* Mobile Logo */}
      <div className="flex items-center gap-3 mb-10 lg:hidden">
        <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#f43f5e] to-[#e11d48] flex items-center justify-center shadow-lg shadow-[#f43f5e]/20">
          <span className="text-white font-bold text-lg">N</span>
        </div>
        <span className="text-xl font-semibold tracking-tight">NIBLAN</span>
      </div>

      <div className="mb-8">
        <h2 className="text-2xl sm:text-3xl font-semibold tracking-tight">تسجيل الدخول</h2>
        <p className="text-slate-400 mt-2 text-sm sm:text-base">أدخل بياناتك للوصول إلى حسابك</p>
      </div>

      {/* Social Login */}
      <div className="grid grid-cols-2 gap-3 mb-8">
        <OAuthButton provider="google" />
        <OAuthButton provider="github" />
      </div>

      {/* Divider */}
      <div className="relative mb-8">
        <div className="absolute inset-0 flex items-center">
          <div className="w-full border-t border-white/[0.08]" />
        </div>
        <div className="relative flex justify-center">
          <span className="bg-[#0f172a] px-4 text-xs text-slate-500 tracking-wide uppercase">أو استخدم البريد الإلكتروني</span>
        </div>
      </div>

      {/* Form */}
      {displayError ? (
        <div className="rounded-2xl border border-red-500/30 bg-red-500/10 p-4 text-sm text-red-100">
          {displayError}
        </div>
      ) : null}
      <form onSubmit={handleSubmit} className="space-y-5">
        {/* Email */}
        <div className="relative">
          <label
            className={`absolute right-4 transition-all duration-300 pointer-events-none z-10 ${
              focusedField === 'email' || email
                ? 'top-2 text-[10px] text-[#f43f5e] font-semibold tracking-wider uppercase'
                : 'top-1/2 -translate-y-1/2 text-sm text-slate-500'
            }`}
          >
            البريد الإلكتروني
          </label>
          <input
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            onFocus={() => setFocusedField('email')}
            onBlur={() => setFocusedField(null)}
            className={`w-full bg-white/[0.04] border rounded-xl py-4 px-4 text-sm text-white placeholder-transparent outline-none transition-all duration-300 ${
              focusedField === 'email'
                ? 'border-[#f43f5e]/50 shadow-[0_0_0_3px_rgba(244,63,94,0.1)] bg-white/[0.06]'
                : 'border-white/[0.08] hover:border-white/[0.15]'
            }`}
            dir="ltr"
          />
        </div>

        {/* Password */}
        <div className="relative">
          <label
            className={`absolute right-4 transition-all duration-300 pointer-events-none z-10 ${
              focusedField === 'password' || password
                ? 'top-2 text-[10px] text-[#f43f5e] font-semibold tracking-wider uppercase'
                : 'top-1/2 -translate-y-1/2 text-sm text-slate-500'
            }`}
          >
            كلمة المرور
          </label>
          <input
            type={showPassword ? 'text' : 'password'}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            onFocus={() => setFocusedField('password')}
            onBlur={() => setFocusedField(null)}
            className={`w-full bg-white/[0.04] border rounded-xl py-4 px-12 text-sm text-white placeholder-transparent outline-none transition-all duration-300 ${
              focusedField === 'password'
                ? 'border-[#f43f5e]/50 shadow-[0_0_0_3px_rgba(244,63,94,0.1)] bg-white/[0.06]'
                : 'border-white/[0.08] hover:border-white/[0.15]'
            }`}
            dir="ltr"
          />
          <button
            type="button"
            onClick={() => setShowPassword(!showPassword)}
            className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-500 hover:text-slate-300 transition-colors"
          >
            {showPassword ? (
              <svg className="w-5 h-5" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" d="M3.98 8.223A10.477 10.477 0 001.934 12C3.226 16.338 7.244 19.5 12 19.5c.993 0 1.953-.138 2.863-.395M6.228 6.228A10.45 10.45 0 0112 4.5c4.756 0 8.773 3.162 10.065 7.498a10.523 10.523 0 01-4.293 5.774M6.228 6.228L3 3m3.228 3.228l3.65 3.65m7.894 7.894L21 21m-3.228-3.228l-3.65-3.65m0 0a3 3 0 10-4.243-4.243m4.242 4.242L9.88 9.88" />
              </svg>
            ) : (
              <svg className="w-5 h-5" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" d="M2.036 12.322a1.012 1.012 0 010-.639C3.423 7.51 7.36 4.5 12 4.5c4.638 0 8.573 3.007 9.963 7.178.07.207.07.431 0 .639C20.577 16.49 16.64 19.5 12 19.5c-4.638 0-8.573-3.007-9.963-7.178z" />
                <path strokeLinecap="round" strokeLinejoin="round" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
              </svg>
            )}
          </button>
        </div>

        {/* Remember & Forgot */}
        <div className="flex items-center justify-between">
          <label className="group flex items-center gap-2.5 cursor-pointer">
            <div className="relative">
              <input type="checkbox" className="peer sr-only" checked={remember} onChange={(e) => setRemember(e.target.checked)} />
              <div className="w-5 h-5 rounded-md border border-white/[0.15] bg-white/[0.04] peer-checked:bg-[#f43f5e] peer-checked:border-[#f43f5e] transition-all duration-300" />
              <svg className="w-3 h-3 text-white absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 opacity-0 peer-checked:opacity-100 transition-opacity pointer-events-none" fill="none" stroke="currentColor" strokeWidth="3" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" d="M4.5 12.75l6 6 9-13.5" />
              </svg>
            </div>
            <span className="text-sm text-slate-400 group-hover:text-slate-300 transition-colors">تذكرني</span>
          </label>

          <button type="button" onClick={onForgotPassword} className="text-sm text-[#f43f5e] hover:text-[#fb7185] transition-colors font-medium">
            نسيت كلمة المرور؟
          </button>
        </div>

        {/* Submit */}
        <button
          type="submit"
          disabled={isLoading}
          className="group relative w-full py-4 rounded-xl bg-gradient-to-r from-[#f43f5e] to-[#e11d48] text-white font-semibold text-sm overflow-hidden transition-all duration-300 hover:shadow-[0_10px_40px_-10px_rgba(244,63,94,0.4)] hover:scale-[1.02] active:scale-[0.98] disabled:opacity-70 disabled:cursor-not-allowed disabled:hover:scale-100"
        >
          <div className="absolute inset-0 -translate-x-full group-hover:translate-x-full transition-transform duration-700 bg-gradient-to-r from-transparent via-white/20 to-transparent" />
          <span className="relative flex items-center justify-center gap-2">
            {isLoading ? (
              <>
                <svg className="animate-spin w-5 h-5" fill="none" viewBox="0 0 24 24">
                  <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
                  <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z" />
                </svg>
                <span>جاري تسجيل الدخول...</span>
              </>
            ) : (
              <>
                <span>تسجيل الدخول</span>
                <svg className="w-4 h-4 rotate-180 group-hover:-translate-x-1 transition-transform duration-300" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" d="M17.25 8.25L21 12m0 0l-3.75 3.75M21 12H3" />
                </svg>
              </>
            )}
          </span>
        </button>
      </form>

      {/* Register Link */}
      <p className="text-center text-sm text-slate-500 mt-8">
        ليس لديك حساب؟{' '}
        <button type="button" onClick={onRegister} className="text-white font-medium hover:text-[#f43f5e] transition-colors">
          أنشئ حساب جديد
        </button>
      </p>

      {/* Footer */}
      <div className="mt-12 pt-6 border-t border-white/[0.06] flex items-center justify-center gap-4">
        <a href="#" className="text-xs text-slate-600 hover:text-slate-400 transition-colors">الشروط والأحكام</a>
        <span className="text-slate-700">•</span>
        <a href="#" className="text-xs text-slate-600 hover:text-slate-400 transition-colors">سياسة الخصوصية</a>
        <span className="text-slate-700">•</span>
        <a href="#" className="text-xs text-slate-600 hover:text-slate-400 transition-colors">المساعدة</a>
      </div>
    </div>
  );
}