import type {
  ResourceId,
  AnnotationId,
  ConversationId,
  Motivation,
  EventBus,
  EventMap,
  Instrument,
  MarkJobParams,
  ClientTiming,
  Bus,
  ITransport,
  components,
  MarkJobCompleteCommand,
} from '@xynolog/core';
import { isMarkJobResult, isReportedJobResult } from '@xynolog/core';
import type { DelegationObservable } from '../awaitable';
import { doneWith } from '../instrument';
import { delegated, type DelegatedVerb } from './delegation';
import { signal } from './signal';
import type { MarkNamespace } from './surface';

/** A `mark` job's completion, as its follower hears or learns it. */
const MARK: DelegatedVerb<MarkJobCompleteCommand> = {
  jobType: 'mark',
  heard: (frame) => (frame.jobType === 'mark' ? frame : undefined),
  learned: ({ metadata, params, result }) => {
    if (metadata.type !== 'mark') return undefined;
    const completion = {
      jobId: metadata.id,
      jobType: metadata.type,
      resourceId: params.resourceId,
    };
    // A job completed without a result is stored with an empty one; the
    // job:complete this stands for carried none.
    if (!isReportedJobResult(result)) return completion;
    return isMarkJobResult(result) ? { ...completion, result } : undefined;
  },
};

export class Mark implements MarkNamespace {
  constructor(
    private readonly transport: ITransport,
    private readonly wire: Bus,
    private readonly bus: EventBus,
    /** What a job's follower keeps. */
    private readonly timing: ClientTiming,
  ) {}

  async annotation(
    input: components['schemas']['CreateAnnotationRequest'],
    instrument?: Instrument[],
  ): Promise<components['schemas']['MarkCreateOkResponse']> {
    // The wire schema (`MarkCreateRequest`) carries `resourceId` separately
    // for routing — we derive it from `input.target.source`, which is the
    // same value semantically.
    const resourceId = input.target.source;
    return (
      await this.wire.request('mark:create-request', {
        resourceId,
        request: input,
        ...doneWith(instrument),
      })
    ).response;
  }

  async delete(
    resourceId: ResourceId,
    annotationId: AnnotationId,
    instrument?: Instrument[],
  ): Promise<void> {
    // Confirmed write (matches `annotation()` above): await the
    // correlation-keyed reply and REJECT on failure, rather than fire-and-forget
    // an emit whose mark:delete-failed nobody awaits.
    await this.wire.request('mark:delete', {
      annotationId,
      resourceId,
      ...doneWith(instrument),
    });
  }

  async archive(
    resourceId: ResourceId,
    instrument?: Instrument[],
  ): Promise<void> {
    // Confirmed write: await the correlation-keyed reply and REJECT on failure,
    // rather than fire-and-forget an emit whose failure has nowhere to go.
    await this.wire.request('mark:archive', {
      resourceId,
      ...doneWith(instrument),
    });
  }

  async unarchive(
    resourceId: ResourceId,
    instrument?: Instrument[],
  ): Promise<void> {
    await this.wire.request('mark:unarchive', {
      resourceId,
      ...doneWith(instrument),
    });
  }

  /**
   * Replace a resource's own entity-type classification. The Archivist diffs
   * `current` vs `updated` and folds the changes into `resource.entityTypes`
   * (mark:entity-tag-added/-removed → Weaver), so the change surfaces in
   * `browse.resources({ entityType })` and `getResourceEntityTypes`. A
   * **replace/diff** operation: pass the resource's current types as `current`,
   * the desired full set as `updated`.
   *
   * Confirmed write (like `delete`/`archive`): awaits the correlation-keyed
   * reply and REJECTS on failure rather than fire-and-forget an emit whose
   * failure has nowhere to go.
   */
  async updateEntityTypes(
    resourceId: ResourceId,
    current: string[],
    updated: string[],
    instrument?: Instrument[],
  ): Promise<void> {
    await this.wire.request('mark:update-entity-types', {
      resourceId,
      currentEntityTypes: current,
      updatedEntityTypes: updated,
      ...doneWith(instrument),
    });
  }

  /**
   * Name a conversation, in place of what it is called when nobody has named
   * it. A confirmed write: it rejects when the conversation was not named.
   */
  async nameConversation(
    conversationId: ConversationId,
    name: string,
    instrument?: Instrument[],
  ): Promise<void> {
    await this.wire.request('mark:name-conversation', {
      conversationId,
      name,
      ...doneWith(instrument),
    });
  }

  delegate(
    resourceId: ResourceId,
    params: MarkJobParams,
  ): DelegationObservable<MarkJobCompleteCommand> {
    return delegated(
      this.transport,
      this.wire,
      this.bus,
      this.timing,
      { jobType: 'mark', resourceId, params },
      MARK,
    );
  }

  request(
    source: ResourceId,
    selector: components['schemas']['MarkRequestedEvent']['selector'],
    motivation: Motivation,
  ): void {
    // Local emit: mark-state-unit subscribes via the local bus and routes by
    // `source` — resource-first, like every other mark.* method.
    signal(this.bus, 'mark:requested', { source, selector, motivation });
  }

  submit(input: components['schemas']['MarkSubmitEvent']): void {
    signal(this.bus, 'mark:submit', input);
  }

  reportDeleteError(input: EventMap['mark:delete-error']): void {
    // Local emit: the client-local, resource-stamped UI notice for a delete
    // that failed at the caller that awaited it (the viewer, which may be
    // embedded with no state unit mounted); useOutcomeToasts subscribes and
    // surfaces it. Distinct from the mark:delete-failed wire reply, which is
    // Bus.request plumbing.
    signal(this.bus, 'mark:delete-error', input);
  }
}
