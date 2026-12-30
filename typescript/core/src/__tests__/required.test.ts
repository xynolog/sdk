/**
 * The first fault of a value as one of the spec's schemas, as every SDK names
 * it: the table generated from the spec (codegen/lib/required/shape.ml),
 * read as Go's is (go/internal/required/required_test.go).
 */

import { describe, it, expect } from 'vitest';
import { faultOf, membersOf, readOfShape, type Shape } from '../required';
import type { Fault } from '../types';

const lacks = (member: string): Fault => ({ member, reason: 'lacks' });
const malformed = (member: string): Fault => ({ member, reason: 'malformed' });

type Term = NonNullable<Shape['pattern']>[number];

/** The steps that take `text`: each of its code points, once. */
function spelled(text: string): Term[] {
  return Array.from(text, (point): Term => {
    const code = point.codePointAt(0)!;
    return { of: [[code, code]], min: 1, max: 1 };
  });
}

describe('faultOf', () => {
  it('is the first member a value lacks, or the first of a kind its schema does not allow, wherever it is', () => {
    for (const [text, fault] of [
      ['{"@id":"r","name":"n","representations":[]}', lacks('@context')],
      ['{"@context":"c","@id":"r","name":"n","representations":[]}', undefined],
      [
        '{"@context":"c","@id":"r","name":null,"representations":[]}',
        lacks('name'),
      ],
      [
        '{"@context":"c","@id":"r","name":7,"representations":[]}',
        malformed('name'),
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":"text"}',
        malformed('representations'),
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":[null]}',
        malformed('representations'),
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":{}}',
        lacks('representations.mediaType'),
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":[{}]}',
        lacks('representations.mediaType'),
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":[{"mediaType":"text/plain","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","byteSize":1.5}]}',
        malformed('representations.byteSize'),
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":[{"mediaType":"text/plain","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","byteSize":2.0}]}',
        undefined,
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":[],"wasAttributedTo":{"@type":"Software"}}',
        lacks('wasAttributedTo.@id'),
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":[],"wasAttributedTo":[{"@type":"Person","@id":"a"},{"@type":"Software"}]}',
        lacks('wasAttributedTo.@id'),
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":[],"wasAttributedTo":{"@type":"Person","@id":"a"}}',
        undefined,
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":[],"wasAttributedTo":{"@type":"Software","@id":"a","model":"m"}}',
        malformed('wasAttributedTo.model'),
      ],
      [
        '{"@context":"c","@id":"r","name":"n","representations":[],"wasAttributedTo":"a person"}',
        malformed('wasAttributedTo'),
      ],
      ['{"@context":1998,"@id":"r","representations":[]}', lacks('name')],
      ['"a resource"', malformed('')],
    ] as const) {
      expect(faultOf('ResourceDescriptor', JSON.parse(text)), text).toEqual(
        fault,
      );
    }
  });

  it('lets a member that may be null hold null, and still requires it', () => {
    const user = {
      did: 'did:web:example.org:users:a',
      domain: 'example.org',
      email: null,
      name: null,
      image: null,
    };
    expect(faultOf('UserResponse', user)).toBeUndefined();
    expect(faultOf('UserResponse', { ...user, image: undefined })).toEqual(
      lacks('image'),
    );
    expect(faultOf('UserResponse', { ...user, image: 5 })).toEqual(
      malformed('image'),
    );
  });

  it('holds a value to each part of a composite, and each value of a map', () => {
    expect(faultOf('GatherFailed', { message: 'no context' })).toEqual(
      lacks('annotationId'),
    );
    expect(
      faultOf('JobCheckpoint', {
        completedUnits: [],
        unitCursors: { Place: {} },
      }),
    ).toEqual(lacks('unitCursors.next'));
    expect(
      faultOf('JobCheckpoint', {
        completedUnits: [],
        unitCursors: { Place: null },
      }),
    ).toEqual(malformed('unitCursors'));
  });
});

