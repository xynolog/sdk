/**
 * Which workers a client's program runs, said to the queue (WORKER-CONTRACT
 * § Saying who works here).
 *
 * A client says one list, of every worker it was given, and its answer says
 * what the account's workers hold. The list is the client's to say, and no
 * worker says one of its own. One list is unanswered at a time, and whatever
 * asks for another meanwhile has one more said, as things are by then.
 */

import type { Subscription } from 'rxjs';
import { uuidV4 } from '@xynolog/core';
import type {
  Bus,
  BusPrimitive,
  ClaimRefusal,
  ConnectionState,
  JobHeld,
  JobRegisterWorkersCommand,
  JobWorkerId,
} from '@xynolog/core';
import { beginTrace, withoutTrace } from '@xynolog/observability';
import { End, follows, is, jobError, refusalOf } from './ending';
import type { At, Own } from './worker';

/** The error of an attempt that an earlier run of the program left behind. */
const ENDED_UNSAID =
  'The program that was doing this job ended without saying how it went.';

const NEVER = new AbortController().signal;

/** What the account's workers hold, by a list's answer; `null` where it got none. */
type ListAnswer = JobHeld[] | null;

/** A worker the client was given. */
interface Member {
  readonly own: Own;
  /**
   * `takes` jobs here; `stopped`, and listed as one that takes none now; or
   * `elsewhere`: given to another client, which lists it.
   */
  standing: 'takes' | 'stopped' | 'elsewhere';
  /** Its claims, until they end. */
  at: At | null;
  /** The stop that waits for the next list's answer. */
  stop: ((answer: ListAnswer) => void) | null;
}

/** A list as it is said. */
interface Said {
  readonly command: JobRegisterWorkersCommand;
  /** How long it waits for its answer. */
  readonly within: number;
  /** Whether it lists a worker that takes jobs. */
  readonly takes: boolean;
  readonly stops: ((answer: ListAnswer) => void)[];
}

/** The workers a client was given. */
export class Roster {
  /** The client's own id, made with it. */
  readonly #client = uuidV4();
  /** How many lists have been said. */
  #number = 0;
  #members: Member[] = [];
  /** The connection, watched while a worker's claims are to be said a list for. */
  #watch: Subscription | null = null;
  #state: ConnectionState | null = null;

  /** Whether a list is to be said. */
  #asked = false;
  /** Whether one is unanswered. */
  #saying = false;
  #again: ReturnType<typeof setTimeout> | undefined;
  /** Whether the last list was answered, and its workers are still to be told. */
  #answered = false;
  /** The attempts of an earlier run on the lists whose workers are still to be told, and how many of them are being ended. */
  readonly #leftBehind = new Set<string>();
  #ending = 0;

  /** `jobAskAgainMs`: how long after a request that failed it is made again. */
  constructor(
    readonly bus: BusPrimitive,
    readonly wire: Bus,
    readonly askAgainMs: number,
  ) {}

  /** Have a list said, or one more when one is unanswered. */
  ask(): void {
    this.#asked = true;
    this.#turn();
  }

  /** The worker `own` takes jobs here, by the claims `at`, which are told what becomes of each list from now on. */
  join(own: Own, at: At): void {
    this.#members = [
      ...this.#members.filter((member) => member.own !== own),
      { own, standing: 'takes', at, stop: null },
    ];
    this.#asked = true;
    // The present state is given at once, as a change to it, which asks too.
    if (this.#watch === null) this.#begin();
    else this.#turn();
  }

  /**
   * The worker of the claims `at` takes no more jobs: a list says so at once.
   * Resolves to what the account's workers hold by its answer, or to `null`
   * where it got none.
   */
  stop(at: At): Promise<ListAnswer> {
    return new Promise((resolve) => {
      const member = this.#memberOf(at);
      if (member === undefined) {
        resolve(null);
        return;
      }
      member.standing = 'stopped';
      member.stop = resolve;
      this.ask();
    });
  }

  /**
   * The claims `at` have ended: they are told nothing more. A worker that went
   * to another client is on this one's list no more, of which nothing is said.
   */
  leave(at: At): void {
    const member = this.#memberOf(at);
    if (member !== undefined) {
      if (member.own.at !== null && member.own.at !== at)
        member.standing = 'elsewhere';
      member.at = null;
    }
    this.#turn();
  }

