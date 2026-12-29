/**
 * Who takes jobs, for what a host says beside an engine and for how long a
 * resource it may ask for. It is decoration: a list that cannot be read leaves
 * the host with the one it had, never with an error.
 */
import { describe, it, expect, vi, afterEach } from 'vitest';
import { act, renderHook, waitFor } from '@testing-library/react';
import { BehaviorSubject } from 'rxjs';
import {
  userId,
  type ConnectionState,
  type JobWorkersOfAccount,
} from '@xynolog/core';
import { makeTestClient } from '../../__tests__/test-client';
import { useJobWorkers } from '../useJobWorkers';

const accounts = (name: string): JobWorkersOfAccount[] => [
  {
    account: userId(`did:web:example.org:agents:${name}`),
    registeredAt: '2026-10-01T00:00:00.000Z',
    workers: [],
  },
];

afterEach(() => {
  vi.restoreAllMocks();
});

/** A client whose connection a test opens and drops. */
function connecting(workers: () => Promise<JobWorkersOfAccount[]>) {
  const state$ = new BehaviorSubject<ConnectionState>('connecting');
  const { client } = makeTestClient({
    state$: state$.asObservable(),
    job: { workers },
  });
  return {
    client,
    say: (state: ConnectionState) => act(() => state$.next(state)),
  };
}

describe('useJobWorkers', () => {
  it('asks each time the stream opens, and not before', async () => {
    const workers = vi
      .fn<() => Promise<JobWorkersOfAccount[]>>()
      .mockResolvedValueOnce(accounts('one'))
      .mockResolvedValueOnce(accounts('two'));
    const { client, say } = connecting(workers);
    const { result } = renderHook(() => useJobWorkers(client));
    expect(result.current).toEqual([]);
    expect(workers).not.toHaveBeenCalled();

    say('open');
    await waitFor(() => expect(result.current).toEqual(accounts('one')));

    say('reconnecting');
    expect(result.current).toEqual(accounts('one'));
    say('open');
    await waitFor(() => expect(result.current).toEqual(accounts('two')));
    expect(workers).toHaveBeenCalledTimes(2);
  });

  it('keeps the list it had when it cannot be read again, and reads it at the next opening', async () => {
    const logged = vi.spyOn(console, 'error').mockImplementation(() => {});
    const workers = vi
      .fn<() => Promise<JobWorkersOfAccount[]>>()
      .mockResolvedValueOnce(accounts('one'))
      .mockRejectedValueOnce(new Error('refused'))
      .mockResolvedValueOnce(accounts('two'));
    const { client, say } = connecting(workers);
    const { result } = renderHook(() => useJobWorkers(client));

    say('open');
    await waitFor(() => expect(result.current).toEqual(accounts('one')));
    say('reconnecting');
    say('open');
    await waitFor(() => expect(logged).toHaveBeenCalledTimes(1));
    expect(result.current).toEqual(accounts('one'));

    say('reconnecting');
    say('open');
    await waitFor(() => expect(result.current).toEqual(accounts('two')));
  });

  it("does not show one knowledge base's workers as another's", async () => {
    const first = connecting(() => Promise.resolve(accounts('one')));
    const second = connecting(() => Promise.resolve(accounts('two')));
    const { result, rerender } = renderHook(
      ({ client }: { client: typeof first.client | null }) =>
        useJobWorkers(client),
      { initialProps: { client: first.client } },
    );
    first.say('open');
    await waitFor(() => expect(result.current).toEqual(accounts('one')));

    rerender({ client: second.client });
    expect(result.current).toEqual([]);
  });
});
