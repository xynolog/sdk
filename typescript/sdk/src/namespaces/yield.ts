import type {
  AnchoredTextJobParams,
  ResourceId,
  EventBus,
  GenerationJobParams,
  ClientTiming,
  CloneResourceWithTokenResponse,
  YieldJobCompleteCommand,
} from '@xynolog/core';
import {
  cloneFormat,
  getPrimaryRepresentation,
  lengthOf,
  sourcesOf,
} from '@xynolog/core';

import type { Bus, IContentTransport, ITransport } from '@xynolog/core';
import { isReportedJobResult, isYieldJobResult } from '@xynolog/core';
import { UploadObservable, type DelegationObservable } from '../awaitable';
import { doneWith } from '../instrument';
import { delegated, type DelegatedVerb } from './delegation';
import { deriveStallDeadlineMs } from './generation-stall';
import { signal } from './signal';
import type { YieldNamespace } from './surface';

import type {
  AddRepresentationResponse,
  ConversationId,
  CreateFromTokenOptions,
  CreateResourceResponse,
  Instrument,
  PutAnchoredTextRequest,
  PutBinaryOptions,
  PutBinaryRequest,
  PutGivenTextRequest,
  PutMessageRequest,
  PutRepresentationRequest,
  ResourceDescriptor,
  RunId,
  TurnId,
} from '@xynolog/core';

/** A `yield` job's completion, as its follower hears or learns it. */
const YIELD: DelegatedVerb<YieldJobCompleteCommand> = {
  jobType: 'yield',
  heard: (frame) => (frame.jobType === 'yield' ? frame : undefined),
  learned: ({ metadata, params, result }) => {
    if (metadata.type !== 'yield') return undefined;
    const completion = {
      jobId: metadata.id,
      jobType: metadata.type,
      resourceId: params.resourceId,
    };
    // A job completed without a result is stored with an empty one; the
    // job:complete this stands for carried none.
    if (!isReportedJobResult(result)) return completion;
    return isYieldJobResult(result) ? { ...completion, result } : undefined;
  },
};

/**
 * An upload that `send` sends, of `totalBytes` where its sources state how
 * many. Its last event names the resource its answer is about, which
 * `resourceOf` says; the answer itself goes to whoever awaits the upload.
 */
function uploading<T>(
  totalBytes: number | undefined,
  send: (options: PutBinaryOptions) => Promise<T>,
  resourceOf: (answer: T) => ResourceId,
): UploadObservable<T> {
  return new UploadObservable((subscriber, answered) => {
    // `started` fires synchronously so subscribers can render an upload-
    // in-progress indicator before any I/O begins.
    subscriber.next(
      totalBytes === undefined
        ? { phase: 'started' }
        : { phase: 'started', totalBytes },
    );
    let cancelled = false;
    const abortController = new AbortController();
    send({
      // Byte-progress hook: the transport calls it as the files' bytes are
      // sent.
      onProgress: (progress) => {
        if (cancelled) return;
        subscriber.next({ phase: 'progress', ...progress });
      },
      signal: abortController.signal,
    })
      .then((answer) => {
        if (cancelled) return;
        answered(answer);
        subscriber.next({
          phase: 'finished',
          resourceId: resourceOf(answer),
        });
        subscriber.complete();
      })
      .catch((err) => {
        if (!cancelled) subscriber.error(err);
      });
    return () => {
      cancelled = true;
      // Cancel the upload when the subscriber unsubscribes: over HTTP its
      // connection is closed. The transport's rejection is the signal's
      // reason, which `cancelled` keeps from the subscriber.
      abortController.abort();
    };
  });
}

export class Yield implements YieldNamespace {
  constructor(
    private readonly transport: ITransport,
    private readonly wire: Bus,
    private readonly bus: EventBus,
    private readonly content: IContentTransport,
    /** What a job's follower keeps. */
    private readonly timing: ClientTiming,
  ) {}

  resource(data: PutBinaryRequest): UploadObservable<CreateResourceResponse> {
    return uploading(
      lengthOf(...sourcesOf(data)),
      (options) => this.content.putBinary(data, options),
      (answer) => answer.resourceId,
    );
  }

  /**
   * Add one more file to a resource, beside its display: the drawing a
   * picture was made from, say. Awaited, it gives the representation as the
   * resource holds it. Of bytes the resource held already that is the
   * representation that holds them, whose `rel` and `storageUri` are its own.
   */
  representation(
    resourceId: ResourceId,
    data: PutRepresentationRequest,
  ): UploadObservable<AddRepresentationResponse> {
    return uploading(
      lengthOf(data.file),
      (options) => this.content.putRepresentation(resourceId, data, options),
      () => resourceId,
    );
  }

  /**
   * Add the anchored text of a file whose bytes are not its text, such as a
   * PDF, to the resource that shows it. `data.contentChecksum` names the bytes
   * it was read from, and `data.replaces` the anchored text of theirs it takes
   * the place of. Awaited, it gives the representation as the resource holds
   * it.
   */
  anchoredText(
    resourceId: ResourceId,
    data: PutAnchoredTextRequest,
  ): UploadObservable<AddRepresentationResponse> {
    return uploading(
      lengthOf(data.file),
      (options) => this.content.putAnchoredText(resourceId, data, options),
      () => resourceId,
    );
  }

  /**
   * Make a message, and add it to a conversation as a turn. The upload
   * begins the conversation when it is its first turn, and ends the run whose
   * answer it is when it states one. The two ids are its name: sent again
   * with the same content, it is the same turn.
   */
  message(
    conversationId: ConversationId,
    turnId: TurnId,
    data: PutMessageRequest,
  ): UploadObservable<CreateResourceResponse> {
    return uploading(
      lengthOf(data.file),
      (options) =>
        this.content.putMessage(conversationId, turnId, data, options),
      (answer) => answer.resourceId,
    );
  }

