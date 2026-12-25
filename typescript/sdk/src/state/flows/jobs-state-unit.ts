import { BehaviorSubject, type Subscription } from 'rxjs';
import {
  RETRY_RULES,
  Refused,
  requestFailureCode,
  watched,
  type Job,
  type JobId,
  type JobPosition,
  type JobsState,
  type ResourceId,
  type StateUnit,
  type Watched,
} from '@xynolog/core';
import type { XynologClient } from '../../client';
import { timingOf } from '../../namespaces/owned';

/** How many jobs each page is asked for (contract/JOBS.md § Following every job). */
const PAGE_JOBS = 200;

/**
 * Every job the queue of a knowledge base has, or those of one of its
 * resources, whoever asked for them: the open ones, and each that ended, for
 * as long as the queue keeps it. It rests on the queue's word alone, the list
 * and the announcements (contract/JOBS.md § Following every job), and starts
 * no job and cancels none.
 */
export interface JobsStateUnit extends StateUnit {
  state$: Watched<JobsState>;
}

/** Oldest first, and by id among equals: the queue's own order, which compares both as text. */
function inOrder(a: Job, b: Job): number {
  const [ofA, ofB] = [a.metadata, b.metadata];
  if (ofA.created !== ofB.created) return ofA.created < ofB.created ? -1 : 1;
  if (ofA.id === ofB.id) return 0;
  return ofA.id < ofB.id ? -1 : 1;
}

/** Follows the jobs of `resourceId`, or, without one, every job of the knowledge base. */
export function createJobsStateUnit(
  client: XynologClient,
  resourceId?: ResourceId,
): JobsStateUnit {
  const state$ = new BehaviorSubject<JobsState>({ jobs: [], isListed: false });
  const { jobStatusPollMs } = timingOf(client);
  const held = new Map<JobId, Job>();
  const subs: Subscription[] = [];
  // The listing under way: each job it has given, or that was announced since
  // it began. An answer to any other is not read.
  let listing: Set<JobId> | null = null;
  let waiting: ReturnType<typeof setTimeout> | null = null;

  /** Holds `job`, unless the copy held is as late: whether it was taken. */
  const take = (job: Job): boolean => {
    const { id, revision } = job.metadata;
    const before = held.get(id);
    if (before !== undefined && before.metadata.revision >= revision)
      return false;
    held.set(id, job);
    return true;
  };

  const show = (): void =>
    state$.next({
      ...state$.getValue(),
      jobs: [...held.values()].sort(inOrder),
    });

  const giveUpListing = (): void => {
    listing = null;
    if (waiting) clearTimeout(waiting);
    waiting = null;
  };

  const list = (): void => {
    giveUpListing();
    const heardOf = new Set<JobId>();
    listing = heardOf;
    ask(heardOf, undefined);
  };

  const ask = (heardOf: Set<JobId>, after: JobPosition | undefined): void => {
    client.job
      .list({
        limit: PAGE_JOBS,
        ...(resourceId === undefined ? {} : { resourceId }),
        ...(after === undefined ? {} : { after }),
      })
      .then(
        ({ jobs, next }) => {
          if (listing !== heardOf) return;
          for (const job of jobs) {
            const { id } = job.metadata;
            // The queue let go of it since the page was read.
            if (heardOf.has(id) && !held.has(id)) continue;
            heardOf.add(id);
            take(job);
          }
          if (next !== undefined) {
            show();
            ask(heardOf, next);
            return;
          }
          listing = null;
          for (const id of held.keys()) if (!heardOf.has(id)) held.delete(id);
          state$.next({
            jobs: [...held.values()].sort(inOrder),
            isListed: true,
          });
        },
        (error: unknown) => {
          if (listing !== heardOf) return;
          listing = null;
          state$.next({
            ...state$.getValue(),
            failure: error instanceof Error ? error : new Error(String(error)),
          });
          const code = requestFailureCode(error);
          if (RETRY_RULES.follow.retryable({ code }))
            waiting = setTimeout(list, jobStatusPollMs);
        },
      );
  };

  subs.push(
    client.job.announce$.subscribe((announced) => {
      if (announced instanceof Refused) {
        list();
        return;
      }
      const { jobId, job } = announced;
      if (
        job !== undefined &&
        resourceId !== undefined &&
        job.params.resourceId !== resourceId
      )
        return;
      listing?.add(jobId);
      if (job === undefined ? held.delete(jobId) : take(job)) show();
    }),
  );
  // Every opening is one to list at: what was announced before it, or while
  // the stream was down, was not heard.
  let open = false;
  subs.push(
    client.state$.subscribe((state) => {
      const opened = state === 'open' && !open;
      open = state === 'open';
      if (opened) list();
    }),
  );

  return {
    state$: watched(state$),
    dispose() {
      giveUpListing();
      for (const sub of subs) sub.unsubscribe();
      state$.complete();
    },
  };
}
