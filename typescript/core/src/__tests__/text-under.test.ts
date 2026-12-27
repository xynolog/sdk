/**
 * The text under a rectangle on a page of a PDF, which the quote of an
 * annotation drawn there is made of, held to
 * protocol/specs/src/annotations/text-under-cases.json: the table every
 * implementation runs. `locate`, the inverse, is held to its own in
 * `pdf-locate-cases.test.ts`.
 */

import { describe, it, expect, inject } from 'vitest';
import { textUnder } from '../pdf-anchoring';
import { SpanRefusedError } from '../span-refusal';
import type { AnchoredText } from '../types';
import * as protocolData from '@xynolog/protocol-data';

const table = protocolData.annotationsTextUnderCases(inject('protocol'));

describe('the text under a rectangle', () => {
  it('has cases of a text, of none, and of an anchored text that is refused', () => {
    const answered = table.cases.flatMap((stated) =>
      'under' in stated ? [stated.under] : [],
    );
    expect(answered).toContain('');
    expect(answered.some((under) => under !== '')).toBe(true);
    expect(answered.length).toBeLessThan(table.cases.length);
  });

  for (const stated of table.cases) {
    it(stated.why, () => {
      const under = () =>
        textUnder(stated.anchored as AnchoredText, stated.rect);
      if ('under' in stated) {
        expect(under()).toBe(stated.under);
        return;
      }
      let refusal: unknown;
      try {
        under();
      } catch (error) {
        refusal = error;
      }
      expect(refusal).toBeInstanceOf(SpanRefusedError);
      expect(refusal).toMatchObject({ code: stated.refused });
    });
  }
});
