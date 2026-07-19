import React from 'react';
import HomeHero from '../HomeHero/HomeHero';
import HomeFeatures from '../HomeFeatures/HomeFeatures';

type SeasonalProps = {
  locale?: string;
};

export default function Seasonal({ locale }: SeasonalProps) {
  return (
    <div>
      <HomeHero locale={locale} />
      <div className="max-w-6xl mx-auto mt-8">
        <HomeFeatures locale={locale} />
      </div>
    </div>
  );
}
