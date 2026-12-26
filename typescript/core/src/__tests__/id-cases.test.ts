/**
 * The id of an annotation, held to protocol/specs/src/annotations/id-cases.json: the
 * table every SDK's builders run, so that the same annotation has the same id
 * whoever makes it, and making it again writes nothing new. Each case's body
 * is read as its text states it, each whole number at its exact value.
 */

import { describe, it, expect, inject } from 'vitest';
import { annotationIdFor } from '../annotation-id';
import * as protocolData from '@xynolog/protocol-data';

const table = protocolData.annotationsIdCases(inject('protocol'));

describe('the id of an annotation', () => {
  it('has cases of both kinds: an id derived, and an annotation refused', () => {
    expect(table.cases.some((stated) => 'id' in stated)).toBe(true);
    expect(table.cases.some((stated) => 'refused' in stated)).toBe(true);
  });

  for (const stated of table.cases) {
    const identity = {
      resourceId: stated.resourceId,
      motivation: stated.motivation,
      anchor: stated.anchor,
      body:
        stated.body === undefined
          ? undefined
          : protocolData.asStated(stated.body),
    };
    if ('refused' in stated)
      it(stated.why, () => {
        expect(() => annotationIdFor(identity)).toThrow(RangeError);
        expect(() => annotationIdFor(identity)).toThrow(
          'past 2^53 in magnitude',
        );
      });
    else
      it(stated.why, () => {
        expect(annotationIdFor(identity)).toBe(stated.id);
      });
  }
});
