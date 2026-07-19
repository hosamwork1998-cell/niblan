"use client";
import React, { useState, useRef, useEffect, KeyboardEvent } from 'react';

interface MFAChallengeProps {
  method?: 'totp' | 'sms';
  maskedContact?: string;
  onVerify?: (code: string) => void;
  onFallback?: () => void;
  onResend?: () => void;
  onLogout?: () => void;
  isLoading?: boolean;
}

const CODE_LENGTH = 6;

export default function MFAChallenge({
  method = 'totp',
  maskedContact = '*** *** 4521',
  onVerify,
  onFallback,
  onResend,
  onLogout,
  isLoading: externalLoading,
}: MFAChallengeProps) {
  const [code, setCode] = useState<string[]>(Array(CODE_LENGTH).fill(''));
  const [internalLoading, setInternalLoading] = useState(false);
  const [countdown, setCountdown] = useState(30);
  const [error, setError] = useState(false);
  const [attempts, setAttempts] = useState(3);

  const isLoading = externalLoading ?? internalLoading;
  const inputRefs = useRef<(HTMLInputElement | null)[]>([]);

  useEffect(() => {
    inputRefs.current[0]?.focus();
  }, []);

  useEffect(() => {
    if (countdown <= 0) return;
    if (method === 'totp') return; // TOTP doesn't need countdown
    const timer = setInterval(() => setCountdown((prev) => prev - 1), 1000);
    return () => clearInterval(timer);
  }, [countdown, method]);

  const handleChange = (index: number, value: string) => {
    if (!/^\d*$/.test(value)) return;
    setError(false);

    const newCode = [...code];
    newCode[index] = value.slice(-1);
    setCode(newCode);

    if (value && index < CODE_LENGTH - 1) {
      inputRefs.current[index + 1]?.focus();
    }

    if (newCode.every((d) => d !== '') && index === CODE_LENGTH - 1) {
      handleVerify(newCode.join(''));
    }
  };

  const handleKeyDown = (index: number, e: KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Backspace' && !code[index] && index > 0) {
      inputRefs.current[index - 1]?.focus();
    }
  };

  const handlePaste = (e: React.ClipboardEvent) => {
    e.preventDefault();
    const pasted = e.clipboardData.getData('text').replace(/\D/g, '').slice(0, CODE_LENGTH);
    if (!pasted) return;

    const newCode = [...code];
    pasted.split('').forEach((char, i) => { newCode[i] = char; });
    setCode(newCode);
    inputRefs.current[Math.min(pasted.length, CODE_LENGTH - 1)]?.focus();

    if (pasted.length === CODE_LENGTH) handleVerify(pasted);
  };

  const handleVerify = (codeStr?: string) => {
    const fullCode = codeStr || code.join('');
    if (fullCode.length !== CODE_LENGTH) return;

    if (externalLoading === undefined) {
      setInternalLoading(true);
      setTimeout(() => {
        setInternalLoading(false);
        setError(true);
        setAttempts((prev) => prev - 1);
        setCode(Array(CODE_LENGTH).fill(''));
        inputRefs.current[0]?.focus();
      }, 1500);
    } else {
      onVerify?.(fullCode);
    }
  };

  const handleResend = () => {
    if (countdown > 0 || method === 'totp') return;
    setCode(Array(CODE_LENGTH).fill(''));
    setError(false);
    setCountdown(30);
    onResend?.();
    inputRefs.current[0]?.focus();
  };

  const formatCountdown = (seconds: number) => `${seconds}s`;

  return (
    <div className="w-full max-w-md">
      {/* Mobile Logo */}
      <div className="flex items-center gap-3 mb-10 lg:hidden">
        <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#f43f5e] to-[#e11d48] flex items-center justify-center shadow-lg shadow-[#f43f5e]/20">
          <span className="text-white font-bold text-lg">N</span>
        </div>
        <span className="text-xl font-semibold tracking-tight">NIBLAN</span>
      </div>

      {/* Shield Icon */}
      <div className="w-16 h-16 rounded-2xl bg-gradient-to-br from-amber-500/20 to-amber-500/10 border border-amber-500/20 flex items-center justify-center mb-6">
        <svg className="w-8 h-8 text-amber-400" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M9 12.75L11.25 15 15 9.75m-3-7.036A11.959 11.959 0 013.598 6 11.99 11.99 0 003 9.749c0 5.592 3.824 10.29 9 11.623 5.176-1.332 9-6.03 9-11.622 0-1.31-.21-2.571-.598-3.751h-.152c-3.196 0-6.1-1.248-8.25-3.285z" />
        </svg>
      </div>

      <div className="mb-8">
        <h2 className="text-2xl sm:text-3xl font-semibold tracking-tight">التحقق بخطوتين</h2>
        <p className="text-slate-400 mt-3 text-sm sm:text-base leading-relaxed">
          {method === 'totp'
            ? 'أدخل الرمز المكون من 6 أرقام من تطبيق المصادقة الخاص بك'
            : <>أدخل الرمز المرسل إلى <span className="text-white font-medium" dir="ltr">{maskedContact}</span></>
          }
        </p>
      </div>

      {/* Method Badge */}
      <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-lg bg-white/[0.04] border border-white/[0.08] mb-8">
        {method === 'totp' ? (
          <svg className="w-4 h-4 text-amber-400" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" d="M10.5 1.5H8.25A2.25 2.25 0 006 3.75v16.5a2.25 2.25 0 002.25 2.25h7.5A2.25 2.25 0 0018 20.25V3.75a2.25 2.25 0 00-2.25-2.25H13.5m-3 0V3h3V1.5m-3 0h3m-3 18.75h3" />
          </svg>
        ) : (
          <svg className="w-4 h-4 text-[#0ea5e9]" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" d="M10.5 1.5H8.25A2.25 2.25 0 006 3.75v16.5a2.25 2.25 0 002.25 2.25h7.5A2.25 2.25 0 0018 20.25V3.75a2.25 2.25 0 00-2.25-2.25H13.5m-3 0V3h3V1.5m-3 0h3m-3 18.75h3" />
          </svg>
        )}
        <span className="text-xs font-medium text-slate-400">
          {method === 'totp' ? 'تطبيق المصادقة' : 'رسالة نصية SMS'}
        </span>
      </div>

      {/* OTP Inputs */}
      <div className="flex gap-2.5 sm:gap-3 justify-center mb-4" dir="ltr">
        {code.map((digit, index) => (
          <input
            key={index}
            ref={(el) => { inputRefs.current[index] = el; }}
            type="text"
            inputMode="numeric"
            maxLength={1}
            value={digit}
            onChange={(e) => handleChange(index, e.target.value)}
            onKeyDown={(e) => handleKeyDown(index, e)}
            onPaste={index === 0 ? handlePaste : undefined}
            disabled={isLoading}
            className={`w-11 h-14 sm:w-13 sm:h-16 text-center text-xl font-semibold rounded-xl border outline-none transition-all duration-300 ${
              error && index === 0
                ? 'bg-red-500/10 border-red-500/50 text-red-400'
                : digit
                  ? 'bg-white/[0.08] border-[#f43f5e]/40 text-white'
                  : 'bg-white/[0.04] border-white/[0.08] text-white hover:border-white/[0.15]'
            } focus:border-[#f43f5e] focus:shadow-[0_0_0_3px_rgba(244,63,94,0.1)] focus:bg-white/[0.06] disabled:opacity-50`}
          />
        ))}
      </div>

      {/* Error */}
      {error && (
        <div className="flex items-center justify-center gap-2 mb-4 text-red-400 text-sm animate-fade-in">
          <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" d="M12 9v3.75m9-.75a9 9 0 11-18 0 9 9 0 0118 0zm-9 3.75h.008v.008H12v-.008z" />
          </svg>
          رمز غير صحيح — متبقي {attempts} محاول{attempts === 1 ? 'ة' : 'ات'}
        </div>
      )}

      {/* Attempts Remaining Bar */}
      <div className="flex items-center gap-2 mb-6">
        <span className="text-[10px] text-slate-600 uppercase tracking-wider">المحاولات المتبقية</span>
        <div className="flex-1 h-1 bg-white/[0.06] rounded-full overflow-hidden">
          <div
            className={`h-full rounded-full transition-all duration-500 ${attempts > 1 ? 'bg-amber-500/60' : 'bg-red-500/60'}`}
            style={{ width: `${(attempts / 3) * 100}%` }}
          />
        </div>
        <span className="text-xs text-slate-500 font-mono">{attempts}/3</span>
      </div>

      {/* Resend / TOTP hint */}
      <div className="text-center mb-8">
        {method === 'sms' ? (
          countdown > 0 ? (
            <p className="text-sm text-slate-500">
              إعادة الإرسال بعد <span className="text-white font-mono font-medium">{formatCountdown(countdown)}</span>
            </p>
          ) : (
            <button onClick={handleResend} className="text-sm text-[#f43f5e] hover:text-[#fb7185] transition-colors font-medium">
              إعادة إرسال الرمز
            </button>
          )
        ) : (
          <p className="text-xs text-slate-600">
            الرمز يتجدد كل 30 ثانية تلقائياً في تطبيق المصادقة
          </p>
        )}
      </div>

      {/* Verify Button */}
      <button
        onClick={() => {
          if (code.every((d) => d !== '')) {
            handleVerify();
          } else {
            setError(true);
            setTimeout(() => setError(false), 2000);
          }
        }}
        disabled={isLoading || code.some((d) => d === '') || attempts <= 0}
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
              <span>جاري التحقق...</span>
            </>
          ) : (
            <>
              <span>تحقق</span>
              <svg className="w-4 h-4 group-hover:translate-x-0.5 transition-transform duration-300" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" d="M13.5 4.5L21 12m0 0l-7.5 7.5M21 12H3" />
              </svg>
            </>
          )}
        </span>
      </button>

      {/* Fallback & Logout */}
      <div className="mt-6 space-y-3">
        {onFallback && (
          <button onClick={onFallback} className="w-full text-sm text-slate-500 hover:text-slate-300 transition-colors py-2">
            {method === 'totp' ? 'استخدم رمز SMS بدلاً من ذلك' : 'استخدم تطبيق المصادقة بدلاً من ذلك'}
          </button>
        )}

        <div className="relative">
          <div className="absolute inset-0 flex items-center">
            <div className="w-full border-t border-white/[0.06]" />
          </div>
          <div className="relative flex justify-center">
            <span className="bg-[#0f172a] px-3 text-xs text-slate-700">أو</span>
          </div>
        </div>

        {onLogout && (
          <button onClick={onLogout} className="w-full flex items-center justify-center gap-2 text-sm text-slate-600 hover:text-red-400 transition-colors py-2 group">
            <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" d="M15.75 9V5.25A2.25 2.25 0 0013.5 3h-6a2.25 2.25 0 00-2.25 2.25v13.5A2.25 2.25 0 007.5 21h6a2.25 2.25 0 002.25-2.25V15m3 0l3-3m0 0l-3-3m3 3H9" />
            </svg>
            تسجيل الخروج
          </button>
        )}
      </div>
    </div>
  );
}