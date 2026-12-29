/**
 * The region an image's SvgSelector draws, and the markup written of one, held
 * to every case of protocol/specs/src/annotations/region-cases.json.
 */

import { describe, it, expect, inject } from 'vitest';
import { createSvgSelector, parseSvgSelector } from '../svg-utils';
import type { SvgShape } from '../svg-utils';
import * as protocolData from '@xynolog/protocol-data';
import type { AnnotationsRegionCasesShape } from '@xynolog/protocol-data';

const table = protocolData.annotationsRegionCases(inject('protocol'));

/** A shape as the table states one, as `SvgShape` holds it. */
function svgShape(shape: AnnotationsRegionCasesShape): SvgShape {
  if ('width' in shape) return { type: 'rect', data: shape };
  if ('r' in shape) return { type: 'circle', data: shape };
  return { type: 'polygon', data: shape };
}

describe('the region an SvgSelector draws', () => {
  for (const { why, svg, shape } of table.shapes) {
    it(why, () => {
      expect(parseSvgSelector(svg)).toStrictEqual(
        shape === null ? null : svgShape(shape),
      );
    });
  }
});

describe('the markup written of a region of an image', () => {
  for (const { why, shape, svg } of table.written) {
    it(why, () => {
      expect(createSvgSelector(svgShape(shape))).toBe(svg);
      expect(parseSvgSelector(svg)).toStrictEqual(svgShape(shape));
    });
  }
});
