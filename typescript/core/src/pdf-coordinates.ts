/**
 * A rectangle on a page of a PDF, written as a `FragmentSelector` and read
 * from one.
 *
 * `PdfCoordinate` is a rectangle in PDF points: origin at the bottom-left of
 * the page, Y increasing upward. The Y-flip to canvas pixels lives in the
 * browser (`react-ui`); the server has no canvas.
 *
 * A selector's value has the parameters of RFC 3778, `page` and `viewrect`,
 * and not its rectangle, which the RFC measures from the page's top left
 * corner. How a value is written and read is Protocol's own rule:
 * protocol/specs/src/annotations/pdf-fragment-cases.json holds every SDK's
 * pair to it. The annotation builders and the browser's canvas both take the
 * pair from here.
 */

import type { FragmentSelector, PdfCoordinate } from './types';

/** What the selector of a rectangle on a page of a PDF conforms to. */
const PDF_FRAGMENTS = 'http://tools.ietf.org/rfc/rfc3778';

/** Whether a number is a page of a PDF: a whole number, the first page 1. */
const isPage = (page: number): boolean =>
  Number.isSafeInteger(page) && page >= 1;

/**
 * A finite number in the digits JSON writes it in, and never with an exponent,
 * which a viewrect has no form for. JSON writes one only from 10^21 and below
 * 10^-6, so the digits all come before the point, or all after it.
 */
function decimal(value: number): string {
  const [written, exponent] = String(value).split('e');
  if (exponent === undefined) return written;
  const sign = value < 0 ? '-' : '';
  const digits = written.replace(/[-.]/g, '');
  const shift = Number(exponent);
  return shift < 0
    ? `${sign}0.${'0'.repeat(-shift - 1)}${digits}`
    : `${sign}${digits}${'0'.repeat(shift + 1 - digits.length)}`;
}

/**
 * The selector of a rectangle on a page of a PDF, for an annotation drawn
 * there. `pdfRectangle` reads it back as the same rectangle.
 *
 * A rectangle that no reader would find throws a `RangeError`: one on a page
 * that is no whole number from 1 to 9007199254740991, or with a number that is
 * not finite.
 */
export function pdfFragment(rectangle: PdfCoordinate): FragmentSelector {
  const { page, x, y, width, height } = rectangle;
  const viewrect = [x, y, width, height];
  if (!isPage(page) || !viewrect.every(Number.isFinite))
    throw new RangeError(
      `${viewrect.join(',')} on page ${page} is no rectangle on a page of a PDF: a page is a whole number from 1 to ${Number.MAX_SAFE_INTEGER}, and the rectangle's numbers are finite`,
    );
  return {
    type: 'FragmentSelector',
    conformsTo: PDF_FRAGMENTS,
    value: `page=${page}&viewrect=${viewrect.map(decimal).join(',')}`,
  };
}

const viewrectNumber = /^-?[0-9]+(?:\.[0-9]+)?$/;

/**
 * The rectangle on a page of a PDF that a selector finds, or null where it
 * finds none: a recording's selector, or one whose value lacks a `page` or a
 * `viewrect` or has one that is none. The selector's `conformsTo` is not read.
 */
export function pdfRectangle(selector: FragmentSelector): PdfCoordinate | null {
  const parameters = new Map<string, string>();
  for (const parameter of selector.value.split('&')) {
    const equals = parameter.indexOf('=');
    if (equals === -1) continue;
    const name = parameter.slice(0, equals);
    if (!parameters.has(name))
      parameters.set(name, parameter.slice(equals + 1));
  }
  const page = parameters.get('page');
  const viewrect = parameters.get('viewrect')?.split(',');
  if (page === undefined || !/^[0-9]+$/.test(page) || !isPage(Number(page)))
    return null;
  if (
    viewrect?.length !== 4 ||
    !viewrect.every((n) => viewrectNumber.test(n))
  ) {
    return null;
  }
  const [x, y, width, height] = viewrect.map(Number);
  if (![x, y, width, height].every(Number.isFinite)) return null;
  return { page: Number(page), x, y, width, height };
}
