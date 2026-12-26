/**
 * `reconcile`, held to protocol/specs/src/annotations/reconcile-cases.json: the table
 * every SDK's `reconcile` runs, so that what a model quoted lands on the same
 * span of the text whoever reconciles it.
 */

import { describe, it, expect, inject } from 'vitest';
import { reconcile } from '../annotation-builders';
import type { QuotedText } from '../types';
import * as protocolData from '@xynolog/protocol-data';

const table = protocolData.annotationsReconcileCases(inject('protocol'));

describe('reconciling a quoted span', () => {
  it('has cases', () => {
    expect(table.cases.length).toBeGreaterThan(0);
  });

  for (const { why, text, quoted, reconciled } of table.cases) {
    it(why, () => {
      expect(reconcile(text, quoted as QuotedText)).toStrictEqual(reconciled);
    });
  }
});
