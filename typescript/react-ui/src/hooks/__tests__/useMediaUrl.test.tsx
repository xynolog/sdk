/**
 * The address of one file of a resource, from a bare client.
 *
 * `useMediaUrl` takes the client explicitly (not `useXynolog()`), so a
 * bring-your-own-session host can show a picture, a PDF or a recording from a
 * bare session: no provider.
 */
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { act, renderHook, waitFor } from '@testing-library/react';
import { resourceId } from '@xynolog/core';
import type { MediaUrl, ResourceId } from '@xynolog/core';
import type { AuthNamespace, XynologClient } from '@xynolog/sdk';
import { useMediaUrl, type UseMediaUrlResult } from '../useMediaUrl';

type Ask = AuthNamespace['mediaUrl'];

const RESOURCE = resourceId('res-1');
const FILE = 'c0ffee';

const SECOND = 1000;
const MINUTE = 60 * SECOND;
const HOUR = 60 * MINUTE;

/** An address good for an hour, unless a test says for how long. */
const made = (url: string, expiresInSeconds = 3600): MediaUrl => ({
  url,
  expiresInSeconds,
});

const never = () => new Promise<MediaUrl>(() => {});

/** An ask that the test answers when it chooses. */
function byHand() {
  let answer!: (address: MediaUrl) => void;
  let refuse!: (error: Error) => void;
  const asked = new Promise<MediaUrl>((resolve, reject) => {
    answer = resolve;
    refuse = reject;
  });
  return { asked, answer, refuse };
}

const clientOf = (mediaUrl: Ask) =>
  ({ auth: { mediaUrl } }) as unknown as XynologClient;

/** A client over a bare transport, which has no gateway to ask. */
const BARE = {} as unknown as XynologClient;

describe('useMediaUrl', () => {
  it('gives the address the client makes for the file', async () => {
    const mediaUrl = vi.fn<Ask>().mockResolvedValue(made('one'));
    const client = clientOf(mediaUrl);
    const { result } = renderHook(() => useMediaUrl(client, RESOURCE, FILE));
    expect(result.current).toEqual({ url: undefined, loading: true });

    await waitFor(() =>
      expect(result.current).toEqual({ url: 'one', loading: false }),
    );
    expect(mediaUrl.mock.calls).toEqual([[RESOURCE, FILE]]);
  });

  it('gives none, and is not loading, when it could not be made', async () => {
    const client = clientOf(vi.fn<Ask>().mockRejectedValue(new Error('no')));
    const { result } = renderHook(() => useMediaUrl(client, RESOURCE, FILE));

    await waitFor(() =>
      expect(result.current).toEqual({ url: undefined, loading: false }),
    );
  });

  it.each([
    ['no client', null],
    ['a client with no gateway', BARE],
  ])('gives none, and is not loading, for %s', (_what, client) => {
    const { result } = renderHook(() => useMediaUrl(client, RESOURCE, FILE));
    expect(result.current).toEqual({ url: undefined, loading: false });
  });

  it('asks nothing for a resource with no display', () => {
    const mediaUrl = vi.fn<Ask>(never);
    const client = clientOf(mediaUrl);
    const { result } = renderHook(() =>
      useMediaUrl(client, RESOURCE, undefined),
    );
    expect(result.current).toEqual({ url: undefined, loading: false });
    expect(mediaUrl).not.toHaveBeenCalled();
  });
});

