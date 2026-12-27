import { useEffect, useRef, useState } from 'react';
import type { UserId } from '@xynolog/core';
import type { XynologClient } from '@xynolog/sdk';
import { renderAgentLabel } from '../components/resource/panels/agent-label';

/**
 * What each of `dids` goes by: the name its profile in the knowledge base
 * says, or the DID itself where no name is known, which is so of each until
 * the knowledge base has answered, and stays so of one it cannot name.
 *
 * Each DID is asked about once. What shows a name shows the DID in its place
 * meanwhile, and waits for nothing.
 */
export function useNames(
  client: XynologClient | null,
  dids: readonly UserId[],
): (did: UserId) => string {
  const [names, setNames] = useState<ReadonlyMap<string, string>>(new Map());
  // Whom this client was asked about already: another is of another knowledge
  // base, which may know others.
  const asked = useRef<{ client: XynologClient | null; dids: Set<UserId> }>({
    client: null,
    dids: new Set(),
  });

  useEffect(() => {
    if (!client) return;
    if (asked.current.client !== client)
      asked.current = { client, dids: new Set() };
    const already = asked.current.dids;
    const unasked = dids.filter((did) => !already.has(did));
    if (unasked.length === 0) return;
    for (const did of unasked) already.add(did);
    client.browse.profiles(unasked).then(
      (profiles) =>
        setNames(
          (known) =>
            new Map([
              ...known,
              ...profiles.map(
                (agent) => [agent['@id'], renderAgentLabel(agent)] as const,
              ),
            ]),
        ),
      (error: unknown) => {
        console.error('Failed to look up who somebody is:', error);
      },
    );
  }, [client, dids]);

  return (did) => names.get(did) ?? did;
}
