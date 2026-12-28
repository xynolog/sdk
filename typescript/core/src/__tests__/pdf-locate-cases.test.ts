/**
 * Locating a span of a PDF's text, held to the `cases` of
 * protocol/specs/src/annotations/pdf-locate-cases.json: the table every implementation
 * runs, so that a span is anchored to the same rectangles and written as the
 * same selectors, whoever does it. The table's `claims` are the rule of
 * Xynolog's worker alone, and are run there.
 */

import { describe, it, expect, inject } from 'vitest';
import { locate } from '../pdf-anchoring';
import { pdfFragment } from '../pdf-coordinates';
import type { AnchoredText } from '../types';
import * as protocolData from '@xynolog/protocol-data';

const table = protocolData.annotationsPdfLocateCases(inject('protocol'));

describe('locating a span of a PDF', () => {
  it('has cases', () => {
    expect(table.cases.length).toBeGreaterThan(0);
  });

  for (const {
    why,
    anchored,
    span,
    overlapping,
    rects,
    fragments,
  } of table.cases) {
    it(why, () => {
      const located = locate(anchored as AnchoredText, span.start, span.end);
      expect(located.overlap, 'overlapping').toStrictEqual(overlapping);
      expect(located.rects, 'rects').toStrictEqual(rects);
      expect(
        rects.map((rect) => pdfFragment(rect).value),
        'fragments',
      ).toStrictEqual(fragments);
    });
  }
});
