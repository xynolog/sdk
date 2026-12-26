/**
 * What every SDK's reading of a value finds of it, held to
 * protocol/specs/src/client/shape-cases.json: each case's value is held to
 * the schema it names, from the value itself, and its first fault is the one
 * the case states, or none.
 */

import { describe, it, expect, inject } from 'vitest';
import { codeVocabularies } from '../error-codes';
import { faultOf, isSchemaName } from '../required';
import * as protocolData from '@xynolog/protocol-data';

const root = inject('protocol');
const table = protocolData.clientShapeCases(root);

/** Each schema of these cases that states a text is a code (`x-xynolog-codes`), by its name, as Protocol states it. */
const coded = new Map<string, unknown>([
  [
    'RequestFailureCode',
    protocolData.schema(
      root,
      'https://xynolog.org/protocol/RequestFailureCode.json',
    ),
  ],
  [
    'ErrorData',
    protocolData.schema(root, 'https://xynolog.org/protocol/ErrorData.json'),
  ],
]);

const record = (
  value: unknown,
): Readonly<Record<string, unknown>> | undefined =>
  typeof value === 'object' && value !== null && !Array.isArray(value)
    ? (value as Record<string, unknown>)
    : undefined;

/** What `schema` states is a code: each vocabulary it names, by its member, empty for the value itself. */
const codedMembers = (schema: unknown): [string, unknown[]][] =>
  [
    ['', schema] as [string, unknown],
    ...Object.entries(record(record(schema)?.['properties']) ?? {}),
  ].flatMap(([member, held]): [string, unknown[]][] => {
    const names = record(held)?.['x-xynolog-codes'];
    return Array.isArray(names) ? [[member, names]] : [];
  });

describe('the first fault of a value as a schema', () => {
  it('has cases', () => {
    expect(table.cases.length).toBeGreaterThan(0);
  });

  for (const stated of table.cases) {
    it(stated.why, () => {
      const { schema, value } = stated;
      if (!isSchemaName(schema))
        throw new Error(`the table has no schema ${schema}`);
      expect(faultOf(schema, value)).toEqual(
        'refused' in stated
          ? { member: stated.member, reason: stated.reason }
          : undefined,
      );
    });
  }

  it("holds each code to the codes codeVocabularies gives the vocabularies its schema's x-xynolog-codes names", () => {
    let held = 0;
    for (const stated of table.cases) {
      for (const [member, names] of codedMembers(coded.get(stated.schema))) {
        const at =
          member === '' ? stated.value : record(stated.value)?.[member];
        if (typeof at !== 'string') continue;
        held += 1;
        const isCode = names.some((name) => {
          const codes =
            typeof name === 'string' ? codeVocabularies.get(name) : undefined;
          if (codes === undefined)
            throw new Error(
              `codeVocabularies has no vocabulary ${String(name)}`,
            );
          return codes.includes(at);
        });
        expect(isCode, stated.why).toBe(
          !('refused' in stated && stated.member === member),
        );
      }
    }
    expect(held).toBeGreaterThan(0);
  });
});