  #memberOf(at: At): Member | undefined {
    return this.#members.find((member) => member.at === at);
  }

  #tell(tell: (at: At) => void): void {
    for (const { at } of this.#members) if (at !== null) tell(at);
  }

  #begin(): void {
    // A state that is given as the watch begins is given before `#watch` is set.
    const watch = this.bus.state$.subscribe({
      next: (state) => this.#connection(state),
      complete: () => this.#close(),
    });
    if (this.#state === 'closed') watch.unsubscribe();
    else this.#watch = watch;
    this.#turn();
  }

  #connection(state: ConnectionState): void {
    const first = this.#state === null;
    this.#state = state;
    if (state === 'closed') {
      this.#close();
      return;
    }
    if (!first) {
      // Each `open` read here is an opening: the state has changed since.
      this.#answered = false;
      this.#asked = true;
      this.#tell((at) => at.dropped());
    }
    this.#turn();
  }

  /** Say what there is to say. */
  #turn(): void {
    if (this.#watch === null) return;
    if (this.#answered && this.#ending === 0) {
      this.#answered = false;
      this.#leftBehind.clear();
      // One that comes after it is as things are by then, and is told when it
      // is answered.
      if (!this.#asked) this.#tell((at) => at.listed());
    }
    const next = this.#saying ? null : this.#next();
    if (next !== null) void this.#say(next);
    // No worker's claims are left to say a list for. A worker given later has
    // the connection watched again.
    if (
      !this.#saying &&
      this.#ending === 0 &&
      this.#members.every((member) => member.at === null)
    )
      this.#rest();
  }

  /**
   * The list to be said now, if any. One waits for the stream to be open,
   * unless a worker is stopping: that is said at once, or not at all.
   */
  #next(): Said | null {
    const claiming = this.#members.flatMap(({ at }) =>
      at === null ? [] : [at],
    );
    const stops = this.#members.flatMap(({ stop }) =>
      stop === null ? [] : [stop],
    );
    if (
      !this.#asked ||
      claiming.length === 0 ||
      !(this.#state === 'open' || stops.length > 0)
    )
      return null;
    this.#asked = false;
    this.#number += 1;
    for (const member of this.#members) member.stop = null;
    const workers = this.#members
      .filter(({ standing }) => standing !== 'elsewhere')
      .map(({ own, standing }) => own.listed(standing === 'takes'));
    return {
      command: { client: this.#client, number: this.#number, workers },
      within: Math.max(
        ...claiming.map(({ timing }) => timing.jobClaimTimeoutMs),
      ),
      takes: workers.some(({ id }) => id !== undefined),
      stops,
    };
  }

  async #say({ command, within, takes, stops }: Said): Promise<void> {
    this.#saying = true;
    clearTimeout(this.#again);
    this.#answered = false;
    try {
      // In no trace: who works here is nobody's job.
      const { response } = await withoutTrace(() =>
        this.wire.request('job:register-workers', command, within),
      );
      this.#saying = false;
      for (const stop of stops) stop(response.held);
      for (const left of response.held)
        if (!this.#given(left.worker)) this.#endLeftBehind(left, within);
      // An answer that comes after the stream dropped again releases nobody:
      // the next list does.
      this.#answered = this.#state === 'open';
    } catch (failure) {
      this.#saying = false;
      for (const stop of stops) stop(null);
      // The client closes, which its claims see for themselves. A list said
      // for a stop alone is said once, and nobody is told of its failure.
      if (takes && !is(failure, 'bus.closed')) {
        if (follows(failure))
          this.#again = setTimeout(() => this.ask(), this.askAgainMs);
        const refusal: ClaimRefusal = refusalOf(failure);
        this.#tell((at) => at.notListed(refusal));
      }
    }
    this.#turn();
  }

  /** Whether the client was ever given the worker `id`. */
  #given(id: JobWorkerId): boolean {
    return this.#members.some(({ own }) => own.id === id);
  }

  /**
   * End an attempt an earlier run of the program left behind. How it was
   * answered is nobody's to act on: the attempt is over, or the next list
   * shows it again.
   */
  #endLeftBehind({ jobId, attempt }: JobHeld, within: number): void {
    const which = `${jobId} ${attempt}`;
    if (this.#leftBehind.has(which)) return;
    this.#leftBehind.add(which);
    this.#ending += 1;
    const end = new End(
      {
        jobId,
        attempt,
        outcome: 'failed',
        error: jobError(ENDED_UNSAID),
        failureClass: 'transient',
      },
      beginTrace(),
    );
    const waits = { answer: within, again: this.askAgainMs };
    void end.say(this.wire, waits, NEVER, NEVER).then(() => {
      this.#ending -= 1;
      this.#turn();
    });
  }

  /** The client's stream has ended, and with it each worker's claims. */
  #close(): void {
    this.#rest();
    this.#state = 'closed';
    const members = this.#members;
    for (const { stop } of members) stop?.(null);
    const claiming = members.flatMap(({ at }) => (at === null ? [] : [at]));
    for (const member of members) {
      member.stop = null;
      member.at = null;
    }
    for (const at of claiming) at.closed();
  }

  #rest(): void {
    clearTimeout(this.#again);
    this.#watch?.unsubscribe();
    this.#watch = null;
    this.#state = null;
  }
}