  /**
   * Add to a conversation, as a turn, a message whose resource exists
   * already: a branch or a fork begins with one that another conversation
   * holds. Confirmed: it rejects when the turn was not recorded.
   */
  async turn(
    conversationId: ConversationId,
    turnId: TurnId,
    resourceId: ResourceId,
    priorTurnId?: TurnId,
    runId?: RunId,
    instrument?: Instrument[],
  ): Promise<void> {
    await this.wire.request('yield:add-turn', {
      conversationId,
      turnId,
      resourceId,
      priorTurnId,
      runId,
      ...doneWith(instrument),
    });
  }

  /**
   * Keep a text a model is given: its instructions, or the definitions of its
   * tools. A text the knowledge base holds already is answered with the
   * resource that has it.
   */
  givenText(
    data: PutGivenTextRequest,
  ): UploadObservable<CreateResourceResponse> {
    return uploading(
      lengthOf(data.file),
      (options) => this.content.putGivenText(data, options),
      (answer) => answer.resourceId,
    );
  }

  /**
   * Grounded generation, delegated as a `yield` job — translate, summarize,
   * answer, synthesize; the role is carried by `params.task`/`params.prompt`
   * (+ `language`, `outputMediaType`). The job names no resource: the focus
   * of `params.context` does, and the dispatcher derives the job's resource
   * from it (a mismatched pair is unrepresentable):
   *
   * - `resource` focus (from `gather.resource`) — the job is about
   *   `focus.resource`; on completion the worker mints a navigable
   *   source→derived reference annotation (provenance).
   * - `annotation` focus (from `gather.annotation`) — the job is about
   *   `focus.sourceResource`, and the worker binds the new resource to
   *   `focus.annotation`.
   *
   * A context without a usable focus throws synchronously — the runtime half
   * of the schema's `required: focus` for values whose type history was
   * severed (wire JSON, storage, casts). Never guesses, never defaults.
   *
   * `stallDeadlineMs` is how long the follower waits in silence before it
   * gives the job up. It is the client's own and is not sent. Unset, it
   * derives from `params.maxTokens` — see `deriveStallDeadlineMs`. On firing,
   * the job is asked to be cancelled and the stream errors with
   * `GenerationStallError`.
   *
   * ⚠️ Cold: do NOT both `.subscribe(...)` and `await` the same instance —
   * that creates the job twice. Use `.run(onNext)` for progress + completion.
   */
  delegate(
    params: GenerationJobParams,
    stallDeadlineMs?: number,
  ): DelegationObservable<YieldJobCompleteCommand> {
    const focus = params.context?.focus;
    const focused =
      focus?.kind === 'resource'
        ? focus.resource
        : focus?.kind === 'annotation'
          ? focus.sourceResource
          : undefined;
    if (typeof focused?.['@id'] !== 'string') {
      throw new Error(
        'yield.delegate: params.context has no usable focus — pass a GatheredContext ' +
          'produced by gather.resource(...) or gather.annotation(...).',
      );
    }
    return delegated(
      this.transport,
      this.wire,
      this.bus,
      this.timing,
      { jobType: 'yield', params },
      YIELD,
      stallDeadlineMs ?? deriveStallDeadlineMs(params.maxTokens),
    );
  }

  /**
   * Ask a worker to read a resource's file for its text, and follow the job.
   * Its result says what became of the text, which is then the resource's
   * anchored text (`browse.resourceAnchoredText`). The follower waits for as
   * long as the job runs: a long scan is read page by page, and says little.
   *
   * ⚠️ Cold, as `delegate` is: each subscription creates the job again.
   */
  delegateAnchoredText(
    resourceId: ResourceId,
    params: AnchoredTextJobParams,
  ): DelegationObservable<YieldJobCompleteCommand> {
    return delegated(
      this.transport,
      this.wire,
      this.bus,
      this.timing,
      { jobType: 'yield', resourceId, params },
      YIELD,
    );
  }

  async cloneToken(
    resourceId: ResourceId,
  ): Promise<CloneResourceWithTokenResponse> {
    return (
      await this.wire.request('yield:clone-token-requested', { resourceId })
    ).response;
  }

  async fromToken(token: string): Promise<ResourceDescriptor> {
    const { response: result } = await this.wire.request(
      'yield:clone-resource-requested',
      { token },
    );
    return result.sourceResource as ResourceDescriptor;
  }

  async createFromToken(
    options: CreateFromTokenOptions,
  ): Promise<{ resourceId: ResourceId }> {
    // The clone's bytes ride the upload path, never the bus: fetch the
    // source, apply the clone-format gate (authorable sources keep their base
    // type, everything else falls back to text/plain), and put the bytes with
    // the token at the place the caller names — the Archivist stores them and
    // routes creation through `yield:clone-create`.
    const source = await this.fromToken(options.token);
    const format = cloneFormat(getPrimaryRepresentation(source)?.mediaType);
    return this.content.putBinary({
      name: options.name,
      file: new Blob([options.content], { type: format }),
      format,
      storageUri: options.storageUri,
      cloneToken: options.token,
      ...doneWith(options.instrument),
      ...(options.archiveOriginal !== undefined
        ? { archiveOriginal: options.archiveOriginal }
        : {}),
    });
  }

  clone(): void {
    signal(this.bus, 'yield:clone', undefined);
  }
}
