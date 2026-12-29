/**
 * Why a stretch of a text is refused: one an annotation is to be built of, or
 * one an anchored text says a word is at.
 */

import { XynologError } from './errors';
import type { SpanRefusal } from './error-codes';
import type { TextOffsets } from './text-offsets';
import type { AnchoredText } from './types';

/**
 * A span `annotationOfSpan` refused, or an anchored text `textUnder` did.
 * `code` names the refusal: one of the `spanRefusal` codes of
 * protocol/specs/src/errors/codes.json, the table every SDK's codes are
 * generated from.
 */
export class SpanRefusedError extends XynologError {
  constructor(
    message: string,
    public readonly code: SpanRefusal,
  ) {
    super(message);
    this.name = 'SpanRefusedError';
  }
}

/** Whether two numbers are the offsets of a stretch of a text of `length` code points: whole, in order, inside it. */
export const isStretchOf = (
  length: number,
  start: number,
  end: number,
): boolean =>
  Number.isInteger(start) &&
  Number.isInteger(end) &&
  0 <= start &&
  start <= end &&
  end <= length;

/**
 * What is wrong with an anchored text one of whose items is no stretch of it,
 * or `undefined` where each is one. The items are what say where the text is
 * on a page, by their own offsets: one that is no stretch of the text shows
 * that the items do not index it. A rectangle made from any of them may then
 * be drawn in the wrong place, and words found by any of them may be the wrong
 * ones. So every item is held to the text, whichever of them is asked about. A
 * producer that counts offsets another way than the text is counted is what
 * this finds: its last items run past the end, and every item before them is
 * shifted where nothing would show it. `offsets` is the text's own.
 */
export function strayItem(
  { items }: AnchoredText,
  offsets: TextOffsets,
): string | undefined {
  const index = items.findIndex(
    ({ start, end }) => !isStretchOf(offsets.length, start, end),
  );
  if (index === -1) return undefined;
  const { start, end } = items[index]!;
  return `item ${index} of the anchored text is offsets ${start} to ${end}, which is no stretch of a text of ${offsets.length} code points`;
}