// State cleared in an effect arrives one render late. An address opens ONE
// file, so for that frame a caller shows the old file as the new one. These
// specs record what EVERY render returned, so a single stale frame shows.
describe('useMediaUrl: every render answers for its own inputs', () => {
  interface Inputs {
    client: XynologClient | null;
    id: ResourceId;
    checksum: string | undefined;
  }

  /** The hook, and what every render returned since it was last `given` inputs. */
  function recorded(mediaUrl: Ask) {
    const renders: UseMediaUrlResult[] = [];
    const first: Inputs = {
      client: clientOf(mediaUrl),
      id: RESOURCE,
      checksum: FILE,
    };
    const { result, rerender } = renderHook(
      ({ client, id, checksum }: Inputs) => {
        const returned = useMediaUrl(client, id, checksum);
        renders.push(returned);
        return returned;
      },
      { initialProps: first },
    );
    const given = (inputs: Partial<Inputs>): UseMediaUrlResult[] => {
      renders.length = 0;
      rerender({ ...first, ...inputs });
      return [...renders];
    };
    return { result, renders, given };
  }

  /** The hook, once it has the address `one` for its first inputs. */
  async function heldOne(mediaUrl: Ask) {
    const hook = recorded(mediaUrl);
    await waitFor(() => expect(hook.result.current.url).toBe('one'));
    return hook;
  }

  const LOADING = { url: undefined, loading: true };
  const NONE = { url: undefined, loading: false };

  it.each([
    ['another resource', { id: resourceId('res-2') }],
    ['new content of the same resource', { checksum: 'decaf' }],
    ['another client', { client: clientOf(vi.fn<Ask>(never)) }],
  ])("never returns the last file's address for %s", async (_what, next) => {
    const { given } = await heldOne(
      vi.fn<Ask>(never).mockResolvedValueOnce(made('one')),
    );

    const renders = given(next);

    expect(renders).not.toHaveLength(0);
    for (const returned of renders) expect(returned).toEqual(LOADING);
  });

  it.each([
    ['a client with no gateway', { client: BARE }],
    ['a resource with no display', { checksum: undefined }],
  ])('never returns an address for %s', async (_what, next) => {
    const { given } = await heldOne(
      vi.fn<Ask>().mockResolvedValue(made('one')),
    );

    const renders = given(next);

    expect(renders).not.toHaveLength(0);
    for (const returned of renders) expect(returned).toEqual(NONE);
  });

  // An address is only good while something renews it. Once the client goes
  // away nothing does, so by the time the same client returns the one held
  // before the gap may have ended.
  it('a returning client starts from no address, never the one from before the gap', async () => {
    const mediaUrl = vi.fn<Ask>(never).mockResolvedValueOnce(made('one'));
    const { given } = await heldOne(mediaUrl);

    for (const returned of given({ client: null }))
      expect(returned).toEqual(NONE);
    const returning = given({});

    expect(returning).not.toHaveLength(0);
    for (const returned of returning) expect(returned).toEqual(LOADING);
    expect(mediaUrl).toHaveBeenCalledTimes(2);
  });

  // On a slow gateway the last file's answer may come after this one's.
  it('an answer for the last file changes nothing', async () => {
    const last = byHand();
    const { result, renders, given } = recorded(
      vi
        .fn<Ask>()
        .mockReturnValueOnce(last.asked)
        .mockResolvedValueOnce(made('two')),
    );
    given({ id: resourceId('res-2') });
    await waitFor(() => expect(result.current.url).toBe('two'));

    renders.length = 0;
    await act(async () => last.answer(made('one')));

    expect(result.current).toEqual({ url: 'two', loading: false });
    expect(renders).toEqual([]);
  });

  // Refused, the ask from before the gap would say that there is no address,
  // while the one made since is still under way.
  it('a refusal from before the gap says nothing of the ask made since', async () => {
    const before = byHand();
    const { result, renders, given } = recorded(
      vi.fn<Ask>(never).mockReturnValueOnce(before.asked),
    );
    given({ client: null });
    given({});

    await act(async () => before.refuse(new Error('no')));

    expect(result.current).toEqual(LOADING);
    for (const returned of renders) expect(returned).toEqual(LOADING);
  });
});

