/**
 * Type-level guard — what an anchored text holds is the extraction outcome.
 *
 * The file of an anchored text unpacks (`unpackAnchoredText`) to the full
 * extraction outcome — success (`AnchoredText` +
 * `method`/`pdfClass`/`ocrConfidence`/`unreadPages`) or a named decline — not
 * the bare `AnchoredText`. A reader is given an `AnchoredTextAnswer`
 * (`browse.resourceAnchoredText`), which widens this union with named absences
 * and is never null. `AnchoredText` itself is the base vocabulary shape; what
 * this guard forbids is an outcome carrying it bare (one without `method` or
 * `declined` must not typecheck).
 *
 * Whether a viewer should tell a reader how well a scan was read
 * (`ocrConfidence`) stays an open question. Enforced by `tsc --noEmit`.
 */
import { describe, it, expect } from 'vitest';
import type { ExtractionOutcome, AnchoredTextAnswer } from '../types';

/**
 * Axioms A2 and A3 of job-result-types.test.ts, for THIS union. Both members
 * carry a single-valued `kind` — a two-member discriminant, with the decline's
 * reason enum kept as its detail; a consumer narrows without a type
 * assertion, and an unhandled member is a compile error. Without `kind`,
 * success carries `method` and the decline carries `declined` with NO shared
 * property — a union with nothing in band to switch on, which forces
 * `Exclude`/`Extract` probes on whoever reads one.
 */
function describeOutcome(o: ExtractionOutcome): string {
  switch (o.kind) {
    case 'extracted':
      return `${o.method}: ${o.text.length} chars`;
    case 'declined':
      return o.declined;
    default: {
      const unhandled: never = o;
      return unhandled;
    }
  }
}

describe('ExtractionOutcome — the union discriminates', () => {
  it('narrows both members by kind, castless', () => {
    expect(
      describeOutcome({
        kind: 'extracted',
        text: 'abc',
        items: [],
        method: 'ocr',
      }),
    ).toBe('ocr: 3 chars');
    expect(describeOutcome({ kind: 'declined', declined: 'encrypted' })).toBe(
      'encrypted',
    );
  });
});

describe('what an anchored text holds — extraction outcome guard', () => {
  it('a success outcome carries geometry plus provenance', () => {
    const success: ExtractionOutcome = {
      kind: 'extracted',
      text: 'scanned words',
      items: [],
      method: 'ocr',
      pdfClass: 'B',
      ocrConfidence: { mean: 91.2, lowConfidenceWords: 3, totalWords: 120 },
      unreadPages: [4],
    };
    expect(success).toBeDefined();
  });

  it('a named decline is a first-class outcome', () => {
    const decline: ExtractionOutcome = {
      kind: 'declined',
      declined: 'no-text-layer',
    };
    expect(decline).toBeDefined();
  });

  it('the answer carries the outcome', () => {
    const outcome: ExtractionOutcome = {
      kind: 'extracted',
      text: 't',
      items: [],
      method: 'pdf-text-layer',
    };
    const answer: AnchoredTextAnswer = outcome;
    expect(answer).toBeDefined();
  });

  it('the answer is NEVER null — absence is named', () => {
    // One `null` would cover two facts: a text that nobody has added yet, and
    // a media type that has none to add. A reader shows them differently, and
    // `AnchoredTextAnswer` names them.
    // @ts-expect-error null is not an inhabitant of the answer type
    const answerNull: AnchoredTextAnswer = null;
    expect(answerNull).toBeNull();
  });

  it('the answer widens ExtractionOutcome rather than replacing it', () => {
    // An outcome is a valid answer as it is, and never gains the absence
    // members: a file holds an extraction or a decline, never a "not yet".
    const held: ExtractionOutcome = {
      kind: 'declined',
      declined: 'encrypted',
    };
    const asAnswer: AnchoredTextAnswer = held;
    const absent: AnchoredTextAnswer = { kind: 'not-yet' };
    expect({ asAnswer, absent }).toBeDefined();
  });
});
