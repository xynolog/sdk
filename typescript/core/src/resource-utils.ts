/**
 * Helper functions for working with W3C ResourceDescriptor
 */

import type { Representation, ResourceDescriptor, ResourceId } from './types';
import { TransportError } from './errors';
import type { TransportErrorCode } from './error-codes';
import { derivesTextOf, textSourceOf } from './media-types';
import { decodeWithCharset } from './text-encoding';

/**
 * Get the resource ID from @id property
 *
 * @id is always a bare ID (UUID), never a full URI.
 */
export function getResourceId(
  resource: ResourceDescriptor | undefined,
): ResourceId | undefined {
  if (!resource) return undefined;
  return resource['@id'] || undefined;
}

/** Whether `value` is a representation as its schema has one: an object that states its media type as text. */
function isRepresentation(value: unknown): value is Representation {
  return (
    typeof value === 'object' &&
    value !== null &&
    !Array.isArray(value) &&
    'mediaType' in value &&
    typeof value.mediaType === 'string'
  );
}

/**
 * A resource's representations, in the order it states them. A resource that
 * states no `representations`, or one that is neither one representation nor a
 * list of them, is no ResourceDescriptor and is refused, as the Rust and
 * Python SDKs refuse it when they decode it
 * (protocol/specs/src/resources/reader-cases.json).
 */
export function representationsOf(
  resource: ResourceDescriptor,
): Representation[] {
  const stated: unknown = resource.representations;
  const held: unknown[] = Array.isArray(stated) ? stated : [stated];
  if (held.every(isRepresentation)) return held;
  throw new TransportError(
    `The resource ${resource['@id']} is no ResourceDescriptor: its representations are ${stated === undefined ? 'not stated' : 'neither one representation nor a list of them'}`,
    'error' satisfies TransportErrorCode,
  );
}

/**
 * The primary representation: the resource's display, the one whose `rel` is
 * `display`, wherever it is in the list. Undefined for a resource with none,
 * since no other representation stands in for it, and for no resource. A
 * resource that is no ResourceDescriptor is refused (`representationsOf`).
 */
export function getPrimaryRepresentation(
  resource: ResourceDescriptor | undefined,
): Representation | undefined {
  return resource === undefined
    ? undefined
    : representationsOf(resource).find(({ rel }) => rel === 'display');
}

/**
 * Get the media type from the primary representation. A resource that is no
 * ResourceDescriptor is refused, as getPrimaryRepresentation refuses it.
 */
export function getPrimaryMediaType(
  resource: ResourceDescriptor | undefined,
): string | undefined {
  return getPrimaryRepresentation(resource)?.mediaType;
}

/**
 * Get the language from the primary representation
 */
export function getLanguage(
  resource: ResourceDescriptor | undefined,
): string | undefined {
  return getPrimaryRepresentation(resource)?.language;
}

/**
 * Get the storage URI from the primary representation — the field's ONE
 * home: bytes are a fact about a rendition, so their location lives on the
 * Representation, never on the descriptor. This is the accessor every
 * descriptor-holding read goes through, and it says where the display's bytes
 * are: `undefined` means the resource has no display, or a display with no
 * stored bytes. Its other representations each have a `storageUri` of their own.
 *
 * @param resource - ResourceDescriptor
 * @returns Storage URI or undefined
 */
export function getStorageUri(
  resource: ResourceDescriptor | undefined,
): string | undefined {
  return getPrimaryRepresentation(resource)?.storageUri;
}

/**
 * Check if resource is archived (application-specific field)
 *
 * @param resource - ResourceDescriptor
 * @returns True if archived, false otherwise
 */
export function isArchived(resource: ResourceDescriptor | undefined): boolean {
  return resource?.archived === true;
}

/**
 * Get entity types from resource (application-specific field)
 *
 * @param resource - ResourceDescriptor
 * @returns Array of entity types, empty if not set
 */
export function getResourceEntityTypes(
  resource: ResourceDescriptor | undefined,
): string[] {
  return resource?.entityTypes || [];
}

/**
 * Check if resource is a draft (application-specific field)
 *
 * @param resource - ResourceDescriptor
 * @returns True if draft, false otherwise
 */
export function isDraft(resource: ResourceDescriptor | undefined): boolean {
  return resource?.isDraft === true;
}

/**
 * A representation's bytes as the text they are, for a media type whose bytes
 * are its text. The reading is `decodeWithCharset`'s, which keeps the rule
 * every reader of a resource's text keeps (protocol/contract/W3C-SELECTORS.md,
 * "The text of a resource"). An offset counts the code points of this text,
 * so every reader makes the same text of the same bytes.
 *
 * A refusal is the reader's own failure, whichever it is of: a media type
 * whose bytes are not its text, or a charset that is not decoded.
 *
 * @param buffer - The raw representation data
 * @param mediaType - Media type with optional charset (e.g., "text/plain; charset=iso-8859-1")
 * @returns Decoded string
 * @throws A `TransportError` whose code is `error`: naming the media type, for one whose bytes are not its text, and naming the charset, for one that is not decoded
 *
 * @example
 * ```typescript
 * const content = decodeRepresentation(buffer, "text/plain; charset=utf-8");
 * const legacy = decodeRepresentation(buffer, "text/plain; charset=windows-1252");
 * ```
 */
export function decodeRepresentation(
  buffer: ArrayBuffer | Uint8Array,
  mediaType: string,
): string {
  // The chokepoint gate: decoding is only legitimate for media whose bytes
  // ARE its text — not for media whose text is derived (their anchored text
  // is read for that) and not for media with no text at all. A PDF decoded
  // here would become megabytes of mojibake; refusing means no caller —
  // present or future — can decode bytes that were never text, which is why
  // this gate supersedes a caller census.
  const source = textSourceOf(mediaType);
  if (derivesTextOf(mediaType) || source === 'none') {
    throw new TransportError(
      `decodeRepresentation refused ${mediaType}: its text source is '${source}' — ` +
        `a derived text is the resource's anchored text, never its bytes decoded`,
      'error' satisfies TransportErrorCode,
    );
  }

  return decodeWithCharset(buffer, mediaType);
}