describe('useMediaUrl: the address is renewed before it ends', () => {
  beforeEach(() => {
    vi.useFakeTimers();
  });
  afterEach(() => {
    vi.useRealTimers();
  });

  const pass = (ms: number) => act(() => vi.advanceTimersByTimeAsync(ms));

  async function shown(mediaUrl: Ask) {
    const client = clientOf(mediaUrl);
    const hook = renderHook(() => useMediaUrl(client, RESOURCE, FILE));
    await pass(0);
    return hook;
  }

  it('at 55 minutes of an hour, and not before', async () => {
    const mediaUrl = vi
      .fn<Ask>()
      .mockResolvedValueOnce(made('one'))
      .mockResolvedValueOnce(made('two'))
      .mockResolvedValueOnce(made('three'));
    const { result } = await shown(mediaUrl);

    await pass(55 * MINUTE - 1);
    expect(mediaUrl).toHaveBeenCalledTimes(1);
    expect(result.current).toEqual({ url: 'one', loading: false });

    await pass(1);
    expect(mediaUrl.mock.calls).toEqual([
      [RESOURCE, FILE],
      [RESOURCE, FILE],
    ]);
    expect(result.current).toEqual({ url: 'two', loading: false });

    await pass(55 * MINUTE);
    expect(result.current.url).toBe('three');
  });

  // Due at 45 seconds, half of what it is good for, and looked at every ten.
  it('at the first look past half of 90 seconds', async () => {
    const mediaUrl = vi
      .fn<Ask>()
      .mockResolvedValueOnce(made('one', 90))
      .mockResolvedValueOnce(made('two', 90));
    const { result } = await shown(mediaUrl);

    await pass(50 * SECOND - 1);
    expect(mediaUrl).toHaveBeenCalledTimes(1);

    await pass(1);
    expect(result.current.url).toBe('two');
  });

  it('counted from when it was asked for, and not from when the answer came', async () => {
    const mediaUrl = vi
      .fn<Ask>(never)
      .mockImplementationOnce(
        () =>
          new Promise((resolve) =>
            setTimeout(() => resolve(made('one', 90)), 25 * SECOND),
          ),
      );
    const { result } = await shown(mediaUrl);
    await pass(25 * SECOND);
    expect(result.current.url).toBe('one');

    await pass(25 * SECOND);
    expect(mediaUrl).toHaveBeenCalledTimes(2);
  });

  it('again ten seconds after a renewal that failed, with the old address meanwhile', async () => {
    const mediaUrl = vi
      .fn<Ask>()
      .mockResolvedValueOnce(made('one'))
      .mockRejectedValueOnce(new Error('no'))
      .mockResolvedValueOnce(made('two'));
    const { result } = await shown(mediaUrl);

    await pass(55 * MINUTE);
    expect(mediaUrl).toHaveBeenCalledTimes(2);
    expect(result.current).toEqual({ url: 'one', loading: false });

    await pass(10 * SECOND - 1);
    expect(mediaUrl).toHaveBeenCalledTimes(2);
    expect(result.current).toEqual({ url: 'one', loading: false });

    await pass(1);
    expect(mediaUrl).toHaveBeenCalledTimes(3);
    expect(result.current).toEqual({ url: 'two', loading: false });
  });

  it('ten seconds after a first ask that failed', async () => {
    const mediaUrl = vi
      .fn<Ask>()
      .mockRejectedValueOnce(new Error('no'))
      .mockResolvedValueOnce(made('one'));
    const { result } = await shown(mediaUrl);
    expect(result.current).toEqual({ url: undefined, loading: false });

    await pass(10 * SECOND);
    expect(result.current).toEqual({ url: 'one', loading: false });
  });

  // A machine that slept counts the time in its clock, and in no timer.
  it('at the first look after a sleep it ended in', async () => {
    const mediaUrl = vi
      .fn<Ask>()
      .mockResolvedValueOnce(made('one'))
      .mockResolvedValueOnce(made('two'));
    const { result } = await shown(mediaUrl);

    vi.setSystemTime(Date.now() + 8 * HOUR);
    await pass(10 * SECOND);

    expect(mediaUrl).toHaveBeenCalledTimes(2);
    expect(result.current.url).toBe('two');
  });

  it('at 55 minutes of an hour, though the system clock is set back meanwhile', async () => {
    const mediaUrl = vi
      .fn<Ask>()
      .mockResolvedValueOnce(made('one'))
      .mockResolvedValueOnce(made('two'));
    const { result } = await shown(mediaUrl);

    await pass(30 * MINUTE);
    vi.setSystemTime(Date.now() - HOUR);
    await pass(25 * MINUTE);

    expect(mediaUrl).toHaveBeenCalledTimes(2);
    expect(result.current.url).toBe('two');
  });

  // `loading` takes a viewer down, and a recording would lose its place.
  it('by one ask at a time, with the old address and no loading meanwhile', async () => {
    const mediaUrl = vi.fn<Ask>(never).mockResolvedValueOnce(made('one'));
    const { result } = await shown(mediaUrl);

    await pass(55 * MINUTE);
    expect(mediaUrl).toHaveBeenCalledTimes(2);
    expect(result.current).toEqual({ url: 'one', loading: false });

    await pass(5 * MINUTE);
    expect(mediaUrl).toHaveBeenCalledTimes(2);
  });

  it('by nothing once it is unmounted', async () => {
    const mediaUrl = vi.fn<Ask>().mockResolvedValue(made('one'));
    const { unmount } = await shown(mediaUrl);

    unmount();
    await pass(2 * HOUR);

    expect(mediaUrl).toHaveBeenCalledTimes(1);
  });
});
