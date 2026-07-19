"use client";
import React, { useState } from 'react';
import OAuthButton from '../OAuthButton';

interface RegisterFormProps {
  onSubmit?: (data: { username: string; name: string; email: string; password: string; agreeTerms: boolean }) => void;
  onLogin?: () => void;
  isLoading?: boolean;
  errorMessage?: string | null;
}

function getPasswordStrength(password: string): { level: number; label: string; color: string; width: string } {
  if (!password) return { level: 0, label: '', color: '', width: '0%' };
  let score = 0;
  if (password.length >= 8) score++;
  if (/[A-Z]/.test(password)) score++;
  if (/[0-9]/.test(password)) score++;
  if (/[^A-Za-z0-9]/.test(password)) score++;

  const levels = [
    { label: 'ضعيفة جداً', color: 'bg-red-500', width: '25%' },
    { label: 'ضعيفة', color: 'bg-orange-500', width: '50%' },
    { label: 'متوسطة', color: 'bg-yellow-500', width: '75%' },
    { label: 'قوية', color: 'bg-[#22c55e]', width: '100%' },
  ];

  const current = levels[score - 1] || levels[0];
  return { level: score, ...current };
}

export default function RegisterForm({ onSubmit, onLogin, isLoading: externalLoading, errorMessage }: RegisterFormProps) {
  const [username, setUsername] = useState('');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [focusedField, setFocusedField] = useState<string | null>(null);
  const [internalLoading, setInternalLoading] = useState(false);
  const [agreeTerms, setAgreeTerms] = useState(false);

  const isLoading = externalLoading ?? internalLoading;
  const strength = getPasswordStrength(password);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (externalLoading === undefined) setInternalLoading(true);
    onSubmit?.({ username, name, email, password, agreeTerms });
    if (externalLoading === undefined) setTimeout(() => setInternalLoading(false), 2000);
  };

  const renderField = (fieldKey: string, value: string, label: string, type: string = 'text', extra?: React.ReactNode) => (
    <div className="relative">
      <label
        className={`absolute right-4 transition-all duration-300 pointer-events-none z-10 ${
          focusedField === fieldKey || value
            ? 'top-2 text-[10px] text-[#f43f5e] font-semibold tracking-wider uppercase'
            : 'top-1/2 -translate-y-1/2 text-sm text-slate-500'
        }`}
      >
        {label}
      </label>
      <input
        type={type}
        value={value}
        onChange={(e) => {
          if (fieldKey === 'username') setUsername(e.target.value);
          if (fieldKey === 'name') setName(e.target.value);
          if (fieldKey === 'email') setEmail(e.target.value);
          if (fieldKey === 'password') setPassword(e.target.value);
        }}
        onFocus={() => setFocusedField(fieldKey)}
        onBlur={() => setFocusedField(null)}
        className={`w-full bg-white/[0.04] border rounded-xl py-4 ${extra ? 'pl-12' : 'px-4'} text-sm text-white placeholder-transparent outline-none transition-all duration-300 ${
          focusedField === fieldKey
            ? 'border-[#f43f5e]/50 shadow-[0_0_0_3px_rgba(244,63,94,0.1)] bg-white/[0.06]'
            : 'border-white/[0.08] hover:border-white/[0.15]'
        }`}
        dir={fieldKey === 'name' ? 'rtl' : 'ltr'}
      />
      {extra}
    </div>
  );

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
        <h2 className="text-2xl sm:text-3xl font-semibold tracking-tight">إنشاء حساب جديد</h2>
        <p className="text-slate-400 mt-2 text-sm sm:text-base">انضم إلى niblan وابدأ رحلتك معنا</p>
      </div>
      {errorMessage ? (
        <div className="rounded-2xl border border-red-500/30 bg-red-500/10 p-4 text-sm text-red-100 mb-6">
          {errorMessage}
        </div>
      ) : null}

      {/* Social Login */}
      <div className="grid grid-cols-2 gap-3 mb-8">
        <OAuthButton provider="google" />
        <OAuthButton provider="apple" />
      </div>

      {/* Divider */}
      <div className="relative mb-8">
        <div className="absolute inset-0 flex items-center">
          <div className="w-full border-t border-white/[0.08]" />
        </div>
        <div className="relative flex justify-center">
          <span className="bg-[#0f172a] px-4 text-xs text-slate-500 tracking-wide uppercase">أو سجّل بالبريد الإلكتروني</span>
        </div>
      </div>

      <form onSubmit={handleSubmit} className="space-y-5">
        {/* Username */}
        {renderField('username', username, 'اسم المستخدم (بالإنجليزية، بدون مسافات)')}

        {/* Full Name */}
        {renderField('name', name, 'الاسم الكامل')}

        {/* Email */}
        {renderField('email', email, 'البريد الإلكتروني', 'email')}

        {/* Password */}
        {renderField('password', password, 'كلمة المرور', showPassword ? 'text' : 'password',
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
        )}

        {/* Password Strength */}
        {password && (
          <div className="space-y-2 transition-all duration-300">
            <div className="flex items-center justify-between">
              <span className="text-xs text-slate-500">قوة كلمة المرور</span>
              <span className="text-xs font-medium" style={{ color: strength.level >= 3 ? '#22c55e' : strength.level >= 2 ? '#eab308' : '#ef4444' }}>
                {strength.label}
              </span>
            </div>
            <div className="h-1.5 bg-white/[0.06] rounded-full overflow-hidden">
              <div
                className={`h-full rounded-full transition-all duration-500 ease-out ${strength.color}`}
                style={{ width: strength.width }}
              />
            </div>
            <div className="flex gap-3">
              {['8 أحرف على الأقل', 'حرف كبير', 'رقم', 'رمز خاص'].map((req, i) => {
                const checks = [
                  password.length >= 8,
                  /[A-Z]/.test(password),
                  /[0-9]/.test(password),
                  /[^A-Za-z0-9]/.test(password),
                ];
                return (
                  <span key={i} className={`text-[10px] transition-colors duration-300 ${checks[i] ? 'text-[#22c55e]' : 'text-slate-600'}`}>
                    {req}
                  </span>
                );
              })}
            </div>
          </div>
        )}

        {/* Terms */}
        <label className="group flex items-start gap-3 cursor-pointer">
          <div className="relative mt-0.5">
            <input type="checkbox" className="peer sr-only" checked={agreeTerms} onChange={(e) => setAgreeTerms(e.target.checked)} />
            <div className="w-5 h-5 rounded-md border border-white/[0.15] bg-white/[0.04] peer-checked:bg-[#f43f5e] peer-checked:border-[#f43f5e] transition-all duration-300" />
            <svg className="w-3 h-3 text-white absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 opacity-0 peer-checked:opacity-100 transition-opacity pointer-events-none" fill="none" stroke="currentColor" strokeWidth="3" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" d="M4.5 12.75l6 6 9-13.5" />
            </svg>
          </div>
          <span className="text-sm text-slate-400 leading-relaxed">
            أوافق على{' '}
            <a href="#" className="text-[#f43f5e] hover:text-[#fb7185] transition-colors font-medium">الشروط والأحكام</a>
            {' '}و{' '}
            <a href="#" className="text-[#f43f5e] hover:text-[#fb7185] transition-colors font-medium">سياسة الخصوصية</a>
          </span>
        </label>

        {/* Submit */}
        <button
          type="submit"
          disabled={isLoading || !agreeTerms}
          className="group relative w-full py-4 rounded-xl bg-gradient-to-r from-[#f43f5e] to-[#e11d48] text-white font-semibold text-sm overflow-hidden transition-all duration-300 hover:shadow-[0_10px_40px_-10px_rgba(244,63,94,0.4)] hover:scale-[1.02] active:scale-[0.98] disabled:opacity-40 disabled:cursor-not-allowed disabled:hover:scale-100"
        >
          <div className="absolute inset-0 -translate-x-full group-hover:translate-x-full transition-transform duration-700 bg-gradient-to-r from-transparent via-white/20 to-transparent" />
          <span className="relative flex items-center justify-center gap-2">
            {isLoading ? (
              <>
                <svg className="animate-spin w-5 h-5" fill="none" viewBox="0 0 24 24">
                  <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
                  <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z" />
                </svg>
                <span>جاري إنشاء الحساب...</span>
              </>
            ) : (
              <>
                <span>إنشاء حساب</span>
                <svg className="w-4 h-4 rotate-180 group-hover:-translate-x-1 transition-transform duration-300" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" d="M17.25 8.25L21 12m0 0l-3.75 3.75M21 12H3" />
                </svg>
              </>
            )}
          </span>
        </button>
      </form>

      {/* Login Link */}
      <p className="text-center text-sm text-slate-500 mt-8">
        لديك حساب بالفعل؟{' '}
        <button type="button" onClick={onLogin} className="text-white font-medium hover:text-[#f43f5e] transition-colors">
          سجّل دخولك
        </button>
      </p>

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