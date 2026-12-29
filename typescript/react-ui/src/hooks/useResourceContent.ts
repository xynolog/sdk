import { useEffect, useState } from 'react';
import type { ResourceDescriptor, ResourceId } from '@xynolog/core';
import { decodeWithCharset, getPrimaryRepresentation } from '@xynolog/core';
import type { XynologClient } from '@xynolog/sdk';

export interface UseResourceContentResult {
  /**
   * The decoded text, or `undefined` until it has loaded. A zero-byte document
   * loads as `''`, so "is it loaded?" is `content !== undefined` — never a
   * length check, which gets every empty document wrong.
   */
  content: string | undefined;
  loading: boolean;
  error: Error | null;
}

/** A finished fetch, held with the inputs it was made for. */
interface Outcome {
  client: XynologClient;
  rUri: ResourceId;
  mediaType: string;
  checksum: string | undefined;
  result: { content: string } | { error: Error };
}

/**
 * Fetch + decode a resource's content, its display, from a bare client — the
 * content sibling of `useResourceLoader`/`useMediaUrl` (bring-your-own-client;
 * `null` → idle). Headless: errors are RETURNED, never toasted — the host
 * decides chrome (`ResourceViewerPage` toasts; an embedded host may render
 * inline or ignore). `enabled=false` fetches nothing (a view that loads by
 * address), and nor does a resource with no display, which has no content to
 * read. The display is read by the checksum the description gives it, so a
 * browser may keep it, and new content is read when the description has it.
 */
export function useResourceContent(
  client: XynologClient | null,
  rUri: ResourceId,
  resource: ResourceDescriptor,
  enabled = true,
): UseResourceContentResult {
  const display = enabled ? getPrimaryRepresentation(resource) : undefined;
  const mediaType = display?.mediaType;
  const checksum = display?.checksum;

  const [outcome, setOutcome] = useState<Outcome | null>(null);

  useEffect(() => {
    if (!client || mediaType === undefined) return;
    let cancelled = false;
    client.browse
      .resourceRepresentation(rUri, checksum)
      .then(({ data, contentType }) => {
        if (cancelled) return;
        setOutcome({
          client,
          rUri,
          mediaType,
          checksum,
          result: { content: decodeWithCharset(data, contentType) },
        });
      })
      .catch((err) => {
        if (cancelled) return;
        setOutcome({
          client,
          rUri,
          mediaType,
          checksum,
          result: {
            error: err instanceof Error ? err : new Error(String(err)),
          },
        });
      });

    return () => {
      cancelled = true;
    };
  }, [client, rUri, mediaType, checksum]);

  if (!client || mediaType === undefined)
    return { content: undefined, loading: false, error: null };

  // An outcome answers only for the inputs it was fetched for, and that is
  // checked HERE, during render. State cleared in the effect arrives one render
  // late: for that frame the caller is handed the previous resource's content,
  // its error, or "not loading" for a fetch that has not started yet.
  if (
    outcome === null ||
    outcome.client !== client ||
    outcome.rUri !== rUri ||
    outcome.mediaType !== mediaType ||
    outcome.checksum !== checksum
  ) {
    return { content: undefined, loading: true, error: null };
  }

  return 'content' in outcome.result
    ? { content: outcome.result.content, loading: false, error: null }
    : { content: undefined, loading: false, error: outcome.result.error };
}
