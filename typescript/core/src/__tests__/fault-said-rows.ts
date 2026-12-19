// Generated from protocol/specs/src/client/fault-words.json; do not edit.
// Regenerate: make generate (codegen/lib/fault_words/typescript.ml)

import type { Fault } from '../types';

/** Each kind of fault, its member the placeholder the table writes for one, with what the table says of it. */
export const FAULT_SAID_ROWS: readonly { fault: Fault; words: string }[] = [
  {
    fault: { member: '{member}', reason: 'lacks' },
    words: 'it has no `{member}`',
  },
  {
    fault: { member: '{member}', reason: 'malformed' },
    words: 'its `{member}` is malformed',
  },
  {
    fault: { member: '', reason: 'malformed' },
    words: 'it is malformed',
  },
];
