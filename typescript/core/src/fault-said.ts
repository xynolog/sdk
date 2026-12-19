// Generated from protocol/specs/src/client/fault-words.json; do not edit.
// Regenerate: make generate (codegen/lib/fault_words/typescript.ml)

import type { Fault } from './types';

/** What every SDK says of the fault, in the words of protocol/specs/src/client/fault-words.json. */
export function said(fault: Fault): string {
  if (fault.reason === 'lacks') return `it has no \`${fault.member}\``;
  if (fault.member === '') return 'it is malformed';
  return `its \`${fault.member}\` is malformed`;
}
