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
 * The event types that get appended to the JSONL event log, each with the
 * component schema of its payload. The PersistedEvent union derives from this
 * catalog.
 */

import type { components, ResourceId } from './types';
import type { EventBase } from './event-base';

/** Each persisted event type and the component schema of the payload the registry states it carries. */
export const PERSISTED_EVENT_PAYLOADS = {
  'yield:created': 'ResourceCreatedPayload',
  'yield:cloned': 'ResourceClonedPayload',
  'yield:updated': 'ResourceUpdatedPayload',
  'yield:moved': 'ResourceMovedPayload',
  'yield:representation-added': 'RepresentationAddedPayload',
  'yield:representation-removed': 'RepresentationRemovedPayload',
  'yield:turn-added': 'TurnAddedPayload',
  'mark:added': 'AnnotationAddedPayload',
  'mark:removed': 'AnnotationRemovedPayload',
  'mark:body-updated': 'AnnotationBodyUpdatedPayload',
  'mark:entity-tag-added': 'EntityTagChangedPayload',
  'mark:entity-tag-removed': 'EntityTagChangedPayload',
  'mark:archived': 'ResourceArchivedPayload',
  'mark:unarchived': 'ResourceUnarchivedPayload',
  'mark:conversation-named': 'ConversationNamedPayload',
  'frame:entity-type-added': 'EntityTypeAddedPayload',
  'frame:tag-schema-added': 'TagSchemaAddedPayload',
  'principal:profiled': 'PrincipalProfiledPayload',
  'job:started': 'JobStartedPayload',
  'job:assigned': 'JobAssignedPayload',
  'job:completed': 'JobCompletedPayload',
  'job:failed': 'JobFailedPayload',
  'job:cancelled': 'JobCancelledPayload',
  'conversation:run-started': 'RunStartedPayload',
  'conversation:tools-called': 'ToolsCalledPayload',
  'conversation:tool-returned': 'ToolReturnedPayload',
  'conversation:run-ended': 'RunEndedPayload',
} as const satisfies Record<string, keyof components['schemas']>;

/** Each persisted event type and the payload it carries. */
type PersistedEventCatalog = {
  [
    K in keyof typeof PERSISTED_EVENT_PAYLOADS
  ]: components['schemas'][(typeof PERSISTED_EVENT_PAYLOADS)[K]];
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
  'job:started',
  'job:assigned',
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
