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

/** `browse.resource` of a resource whose files never change, for a session a test writes out. */
export function describedOnce(
  id: ResourceId,
): Observable<CacheState<ResourceDescriptor>> {
  return of({ status: 'ready', value: describedWith(id, 'the-content') });
}
