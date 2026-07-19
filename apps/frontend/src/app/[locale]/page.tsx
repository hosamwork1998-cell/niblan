import React from 'react';
import Header from '../../components/Header';
import HomeHero from '../../components/HomeHero';
import HomeFeatures from '../../components/HomeFeatures';

interface RootPageProps {
  params: Promise<{
    locale: string;
  }>;
}

export default async function RootPage({ params }: RootPageProps) {
  const { locale } = await params;

  return (
    <main className="min-h-screen bg-gradient-to-br from-slate-900 via-slate-800 to-slate-900">
      <Header locale={locale} />
      <HomeHero locale={locale} />
      <HomeFeatures locale={locale} />
    </main>
  );
}
