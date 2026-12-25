import {
  cloneFormat,
  folderOf,
  getPrimaryRepresentation,
  getStorageUri,
  proposeStoragePath,
  type DirectoryEntry,
} from '@xynolog/core';
import type { XynologClient } from '@xynolog/sdk';
import type { CloneData } from './compose-page-state-unit';

/** Whether two names are one file's on a disk that ignores case, as a Mac's does. */
const sameName = (a: string, b: string): boolean =>
  a.normalize().toLowerCase() === b.normalize().toLowerCase();

/**
 * The place a form proposes for a clone: beside its source, named for the
 * clone's title, or for the title and the first number from 2 that makes a
 * free name. An untouched title often names the source's own file.
 *
 * Returns `''` for a title that names no file, as `proposeStoragePath` does.
 */
export function proposeClonePath(clone: CloneData, title: string): string {
  const { sourceResource, sourceFolderNames } = clone;
  const folder = folderOf(getStorageUri(sourceResource));
  const format = cloneFormat(
    getPrimaryRepresentation(sourceResource)?.mediaType,
  );
  const isTaken = (path: string) =>
    sourceFolderNames.some((name) =>
      sameName(name, path.slice(path.lastIndexOf('/') + 1)),
    );

  let path = proposeStoragePath(folder, title, format);
  for (let number = 2; isTaken(path); number++) {
    path = proposeStoragePath(folder, `${title} ${number}`, format);
  }
  return path;
}

/**
 * What is at `path` in the working tree already: a file, a folder, or a file
 * on the way to it. Undefined where nothing is.
 *
 * Each folder is looked for in the one above it. A folder that is not there
 * yet is made for the file, and asking for its listing fails.
 */
export async function entryAt(
  client: XynologClient,
  path: string,
): Promise<DirectoryEntry | undefined> {
  let found: DirectoryEntry | undefined;
  for (const part of path.split('/')) {
    if (part === '' || part === '.') continue;
    const { entries } = await client.browse.files(found?.path);
    found = entries.find((entry) => sameName(entry.name, part));
    if (found?.type !== 'dir') return found;
  }
  return found;
}
