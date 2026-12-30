import { describe, it, expect, vi } from 'vitest';
import { resourceId, type DirectoryEntry } from '@xynolog/core';
import type { XynologClient } from '@xynolog/sdk';
import type { CloneData } from '../compose-page-state-unit';
import { entryAt, proposeClonePath } from '../clone-place';

const cloneOf = (
  storageUri: string,
  mediaType: string,
  sourceFolderNames: string[],
): CloneData => ({
  sourceResource: {
    '@context': 'https://schema.org/',
    '@id': resourceId('src-1'),
    name: 'My Document',
    representations: [
      { mediaType, checksum: 'a'.repeat(64), rel: 'display', storageUri },
    ],
  },
  sourceContent: '',
  sourceFolderNames,
});

describe('proposeClonePath — the Save location a clone starts with', () => {
  it('is not the source’s own file, which an untouched title names', () => {
    const clone = cloneOf('file://notes/my-document.md', 'text/markdown', [
      'my-document.md',
    ]);
    expect(proposeClonePath(clone, 'My Document')).toBe(
      'notes/my-document-2.md',
    );
  });

  it('is the first number that is free', () => {
    const clone = cloneOf('file://my-document.md', 'text/markdown', [
      'my-document.md',
      'my-document-2.md',
      'my-document-4.md',
    ]);
    expect(proposeClonePath(clone, 'My Document')).toBe('my-document-3.md');
  });

  it('is named for the title alone where that is free', () => {
    const clone = cloneOf('file://notes/my-document.md', 'text/markdown', [
      'my-document.md',
    ]);
    expect(proposeClonePath(clone, 'A Second Draft')).toBe(
      'notes/a-second-draft.md',
    );
  });

  it('takes a name spelled in another case as taken, as a Mac’s disk does', () => {
    const clone = cloneOf('file://README.md', 'text/markdown', ['README.md']);
    expect(proposeClonePath(clone, 'Readme')).toBe('readme-2.md');
  });

  it('has the extension of the format the clone is stored in, not of a new resource’s', () => {
    expect(
      proposeClonePath(cloneOf('file://page.html', 'text/html', []), 'Page'),
    ).toBe('page.html');
    expect(
      proposeClonePath(
        cloneOf('file://paper.pdf', 'application/pdf', ['paper.pdf']),
        'Paper',
      ),
    ).toBe('paper.txt');
  });

  it('is nothing for a title that names no file, which leaves the person to type one', () => {
    const clone = cloneOf('file://第二稿.md', 'text/markdown', ['第二稿.md']);
    expect(proposeClonePath(clone, '第二稿')).toBe('');
  });
});

const file = (path: string): DirectoryEntry => ({
  type: 'file',
  name: path.split('/').at(-1)!,
  path,
  size: 1,
  mtime: '2026-01-01T00:00:00.000Z',
  tracked: false,
});
const folder = (path: string): DirectoryEntry => ({
  type: 'dir',
  name: path.split('/').at(-1)!,
  path,
  mtime: '2026-01-01T00:00:00.000Z',
});

/** A knowledge base that lists `folders` alone: any other path is not there, and listing it fails. */
function listing(folders: Record<string, DirectoryEntry[]>) {
  const files = vi.fn(async (path?: string) => {
    const entries = folders[path ?? ''];
    if (entries === undefined) throw new Error('path not found');
    return { path: path ?? '.', entries };
  });
  return { client: { browse: { files } } as unknown as XynologClient, files };
}

describe('entryAt — what is at a place in the working tree already', () => {
  const tree = {
    '': [folder('notes'), file('readme.md')],
    notes: [folder('notes/q3'), file('notes/plan.md')],
    'notes/q3': [file('notes/q3/Report.md')],
  };

  it('finds a file, below folders and in another case', async () => {
    const { client } = listing(tree);
    expect(await entryAt(client, 'notes/plan.md')).toEqual(
      file('notes/plan.md'),
    );
    expect(await entryAt(client, 'notes/q3/report.md')).toEqual(
      file('notes/q3/Report.md'),
    );
  });

  it('finds nothing where nothing is', async () => {
    const { client } = listing(tree);
    expect(await entryAt(client, 'notes/q3/draft.md')).toBeUndefined();
  });

  it('finds nothing in a folder that is not there yet, which it does not list', async () => {
    const { client, files } = listing(tree);
    expect(await entryAt(client, 'drafts/2026/plan.md')).toBeUndefined();
    expect(files.mock.calls).toEqual([[undefined]]);
  });

  it('finds a folder at the place, and a file on the way to it', async () => {
    const { client } = listing(tree);
    expect(await entryAt(client, 'notes/q3')).toEqual(folder('notes/q3'));
    expect(await entryAt(client, 'readme.md/plan.md')).toEqual(
      file('readme.md'),
    );
  });
});
