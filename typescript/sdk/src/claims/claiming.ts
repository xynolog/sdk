/** One worker's claiming at one client: the loop behind `job.claim`. */

import type { Subscriber, Subscription } from 'rxjs';
import {
  BusRequestError,
  JOB_TYPES,
  KeptForFirstReader,
  Refused,
  asDeclared,
  isObject,
  isString,
  jobMatchesFilter,
} from '@xynolog/core';
import type {
  Bus,
  BusPrimitive,
  ClaimRefusal,
  EventMap,
  FilterableJob,
  Frame,
  HeldJobStall,
  JobClaimReply,
  JobHeld,
  JobType,
  TraceCarrier,
} from '@xynolog/core';
import {
  beginTrace,
  continuedTrace,
  withTraceparent,
  withoutTrace,
} from '@xynolog/observability';
import { JOB_CLAIM_CHANNELS } from '../worker-channels';
import { follows, is, pause, refusalOf } from './ending';
import { giveBack, held, type HeldJob, type Holding } from './held';
import type { Roster } from './roster';
import type { At, ClaimTiming, Own } from './worker';

const isJobType = (value: unknown): value is JobType =>
  JOB_TYPES.some((jobType) => jobType === value);

/**
 * A job as a filter is compared with it, read from an announcement as it
 * came. None for one whose type or parameters cannot be read: no filter
 * matches it.
 */
function described(job: Record<string, unknown>): FilterableJob | null {
  const { metadata, params } = job;
  return isObject(metadata) && isJobType(metadata['type']) && isObject(params)
    ? { jobType: metadata['type'], params }
    : null;
}

/** A job that a reply handed over while a claim was in flight: the trace the reply arrived in, and what was announced of the job since. */
interface HandedOver {
  readonly trace: TraceCarrier;
  readonly announced: Frame<EventMap['job:announce'] | Refused>[];
}

/**
 * One worker's claiming at one client, from the first read of its claims until
 * it stops, or its client's stream has ended. Whatever happens changes what is
 * known here, and then `#turn` begins what that asks for.
 */
export class Claiming implements At {
  readonly refused = new KeptForFirstReader<ClaimRefusal>();
  readonly stalled = new KeptForFirstReader<HeldJobStall>();

  readonly #own: Own;
  #reader: Subscriber<HeldJob> | null = null;
  #subscriptions: Subscription[] = [];
  #stallCheck: ReturnType<typeof setInterval> | undefined;

  /** Whether the client's list was ever answered, and whether it is now: a drop takes it back. */
  #known = false;
  #listed = false;
  /** Whether the worker takes jobs. */
  #takes = true;
  /** Whether an idle moment has asked for a claim. While one is in flight it earns one more. */
  #want = false;
  /** The claim in flight, abandoned by its abort. */
  #claim: AbortController | null = null;
  #claimAgain: ReturnType<typeof setTimeout> | undefined;
  /** Whether the client says its list again because the queue did not know the worker, and whether the claim in flight is the first after that. */
  #unknown = false;
  #firstSince = false;
  /**
   * The jobs handed over during the claim in flight, by id. A frame is
   * delivered inside the span of its arrival, and the claim's answer is read
   * after it, outside that span: so the trace is kept here, at the delivery.
   * What is announced of the job between the two is kept with it. By the job,
   * because every worker's reply reaches a stream that names the channel, and
   * a job is claimed by one.
   */
  readonly #handedOver = new Map<string, HandedOver>();

  /** Whether the end of the attempt in hand is being said, and whether it went unanswered: it is then the worker's to say at its next client. */
  #ending = false;
  #unanswered = false;

  /** Whether the job held may have changed unheard since it was last asked for. What an earlier client missed of one in hand is not known. */
  #missed = true;
  /** The asking in flight, abandoned by its abort. */
  #asking: AbortController | null = null;
  #askAgain: ReturnType<typeof setTimeout> | undefined;

  /** Aborted once the worker stops: an end is said once more, and no longer. */
  readonly #stopping = new AbortController();
  /** Since the worker takes no more: whether what its client's last list shows it to hold is waited for, and how many attempts nobody here has are being given back. */
  #lastList = false;
  #givingBack = 0;

  /** Aborted once these claims are over. */
  readonly #done = new AbortController();
  /** Aborted once the worker stopped, or its client closed, and not where it was given to another. */
  readonly #over = new AbortController();
  readonly over: AbortSignal = this.#over.signal;

  constructor(
    own: Own,
    readonly roster: Roster,
    readonly timing: ClaimTiming,
  ) {
    this.#own = own;
  }