describe('readOfShape', () => {
  const faultsAs = (
    shape: Shape,
    cases: readonly (readonly [string, Fault | undefined])[],
  ): void => {
    for (const [text, fault] of cases) {
      const reading = readOfShape(shape, JSON.parse(text));
      expect('fault' in reading ? reading.fault : undefined, text).toEqual(
        fault,
      );
    }
  };

  it('holds a value to its values, its form and its size', () => {
    faultsAs({ kinds: ['string', 'integer'], enum: ['mark', 2] }, [
      ['"mark"', undefined],
      ['2.0', undefined],
      ['"yield"', malformed('')],
      ['3', malformed('')],
    ]);
    const anyThenDigits: Shape = {
      kinds: ['string', 'null'],
      pattern: [
        {
          of: [
            [0, 9],
            [11, 12],
            [14, 8231],
            [8234, 1114111],
          ],
          min: 1,
        },
        { of: [[45, 45]], min: 1, max: 1 },
        { of: [[48, 57]], min: 1 },
      ],
    };
    faultsAs(anyThenDigits, [
      ['"p-a-1-2"', undefined],
      ['"\\ud83d\\ude00-1"', undefined],
      ['null', undefined],
      ['"p-"', malformed('')],
      ['"\\n-1"', malformed('')],
    ]);
    faultsAs({ kinds: ['string'], minLength: 2, maxLength: 3 }, [
      ['"\\ud83d\\ude00\\ud83d\\ude00"', undefined],
      ['"\\ud83d\\ude00"', malformed('')],
      ['"abcd"', malformed('')],
    ]);
    faultsAs({ kinds: ['number'], minimum: 0, maximum: 1 }, [
      ['0', undefined],
      ['1', undefined],
      ['-0.5', malformed('')],
      ['1.5', malformed('')],
    ]);
    faultsAs({ kinds: ['array'], minItems: 1, maxItems: 2 }, [
      ['[1]', undefined],
      ['[]', malformed('')],
      ['[1,2,3]', malformed('')],
    ]);
  });

  it('reads a text as of a pattern when some way of reading its groups takes all of it', () => {
    const verb: Term = {
      either: [spelled('GET'), spelled('POST')],
      min: 1,
      max: 1,
    };
    faultsAs(
      {
        kinds: ['string'],
        pattern: [verb, ...spelled(' /'), { of: [[0, 1114111]], min: 0 }],
      },
      [
        ['"GET /"', undefined],
        ['"POST /runs"', undefined],
        ['"PUT /"', malformed('')],
        ['"GET"', malformed('')],
        ['"xGET /"', malformed('')],
      ],
    );
    faultsAs({ kinds: ['string'], pattern: [verb, ...spelled(' /')] }, [
      ['"GET /"', undefined],
      ['"GET /runs"', malformed('')],
    ]);
    faultsAs(
      {
        kinds: ['string'],
        pattern: [
          { either: [spelled('a'), spelled('ab')], min: 1, max: 1 },
          ...spelled('c'),
        ],
      },
      [
        ['"ac"', undefined],
        ['"abc"', undefined],
        ['"abbc"', malformed('')],
      ],
    );
  });

  it('repeats a group as often as it may, and gives repetitions back', () => {
    faultsAs(
      {
        kinds: ['string'],
        pattern: [{ either: [spelled('ab')], min: 0 }, ...spelled('ab')],
      },
      [
        ['"ab"', undefined],
        ['"ababab"', undefined],
        ['""', malformed('')],
        ['"aba"', malformed('')],
      ],
    );
    faultsAs(
      {
        kinds: ['string'],
        pattern: [{ either: [spelled('ab')], min: 1, max: 2 }],
      },
      [
        ['"ab"', undefined],
        ['"abab"', undefined],
        ['""', malformed('')],
        ['"ababab"', malformed('')],
      ],
    );
    faultsAs(
      {
        kinds: ['string'],
        pattern: [
          { either: [[{ of: [[97, 97]], min: 0 }]], min: 0 },
          ...spelled('b'),
        ],
      },
      [
        ['"b"', undefined],
        ['"aaab"', undefined],
        ['"aaa"', malformed('')],
        ['"aac"', malformed('')],
        // Longer than a reader that calls itself for each repetition reads.
        [`"${'a'.repeat(100_000)}b"`, undefined],
      ],
    );
    faultsAs(
      {
        kinds: ['string'],
        pattern: [{ either: [spelled('ab')], min: 0 }, ...spelled('ab')],
      },
      [
        [`"${'ab'.repeat(100_000)}"`, undefined],
        [`"${'ab'.repeat(100_000)}a"`, malformed('')],
      ],
    );
  });

  it('refuses an object that carries every member of a set it may not carry all of, whatever each holds', () => {
    const spec: Shape = {
      kinds: ['object'],
      notAll: [['image', 'external'], ['shared']],
    };
    faultsAs({ kinds: ['object'], members: { spec } }, [
      ['{"spec":{}}', undefined],
      ['{"spec":{"image":"i","resources":{}}}', undefined],
      ['{"spec":{"image":"i","external":true}}', malformed('spec')],
      ['{"spec":{"image":null,"external":null}}', malformed('spec')],
      ['{"spec":{"shared":null}}', malformed('spec')],
    ]);
  });

  it('refuses an object with fewer members than it may carry', () => {
    faultsAs({ kinds: ['object'], minMembers: 1 }, [
      ['{"a":null}', undefined],
      ['{}', malformed('')],
    ]);
  });

  it('refuses an object with more members than it may carry', () => {
    faultsAs({ kinds: ['object'], maxMembers: 1 }, [
      ['{}', undefined],
      ['{"a":1}', undefined],
      ['{"a":1,"b":null}', malformed('')],
    ]);
  });

  it("refuses a member whose name is not of the object's names, the first by code point", () => {
    faultsAs(
      {
        kinds: ['object'],
        members: {
          providers: {
            kinds: ['object'],
            values: { kinds: ['object'] },
            names: { kinds: ['string'], enum: ['anthropic', 'openai'] },
          },
        },
      },
      [
        ['{"providers":{"openai":{}}}', undefined],
        ['{"providers":{"zeta":{},"bogus":{}}}', malformed('providers.bogus')],
        ['{"providers":{"bogus":1}}', malformed('providers.bogus')],
        ['{"providers":{"openai":1}}', malformed('providers')],
      ],
    );
  });

  it("finds an object's bounds before the members it requires, and its members' names before the sets it may not carry all of", () => {
    faultsAs({ kinds: ['object'], required: ['a'], minMembers: 2 }, [
      ['{"b":1}', malformed('')],
      ['{"b":1,"c":1}', lacks('a')],
    ]);
    faultsAs(
      {
        kinds: ['object'],
        notAll: [['a', 'b']],
        names: { kinds: ['string'], pattern: [{ of: [[97, 122]], min: 1 }] },
      },
      [
        ['{"a":1,"b":1,"C":1}', malformed('C')],
        ['{"a":1,"b":1}', malformed('')],
      ],
    );
  });

  it('refuses a member a closed object does not name, after the members it describes, the first by code point', () => {
    faultsAs(
      {
        kinds: ['object'],
        required: ['a'],
        members: { a: { kinds: ['string'] } },
        closed: ['a'],
      },
      [
        ['{"a":"x"}', undefined],
        ['{"b":1}', lacks('a')],
        ['{"a":1,"b":1}', malformed('a')],
        ['{"a":"x","z":1,"b":1}', malformed('b')],
        ['{"a":"x","\\ud83d\\ude00":1,"\\uff61":1}', malformed('\uff61')],
      ],
    );
    faultsAs({ kinds: ['object'], closed: [] }, [
      ['{}', undefined],
      ['{"x":1}', malformed('x')],
    ]);
  });

  it('reads a member that holds a text none of its recognized texts as absent, wherever it is, and leaves the rest as it is', () => {
    const coded: Shape = {
      kinds: ['object'],
      members: { code: { kinds: ['string'], recognized: ['not-found'] } },
    };
    const shape: Shape = {
      kinds: ['array'],
      items: { allOf: [coded, { kinds: ['object'], required: ['message'] }] },
    };
    const value = [
      { message: 'a', code: 'not-found' },
      { message: 'b', code: 'not-invented-yet' },
    ];
    expect(readOfShape(shape, value)).toEqual({
      read: [{ message: 'a', code: 'not-found' }, { message: 'b' }],
    });
    expect(value[1]).toEqual({ message: 'b', code: 'not-invented-yet' });
    expect(readOfShape(shape, [{ message: 'c', code: 7 }])).toEqual({
      fault: malformed('code'),
    });
  });

  it('reads past a member no shape that holds its object names, where one of them states held, at any depth', () => {
    const part: Shape = {
      kinds: ['object'],
      members: { a: { kinds: ['string'] } },
      held: ['a'],
    };
    const shape: Shape = {
      kinds: ['object'],
      members: {
        inner: { allOf: [part, { kinds: ['object'], held: ['b'] }] },
        open: { kinds: ['object'] },
      },
      held: ['inner', 'open'],
    };
    const value = {
      inner: { a: 'x', b: 1, c: 2 },
      open: { any: 1 },
      unnamed: true,
    };
    expect(readOfShape(shape, value)).toEqual({
      read: { inner: { a: 'x', b: 1 }, open: { any: 1 } },
    });
    expect(value.inner).toEqual({ a: 'x', b: 1, c: 2 });
  });

  it("reads past a member neither an object's shape nor the branch it is names", () => {
    const shape: Shape = {
      kinds: ['object'],
      held: ['kind'],
      oneOf: [
        { kinds: ['object'], required: ['x'], held: ['x'] },
        { kinds: ['object'], required: ['y'], held: ['y'] },
      ],
    };
    expect(readOfShape(shape, { kind: 'k', y: 1, x2: 2 })).toEqual({
      read: { kind: 'k', y: 1 },
    });
  });

  it('keeps every member of an object a part allows any member of', () => {
    const value = {
      '@context': 'c',
      '@id': 'res-1',
      name: 'n',
      representations: [],
      score: 1,
      unnamed: true,
    };
    expect(readOfShape({ ref: 'ScoredResource' }, value)).toEqual({
      read: value,
    });
  });
});

describe('membersOf', () => {
  it('is the names of the members a schema states, and none for one that states none', () => {
    expect(membersOf('JobParams')).toEqual([
      'annotationId',
      'resourceId',
      'schema',
    ]);
    expect(membersOf('ResourceId')).toEqual([]);
  });

  it('holds the members of each part a schema is all of', () => {
    const members = membersOf('GenerationJobParams');
    expect(members).toContain('context');
    expect(members).toEqual(
      expect.arrayContaining([...membersOf('GenerationJobRequest'), 'context']),
    );
    expect(new Set(members).size).toBe(members.length);
  });
});
