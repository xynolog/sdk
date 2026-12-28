import { BehaviorSubject, type Subscription } from 'rxjs';
import type { XynologClient } from '../../client';
import {
  Refused,
  watched,
  type Job,
  type MarkJobParams,
  type Motivation,
  type PendingAnnotation,
  type ResourceId,
  type Selector,
  type StateUnit,
  type UserId,
  type Watched,
} from '@xynolog/core';
import type { DelegationFailure } from '../../namespaces/delegation';
import { Delegated } from '../lib/delegated';

export interface MarkStateUnit extends StateUnit {
  pendingAnnotation$: Watched<PendingAnnotation | null>;
  /** The motivation of the delegated job that is under way, or null. */
  delegatingMotivation$: Watched<Motivation | null>;
  /**
   * The job asked for last, as the queue has it and then as it ended. Null
   * before the queue has it, and once dismissed.
   */
  job$: Watched<Job | null>;
  /**
   * Why the last job ended without completing: it failed or was cancelled, or
   * it could be followed no further. Its `code` (`errorCodeOf`) says which.
   * Null while a job is under way, after one that completed, and once
   * dismissed.
   */
  failure$: Watched<DelegationFailure | null>;
  /**
   * Delegate annotating this unit's resource as a `mark` job of `params`, as
   * `client.mark.delegate` does, and follow it. A job delegated while another
   * runs is the one shown here from then on; the other goes on.
   */
  requestDelegate(params: MarkJobParams, askedOf?: UserId): void;
  /** Drop the annotation being composed. */
  cancelPending(): void;
  /** Show the last job no more, nor why it ended. */
  dismissJob(): void;
}

export function createMarkStateUnit(
  client: XynologClient,
  resourceId: ResourceId,
): MarkStateUnit {
  const subs: Subscription[] = [];
  const pendingAnnotation$ = new BehaviorSubject<PendingAnnotation | null>(
    null,
  );
  const delegated = new Delegated<Motivation | null>(null);
  // A completed BehaviorSubject still takes a value from `next`, which its
  // `getValue` then gives: once disposed, nothing here may set one.
  let disposed = false;

  // A request and a submission reach this unit as signals on the client's own
  // bus, which name their resource: N units on one client (multi-viewer hosts)
  // each act on their own. Everything else is asked of the unit itself.
  //
  // The view layer opens the annotations panel when `pendingAnnotation$`
  // becomes non-null: the unit updates state, and UI side effects belong to
  // the view, where the host's bus is.
  // A signal whose payload is not its channel's names no resource it is for.
  subs.push(
    client.bus.on('mark:requested').subscribe((event) => {
      if (event instanceof Refused || event.source !== resourceId) return;
      pendingAnnotation$.next({
        selector: event.selector as Selector | Selector[],
        motivation: event.motivation,
      });
    }),
  );

  subs.push(
    client.bus.on('mark:submit').subscribe(async (event) => {
      if (event instanceof Refused || event.source !== resourceId) return;
      try {
        await client.mark.annotation({
          motivation: event.motivation,
          target: { source: resourceId, selector: event.selector as Selector },
          body: event.body,
        });
        if (disposed) return;
        // The composer closes HERE, not on `mark:create-ok`. The wire reply
        // carries no `resourceId` (MarkCreateOk is `{ response: { annotationId } }`),
        // so it could not be told apart: with two viewers on one session,
        // creating an annotation in either would discard the other's
        // in-progress selection. Clearing in the flow that owns the pending state
        // is correlated by construction. A host that wants to cancel a composer
        // calls `cancelPending`.
        pendingAnnotation$.next(null);
      } catch (error) {
        if (disposed) return;
        // Client-local, resource-stamped UI notification — the wire reply
        // (mark:create-failed) is Bus.request plumbing, not for UI consumption.
        client.bus.emit('mark:create-error', {
          resourceId,
          message: error instanceof Error ? error.message : String(error),
        });
      }
    }),
  );

  return {
    pendingAnnotation$: watched(pendingAnnotation$),
    delegatingMotivation$: delegated.underWay$,
    job$: delegated.job$,
    failure$: delegated.failure$,
    requestDelegate(params, askedOf) {
      if (disposed) return;
      delegated.show(
        params.motivation,
        client.mark.delegate(resourceId, params, askedOf),
      );
    },
    cancelPending() {
      if (!disposed) pendingAnnotation$.next(null);
    },
    dismissJob: () => delegated.dismiss(),
    dispose() {
      disposed = true;
      subs.forEach((s) => s.unsubscribe());
      pendingAnnotation$.complete();
      delegated.dispose();
    },
  };
}
