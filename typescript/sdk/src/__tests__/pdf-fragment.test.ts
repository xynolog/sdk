/**
 * The pair that writes a rectangle on a page of a PDF as a `FragmentSelector`
 * and reads one back is the SDK's to hand out: a program that marks a PDF, or
 * shows its marks, imports the two with its client, and takes no fragment
 * apart by hand. The set is the one
 * protocol/specs/src/annotations/pdf-fragment-cases.json holds every SDK to,
 * and each is core's own function, whose behaviour that table's test holds.
 */

import { describe, it, expect, inject } from 'vitest';
import * as core from '@xynolog/core';
import { pdfFragment, pdfRectangle } from '../index';
import * as protocolData from '@xynolog/protocol-data';

const table = protocolData.annotationsPdfFragmentCases(inject('protocol'));

/** Each function the SDK exports, under the name the table gives it, beside core's. */
const PAIR = {
  pdfRectangle: [pdfRectangle, core.pdfRectangle],
  pdfFragment: [pdfFragment, core.pdfFragment],
} as const;

describe("the SDK's reader and writer of a rectangle on a page of a PDF", () => {
  it('are the ones the table names, and no other', () => {
    expect(Object.keys(PAIR).sort()).toEqual([...table.functions].sort());
  });

  it("are each core's own function", () => {
    for (const [name, [exported, own]] of Object.entries(PAIR)) {
      expect(exported, name).toBe(own);
      expect(typeof exported, name).toBe('function');
    }
  });
});
