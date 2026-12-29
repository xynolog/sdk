import type { Job, JobReply } from '@xynolog/core';
import type { MarkStateUnit, XynologSession } from '@xynolog/sdk';

/**
 * What a delegated job's display does when its one control is pressed: ask for
 * the job to be stopped while it goes on, dismiss it once it is over.
 *
 * Its private fields make the type nominal. An object literal is not one, so
 * `DelegateShell`, which takes nothing else, cannot be composed with
 * callbacks written in place: only {@link delegatedJobControls}, which is
 * given the job, makes one.
 */
class Controls {
  readonly #onCancel: (() => Promise<JobReply>) | undefined;
  readonly #onDismiss: (() => void) | undefined;

  constructor(
    onCancel: (() => Promise<JobReply>) | undefined,
    onDismiss: (() => void) | undefined,
  ) {
    this.#onCancel = onCancel;
    this.#onDismiss = onDismiss;
  }

  /** Resolves with whether the queue took the stop, and the job as it stands; rejects when the request was refused. */
  get onCancel(): (() => Promise<JobReply>) | undefined {
    return this.#onCancel;
  }

  get onDismiss(): (() => void) | undefined {
    return this.#onDismiss;
  }
}

export type DelegatedJobControls = Controls;

/**
 * The controls of the display that follows `job`. With no job yet, because the
 * queue has not answered its creation, or with no session to ask on, there is
 * no cancel and the display shows no control while the job goes on.
 *
 * @emits job:cancel-requested - Ask for the delegated job to be stopped, by its id: one that waits is cancelled at once, and one that somebody holds is cancelled when they stop
 */
export function delegatedJobControls(
  session: XynologSession | null,
  job: Job | null,
  onDismiss: (() => void) | undefined,
): DelegatedJobControls {
  const id = job?.metadata.id;
  const onCancel =
    session && id
      ? () =>
          session.client.job.cancel(id).catch((error: unknown) => {
            console.error(`Failed to cancel job ${id}:`, error);
            throw error;
          })
      : undefined;
  return new Controls(onCancel, onDismiss);
}

/** The controls of a `mark` job's display: its dismiss has the resource's mark unit show the job no more. */
export function markJobControls(
  session: XynologSession | null,
  mark: MarkStateUnit | undefined,
  job: Job | null,
): DelegatedJobControls {
  return delegatedJobControls(session, job, () => mark?.dismissJob());
}
