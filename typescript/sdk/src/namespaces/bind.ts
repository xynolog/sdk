import type {
  ResourceId,
  AnnotationId,
  Bus,
  EventBus,
  EventMap,
  Instrument,
  components,
} from '@xynolog/core';
import { doneWith } from '../instrument';
import { signal } from './signal';
import type { BindNamespace } from './surface';

export class Bind implements BindNamespace {
  constructor(
    private readonly wire: Bus,
    private readonly bus: EventBus,
  ) {}

  async body(
    resourceId: ResourceId,
    annotationId: AnnotationId,
    operations: components['schemas']['BindBodyOperation'][],
    instrument?: Instrument[],
  ): Promise<void> {
    // Confirmed write: the bind handler forwards to mark:update-body, matches the
    // persisted outcome by correlationId, and replies on bind:body-updated /
    // bind:body-update-failed. Bus.request awaits that real outcome and REJECTS
    // on failure — it is not an optimistic fire-and-forget ack. Bus.request
    // mints the correlationId.
    await this.wire.request('bind:update-body', {
      annotationId,
      resourceId,
      operations,
      ...doneWith(instrument),
    });
  }

  initiate(input: EventMap['bind:initiate']): void {
    // Local emit: resource-viewer-page-state-unit subscribes via the local bus.
    signal(this.bus, 'bind:initiate', input);
  }

  reportBodyError(input: EventMap['bind:body-error']): void {
    // Local emit: the client-local, resource-stamped UI notification for a
    // bind failure caught by a caller with no toast surface (ReferenceEntry's
    // unlink); useOutcomeToasts subscribes and surfaces it. Distinct from the
    // bind:body-update-failed wire reply, which is Bus.request plumbing.
    signal(this.bus, 'bind:body-error', input);
  }
}
