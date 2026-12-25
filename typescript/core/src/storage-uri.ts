/**
 * Storage paths a form proposes
 *
 * Where a resource's content goes in the working tree is its caller's to say.
 * These make the place a form proposes, from the resource's title and
 * validated media type. Extensions come from the media-type registry; formats
 * are validated upstream at the create/yield boundary, so the lookup is
 * strict — no fallback.
 *
 * Lives in `@xynolog/core` because the generation form proposes a default
 * path, and react-ui depends on no package that needs Node. This module
 * imports only the registry, so it is browser-safe.
 */

import { MEDIA_TYPES } from './media-types';
import type { SupportedMediaType } from './types';

/**
 * A FILENAME made from a resource's title: slug + the registry's extension.
 *
 * The name is lowercased, runs of non-alphanumeric characters collapse to
 * single hyphens, and leading/trailing hyphens are stripped. A title with
 * nothing to keep gives the extension alone, a hidden file's name, which a
 * knowledge base refuses.
 *
 * @example
 * storageFileName("My Document", "text/markdown") // => "my-document.md"
 */
export function storageFileName(
  name: string,
  format: SupportedMediaType,
): string {
  const slug = name
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');
  return `${slug}${MEDIA_TYPES[format].extension}`;
}

/**
 * The folder a resource lives in, WITHOUT a trailing slash — `''` when it sits
 * at the tree root. Accepts a `file://` URI or a bare path.
 */
export function folderOf(storageUri: string | undefined): string {
  const path = (storageUri ?? '').replace(/^file:\/\//, '');
  const cut = path.lastIndexOf('/');
  return cut === -1 ? '' : path.slice(0, cut);
}

/**
 * The Save location a form PROPOSES: beside the source resource, named for the
 * title, extended for the chosen format.
 *
 * Deriving the whole filename — extension included — has a happy consequence:
 * while untouched, switching format rewrites the extension too, so the form's
 * refusal of an extension that disagrees with the format becomes unreachable
 * except on hand-edited paths. It guards deliberate edits rather than trapping
 * ordinary use.
 *
 * Returns `''` for an empty title: a bare extension (".md") reads as a hidden
 * file and is nobody's intent.
 */
export function proposeStoragePath(
  folder: string,
  title: string,
  format: SupportedMediaType,
): string {
  const name = storageFileName(title, format);
  if (name === MEDIA_TYPES[format].extension) return '';
  return folder ? `${folder}/${name}` : name;
}
