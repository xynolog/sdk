/**
 * A rectangle on a page of a PDF, written as a `FragmentSelector` and read
 * from one, held to protocol/specs/src/annotations/pdf-fragment-cases.json:
 * the table every SDK's pair runs. The transforms between a page and a canvas
 * are react-ui's, and are tested there.
 *
 * No JSON text is a NaN or an infinity, so what the writer does with one is
 * held here, with a negative zero and the round trip.
 */

import { describe, it, expect, inject } from 'vitest';
import * as fc from 'fast-check';
import { pdfFragment, pdfRectangle } from '../pdf-coordinates';
import type { FragmentSelector, PdfCoordinate } from '../types';
import * as protocolData from '@xynolog/protocol-data';

const table = protocolData.annotationsPdfFragmentCases(inject('protocol'));

const A_LINE = { page: 1, x: 72, y: 700, width: 240, height: 12 };

it('the pair is the two functions the table names', () => {
  expect(Object.keys({ pdfFragment, pdfRectangle }).sort()).toEqual(
    [...table.functions].sort(),
  );
});

describe('the rectangle a selector finds', () => {
  it('has cases of one and of none', () => {
    expect(table.read.some(({ rectangle }) => rectangle !== null)).toBe(true);
    expect(table.read.some(({ rectangle }) => rectangle === null)).toBe(true);
  });

  for (const { why, selector, rectangle } of table.read) {
    it(why, () => {
      expect(pdfRectangle(selector as FragmentSelector)).toStrictEqual(
        rectangle,
      );
    });
  }
});

describe('the selector written of a rectangle', () => {
  it('has cases of one and of a rectangle that is refused', () => {
    expect(table.written.some((stated) => 'selector' in stated)).toBe(true);
    expect(table.written.some((stated) => 'refused' in stated)).toBe(true);
  });

  for (const stated of table.written) {
    it(stated.why, () => {
      if ('selector' in stated) {
        expect(pdfFragment(stated.rectangle)).toStrictEqual(stated.selector);
        return;
      }
      const { rectangle } = stated;
      expect(() => pdfFragment(rectangle as PdfCoordinate)).toThrow(RangeError);
    });
  }

  it('a negative zero is written as 0', () => {
    expect(pdfFragment({ ...A_LINE, x: -0 }).value).toBe(
      'page=1&viewrect=0,700,240,12',
    );
  });

  it.each([NaN, Infinity, -Infinity])(
    'a rectangle with a number that is %s is refused',
    (none) => {
      for (const member of ['x', 'y', 'width', 'height'])
        expect(() => pdfFragment({ ...A_LINE, [member]: none })).toThrow(
          RangeError,
        );
    },
  );

  it('finds the rectangle it was written of', () => {
    // A negative zero is written as 0, and is read back as that.
    const number = fc
      .double({ noNaN: true, noDefaultInfinity: true })
      .filter((double) => !Object.is(double, -0));
    fc.assert(
      fc.property(
        fc.record({
          page: fc.integer({ min: 1, max: Number.MAX_SAFE_INTEGER }),
          x: number,
          y: number,
          width: number,
          height: number,
        }),
        (rectangle) => {
          expect(pdfRectangle(pdfFragment(rectangle))).toEqual(rectangle);
        },
      ),
    );
  });
});
