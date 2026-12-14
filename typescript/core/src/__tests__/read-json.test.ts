/**
 * `readJson`, the reader of every body, kept value and token's claims: what
 * protocol/contract/TRANSPORT-CONTRACT.md has read as no JSON off the stream
 * throws a `SyntaxError`, as text that is no JSON does from `JSON.parse`.
 */

import { describe, it, expect } from 'vitest';
import { readJson } from '../read-json';

describe('readJson', () => {
  it.each([
    ['1e400', '{"a":1e400}'],
    ['-1e400', '{"a":[1,-1e400]}'],
    ['an integer of 400 digits', `{"a":{"b":1${'0'.repeat(399)}}}`],
    ['1e9223372036854775808', '1e9223372036854775808'],
    ['1e400 as a whole text', '1e400'],
  ])(
    'reads a number past the greatest finite double, %s, as no JSON',
    (_, text) => {
      expect(() => readJson(text)).toThrow(SyntaxError);
    },
  );

  it.each([
    ['U+0000 in a value', '{"a":"x\u0000y"}'],
    ['U+0001 in a value', '{"a":"x\u0001y"}'],
    ['U+0009 in a value', '{"a":"x\ty"}'],
    ['U+000A in a value', '{"a":"x\ny"}'],
    ['U+001F in a member name', '{"x\u001fy":1}'],
  ])('reads a raw character below U+0020, %s, as no JSON', (_, text) => {
    expect(() => readJson(text)).toThrow(SyntaxError);
  });

  it('reads the greatest finite double as a number', () => {
    expect(readJson('{"a":1.7976931348623157e308}')).toEqual({
      a: 1.7976931348623157e308,
    });
  });

  it('reads a number that rounds below the least positive double as 0', () => {
    expect(readJson('1e-9223372036854775809')).toBe(0);
  });

  it('reads a raw U+007F and an escaped U+0001 as the strings they are', () => {
    expect(readJson('{"a":"x\u007fy","x\u007fy":"x\\u0001y"}')).toEqual({
      a: 'x\u007fy',
      'x\u007fy': 'x\u0001y',
    });
  });
});
