import { describe, it, expect } from 'vitest';
import { TRANSLATIONS } from './i18n';

describe('i18n Static Parity Check (AB-1089)', () => {
  it('should verify en-GB, cy-GB, and gd-GB define the exact same set of translation keys and none are blank', () => {
    const locales = Object.keys(TRANSLATIONS) as (keyof typeof TRANSLATIONS)[];
    expect(locales).toContain('en-GB');
    expect(locales).toContain('cy-GB');
    expect(locales).toContain('gd-GB');

    const enKeys = Object.keys(TRANSLATIONS['en-GB']).sort();

    for (const locale of locales) {
      const keys = Object.keys(TRANSLATIONS[locale]).sort();
      expect(keys).toEqual(enKeys);

      for (const key of keys) {
        const val = TRANSLATIONS[locale][key];
        expect(val).toBeDefined();
        expect(typeof val).toBe('string');
        expect(val.trim().length).toBeGreaterThan(0);
      }
    }
  });
});
