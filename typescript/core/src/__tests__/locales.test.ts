/**
 * The language a tag names, held to
 * protocol/specs/src/locales/tag-cases.json: each case's tag is looked up as
 * the language the case states, or as none, and is shown after what that
 * language calls itself.
 */

import { describe, it, expect, inject } from 'vitest';
import { getLocaleInfo, formatLocaleDisplay } from '../locales';
import { LOCALES } from '../locale-registry';
import * as protocolData from '@xynolog/protocol-data';

const { cases } = protocolData.localesTagCases(inject('protocol'));

describe('a tag names the language its case states', () => {
  it('has cases', () => {
    expect(cases.length).toBeGreaterThan(0);
  });

  for (const { why, tag, language } of cases) {
    it(`${tag}: ${why}`, () => {
      const named = LOCALES.find(({ code }) => code === language);
      expect(named?.code ?? null).toBe(language);
      expect(getLocaleInfo(tag)).toBe(named);
      expect(formatLocaleDisplay(tag)).toBe(
        named ? `${named.nativeName} (${tag})` : tag,
      );
    });
  }
});

describe('no tag', () => {
  it.each([undefined, ''])('names no language and shows nothing: %j', (tag) => {
    expect(getLocaleInfo(tag)).toBeUndefined();
    expect(formatLocaleDisplay(tag)).toBeUndefined();
  });
});
