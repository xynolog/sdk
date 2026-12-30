import { describe, test, expect } from 'vitest';
import type { Representation, ResourceDescriptor } from '../types';
import { resourceId } from '../identifiers';
import {
  getResourceId,
  getPrimaryRepresentation,
  getPrimaryMediaType,
  getLanguage,
  getStorageUri,
  isArchived,
  getResourceEntityTypes,
  isDraft,
} from '../resource-utils';

function makeResource(
  overrides?: Partial<ResourceDescriptor>,
): ResourceDescriptor {
  return {
    '@context': 'http://schema.org',
    '@id': resourceId('abc-123'),
    name: 'Test',
    representations: [],
    ...overrides,
  };
}

/** A display, unless `overrides` says another `rel`. */
function makeRep(overrides?: Partial<Representation>): Representation {
  return {
    mediaType: 'text/plain',
    checksum: 'a'.repeat(64),
    rel: 'display',
    ...overrides,
  };
}

describe('getResourceId', () => {
  test('returns bare ID from @id', () => {
    expect(getResourceId(makeResource())).toBe('abc-123');
  });

  test('returns @id as-is', () => {
    expect(getResourceId(makeResource({ '@id': resourceId('xyz-456') }))).toBe(
      'xyz-456',
    );
  });

  test('returns undefined for undefined resource', () => {
    expect(getResourceId(undefined)).toBeUndefined();
  });
});

describe('getPrimaryRepresentation', () => {
  test('returns the display, wherever in the list it is', () => {
    const display = makeRep({ mediaType: 'image/png' });
    const source = makeRep({ rel: 'source' });
    const thumbnail = makeRep({ rel: 'thumbnail' });
    for (const representations of [
      [display, source, thumbnail],
      [source, display, thumbnail],
      [source, thumbnail, display],
    ])
      expect(getPrimaryRepresentation(makeResource({ representations }))).toBe(
        display,
      );
  });

  test('returns undefined where none is the display: nothing stands in for it', () => {
    const source = makeRep({ rel: 'source' });
    const unsaid = makeRep({ rel: undefined });
    for (const representations of [source, unsaid, [source, unsaid], []])
      expect(
        getPrimaryRepresentation(makeResource({ representations })),
      ).toBeUndefined();
  });

  test('returns single representation', () => {
    const rep = makeRep({ mediaType: 'image/png' });
    const r = makeResource({ representations: rep });
    expect(getPrimaryRepresentation(r)).toEqual(rep);
  });

  test('returns undefined for undefined resource', () => {
    expect(getPrimaryRepresentation(undefined)).toBeUndefined();
  });
});

describe('getPrimaryMediaType', () => {
  test('returns media type from primary representation', () => {
    const r = makeResource({
      representations: makeRep({ mediaType: 'text/markdown' }),
    });
    expect(getPrimaryMediaType(r)).toBe('text/markdown');
  });

  test('returns undefined for empty representations', () => {
    expect(
      getPrimaryMediaType(makeResource({ representations: [] })),
    ).toBeUndefined();
  });
});

describe('getLanguage', () => {
  test('returns language from primary representation', () => {
    const r = makeResource({ representations: makeRep({ language: 'en' }) });
    expect(getLanguage(r)).toBe('en');
  });
});

describe('getStorageUri', () => {
  test('returns storageUri from primary representation', () => {
    const r = makeResource({
      representations: makeRep({ storageUri: 'file:///data/abc.txt' }),
    });
    expect(getStorageUri(r)).toBe('file:///data/abc.txt');
  });
});

describe('isArchived', () => {
  test('returns true when archived', () => {
    expect(isArchived(makeResource({ archived: true }))).toBe(true);
  });

  test('returns false when not archived', () => {
    expect(isArchived(makeResource({ archived: false }))).toBe(false);
  });

  test('returns false for undefined', () => {
    expect(isArchived(undefined)).toBe(false);
  });
});

describe('getResourceEntityTypes', () => {
  test('returns entity types', () => {
    expect(
      getResourceEntityTypes(makeResource({ entityTypes: ['Person', 'Org'] })),
    ).toEqual(['Person', 'Org']);
  });

  test('returns empty array when not set', () => {
    expect(getResourceEntityTypes(makeResource())).toEqual([]);
  });
});

describe('isDraft', () => {
  test('returns true when draft', () => {
    expect(isDraft(makeResource({ isDraft: true }))).toBe(true);
  });

  test('returns false when not draft', () => {
    expect(isDraft(makeResource())).toBe(false);
  });
});
