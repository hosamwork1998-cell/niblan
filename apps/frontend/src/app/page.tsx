import Link from 'next/link';

const sections = [
  { label: 'Dashboard', href: '/en/dashboard', description: 'عرض ملخص التطبيق والمستخدم.' },
  { label: 'Explore', href: '/en/explore', description: 'اكتشف المحتوى والصفحات الرئيسية.' },
  { label: 'Books', href: '/en/books', description: 'تصفح الكتب والمجموعات.' },
  { label: 'Articles', href: '/en/articles', description: 'اقرأ المقالات والمواضيع التعليمية.' },
  { label: 'Podcasts', href: '/en/podcasts', description: 'استمع إلى الحلقات والمحتوى الصوتي.' },
  { label: 'Community', href: '/en/community', description: 'تفاعل مع المجتمعات والمحتوى الاجتماعي.' },
  { label: 'Forest', href: '/en/forest', description: 'استكشف الغابة والإنجازات والأهداف.' },
  { label: 'Profile', href: '/en/profile', description: 'عرض الحساب والالبيانات الشخصية.' },
];

const highlights = [
  { title: 'تصميم عصري', description: 'لوحة أنيقة وواضحة تضع المحتوى في المقدمة.' },
  { title: 'تنقل سريع', description: 'روابط مباشرة لأهم الأقسام في الواجهة.' },
  { title: 'دعم متعدد اللغات', description: 'التحكم في الروابط لتناسب اللغات المختلفة.' },
];

export default function HomePage() {
  return (
    <main className="min-h-screen bg-slate-950 text-slate-50">
      <div className="relative overflow-hidden">
        <div className="absolute inset-x-0 top-0 -z-10 h-72 bg-gradient-to-b from-sky-600 via-slate-900 to-slate-950 opacity-90" />
        <div className="mx-auto max-w-6xl px-6 py-16 sm:px-8 lg:px-10 lg:py-24">
          <div className="grid gap-10 lg:grid-cols-[1.3fr_0.7fr] lg:items-center">
            <div className="space-y-8">
              <div className="inline-flex items-center gap-3 rounded-full bg-white/10 px-4 py-2 text-sm text-sky-100 ring-1 ring-sky-200/20 backdrop-blur">
                <span className="h-2.5 w-2.5 rounded-full bg-sky-400" />
                الصفحة الرئيسية الرئيسية لواجهة نِبلان
              </div>

              <div>
                <h1 className="text-4xl font-semibold tracking-tight text-white sm:text-5xl xl:text-6xl">
                  مرحباً بك في منصة نِبلان
                </h1>
                <p className="mt-5 max-w-3xl text-base leading-8 text-slate-300 sm:text-lg">
                  تصفح أهم أقسام المنصة بشكل سريع وجذاب. هذه الصفحة مصممة لتساعدك على الوصول للكتب، المقالات، البودكاست، المجتمع، الغابة، والمزيد بثقة.
                </p>
              </div>

              <div className="flex flex-col gap-4 sm:flex-row sm:items-center">
                <Link
                  href="/en/dashboard"
                  className="inline-flex items-center justify-center rounded-full bg-sky-500 px-6 py-3 text-sm font-semibold text-slate-950 transition hover:bg-sky-400"
                >
                  ابدأ من لوحة التحكم
                </Link>
                <Link
                  href="/en/explore"
                  className="inline-flex items-center justify-center rounded-full border border-slate-700 bg-slate-900/80 px-6 py-3 text-sm font-semibold text-slate-100 transition hover:border-slate-500 hover:bg-slate-800"
                >
                  استكشف المحتوى
                </Link>
              </div>
            </div>

            <div className="space-y-6 rounded-[2rem] border border-slate-800 bg-slate-900/80 p-8 shadow-2xl shadow-slate-950/40 backdrop-blur sm:p-10">
              <div className="space-y-3">
                <p className="text-sm uppercase tracking-[0.25em] text-sky-300/80">نظرة عامة</p>
                <h2 className="text-3xl font-semibold text-white">أسرع طريق لأهم أجزاء التطبيق</h2>
                <p className="text-sm leading-6 text-slate-400">
                  البطاقات أدناه توصل مباشرة إلى الأقسام الأكثر استخداماً في التطبيق، مع واجهة نظيفة وأزرار واضحة.<br />يمكنك تعديل روابط اللغات بسهولة عبر تغيير رمز اللغة في العنوان.
                </p>
              </div>

              <div className="grid gap-4 sm:grid-cols-2">
                {highlights.map((item) => (
                  <div key={item.title} className="rounded-3xl bg-slate-950/90 p-5 ring-1 ring-slate-800/80">
                    <h3 className="text-lg font-semibold text-white">{item.title}</h3>
                    <p className="mt-2 text-sm leading-6 text-slate-400">{item.description}</p>
                  </div>
                ))}
              </div>
            </div>
          </div>

          <section className="mt-16 rounded-[2rem] bg-slate-900/90 p-6 ring-1 ring-slate-700/60 sm:p-8">
            <div className="mb-8 grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
              {sections.map((section) => (
                <Link
                  key={section.href}
                  href={section.href}
                  className="group rounded-3xl border border-slate-800/80 bg-slate-950/80 p-6 transition hover:-translate-y-1 hover:border-sky-500/60 hover:bg-slate-900"
                >
                  <div className="text-lg font-semibold text-white">{section.label}</div>
                  <p className="mt-3 text-sm leading-6 text-slate-400">{section.description}</p>
                  <div className="mt-6 inline-flex items-center gap-2 text-sm font-semibold text-sky-400 transition group-hover:text-sky-300">
                    افتح الصفحة
                  </div>
                </Link>
              ))}
            </div>

            <div className="rounded-3xl border border-slate-800/80 bg-slate-950/70 p-6 text-sm text-slate-400 sm:p-8">
              <p className="font-semibold text-slate-100">معلومة مفيدة</p>
              <p className="mt-3 leading-7">
                استمر في استخدام هذه الصفحة كبوابة مركزية؛ الروابط الآن واضحة والمنظر أكثر احترافية. إذا كنت تريد، أقدر أضيف شريط تنقل علوي ومربع بحث مباشر لاحقاً.
              </p>
            </div>
          </section>
        </div>
      </div>
    </main>
  );
}
