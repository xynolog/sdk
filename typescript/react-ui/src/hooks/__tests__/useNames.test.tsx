import { describe, it, expect, vi, afterEach } from 'vitest';
import { renderHook, waitFor } from '@testing-library/react';
import type { Agent, UserId } from '@xynolog/core';
import { makeTestClient } from '../../__tests__/test-client';
import { ASKER, HOLDER } from '../../__tests__/queued-job';
import { useNames } from '../useNames';

const person = (did: UserId, name: string): Agent => ({
  '@type': 'Person',
  '@id': did,
  name,
});

/** A client whose knowledge base answers so when it is asked who somebody is. */
function naming(profiles: (dids: readonly UserId[]) => Promise<Agent[]>) {
  const asked = vi.fn(profiles);
  return {
    asked,
    client: makeTestClient({ browse: { profiles: asked } }).client,
  };
}

afterEach(() => {
  vi.restoreAllMocks();
});

describe('useNames', () => {
  it('gives the DID until the knowledge base has said the name', async () => {
    const { client } = naming(async () => [person(HOLDER, 'Bob')]);
    const { result } = renderHook(() => useNames(client, [HOLDER]));
    expect(result.current(HOLDER)).toBe(HOLDER);
    await waitFor(() => expect(result.current(HOLDER)).toBe('Bob'));
  });

  it('asks about each person once, however often they are named', async () => {
    const names: Record<UserId, string> = { [HOLDER]: 'Bob', [ASKER]: 'Alice' };
    const { client, asked } = naming(async (dids) =>
      dids.map((did) => person(did, names[did]!)),
    );
    const { result, rerender } = renderHook(
      ({ dids }: { dids: UserId[] }) => useNames(client, dids),
      { initialProps: { dids: [HOLDER] } },
    );
    await waitFor(() => expect(result.current(HOLDER)).toBe('Bob'));

    rerender({ dids: [HOLDER, ASKER] });
    await waitFor(() => expect(result.current(ASKER)).toBe('Alice'));
    expect(result.current(HOLDER)).toBe('Bob');
    expect(asked.mock.calls).toEqual([[[HOLDER]], [[ASKER]]]);
  });

  it('leaves somebody the knowledge base cannot name their DID', async () => {
    const logged = vi.spyOn(console, 'error').mockImplementation(() => {});
    const { client } = naming(() => Promise.reject(new Error('refused')));
    const { result } = renderHook(() => useNames(client, [HOLDER]));
    await waitFor(() => expect(logged).toHaveBeenCalledTimes(1));
    expect(result.current(HOLDER)).toBe(HOLDER);
  });

  it('asks another knowledge base anew', async () => {
    const first = naming(async () => [person(HOLDER, 'Bob')]);
    const second = naming(async () => [person(HOLDER, 'Robert')]);
    const { result, rerender } = renderHook(
      ({ client }: { client: typeof first.client }) =>
        useNames(client, [HOLDER]),
      { initialProps: { client: first.client } },
    );
    await waitFor(() => expect(result.current(HOLDER)).toBe('Bob'));

    rerender({ client: second.client });
    await waitFor(() => expect(result.current(HOLDER)).toBe('Robert'));
  });
});
