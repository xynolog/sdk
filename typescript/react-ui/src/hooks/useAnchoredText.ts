'use client';

import { useEffect, useMemo, useState } from 'react';
import {
  getAnchoredTextChecksum,
  getPrimaryRepresentation,
} from '@xynolog/core';
import type {
  AnchoredText,
  AnchoredTextAnswer,
  Representation,
  ResourceDescriptor,
  ResourceId,
} from '@xynolog/core';
import type { XynologSession } from '@xynolog/sdk';

/** How far reading a resource's anchored text has come. */
export type AnchoredTextReading =
  /** No answer yet for the content the resource has now. */
  | { status: 'reading' }
  | {
      status: 'answered';
      answer: AnchoredTextAnswer;
      /** What the resource says of the text's own file: who added it, when, and what it was made with. */
      file?: Representation | undefined;
    }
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

/** What a resource says of its anchored text of `checksum`. */
function textFileOf(
  { representations }: ResourceDescriptor,
  checksum: string,
): Representation | undefined {
  return [representations]
    .flat()
    .find((file) => file.rel === 'anchored-text' && file.checksum === checksum);
}

/**
 * Reads a resource's anchored text, and reads it again when it is another.
 *
 * It follows `browse.resource`, which is told of each file the resource gains
 * and of each change of its content, and is asked again after the event stream
 * has dropped. So it needs no timer. The description says which file is the
 * text, or that there is none, and why: only a text that is there is read, and
 * only once. One whose read failed is read again when the query next answers.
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
    /** What the answer given is of: the content, and its text where that was read. */
    let given: { content: string | undefined; text: string | null } | null =
      null;

    const following = browse.resource(resourceUri).subscribe((described) => {
      if (described.status === 'pending') return;
      const mine = ++latest;
      if (described.status === 'failed') {
        given = null;
        give(FAILED);
        return;
      }
      const content = getPrimaryRepresentation(described.value)?.checksum;
      const text = getAnchoredTextChecksum(described.value);
      if (typeof text !== 'string') {
        given = { content, text: null };
        give({ status: 'answered', answer: text });
        return;
      }
      if (given && given.content !== content) {
        given = null;
        give(READING);
      }
      if (given?.text === text) return;

      const file = textFileOf(described.value, text);
      browse.resourceAnchoredText(resourceUri).then(
        (answer) => {
          if (mine !== latest) return;
          given = { content, text };
          give({ status: 'answered', answer, file });
        },
        () => {
          if (mine === latest && !given?.text) give(FAILED);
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
  /** It holds none yet: no answer has come, or the resource has no text yet. */
  | { status: 'waiting' }
  /** It holds none: whoever read this content found no text to give
   *  (`declined`). */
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
