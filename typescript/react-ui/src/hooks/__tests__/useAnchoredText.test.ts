/**
 * `useAnchoredText` and `useAnchoredTextReading` — what a viewer holds of a
 * resource's text, tested without a canvas.
 *
 * The rule the canvases keep is that a person may annotate only while the
 * viewer holds the text. This is the one place that holds it, so every answer
 * the read can give is driven here, over a REAL `XynologSession` from
 * `@xynolog/sdk/testing`: what the knowledge base says of the resource is
 * answered on its transport, and changes as events of the record say it does.
 * The read itself, `browse.resourceAnchoredText`, is answered by a spy on the
 * session's own client: the hook depends on that method's answer, not on what
 * carries it.
 */

import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest';
import { renderHook, act } from '@testing-library/react';
import { createTestSession } from '@xynolog/sdk/testing';
import type { XynologSession } from '@xynolog/sdk';
import { resourceId } from '@xynolog/core';
import type {
  AnchoredTextAnswer,
  EventMap,
  ResourceDescriptor,
  ResourceId,
} from '@xynolog/core';
import {
  describedPicture,
  describedWith,
  textFile,
} from '../../__tests__/described';
import { testTiming } from '../../__tests__/test-timing';
import { useAnchoredText, useAnchoredTextReading } from '../useAnchoredText';

const RESOURCE = resourceId('res-anchored-1');

const HELLO: AnchoredTextAnswer = {
  kind: 'extracted',
  method: 'pdf-text-layer',
  text: 'Hello\n',
  items: [{ start: 0, end: 5, page: 1, x: 72, y: 700, width: 30, height: 12 }],
};
const GOODBYE: AnchoredTextAnswer = {
  kind: 'extracted',
  method: 'pdf-text-layer',
  text: 'Goodbye\n',
  items: [{ start: 0, end: 7, page: 1, x: 72, y: 700, width: 42, height: 12 }],
};

/** A paper nobody has added the text of, the paper with a text, with that and a drawing, and with another text. */
const BARE = describedWith(RESOURCE, 'paper');
const PAPER = describedWith(RESOURCE, 'paper', textFile('paper', 'hello'));
const PAPER_AND_DRAWING = describedWith(
  RESOURCE,
  'paper',
  textFile('paper', 'hello'),
  { mediaType: 'image/svg+xml', rel: 'other', checksum: 'drawing' },
);
const PAPER_READ_AGAIN = describedWith(
  RESOURCE,
  'paper',
  textFile('paper', 'goodbye'),
);
/** The resource with other bytes: before their text is added, and with it. */
const NEW_BARE = describedWith(RESOURCE, 'new-paper');
const NEW_PAPER = describedWith(
  RESOURCE,
  'new-paper',
  textFile('new-paper', 'goodbye'),
);

type Reply = AnchoredTextAnswer | Error | Promise<AnchoredTextAnswer>;

/** A session that says `described` of its resource, and whose anchored-text
 *  read gives `replies` in turn. A read past the last of them fails the test. */
function sessionAnswering(
  replies: Reply[],
  described: ResourceDescriptor | Error = PAPER,
) {
  let says = described;
  const { session, client, transport } = createTestSession({
    ...testTiming,
    transport: {
      makeResponse: (operation) => {
        if (operation !== 'browse:resource-requested')
          throw new Error(`no answer to ${operation}`);
        if (says instanceof Error) throw says;
        // Each reply is read off the wire, so none is the object of another.
        return { resource: structuredClone(says), lastSequence: 1 };
      },
    },
  });
  const left = [...replies];
  const ask = vi
    .spyOn(client.browse, 'resourceAnchoredText')
    .mockImplementation(async () => {
      const reply = left.shift();
      if (reply === undefined) throw new Error('a read nobody expected');
      if (reply instanceof Error) throw reply;
      return reply;
    });
  /** The record gains an event that changes what is said of the resource. It
   *  returns once the next change is asked about at once, not owed. */
  const becomes = async (
    now: ResourceDescriptor,
    channel: 'yield:representation-added' | 'yield:updated',
  ) => {
    says = now;
    await act(async () => {
      client.bus.emit(channel, {
        type: channel,
        resourceId: RESOURCE,
      } as EventMap[typeof channel]);
      await vi.advanceTimersByTimeAsync(testTiming.timing.invalidationWindowMs);
    });
  };
  /** It changes, and no event of it arrives. */
  const missed = (now: ResourceDescriptor) => {
    says = now;
  };
  /** The event stream drops, and opens again. */
  const reconnects = () =>
    act(async () => {
      transport.state$.next('reconnecting');
      transport.state$.next('open');
      await vi.advanceTimersByTimeAsync(0);
    });
  return { session, ask, becomes, missed, reconnects };
}

/** Let what has been asked be answered. */
const answered = () => act(() => vi.advanceTimersByTimeAsync(0));
/** Far longer than any wait a viewer could have. */
const anHour = () => act(() => vi.advanceTimersByTimeAsync(3_600_000));

const holding = (session: XynologSession | null, id: ResourceId = RESOURCE) =>
  renderHook(() => useAnchoredText(session, id));

