import Link from 'next/link';
import React from 'react';

interface HeaderProps {
  locale: string;
}

export default function Header({ locale }: HeaderProps) {
  const isArabic = locale === 'ar';

  return (
    <nav className="border-b border-slate-700/50 backdrop-blur-sm sticky top-0 z-50">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 flex justify-between items-center">
        <Link href={`/${locale}`} className="flex items-center gap-2">
          <div className="w-8 h-8 rounded-lg bg-gradient-to-br from-rose-500 to-rose-600 flex items-center justify-center">
            <span className="text-white font-bold text-lg">N</span>
          </div>
          <span className="text-xl font-semibold text-white">NIBLAN</span>
        </Link>

        <div className="flex gap-4">
          <Link
            href={`/${locale}/auth/login`}
            className="px-4 py-2 text-slate-300 hover:text-white transition"
          >
            {isArabic ? 'دخول' : 'Login'}
          </Link>
          <Link
            href={`/${locale}/auth/register`}
            className="px-4 py-2 bg-rose-500 hover:bg-rose-600 text-white rounded-lg transition"
          >
            {isArabic ? 'إنشاء حساب' : 'Sign Up'}
          </Link>
        </div>
      </div>
    </nav>
  );
}
