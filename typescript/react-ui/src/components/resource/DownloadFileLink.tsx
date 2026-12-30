'use client';

import type { ResourceId } from '@xynolog/core';
import type { XynologSession } from '@xynolog/sdk';
import { useMediaUrl } from '../../hooks/useMediaUrl';

interface Props {
  /** The '@id' of the resource whose bytes to offer. */
  resourceUri: ResourceId;
  /** The checksum of the file to offer, its representation's; `undefined` when the resource has no display, and then there is no address to offer. */
  checksum: string | undefined;
  /** Session for that resource. Its client is asked for the file's address. */
  session: XynologSession | null;
}

/**
 * The "Download File" affordance on the unsupported-media fallback, shared by
 * the browse and annotate views.
 *
 * Its own component rather than inline markup, because the address is a hook's
 * and this fallback is a branch: mounting the component only in that branch
 * keeps every text, image and PDF view from asking for an address it will
 * never use.
 *
 * While there is no address the link is a disabled button: one that silently
 * fails is worse than one visibly not ready yet. It stays that for a resource
 * with no display, and for a client with no `auth` namespace (a host on a bare
 * transport), since neither can have an address.
 */
export function DownloadFileLink({ resourceUri, checksum, session }: Props) {
  const { url } = useMediaUrl(session?.client ?? null, resourceUri, checksum);

  if (url === undefined) {
    return (
      <button
        type="button"
        disabled
        className="xynolog-button xynolog-button--primary xynolog-button--disabled"
      >
        Download File
      </button>
    );
  }

  return (
    <a href={url} download className="xynolog-button xynolog-button--primary">
      Download File
    </a>
  );
}
