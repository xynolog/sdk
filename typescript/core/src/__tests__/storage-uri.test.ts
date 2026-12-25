/**
 * Tests of the storage paths a form proposes
 *
 * Extension-mapping coverage lives with the registry in the media-types
 * tests; this file covers name-slugging, and the folder arithmetic the
 * compose and generation forms do with the result.
 * Moved here with the function, which lives in core so a browser form can
 * compute it.
 */

import { describe, it, expect } from 'vitest';
import { storageFileName, folderOf, proposeStoragePath } from '../storage-uri';

describe('storageFileName — the fragment the form composes with', () => {
  it('should slugify the name and append the registry extension', () => {
    expect(storageFileName('My Document', 'text/markdown')).toBe(
      'my-document.md',
    );
  });

  it('should collapse runs of non-alphanumeric characters into single hyphens', () => {
    expect(
      storageFileName('Q3 — Sales & Marketing (final)', 'application/pdf'),
    ).toBe('q3-sales-marketing-final.pdf');
  });

  it('should strip leading and trailing hyphens from the slug', () => {
    expect(storageFileName('  (draft)  ', 'text/plain')).toBe('draft.txt');
  });

  it('should use the canonical registry extension for non-text types', () => {
    expect(storageFileName('Team Photo', 'image/jpeg')).toBe('team-photo.jpg');
    expect(storageFileName('Release Bundle', 'application/zip')).toBe(
      'release-bundle.zip',
    );
  });
});

describe('folderOf — where a form proposes to save, read off the source', () => {
  it('strips the scheme and returns the folder without a trailing slash', () => {
    expect(folderOf('file://notes/q3/report.md')).toBe('notes/q3');
  });

  it('accepts a bare path — the scheme is optional', () => {
    expect(folderOf('notes/report.md')).toBe('notes');
  });

  it('answers "" at the tree root, where there is no folder to name', () => {
    expect(folderOf('file://report.md')).toBe('');
    expect(folderOf('report.md')).toBe('');
  });

  it('answers "" for a resource carrying no storageUri', () => {
    // ResourceViewerPage passes `getStorageUri(resource)` straight through,
    // and the type admits undefined — so the absent case is a caller reality,
    // not a defensive branch.
    expect(folderOf(undefined)).toBe('');
    expect(folderOf('')).toBe('');
  });
});

describe('proposeStoragePath — the Save location a form proposes', () => {
  it('names the file for the title, beside the source', () => {
    expect(proposeStoragePath('notes', 'Q3 Report', 'text/markdown')).toBe(
      'notes/q3-report.md',
    );
  });

  it('drops the folder segment at the tree root', () => {
    expect(proposeStoragePath('', 'Q3 Report', 'text/markdown')).toBe(
      'q3-report.md',
    );
  });

  it('rewrites the extension when the format changes', () => {
    // This is what keeps the form's refusal of an extension that disagrees
    // with the format unreachable while the path is untouched: the proposal
    // owns the whole filename, extension included.
    expect(proposeStoragePath('notes', 'Q3 Report', 'application/pdf')).toBe(
      'notes/q3-report.pdf',
    );
    expect(proposeStoragePath('notes', 'Q3 Report', 'text/plain')).toBe(
      'notes/q3-report.txt',
    );
  });

  it('proposes nothing for an empty title — a bare ".md" is a hidden file, not an intent', () => {
    expect(proposeStoragePath('notes', '', 'text/markdown')).toBe('');
    expect(proposeStoragePath('', '', 'text/markdown')).toBe('');
  });

  it('treats a title that slugs away to nothing the same way', () => {
    expect(proposeStoragePath('notes', '   ', 'text/markdown')).toBe('');
    expect(proposeStoragePath('notes', '!!!', 'text/markdown')).toBe('');
  });

  it('composes with folderOf, which is how the clone form uses both', () => {
    const folder = folderOf('file://notes/q3/source.md');
    const proposed = proposeStoragePath(
      folder,
      'Clone of Source',
      'text/markdown',
    );
    expect(proposed).toBe('notes/q3/clone-of-source.md');
    expect(folderOf(proposed)).toBe(folder);
  });
});