  get bus(): BusPrimitive {
    return this.roster.bus;
  }

  get wire(): Bus {
    return this.roster.wire;
  }

  /** Begin the claiming, once, for `reader`. */
  read(reader: Subscriber<HeldJob>): () => void {
    if (this.#reader !== null || this.#isDone) {
      reader.error(
        new Error(
          "A worker's claims are read once: these are being read already, or have ended",
        ),
      );
      return () => {};
    }
    this.#reader = reader;
    // A worker on a stream that does not name these would never be answered,
    // woken or told of a stop, with nothing to show for it.
    const unnamed = JOB_CLAIM_CHANNELS.filter(
      (channel) => !this.bus.isSubscribed(channel),
    );
    if (unnamed.length > 0) {
      reader.error(
        new BusRequestError(
          `This transport's stream does not name ${unnamed.join(', ')}: a worker on it would never be answered, woken or told of a stop. Give the transport JOB_CLAIM_CHANNELS.`,
          'bus.unsubscribed',
          { channels: unnamed },
        ),
      );
      this.#finish();
      return () => {};
    }
    this.#own.attach(this);
    this.#subscriptions = [
      this.bus.frames('job:claimed').subscribe((frame) => this.#arrived(frame)),
      this.bus
        .frames('job:announce')
        .subscribe((frame) => this.#announced(frame)),
    ];
    this.#stallCheck = setInterval(
      () => this.#lookForStall(),
      this.timing.heldJobStallCheckMs,
    );
    this.roster.join(this.#own, this);
    return () => this.#takeNoMore(false);
  }

  /**
   * Take no more jobs, and let go of the one in hand. Resolves once what the
   * client's list shows the worker to hold is given back, and an end that is
   * being said is answered, or each has waited as long as a claim does.
   */
  async stop(): Promise<void> {
    if (this.#reader === null) this.#finish();
    else this.#takeNoMore(true);
    await new Promise<void>((resolve) => {
      if (this.#isDone) resolve();
      else
        this.#done.signal.addEventListener('abort', () => resolve(), {
          once: true,
        });
    });
  }

  get #isDone(): boolean {
    return this.#done.signal.aborted;
  }

  // ── What its client tells it ─────────────────────────────────────────────

  dropped(): void {
    this.#listed = false;
    this.#missed = true;
    this.#turn();
  }

  listed(): void {
    this.#known = true;
    this.#listed = true;
    this.#want = true;
    this.#turn();
  }

