"use client";
import React, { useState } from 'react';
import { requestPasswordReset, confirmPasswordReset } from '@/services/auth.service';

interface ResetPasswordProps {
  onSubmit?: (data: { password: string; confirmPassword: string }) => void;
  onBack?: () => void;
  isLoading?: boolean;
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

export default function ResetPassword({ onSubmit, onBack, isLoading: externalLoading }: ResetPasswordProps) {
  const [email, setEmail] = useState('');
  const [tokenInput, setTokenInput] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [focusedField, setFocusedField] = useState<string | null>(null);
  const [internalLoading, setInternalLoading] = useState(false);
  const [success, setSuccess] = useState(false);
  const [step, setStep] = useState<'request' | 'confirm'>('request');
  const [infoMessage, setInfoMessage] = useState<string | null>(null);

  const isLoading = externalLoading ?? internalLoading;
  const strength = getPasswordStrength(password);
  const passwordsMatch = password && confirmPassword && password === confirmPassword;
  const passwordsMismatch = password && confirmPassword && password !== confirmPassword;

  const handleSubmit = (e: React.FormEvent) => {
    onSubmit?.({ password, confirmPassword });
    e.preventDefault();
    // Confirm step: submit token + new password
    if (step === 'confirm') {
      if (passwordsMismatch) return;
      setInternalLoading(true);
      confirmPasswordReset(tokenInput, password)
        .then(() => {
          setSuccess(true);
        })
        .catch((err) => setInfoMessage(err instanceof Error ? err.message : 'فشل تحديث كلمة المرور'))
        .finally(() => setInternalLoading(false));
    }
  };

  const handleRequest = (e: React.FormEvent) => {
    e.preventDefault();
    if (!email) return setInfoMessage('البريد مطلوب');
    setInternalLoading(true);
    requestPasswordReset(email)
      .then((res) => {
        setInfoMessage(res.token ? `رمز إعادة التعيين: ${res.token}` : res.message || 'تم إرسال رمز التحقق');
        setStep('confirm');
      })
      .catch((err) => setInfoMessage(err instanceof Error ? err.message : 'فشل إنشاء رمز'))
      .finally(() => setInternalLoading(false));
  };

  if (success) {
    return (
      <div className="w-full max-w-md">
        <div className="flex items-center gap-3 mb-10 lg:hidden">
          <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#f43f5e] to-[#e11d48] flex items-center justify-center shadow-lg shadow-[#f43f5e]/20">
            <span className="text-white font-bold text-lg">N</span>
          </div>
          <span className="text-xl font-semibold tracking-tight">NIBLAN</span>
        </div>

        <div className="text-center py-8">
          <div className="w-20 h-20 rounded-full bg-[#22c55e]/10 border border-[#22c55e]/20 flex items-center justify-center mx-auto mb-6">
            <svg className="w-10 h-10 text-[#22c55e]" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" d="M9 12.75L11.25 15 15 9.75M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
            </svg>
          </div>

          <h2 className="text-2xl sm:text-3xl font-semibold tracking-tight mb-3">تم تغيير كلمة المرور</h2>
          <p className="text-slate-400 text-sm sm:text-base leading-relaxed mb-8">
            تم تحديث كلمة المرور بنجاح. يمكنك الآن تسجيل الدخول بكلمة المرور الجديدة.
          </p>

          <button
            onClick={onBack}
            className="group relative w-full py-4 rounded-xl bg-gradient-to-r from-[#f43f5e] to-[#e11d48] text-white font-semibold text-sm overflow-hidden transition-all duration-300 hover:shadow-[0_10px_40px_-10px_rgba(244,63,94,0.4)] hover:scale-[1.02] active:scale-[0.98]"
          >
            <div className="absolute inset-0 -translate-x-full group-hover:translate-x-full transition-transform duration-700 bg-gradient-to-r from-transparent via-white/20 to-transparent" />
            <span className="relative flex items-center justify-center gap-2">
              <span>الذهاب لتسجيل الدخول</span>
              <svg className="w-4 h-4 rotate-180 group-hover:-translate-x-1 transition-transform duration-300" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" d="M17.25 8.25L21 12m0 0l-3.75 3.75M21 12H3" />
              </svg>
            </span>
          </button>
        </div>
      </div>
    );
  }

  const renderPasswordField = (fieldKey: string, value: string, setVal: (v: string) => void, label: string, show: boolean, setShow: (v: boolean) => void, hasError: boolean) => (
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
        type={show ? 'text' : 'password'}
        value={value}
        onChange={(e) => setVal(e.target.value)}
        onFocus={() => setFocusedField(fieldKey)}
        onBlur={() => setFocusedField(null)}
        className={`w-full bg-white/[0.04] border rounded-xl py-4 pl-12 pr-4 text-sm text-white placeholder-transparent outline-none transition-all duration-300 ${
          hasError
            ? 'border-red-500/50 shadow-[0_0_0_3px_rgba(239,68,68,0.1)]'
            : focusedField === fieldKey
              ? 'border-[#f43f5e]/50 shadow-[0_0_0_3px_rgba(244,63,94,0.1)] bg-white/[0.06]'
              : 'border-white/[0.08] hover:border-white/[0.15]'
        }`}
        dir="ltr"
      />
      <button
        type="button"
        onClick={() => setShow(!show)}
        className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-500 hover:text-slate-300 transition-colors"
      >
        {show ? (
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

      {/* Back */}
      <button onClick={onBack} className="flex items-center gap-2 text-sm text-slate-500 hover:text-slate-300 transition-colors mb-8 group">
        <svg className="w-4 h-4 group-hover:translate-x-1 transition-transform" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M10.5 19.5L3 12m0 0l7.5-7.5M3 12h18" />
        </svg>
        رجوع
      </button>

      {/* Icon */}
      <div className="w-16 h-16 rounded-2xl bg-gradient-to-br from-[#0ea5e9]/20 to-[#0ea5e9]/10 border border-[#0ea5e9]/20 flex items-center justify-center mb-6">
        <svg className="w-8 h-8 text-[#0ea5e9]" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M16.5 10.5V6.75a4.5 4.5 0 10-9 0v3.75m-.75 11.25h10.5a2.25 2.25 0 002.25-2.25v-6.75a2.25 2.25 0 00-2.25-2.25H6.75a2.25 2.25 0 00-2.25 2.25v6.75a2.25 2.25 0 002.25 2.25z" />
        </svg>
      </div>

      <div className="mb-8">
        <h2 className="text-2xl sm:text-3xl font-semibold tracking-tight">تعيين كلمة مرور جديدة</h2>
        <p className="text-slate-400 mt-3 text-sm sm:text-base leading-relaxed">
          أدخل كلمة المرور الجديدة. تأكد من أنها قوية وآمنة.
        </p>
      </div>

      {step === 'request' ? (
        <form onSubmit={handleRequest} className="space-y-5">
          <div>
            <label className="block text-sm text-slate-500 mb-2">البريد الإلكتروني</label>
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="w-full bg-white/[0.04] border rounded-xl py-4 px-4 text-sm text-white placeholder-slate-400 outline-none"
              dir="ltr"
            />
          </div>

          <button
            type="submit"
            disabled={isLoading || !email}
            className="group relative w-full py-4 rounded-xl bg-gradient-to-r from-[#f43f5e] to-[#e11d48] text-white font-semibold text-sm"
          >
            {isLoading ? 'جاري الإرسال...' : 'إرسال رمز التحقق'}
          </button>
          {infoMessage && <div className="text-sm text-slate-400">{infoMessage}</div>}
        </form>
      ) : (
        <form onSubmit={handleSubmit} className="space-y-5">
        {/* New Password */}
        {renderPasswordField('password', password, setPassword, 'كلمة المرور الجديدة', showPassword, setShowPassword, false)}

        {/* Strength */}
        {password && (
          <div className="space-y-2 transition-all duration-300">
            <div className="flex items-center justify-between">
              <span className="text-xs text-slate-500">قوة كلمة المرور</span>
              <span className="text-xs font-medium" style={{ color: strength.level >= 3 ? '#22c55e' : strength.level >= 2 ? '#eab308' : '#ef4444' }}>
                {strength.label}
              </span>
            </div>
            <div className="h-1.5 bg-white/[0.06] rounded-full overflow-hidden">
              <div className={`h-full rounded-full transition-all duration-500 ease-out ${strength.color}`} style={{ width: strength.width }} />
            </div>
          </div>
        )}

        {/* Confirm Password */}
        {renderPasswordField('confirm', confirmPassword, setConfirmPassword, 'تأكيد كلمة المرور', showConfirm, setShowConfirm, !!passwordsMismatch)}

        {/* Match Indicator */}
        {passwordsMatch && (
          <div className="flex items-center gap-2 text-[#22c55e] text-sm animate-fade-in">
            <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" d="M4.5 12.75l6 6 9-13.5" />
            </svg>
            كلمتا المرور متطابقتان
          </div>
        )}

        {passwordsMismatch && (
          <div className="flex items-center gap-2 text-red-400 text-sm animate-fade-in">
            <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" d="M6 18L18 6M6 6l12 12" />
            </svg>
            كلمتا المرور غير متطابقتين
          </div>
        )}

        {/* Requirements */}
        <div className="p-4 rounded-xl bg-white/[0.02] border border-white/[0.06] space-y-2.5">
          <p className="text-xs text-slate-500 font-medium uppercase tracking-wider mb-3">متطلبات كلمة المرور</p>
          {[
            { text: '8 أحرف على الأقل', met: password.length >= 8 },
            { text: 'تحتوي على حرف كبير (A-Z)', met: /[A-Z]/.test(password) },
            { text: 'تحتوي على رقم (0-9)', met: /[0-9]/.test(password) },
            { text: 'تحتوي على رمز خاص (!@#$...)', met: /[^A-Za-z0-9]/.test(password) },
          ].map((req, i) => (
            <div key={i} className="flex items-center gap-2.5">
              <div className={`w-4 h-4 rounded-full flex items-center justify-center transition-all duration-300 ${
                req.met ? 'bg-[#22c55e]/20' : 'bg-white/[0.04]'
              }`}>
                {req.met ? (
                  <svg className="w-2.5 h-2.5 text-[#22c55e]" fill="none" stroke="currentColor" strokeWidth="3" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" d="M4.5 12.75l6 6 9-13.5" />
                  </svg>
                ) : (
                  <div className="w-1.5 h-1.5 rounded-full bg-slate-700" />
                )}
              </div>
              <span className={`text-xs transition-colors duration-300 ${req.met ? 'text-slate-300' : 'text-slate-600'}`}>
                {req.text}
              </span>
            </div>
          ))}
        </div>

        {/* Submit */}
        <div>
          <label className="block text-sm text-slate-500 mb-2">رمز إعادة التعيين</label>
          <input
            type="text"
            value={tokenInput}
            onChange={(e) => setTokenInput(e.target.value)}
            className="w-full bg-white/[0.04] border rounded-xl py-4 px-4 text-sm text-white placeholder-slate-400 outline-none"
            dir="ltr"
          />
        </div>

        <button
          type="submit"
          disabled={isLoading || !password || !confirmPassword || passwordsMismatch || !tokenInput}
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
                <span>جاري التحديث...</span>
              </>
            ) : (
              <>
                <span>تحديث كلمة المرور</span>
                <svg className="w-4 h-4 group-hover:translate-x-0.5 transition-transform duration-300" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" d="M13.5 4.5L21 12m0 0l-7.5 7.5M21 12H3" />
                </svg>
              </>
            )}
          </span>
        </button>
        {infoMessage && <div className="text-sm text-slate-400">{infoMessage}</div>}
        <div className="text-sm text-slate-500 mt-3">إذا وصلك الرمز عبر البريد، ضعه هنا مع كلمة المرور الجديدة.</div>
      </form>
      )}
    </div>
  );
}