import React from 'react';

interface HomeFeaturesProps {
  locale: string;
}

export default function HomeFeatures({ locale }: HomeFeaturesProps) {
  const isArabic = locale === 'ar';

  const features = [
    {
      ar_title: 'مكتبة ضخمة',
      en_title: 'Vast Library',
      ar_desc: 'آلاف الكتب والمقالات والبودكاست',
      en_desc: 'Thousands of books, articles, and podcasts',
    },
    {
      ar_title: 'مجتمع نشط',
      en_title: 'Active Community',
      ar_desc: 'تفاعل مع القراء والمبدعين',
      en_desc: 'Interact with readers and creators',
    },
    {
      ar_title: 'تعلم ذكي',
      en_title: 'Smart Learning',
      ar_desc: 'توصيات مخصصة وتحليلات متقدمة',
      en_desc: 'Personalized recommendations and analytics',
    },
  ];

  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-20">
      <div className="grid md:grid-cols-3 gap-8">
        {features.map((feature, i) => (
          <div
            key={i}
            className="p-6 rounded-lg border border-slate-700/50 bg-slate-800/50 hover:bg-slate-800/80 transition"
          >
            <h3 className="text-lg font-semibold text-white mb-2">
              {isArabic ? feature.ar_title : feature.en_title}
            </h3>
            <p className="text-slate-400">{isArabic ? feature.ar_desc : feature.en_desc}</p>
          </div>
        ))}
      </div>
    </div>
  );
}
