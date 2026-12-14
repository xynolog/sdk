/**
 * PDF viewrect FragmentSelector codec.
 *
 * `PdfCoordinate` is a bounding rectangle in PDF point space: origin at the
 * bottom-left of the page, Y increasing upward. The Y-flip to canvas pixels
 * lives in the browser (`react-ui`); the server has no canvas.
 *
 * These functions are the viewrect peer of the W3C `FragmentSelector` wrapper in
 * `web-annotation-utils`: they serialize/parse the RFC 3778
 * `page=N&viewrect=left,top,width,height` value. The annotation builders here
 * (serialization at write time) and the browser canvas both take them from
 * here — no package reaches into the UI.
 *
 * RFC 3778 PDF Fragment Identifiers: https://tools.ietf.org/html/rfc3778
 */

import type { PdfCoordinate } from './types';

/**
 * Serialize a PdfCoordinate to an RFC 3778 FragmentSelector value.
 * Format: `page=N&viewrect=left,top,width,height` (all in PDF points).
 */
export function createFragmentSelector(coord: PdfCoordinate): string {
  return `page=${coord.page}&viewrect=${coord.x},${coord.y},${coord.width},${coord.height}`;
}

const viewrectNumber = /^-?\d+(?:\.\d+)?$/;

/**
 * The page and the rectangle on it that an RFC 3778 FragmentSelector value
 * finds, as protocol/specs/src/annotations/region-cases.json reads one:
 * parameters separated by `&`, in any order, each found by its whole name;
 * `page` a whole number in digits from 1, and `viewrect` exactly four numbers
 * separated by commas. Null where it finds none.
 */
export function parseFragmentSelector(fragment: string): PdfCoordinate | null {
  const parameters = new Map<string, string>();
  for (const parameter of fragment.split('&')) {
    const equals = parameter.indexOf('=');
    if (equals === -1) continue;
    const name = parameter.slice(0, equals);
    if (!parameters.has(name))
      parameters.set(name, parameter.slice(equals + 1));
  }
  const page = parameters.get('page');
  const viewrect = parameters.get('viewrect')?.split(',');
  if (page === undefined || !/^\d+$/.test(page)) return null;
  const pageNumber = Number(page);
  if (pageNumber === 0 || pageNumber > Number.MAX_SAFE_INTEGER) return null;
  if (
    viewrect?.length !== 4 ||
    !viewrect.every((n) => viewrectNumber.test(n))
  ) {
    return null;
  }
  const [x, y, width, height] = viewrect.map(Number);
  if (![x, y, width, height].every(Number.isFinite)) return null;
  return { page: pageNumber, x, y, width, height };
}
