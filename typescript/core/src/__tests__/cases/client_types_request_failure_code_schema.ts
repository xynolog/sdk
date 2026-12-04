// Generated from protocol/specs/src/client/types/RequestFailureCode.json; do not edit.
// Regenerate: make generate (codegen/lib/case_data/typescript.ml)

export const schema = {
  $schema: 'https://json-schema.org/draft/2020-12/schema',
  $id: 'https://xynolog.org/protocol/RequestFailureCode.json',
  title: 'RequestFailureCode',
  type: 'string',
  'x-xynolog-codes': ['busRequest', 'transport'],
  description:
    "Why a request of a client failed: a live query, a cache's load, or a read asked afresh. A request over the bus fails with a code of `busRequest`; one its transport could not carry, or one over HTTP, with a code of `transport`. Each SDK's errors of those two vocabularies carry it, as each states them.",
} as const;