  notListed(refusal: ClaimRefusal): void {
    if (this.#takes) this.refused.say(refusal);
  }

  closed(): void {
    this.#finish();
  }

  displaced(): void {
    this.#finish();
  }

  ended(): void {
    this.#turn();
  }

  // ── The loop ─────────────────────────────────────────────────────────────

  /**
   * Begin what is asked for: the end of the attempt in hand said, the job's
   * status asked for, or a claim made. Finished, once the worker takes no more
   * and has nothing left to say here.
   */
  #turn(): void {
    if (this.#isDone) return;
    const holding = this.#own.held;
    if (holding === null) {
      if (this.#takes && this.#listed && this.#want && this.#claim === null)
        void this.#claimOnce();
    } else if (holding.settled) {
      this.#stopAsking();
      if (this.#known && !this.#unanswered && !this.#ending)
        void this.#sayEnd(holding);
    } else if (this.#listed && this.#missed && this.#asking === null)
      void this.#ask(holding);
    if (this.#hasFinished()) this.#finish();
  }

  #hasFinished(): boolean {
    if (this.#takes || this.#lastList || this.#givingBack > 0) return false;
    // An attempt that could not be ended as it stopped is the worker's still.
    return (
      this.#own.held === null ||
      (this.#stopping.signal.aborted && !this.#ending)
    );
  }

  /**
   * Ask once. A claim names its worker, never a job. A reply with a fault as
   * its schema's (no job id, no attempt, no parameters) is refused by the
   * request, and never run (WORKER-CONTRACT C9).
   */
  async #claimOnce(): Promise<void> {
    const claim = new AbortController();
    this.#claim = claim;
    this.#want = false;
    clearTimeout(this.#claimAgain);
    this.#firstSince = this.#unknown;
    this.#unknown = false;
    this.#handedOver.clear();
    let reply: JobClaimReply;
    try {
      // In no trace: the claim, and the reading of its answer.
      reply = (
        await withoutTrace(() =>
          this.wire.request(
            'job:claim',
            { worker: this.#own.id },
            this.timing.jobClaimTimeoutMs,
            claim.signal,
          ),
        )
      ).response;
    } catch (failure) {
      if (this.#claim !== claim) return;
      this.#claim = null;
      this.#notClaimed(failure);
      this.#turn();
      return;
    }
    if (this.#claim !== claim) return;
    this.#claim = null;
    this.#claimed(reply);
    this.#turn();
  }

  #notClaimed(failure: unknown): void {
    if (is(failure, 'bus.none-pending')) return;
    if (is(failure, 'bus.not-registered') && !this.#firstSince) {
      this.#unknown = true;
      this.#listed = false;
      this.roster.ask();
      return;
    }
    if (follows(failure))
      this.#claimAgain = setTimeout(() => {
        this.#want = true;
        this.#turn();
      }, this.roster.askAgainMs);
    this.refused.say(refusalOf(failure));
  }

  #claimed(reply: JobClaimReply): void {
    const { id } = reply.job.metadata;
    // A frame reaches every reader as it is delivered, the arrivals among
    // them, and the request resolves after.
    const handedOver = this.#handedOver.get(id);
    if (handedOver === undefined)
      throw new Error(
        `the reply that carries job ${id} was never seen to arrive: every job:claimed is read before the claim's request resolves`,
      );
    this.#handedOver.clear();
    // What was said of the job while the stream was down is not known.
    this.#missed = !this.#listed;
    const { holding, job } = held(this.#own, reply, handedOver.trace);
    this.#own.hold(holding);
    for (const frame of handedOver.announced) this.#follow(holding, frame);
    // In the trace its reply arrived in.
    if (job !== null) withTraceparent(job.trace, () => this.#reader?.next(job));
  }

  #arrived({
    payload: reply,
    trace,
  }: Frame<EventMap['job:claimed'] | Refused>): void {
    // A reply that names no job is refused where the claim's answer is read (C9).
    if (this.#claim === null || reply instanceof Refused) return;
    const response: unknown = reply.response;
    const job = isObject(response) ? response['job'] : undefined;
    const metadata = isObject(job) ? job['metadata'] : undefined;
    if (isObject(metadata) && isString(metadata['id']))
      this.#handedOver.set(metadata['id'], {
        trace: trace === undefined ? beginTrace() : continuedTrace(trace),
        announced: [],
      });
  }

  async #sayEnd(holding: Holding): Promise<void> {
    const { end } = holding;
    if (end === null) return;
    this.#ending = true;
    const ended = await end.say(
      this.wire,
      {
        answer: this.timing.jobClaimTimeoutMs,
        again: this.roster.askAgainMs,
      },
      this.#stopping.signal,
      this.#done.signal,
    );
    if (this.#isDone) return;
    this.#ending = false;
    if (ended === null) this.#unanswered = true;
    else {
      const accepted = 'reply' in ended && ended.reply.accepted;
      this.#own.finished(holding.completes && accepted);
      holding.answered(ended);
      this.#want = true;
    }
    this.#turn();
  }

  /** Ask how the job held stands, in its trace, as every message of the job is (T1). */
  async #ask(holding: Holding): Promise<void> {
    const asking = new AbortController();
    this.#asking = asking;
    this.#missed = false;
    clearTimeout(this.#askAgain);
    try {
      const { response } = await withoutTrace(() =>
        this.wire.request(
          'job:status-requested',
          { jobId: holding.record.jobId },
          undefined,
          asking.signal,
          holding.trace,
        ),
      );
      if (this.#asking !== asking) return;
      this.#asking = null;
      holding.stands(response);
    } catch (failure) {
      if (this.#asking !== asking) return;
      this.#asking = null;
      if (is(failure, 'bus.not-found')) holding.signal();
      else if (follows(failure))
        this.#askAgain = setTimeout(() => {
          this.#missed = true;
          this.#turn();
        }, this.roster.askAgainMs);
    }
    this.#turn();
  }

  #stopAsking(): void {
    clearTimeout(this.#askAgain);
    const asking = this.#asking;
    this.#asking = null;
    asking?.abort();
  }

  /**
   * An announcement. It wakes an idle worker when it is of a job that waits
   * and that the worker takes, or of one it is said to hold and does not. It
   * is compared as it came, and not as this SDK types it: the comparison of a
   * job with a filter knows no field by name.
   */
  #announced(frame: Frame<EventMap['job:announce'] | Refused>): void {
    const { payload } = frame;
    const holding = this.#own.held;
    if (payload instanceof Refused) {
      // It was received all the same, and may have been of any job.
      this.#own.heard();
      if (holding !== null) this.#follow(holding, frame);
      else {
        for (const { announced } of this.#handedOver.values())
          announced.push(frame);
        this.#want = true;
      }
      this.#turn();
      return;
    }
    const job: unknown = payload.job;
    const waits = isObject(job) && job['status'] === 'pending';
    if (waits) this.#own.heard();
    if (holding !== null) this.#follow(holding, frame);
    else {
      this.#handedOver.get(payload.jobId)?.announced.push(frame);
      if (isObject(job) && this.#wakes(job, waits)) this.#want = true;
    }
    this.#turn();
  }

  #wakes(job: Record<string, unknown>, waits: boolean): boolean {
    // The answer to its claim was lost.
    if (!waits)
      return job['status'] === 'running' && job['worker'] === this.#own.id;
    const asked = described(job);
    return (
      asked !== null &&
      this.#own.accepts.some((filter) => jobMatchesFilter(filter, asked))
    );
  }

  /** What an announcement says of the job held, if it is of that job. One refused may have been. */
  #follow(
    holding: Holding,
    frame: Frame<EventMap['job:announce'] | Refused>,
  ): void {
    const { payload } = frame;
    if (!(payload instanceof Refused) && payload.jobId !== holding.record.jobId)
      return;
    const announced = asDeclared('job:announce', payload, frame);
    if (announced instanceof Refused) this.#missed = true;
    else if (announced.job === undefined) holding.signal();
    else holding.stands(announced.job);
  }

  #lookForStall(): void {
    const stall = this.#own.stalled(this.timing.heldJobStallMs);
    if (stall !== null) this.stalled.say(stall);
  }

  // ── Its end ──────────────────────────────────────────────────────────────

  /**
   * The worker's code wants no more jobs. Its client says so, and what the
   * answer shows the worker to hold is let go of. But a job its code goes on
   * with is left to it, unless the worker `stops`.
   */
  #takeNoMore(stops: boolean): void {
    if (this.#isDone) return;
    if (this.#takes) {
      this.#takes = false;
      // What the claim in flight is given, the list's answer shows.
      clearTimeout(this.#claimAgain);
      const claim = this.#claim;
      this.#claim = null;
      claim?.abort();
    } else if (!stops || this.#stopping.signal.aborted) return;
    if (stops) this.#stopping.abort();
    if (!this.#lastList) void this.#hearLastList();
    this.#turn();
  }

  async #hearLastList(): Promise<void> {
    this.#lastList = true;
    const inHand = this.#own.held;
    const heard = new AbortController();
    const answer = await Promise.race([
      this.roster.stop(this),
      pause(
        this.timing.jobClaimTimeoutMs,
        AbortSignal.any([heard.signal, this.#done.signal]),
      ).then(() => null),
    ]);
    heard.abort();
    if (this.#isDone) return;
    this.#lastList = false;
    if (answer !== null) this.#known = true;
    else if (this.#stopping.signal.aborted) this.#unanswered = true;
    for (const job of answer ?? [])
      if (job.worker === this.#own.id) this.#letGoOf(job, inHand);
    this.#turn();
  }

  /** `inHand` is the attempt that was in hand as the list was asked for. It may have been ended since, and is then let go of already. */
  #letGoOf({ jobId, attempt }: JobHeld, inHand: Holding | null): void {
    if (inHand?.isOf(jobId, attempt)) {
      if (this.#stopping.signal.aborted) inHand.release();
      return;
    }
    this.#givingBack += 1;
    void giveBack(
      this.wire,
      this.timing.jobClaimTimeoutMs,
      jobId,
      attempt,
    ).then(() => {
      this.#givingBack -= 1;
      this.#turn();
    });
  }

  /**
   * The claims are over: the worker stopped, or was given to another client,
   * or its client closed.
   */
  #finish(): void {
    if (this.#isDone) return;
    for (const subscription of this.#subscriptions) subscription.unsubscribe();
    clearInterval(this.#stallCheck);
    clearTimeout(this.#claimAgain);
    const claim = this.#claim;
    this.#claim = null;
    claim?.abort();
    this.#stopAsking();
    this.#done.abort();
    if (this.#own.at === this) {
      this.#over.abort(
        new BusRequestError(
          'The worker stopped while mark:commit waited for the record',
          'bus.closed',
        ),
      );
      this.#own.detach();
    }
    this.roster.leave(this);
    this.refused.end();
    this.stalled.end();
    this.#reader?.complete();
  }
}
