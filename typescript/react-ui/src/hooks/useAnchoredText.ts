'use client';

import { useEffect, useMemo, useState } from 'react';
import { getPrimaryRepresentation } from '@xynolog/core';
import type {
  AnchoredText,
  AnchoredTextAnswer,
  ResourceDescriptor,
  ResourceId,
} from '@xynolog/core';
import type { XynologSession } from '@xynolog/sdk';

/** How far reading a resource's anchored text has come. */
export type AnchoredTextReading =
  /** No answer yet for the content the resource has now. */
  | { status: 'reading' }
  | { status: 'answered'; answer: AnchoredTextAnswer }
  /** The resource, or its text, could not be read. */
  | { status: 'failed' };

const READING: AnchoredTextReading = { status: 'reading' };
const FAILED: AnchoredTextReading = { status: 'failed' };

/** A reading, with what it is a reading of. */
interface Read {
  session: XynologSession;
  resourceUri: ResourceId;
  reading: AnchoredTextReading;
}

/** Which files a resource has: a text of its content is one of them. */
function filesOf(resource: ResourceDescriptor): string {
  const stated = resource.representations;
  return JSON.stringify(
    (Array.isArray(stated) ? stated : [stated]).map(({ rel, checksum }) => [
      rel,
      checksum,
    ]),
  );
}

/**
 * Reads a resource's anchored text, and reads it again when it may have
 * changed.
 *
 * It follows `browse.resource`, which is told of each file the resource gains
 * and of each change of its content, and is asked again after the event stream
 * has dropped. So it needs no timer. It reads each time that query answers,
 * until it has an answer for the files the resource has: `not-yet` is none,
 * and neither is a failure.
 *
 * What it gives stands until the next answer, unless the content is another
 * now: the old one's text says nothing of it.
 *
 * With no session it reads nothing, and is `reading`.
 */
export function useAnchoredTextReading(
  session: XynologSession | null | undefined,
  resourceUri: ResourceId,
): AnchoredTextReading {
  const [read, setRead] = useState<Read | null>(null);

  useEffect(() => {
    if (!session) return;
    const { browse } = session.client;
    const give = (reading: AnchoredTextReading) =>
      setRead({ session, resourceUri, reading });

    let latest = 0;
    let settled: { files: string; content: string | undefined } | null = null;

    const following = browse.resource(resourceUri).subscribe((described) => {
      if (described.status === 'pending') return;
      if (described.status === 'failed') {
        give(FAILED);
        return;
      }
      const files = filesOf(described.value);
      if (settled?.files === files) return;

      const content = getPrimaryRepresentation(described.value)?.checksum;
      if (settled && settled.content !== content) {
        settled = null;
        give(READING);
      }

      const mine = ++latest;
      browse.resourceAnchoredText(resourceUri).then(
        (answer) => {
          if (mine !== latest) return;
          if (answer.kind !== 'not-yet') settled = { files, content };
          give({ status: 'answered', answer });
        },
        () => {
          if (mine === latest && !settled) give(FAILED);
        },
      );
    });

    return () => {
      latest++;
      following.unsubscribe();
    };
  }, [session, resourceUri]);

  return read?.session === session && read?.resourceUri === resourceUri
    ? read.reading
    : READING;
}

/**
 * What a viewer holds of a resource's anchored text.
 *
 * A viewer may annotate only while it holds the text (`held`). The quote of an
 * annotation is cut from the text when the annotation is made and never again,
 * so an annotation made without the text has no quote for good.
 */
export type AnchoredTextState =
  /** It holds the text. The text may be empty: nothing drawn then has a quote. */
  | { status: 'held'; text: AnchoredText }
  /** It holds none yet: no answer has come, or the answer was `not-yet`. */
  | { status: 'waiting' }
  /** It holds none, and this content never will have one: it was declined
   *  (`declined`), or there is no such resource (`unknown`). */
  | { status: 'never' }
  /** It holds none, since it could not be read. */
  | { status: 'failed' }
  /** It holds none and has no session to ask with. */
  | { status: 'unasked' };

/** The text of a media type that has none (`no-map`). */
const NO_TEXT: AnchoredText = { text: '', items: [] };

function heldOf(reading: AnchoredTextReading): AnchoredTextState {
  switch (reading.status) {
    case 'reading':
      return { status: 'waiting' };
    case 'failed':
      return { status: 'failed' };
    case 'answered': {
      const { answer } = reading;
      switch (answer.kind) {
        case 'extracted':
          return { status: 'held', text: answer };
        case 'no-map':
          return { status: 'held', text: NO_TEXT };
        case 'not-yet':
          return { status: 'waiting' };
        case 'declined':
        case 'unknown':
          return { status: 'never' };
      }
    }
  }
}

/** Holds a resource's anchored text for a viewer ({@link useAnchoredTextReading}). */
export function useAnchoredText(
  session: XynologSession | null | undefined,
  resourceUri: ResourceId,
): AnchoredTextState {
  const reading = useAnchoredTextReading(session, resourceUri);
  return useMemo(
    () => (session ? heldOf(reading) : { status: 'unasked' }),
    [session, reading],
  );
}
