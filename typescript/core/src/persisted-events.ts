// Generated from protocol/specs/src/bus/registry.json (channels, payloads, operations); do not edit.
// Regenerate: make generate (codegen/lib/bus/typescript.ml)
// Go counterpart: codegen/lib/bus/go.ml → go/bus
//
// Payload schemas themselves live in the OpenAPI components; the registry
// names which one each channel carries, and every payload type here is
// derived from that. Add or change a channel THERE.

/**
 * Persisted Events
 *
 * The event types that get appended to the JSONL event log, each with its
 * payload. The PersistedEvent union derives from this catalog.
 */

import type { components, ResourceId } from './types';
import type { EventBase } from './event-base';

/** Each persisted event type and the payload the registry states it carries. */
type PersistedEventCatalog = {
  'yield:created': components['schemas']['ResourceCreatedPayload'];
  'yield:cloned': components['schemas']['ResourceClonedPayload'];
  'yield:updated': components['schemas']['ResourceUpdatedPayload'];
  'yield:moved': components['schemas']['ResourceMovedPayload'];
  'yield:representation-added': components['schemas']['RepresentationAddedPayload'];
  'yield:representation-removed': components['schemas']['RepresentationRemovedPayload'];
  'yield:turn-added': components['schemas']['TurnAddedPayload'];
  'mark:added': components['schemas']['AnnotationAddedPayload'];
  'mark:removed': components['schemas']['AnnotationRemovedPayload'];
  'mark:body-updated': components['schemas']['AnnotationBodyUpdatedPayload'];
  'mark:entity-tag-added': components['schemas']['EntityTagChangedPayload'];
  'mark:entity-tag-removed': components['schemas']['EntityTagChangedPayload'];
  'mark:archived': components['schemas']['ResourceArchivedPayload'];
  'mark:unarchived': components['schemas']['ResourceUnarchivedPayload'];
  'mark:conversation-named': components['schemas']['ConversationNamedPayload'];
  'frame:entity-type-added': components['schemas']['EntityTypeAddedPayload'];
  'frame:tag-schema-added': components['schemas']['TagSchemaAddedPayload'];
  'principal:profiled': components['schemas']['PrincipalProfiledPayload'];
  'job:assigned': components['schemas']['JobAssignedPayload'];
  'job:cancel-accepted': components['schemas']['JobCancelAcceptedPayload'];
  'job:released': components['schemas']['JobReleasedPayload'];
  'job:completed': components['schemas']['JobCompletedPayload'];
  'job:failed': components['schemas']['JobFailedPayload'];
  'job:cancelled': components['schemas']['JobCancelledPayload'];
  'conversation:run-started': components['schemas']['RunStartedPayload'];
  'conversation:tools-called': components['schemas']['ToolsCalledPayload'];
  'conversation:tool-returned': components['schemas']['ToolReturnedPayload'];
  'conversation:run-ended': components['schemas']['RunEndedPayload'];
};

/** The persisted event types in no resource's stream, which have no resourceId. */
type EventTypeOfNoResource =
  | 'yield:turn-added'
  | 'mark:conversation-named'
  | 'frame:entity-type-added'
  | 'frame:tag-schema-added'
  | 'principal:profiled'
  | 'conversation:run-started'
  | 'conversation:tools-called'
  | 'conversation:tool-returned'
  | 'conversation:run-ended';

/** Extract the concrete persisted event type for a given type string. */
export type EventOfType<K extends keyof PersistedEventCatalog> =
  K extends EventTypeOfNoResource
    ? EventBase & { type: K; payload: PersistedEventCatalog[K] }
    : EventBase & {
        type: K;
        resourceId: ResourceId;
        payload: PersistedEventCatalog[K];
      };

/** The union of all persisted event types. Discriminated on `type`. */
export type PersistedEvent = {
  [K in keyof PersistedEventCatalog]: EventOfType<K>;
}[keyof PersistedEventCatalog];

export type PersistedEventType = PersistedEvent['type'];

/** Every persisted event type, for code that enumerates them at runtime. */
export const PERSISTED_EVENT_TYPES = [
  'yield:created',
  'yield:cloned',
  'yield:updated',
  'yield:moved',
  'yield:representation-added',
  'yield:representation-removed',
  'yield:turn-added',
  'mark:added',
  'mark:removed',
  'mark:body-updated',
  'mark:entity-tag-added',
  'mark:entity-tag-removed',
  'mark:archived',
  'mark:unarchived',
  'mark:conversation-named',
  'frame:entity-type-added',
  'frame:tag-schema-added',
  'principal:profiled',
  'job:assigned',
  'job:cancel-accepted',
  'job:released',
  'job:completed',
  'job:failed',
  'job:cancelled',
  'conversation:run-started',
  'conversation:tools-called',
  'conversation:tool-returned',
  'conversation:run-ended',
] as const satisfies readonly PersistedEventType[];

/** Input type for appendEvent — PersistedEvent without id/timestamp (assigned at persistence time). */
export type EventInput = Omit<PersistedEvent, 'id' | 'timestamp'>;
