/**
 * What the knowledge base says of a resource whose text a viewer reads: its
 * files, each with its checksum. A viewer reads the text again when they
 * change, so a test of one gives them.
 */
import { of, type Observable } from 'rxjs';
import type { CacheState } from '@xynolog/sdk';
import type {
  Representation,
  ResourceDescriptor,
  ResourceId,
} from '@xynolog/core';

/** A resource that shows the bytes `display` names, with any `others` it has. */
export function describedWith(
  id: ResourceId,
  display: string,
  ...others: Representation[]
): ResourceDescriptor {
  return {
    '@context': 'https://schema.org/',
    '@id': id,
    name: 'Paper',
    representations: [
      { mediaType: 'application/pdf', rel: 'display', checksum: display },
      ...others,
    ],
  };
}

/** The file that is the anchored text of the bytes `content` names. */
export function textFile(
  content: string,
  checksum: string,
  stated: Partial<Representation> = {},
): Representation {
  return {
    mediaType: 'application/vnd.xynolog.anchored-text+json',
    rel: 'anchored-text',
    checksum,
    contentChecksum: content,
    ...stated,
  };
}

/** A resource that shows a picture, whose media type has no text. */
export function describedPicture(id: ResourceId): ResourceDescriptor {
  return {
    '@context': 'https://schema.org/',
    '@id': id,
    name: 'Picture',
    representations: [
      { mediaType: 'image/png', rel: 'display', checksum: 'the-picture' },
    ],
  };
}

type Described = Observable<CacheState<ResourceDescriptor>>;

/** `browse.resource` of a resource that has its text, and whose files never change, for a session a test writes out. */
export const describedOnce = (id: ResourceId): Described =>
  of({
    status: 'ready',
    value: describedWith(id, 'the-content', textFile('the-content', 'text')),
  });

/** `browse.resource` of a picture that never changes. */
export const picturedOnce = (id: ResourceId): Described =>
  of({ status: 'ready', value: describedPicture(id) });