describe('useAnchoredText', () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => vi.useRealTimers());

  it('reads the text once it knows which file it is, and holds nothing before the answer arrives', async () => {
    const { session, ask } = sessionAnswering([
      new Promise<AnchoredTextAnswer>(() => {
        /* never answered */
      }),
    ]);
    const { result } = holding(session);

    expect(result.current).toEqual({ status: 'waiting' });
    await answered();
    expect(ask).toHaveBeenCalledTimes(1);
    expect(ask).toHaveBeenCalledWith(RESOURCE);
    expect(result.current).toEqual({ status: 'waiting' });
  });

  it.each<[string, AnchoredTextAnswer, unknown]>([
    ['the text of an `extracted` answer', HELLO, HELLO],
    [
      'an `extracted` text that is empty: the document was read and has no words',
      { kind: 'extracted', method: 'ocr', text: '', items: [] },
      { text: '', items: [] },
    ],
  ])('holds %s, and reads no more', async (_what, answer, text) => {
    const { session, ask } = sessionAnswering([answer]);
    const { result } = holding(session);

    await answered();
    expect(result.current).toMatchObject({ status: 'held', text });

    await anHour();
    expect(ask).toHaveBeenCalledTimes(1);
  });

  it('holds an empty text for a picture, whose media type has none, and reads nothing for it', async () => {
    const { session, ask } = sessionAnswering([], describedPicture(RESOURCE));
    const { result } = holding(session);

    await answered();
    expect(result.current).toEqual({
      status: 'held',
      text: { text: '', items: [] },
    });
    expect(ask).not.toHaveBeenCalled();
  });

  it('holds none after `declined`, and reads no more', async () => {
    const { session, ask } = sessionAnswering([
      { kind: 'declined', declined: 'no-text-layer' },
    ]);
    const { result } = holding(session);

    await answered();
    expect(result.current).toEqual({ status: 'never' });

    await anHour();
    expect(ask).toHaveBeenCalledTimes(1);
    expect(result.current).toEqual({ status: 'never' });
  });

  it('waits for a text nobody has added, and reads it when it is, never because time has passed', async () => {
    const { session, ask, becomes } = sessionAnswering([HELLO], BARE);
    const { result } = holding(session);

    await anHour();
    expect(ask).not.toHaveBeenCalled();
    expect(result.current).toEqual({ status: 'waiting' });

    await becomes(PAPER, 'yield:representation-added');
    expect(ask).toHaveBeenCalledTimes(1);
    expect(result.current).toEqual({ status: 'held', text: HELLO });
  });

  it('learns of a text it was told nothing of when the stream opens after a drop: the event may have been missed', async () => {
    const { session, missed, reconnects } = sessionAnswering([HELLO], BARE);
    const { result } = holding(session);
    await answered();
    expect(result.current).toEqual({ status: 'waiting' });

    missed(PAPER);
    await reconnects();
    expect(result.current).toEqual({ status: 'held', text: HELLO });
  });

  it('says that a read failed, and reads again when the stream opens after a drop', async () => {
    const { session, ask, reconnects } = sessionAnswering([
      new Error('no answer'),
      HELLO,
    ]);
    const { result } = holding(session);

    await anHour();
    expect(ask).toHaveBeenCalledTimes(1);
    expect(result.current).toEqual({ status: 'failed' });

    await reconnects();
    expect(result.current).toEqual({ status: 'held', text: HELLO });
  });

  it('says that it failed when the resource itself cannot be read, and asks for no text', async () => {
    const { session, ask } = sessionAnswering([], new Error('no answer'));
    const { result } = holding(session);

    await anHour();
    expect(result.current).toEqual({ status: 'failed' });
    expect(ask).not.toHaveBeenCalled();
  });

  it('lets go of the text as soon as the content is another, whose text it then holds', async () => {
    let give: (answer: AnchoredTextAnswer) => void = () => {};
    const { session, becomes } = sessionAnswering([
      HELLO,
      new Promise<AnchoredTextAnswer>((resolve) => {
        give = resolve;
      }),
    ]);
    const { result } = holding(session);
    await answered();
    expect(result.current).toEqual({ status: 'held', text: HELLO });

    await becomes(NEW_BARE, 'yield:updated');
    expect(result.current).toEqual({ status: 'waiting' });
    await becomes(NEW_PAPER, 'yield:representation-added');
    expect(result.current).toEqual({ status: 'waiting' });

    give(GOODBYE);
    await answered();
    expect(result.current).toEqual({ status: 'held', text: GOODBYE });
  });

  it('keeps the text it holds while it reads a newer one of the same content', async () => {
    let give: (answer: AnchoredTextAnswer) => void = () => {};
    const { session, becomes } = sessionAnswering([
      HELLO,
      new Promise<AnchoredTextAnswer>((resolve) => {
        give = resolve;
      }),
    ]);
    const { result } = holding(session);
    await answered();

    await becomes(PAPER_READ_AGAIN, 'yield:representation-added');
    expect(result.current).toEqual({ status: 'held', text: HELLO });

    give(GOODBYE);
    await answered();
    expect(result.current).toEqual({ status: 'held', text: GOODBYE });
  });

  it('keeps the text it holds when reading a newer one of the same content fails', async () => {
    const { session, ask, becomes } = sessionAnswering([
      HELLO,
      new Error('no answer'),
    ]);
    const { result } = holding(session);
    await answered();

    await becomes(PAPER_READ_AGAIN, 'yield:representation-added');
    expect(ask).toHaveBeenCalledTimes(2);
    expect(result.current).toEqual({ status: 'held', text: HELLO });
  });

  it('reads nothing again while the text is the same file, whatever else changes of the resource', async () => {
    const { session, ask, becomes, reconnects } = sessionAnswering([HELLO]);
    const { result } = holding(session);
    await answered();

    await becomes({ ...PAPER, name: 'Renamed' }, 'yield:updated');
    await becomes(PAPER_AND_DRAWING, 'yield:representation-added');
    await reconnects();
    expect(ask).toHaveBeenCalledTimes(1);
    expect(result.current).toEqual({ status: 'held', text: HELLO });
  });

  it('takes no answer of a read that a later one has overtaken', async () => {
    let giveLate: (answer: AnchoredTextAnswer) => void = () => {};
    const { session, becomes } = sessionAnswering([
      new Promise<AnchoredTextAnswer>((resolve) => {
        giveLate = resolve;
      }),
      GOODBYE,
    ]);
    const { result } = holding(session);
    await answered();
    await becomes(NEW_PAPER, 'yield:updated');
    expect(result.current).toEqual({ status: 'held', text: GOODBYE });

    giveLate(HELLO);
    await answered();
    expect(result.current).toEqual({ status: 'held', text: GOODBYE });
  });

  it('takes no answer of a read once the content is another, though that has no text yet', async () => {
    let giveLate: (answer: AnchoredTextAnswer) => void = () => {};
    const { session, becomes } = sessionAnswering([
      new Promise<AnchoredTextAnswer>((resolve) => {
        giveLate = resolve;
      }),
    ]);
    const { result } = holding(session);
    await answered();
    await becomes(NEW_BARE, 'yield:updated');

    giveLate(HELLO);
    await answered();
    expect(result.current).toEqual({ status: 'waiting' });
  });

  it('starts over for another resource, holding nothing of the first one meanwhile', async () => {
    const second = resourceId('res-second');
    const { session, ask } = sessionAnswering([
      HELLO,
      new Promise<AnchoredTextAnswer>(() => {
        /* never answered */
      }),
    ]);
    const { result, rerender } = renderHook(
      ({ id }) => useAnchoredText(session, id),
      { initialProps: { id: RESOURCE } },
    );
    await answered();
    expect(result.current).toEqual({ status: 'held', text: HELLO });

    // The render that names the second resource already holds nothing: the
    // first one's text is never a second one's.
    rerender({ id: second });
    expect(result.current).toEqual({ status: 'waiting' });
    await answered();
    expect(ask).toHaveBeenLastCalledWith(second);
    expect(result.current).toEqual({ status: 'waiting' });
  });

  it('reads nothing more once it unmounts', async () => {
    const { session, ask, becomes } = sessionAnswering([], BARE);
    const { unmount } = holding(session);
    await answered();

    unmount();
    await becomes(PAPER, 'yield:representation-added');
    expect(ask).not.toHaveBeenCalled();
  });

  it('reads nothing with no session, and reads when one arrives', async () => {
    const { session, ask } = sessionAnswering([HELLO]);
    const { result, rerender } = renderHook(
      ({ current }: { current: XynologSession | null }) =>
        useAnchoredText(current, RESOURCE),
      { initialProps: { current: null as XynologSession | null } },
    );

    expect(result.current).toEqual({ status: 'unasked' });
    await anHour();
    expect(ask).not.toHaveBeenCalled();

    rerender({ current: session });
    expect(result.current).toEqual({ status: 'waiting' });
    await answered();
    expect(result.current).toEqual({ status: 'held', text: HELLO });
  });
});

describe('useAnchoredTextReading', () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => vi.useRealTimers());

  it('gives the answer as it came with what is said of its file, `not-yet` with none, and keeps it until the next one', async () => {
    let give: (answer: AnchoredTextAnswer) => void = () => {};
    const { session, becomes } = sessionAnswering(
      [
        new Promise<AnchoredTextAnswer>((resolve) => {
          give = resolve;
        }),
      ],
      BARE,
    );
    const { result } = renderHook(() =>
      useAnchoredTextReading(session, RESOURCE),
    );
    expect(result.current).toEqual({ status: 'reading' });
    await answered();
    const notYet = { status: 'answered', answer: { kind: 'not-yet' } };
    expect(result.current).toEqual(notYet);

    await becomes(PAPER, 'yield:representation-added');
    expect(result.current).toEqual(notYet);
    give(HELLO);
    await answered();
    expect(result.current).toEqual({
      status: 'answered',
      answer: HELLO,
      file: textFile('paper', 'hello'),
    });
  });
});
