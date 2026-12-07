/**
 * What protocol/specs/src/annotations/region-cases.json does not state of an
 * image's SvgSelector: that reading markup stays linear in its length, and
 * that markup drawn on an image shown at one size scales to the image's own.
 * The reading and writing themselves are held by region-cases.test.ts.
 */

import { describe, test, expect } from 'vitest';
import {
  createSvgSelector,
  parseSvgSelector,
  scaleSvgToNative,
} from '../svg-utils';

describe('parseSvgSelector', () => {
  test('stays linear on an element that never closes', () => {
    expect(parseSvgSelector(`<rect ${' '.repeat(100_000)}`)).toBeNull();
    expect(parseSvgSelector(`<circle ${'\t'.repeat(100_000)}`)).toBeNull();
    expect(parseSvgSelector('<rect '.repeat(20_000))).toBeNull();
    expect(parseSvgSelector('<'.repeat(100_000))).toBeNull();
  });

  test('stays linear on long runs of white space and commas in points', () => {
    expect(
      parseSvgSelector(`<polygon points="0${' '.repeat(100_000)},0 1,1 2,0"/>`),
    ).toEqual({
      type: 'polygon',
      data: {
        points: [
          { x: 0, y: 0 },
          { x: 1, y: 1 },
          { x: 2, y: 0 },
        ],
      },
    });
    expect(
      parseSvgSelector(`<polygon points="${'0 ,'.repeat(50_000)}"/>`),
    ).toBeNull();
  });
});

describe('scaleSvgToNative', () => {
  test('scales a rect', () => {
    const svg = createSvgSelector({
      type: 'rect',
      data: { x: 10, y: 20, width: 40, height: 40 },
    });
    expect(parseSvgSelector(scaleSvgToNative(svg, 100, 100, 200, 200))).toEqual(
      {
        type: 'rect',
        data: { x: 20, y: 40, width: 80, height: 80 },
      },
    );
  });

  test('scales a circle, its radius by the lesser scale', () => {
    const svg = createSvgSelector({
      type: 'circle',
      data: { cx: 50, cy: 50, r: 10 },
    });
    expect(parseSvgSelector(scaleSvgToNative(svg, 100, 100, 200, 300))).toEqual(
      {
        type: 'circle',
        data: { cx: 100, cy: 150, r: 20 },
      },
    );
  });

  test('scales a polygon', () => {
    const svg = createSvgSelector({
      type: 'polygon',
      data: {
        points: [
          { x: 0, y: 0 },
          { x: 100, y: 0 },
          { x: 50, y: 100 },
        ],
      },
    });
    expect(parseSvgSelector(scaleSvgToNative(svg, 100, 100, 200, 200))).toEqual(
      {
        type: 'polygon',
        data: {
          points: [
            { x: 0, y: 0 },
            { x: 200, y: 0 },
            { x: 100, y: 200 },
          ],
        },
      },
    );
  });

  test('returns markup that draws no region as it is', () => {
    expect(scaleSvgToNative('<invalid>', 100, 100, 200, 200)).toBe('<invalid>');
  });
});
