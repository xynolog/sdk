import { useEffect, useState } from 'react';
import { EMPTY, catchError, defer, filter, switchMap } from 'rxjs';
import type { JobWorkersOfAccount } from '@xynolog/core';
import type { XynologClient } from '@xynolog/sdk';

/**
 * Who takes jobs at the knowledge base, by account: the workers each says it
 * runs, what each takes, and with which engine. It does not say that they are
 * there.
 *
 * Asked each time the client's stream opens: when the host connects, and again
 * after a drop, over which a worker may have come or gone. A list that cannot
 * be read leaves the one before it, which is none at first.
 *
 * Takes the client explicitly, as `useEngines` does.
 */
export function useJobWorkers(
  client: XynologClient | null,
): JobWorkersOfAccount[] {
  const [accounts, setAccounts] = useState<JobWorkersOfAccount[]>([]);

  useEffect(() => {
    setAccounts([]);
    if (!client) return;
    const sub = client.state$
      .pipe(
        filter((state) => state === 'open'),
        switchMap(() =>
          defer(() => client.job.workers()).pipe(
            catchError((error: unknown) => {
              console.error('Failed to read who takes jobs here:', error);
              return EMPTY;
            }),
          ),
        ),
      )
      .subscribe(setAccounts);
    return () => sub.unsubscribe();
  }, [client]);

  return accounts;
}
