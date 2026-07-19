import Link from 'next/link';
import React from 'react';

interface HomeHeroProps {
  locale: string;
}

export default function HomeHero({ locale }: HomeHeroProps) {
  const isArabic = locale === 'ar';

  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-20 text-center">
      <h1 className="text-5xl md:text-6xl font-bold text-white mb-6">
        {isArabic ? 'منصة التعلم والإبداع' : 'Learning & Creation Platform'}
      </h1>
      <p className="text-xl text-slate-400 mb-8 max-w-2xl mx-auto">
        {isArabic
          ? 'اكتشف محتوى تعليمي متنوع وشارك إبداعاتك مع مجتمع عالمي'
          : 'Discover diverse educational content and share your creativity with a global community'}
      </p>

      <div className="flex gap-4 justify-center">
        <Link
          href={`/${locale}/dashboard`}
          className="px-8 py-3 bg-rose-500 hover:bg-rose-600 text-white rounded-lg font-medium transition"
        >
          {isArabic ? 'ابدأ الآن' : 'Get Started'}
        </Link>
        <Link
          href={`/${locale}/(app)/books`}
          className="px-8 py-3 bg-slate-700 hover:bg-slate-600 text-white rounded-lg font-medium transition"
        >
          {isArabic ? 'استكشف المكتبة' : 'Explore Library'}
        </Link>
      </div>
    </div>
  );
}
