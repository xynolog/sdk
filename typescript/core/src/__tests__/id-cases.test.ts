/**
 * The id of an annotation, held to protocol/specs/src/annotations/id-cases.json: the
 * table every SDK's builders run, so that the same annotation has the same id
 * whoever makes it, and making it again writes nothing new.
 */

import { describe, it, expect, inject } from 'vitest';
import { annotationIdFor } from '../annotation-id';
import * as protocolData from '../protocol-data';

const table = protocolData.annotationsIdCases(inject('protocol'));

describe('the id of an annotation', () => {
  it('has cases', () => {
    expect(table.cases.length).toBeGreaterThan(0);
  });

  for (const { why, id, ...identity } of table.cases) {
    it(why, () => {
      expect(annotationIdFor(identity)).toBe(id);
    });
  }
});
