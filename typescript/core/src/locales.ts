/**
 * The languages Xynolog supports, and lookups over them. The table is
 * generated from protocol/specs/src/locales/registry.json.
 */

import { LOCALES, type LocaleInfo } from './locale-registry';

export { LOCALES, LOCALE_CODES } from './locale-registry';
export type { LocaleCode, LocaleInfo } from './locale-registry';

// Create lookup map for efficient access
const localeByCode = new Map<string, LocaleInfo>(
  LOCALES.map((locale) => [locale.code.toLowerCase(), locale]),
);

/** The two ways Norwegian is written, each with a code of its own, and one language in the registry. */
const WAYS_TO_WRITE_NORWEGIAN = ['nb', 'nn'];

/**
 * The language a language tag (BCP 47) names: the one whose code it begins
 * with, whatever more it says. `en-US` is English. Protocol's
 * `locales/tag-cases` states which that is.
 */
export function getLocaleInfo(tag: string | undefined): LocaleInfo | undefined {
  if (!tag) return undefined;
  const end = tag.indexOf('-');
  const first = (end < 0 ? tag : tag.slice(0, end)).toLowerCase();
  return localeByCode.get(
    WAYS_TO_WRITE_NORWEGIAN.includes(first) ? 'no' : first,
  );
}

/**
 * A language tag as a person is shown it: what its language calls itself, and
 * the tag as it was stated, or the tag alone where it names none of ours.
 */
export function formatLocaleDisplay(
  tag: string | undefined,
): string | undefined {
  if (!tag) return undefined;
  const info = getLocaleInfo(tag);
  return info ? `${info.nativeName} (${tag})` : tag;
}
