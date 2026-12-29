// Generated from protocol/specs/src/bus/registry.json; do not edit.
// Regenerate: make generate (codegen/lib/bus/rust.ml)
/// The channels a full client hears globally, which it gives its transport: every operation's result and failure, and the events sent to every client.
pub const BRIDGED_CHANNELS: &[&str] = &[
    "yield:created",
    "yield:cloned",
    "yield:updated",
    "yield:moved",
    "yield:turn-added",
    "yield:create-ok",
    "yield:create-failed",
    "yield:clone-persist-ok",
    "yield:clone-persist-failed",
    "yield:update-ok",
    "yield:update-failed",
    "yield:clone-token-generated",
    "yield:clone-token-failed",
    "yield:clone-resource-result",
    "yield:clone-resource-failed",
    "yield:clone-created",
    "yield:clone-create-failed",
    "yield:add-turn-ok",
    "yield:add-turn-failed",
    "mark:conversation-named",
    "mark:create-ok",
    "mark:create-failed",
    "mark:commit-ok",
    "mark:commit-failed",
    "mark:delete-ok",
    "mark:delete-failed",
    "mark:archive-ok",
    "mark:archive-failed",
    "mark:unarchive-ok",
    "mark:unarchive-failed",
    "mark:update-entity-types-ok",
    "mark:update-entity-types-failed",
    "mark:name-conversation-ok",
    "mark:name-conversation-failed",
    "frame:entity-type-added",
    "frame:tag-schema-added",
    "frame:entity-type-add-ok",
    "frame:entity-type-add-failed",
    "frame:tag-schema-add-ok",
    "frame:tag-schema-add-failed",
    "bind:body-updated",
    "bind:body-update-failed",
    "match:search-results",
    "match:search-failed",
    "match:resources-result",
    "match:resources-failed",
    "match:limits-result",
    "match:limits-failed",
    "gather:complete",
    "gather:failed",
    "gather:resource-complete",
    "gather:resource-failed",
    "gather:summary-result",
    "gather:summary-failed",
    "gather:referenced-by-result",
    "gather:referenced-by-failed",
    "gather:limits-result",
    "gather:limits-failed",
    "browse:resource-result",
    "browse:resource-failed",
    "browse:resources-result",
    "browse:resources-failed",
    "browse:annotation-result",
    "browse:annotation-failed",
    "browse:events-result",
    "browse:events-failed",
    "browse:annotation-history-result",
    "browse:annotation-history-failed",
    "browse:entity-types-result",
    "browse:entity-types-failed",
    "browse:tag-schemas-result",
    "browse:tag-schemas-failed",
    "browse:engines-result",
    "browse:engines-failed",
    "browse:profiles-result",
    "browse:profiles-failed",
    "browse:kb-result",
    "browse:kb-failed",
    "browse:directory-result",
    "browse:directory-failed",
    "browse:conversations-result",
    "browse:conversations-failed",
    "browse:click",
    "browse:resource-open",
    "browse:resource-viewed",
    "beckon:focus",
    "beckon:sparkle",
    "job:append-ok",
    "job:append-failed",
    "job:announce",
    "job:status-result",
    "job:status-failed",
    "job:list-result",
    "job:list-failed",
    "job:created",
    "job:create-failed",
    "job:ask-ok",
    "job:ask-failed",
    "job:take-ok",
    "job:take-failed",
    "job:claimed",
    "job:claim-failed",
    "job:settle-ok",
    "job:settle-failed",
    "job:cancel-ok",
    "job:cancel-failed",
    "job:register-workers-ok",
    "job:register-workers-failed",
    "job:workers-result",
    "job:workers-failed",
    "conversation:run-started",
    "conversation:run-ended",
    "conversation:start-run-ok",
    "conversation:start-run-failed",
    "conversation:call-tools-ok",
    "conversation:call-tools-failed",
    "conversation:return-tool-ok",
    "conversation:return-tool-failed",
    "conversation:end-run-ok",
    "conversation:end-run-failed",
    "smelt:settled",
    "weave:rebuild-ok",
    "weave:rebuild-failed",
    "bus:resume-gap",
    "session:joined",
    "session:left",
];
/// The channels a resource's scope carries: what holding a resource adds to a client's stream.
pub const RESOURCE_SCOPED_CHANNELS: &[&str] = &[
    "yield:representation-added",
    "yield:representation-removed",
    "mark:added",
    "mark:removed",
    "mark:body-updated",
    "mark:entity-tag-added",
    "mark:entity-tag-removed",
    "mark:archived",
    "mark:unarchived",
    "job:assigned",
    "job:cancel-accepted",
    "job:released",
    "job:completed",
    "job:failed",
    "job:cancelled",
];
/// The channels of the events of the record, each named for the event it carries: every event the event log
/// holds. A follower of the record receives each of them (protocol/contract/TRANSPORT-CONTRACT.md § What repairs
/// a passing frame).
pub const PERSISTED_EVENT_TYPES: &[&str] = &[
    "yield:created",
    "yield:cloned",
    "yield:updated",
    "yield:moved",
    "yield:representation-added",
    "yield:representation-removed",
    "yield:turn-added",
    "mark:added",
    "mark:removed",
    "mark:body-updated",
    "mark:entity-tag-added",
    "mark:entity-tag-removed",
    "mark:archived",
    "mark:unarchived",
    "mark:conversation-named",
    "frame:entity-type-added",
    "frame:tag-schema-added",
    "principal:profiled",
    "job:assigned",
    "job:cancel-accepted",
    "job:released",
    "job:completed",
    "job:failed",
    "job:cancelled",
    "conversation:run-started",
    "conversation:tools-called",
    "conversation:tool-returned",
    "conversation:run-ended",
];
/// The field of a relayed frame's payload that carries the trace the frame was published under: a definitions/schemas/client/types/trace_carrier.ml: W3C's `traceparent` and, when it has one, `tracestate`. A frame the gateway relays over the stream has no headers of its own, so the gateway writes the field on its payload, and a receiver takes it off before the payload is delivered and continues the trace from it. No payload schema declares it, and no subscriber sees it. An emit carries its trace in its request's `traceparent` header, and its payload carries no such field.
pub const TRACE_FIELD: &str = "_trace";
/// The member a gateway stamps a payload's emitter under: no part of what was asked.
pub const USER_FIELD: &str = "_userId";
/// What a channel's payload is. A component is a schema of Protocol's. `crate::types` has its type under the same name.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ChannelShape {
    /// A component.
    Schema { component: &'static str },
    /// An object whose `response` is a component. Its type is `Response`.
    Envelope { component: &'static str },
    /// A stored event: the channel carries an event of the record.
    StoredEvent {
        /// The component of the event's own payload.
        payload: &'static str,
        /// Whether it is published with the annotation it changed, as the view then holds it, in the event's `annotation`. That may be absent: one the view does not hold is left out, and an event sent again never has it.
        enriched: bool,
        /// The stream it is recorded in.
        stream: RecordStream,
    },
    /// Nothing.
    Void,
    /// An empty object.
    Empty,
}

/// The stream of the record that an event is in.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct RecordStream {
    /// What it is of.
    pub kind: RecordStreamKind,
    /// The member of the stored event that says which one, as a JSON Pointer; absent where the record has one stream of the kind.
    pub named_by: Option<&'static str>,
}

/// What a stream of the record is of.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RecordStreamKind {
    /// One resource: its own stream.
    Resource,
    /// The knowledge base's vocabulary.
    Vocabulary,
    /// One principal: its own stream.
    Principal,
    /// One conversation: its own stream.
    Conversation,
}

/// What a channel that crosses the wire outside any operation is for.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ChannelKind {
    /// A directive to the one handler that owns it. No reply.
    Command,
    /// A fact, announced after it happened. No reply.
    Event,
}

/// Who receives a channel that crosses the wire outside any operation.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ChannelAudience {
    /// Every full client subscribes to it.
    Everyone,
    /// The clients that hold its resource's scope. A client that names the channel on no scope hears it too.
    Scoped,
    /// Only a client that names it: a worker, a service or the gateway.
    Declared,
}

/// What emitting a channel does to the knowledge base.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ChannelEffect {
    /// It changes it.
    Writes,
    /// It only asks it something.
    Reads,
}

/// What a subscriber is promised about a frame on a channel when its stream drops (protocol/contract/TRANSPORT-CONTRACT.md § Delivery).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ChannelDelivery {
    /// An event of the record, to a subscriber that holds its resource's scope. What it missed is sent again while the record holds it, and where it cannot be, `bus:resume-gap` says so on that scope. The event is published with no scope too, and nothing replays that copy.
    Positioned,
    /// The reply to a request, routed to the client that asked, and sent again while it is retained.
    Correlated,
    /// Every other frame. Nothing replays it.
    Passing,
}

/// Who may emit a channel through the gateway's `POST /bus/emit` (protocol/contract/RBAC.md § Who may emit a channel).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum MayEmit {
    /// Any principal.
    Anyone,
    /// A principal whose token carries this role.
    Role(&'static str),
    /// No principal: the channel never leaves a process, or the gateway publishes it itself.
    Nobody,
}

/// The facts of a channel: what Protocol's bus registry states of it, how it is delivered, and the stamps its payload declares.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ChannelFacts {
    /// What its payload is.
    pub shape: ChannelShape,
    /// The component a payload emitted on it is validated against; absent where it is validated against none. Having one does not say that it may be emitted: the gateway asks who may emit it first.
    pub validate: Option<&'static str>,
    /// Absent on an operation's channel, and on one that never crosses the wire.
    pub kind: Option<ChannelKind>,
    /// Absent on an operation's channel, and on one that never crosses the wire. Absent does not mean one receiver.
    pub audience: Option<ChannelAudience>,
    /// Absent on every channel but a request and a command, which ask the knowledge base to act: a reply and an event report what has already happened. Absent does not mean it only reads.
    pub effect: Option<ChannelEffect>,
    /// Whether it never crosses the wire.
    pub in_process: bool,
    /// Who may emit it through the gateway, as the registry's `mayEmit` decides. The gateway refuses an emit from anyone else, before it reads the payload. Whether one request is granted is the answering service's, which may still refuse it.
    pub may_emit: MayEmit,
    /// Whether its emitter may say what they did it with, in the payload's `instrument`. A stored event has an instrument of its own, which this is not about.
    pub instrument: bool,
    /// Absent exactly when the channel never crosses the wire.
    pub delivery: Option<ChannelDelivery>,
    /// The stamp a gateway puts on a payload (`_userId`), where its payload's schema declares it. Elsewhere it is the bus's, not the payload's, and is left out of what a reader is given.
    pub stamps: &'static [&'static str],
}

/// Each channel's facts, by its name, in the registry's order.
pub const CHANNEL_FACTS: &[(&str, ChannelFacts)] = &[
    (
        "yield:created",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "ResourceCreatedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "yield:cloned",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "ResourceClonedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "yield:updated",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "ResourceUpdatedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "yield:moved",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "ResourceMovedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "yield:representation-added",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "RepresentationAddedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "yield:representation-removed",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "RepresentationRemovedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "yield:turn-added",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "TurnAddedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Conversation,
                    named_by: Some("/payload/conversationId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "yield:create",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldCreateCommand",
            },
            validate: Some("YieldCreateCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "yield:clone-persist",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldClonePersistCommand",
            },
            validate: Some("YieldClonePersistCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "yield:update",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldUpdateCommand",
            },
            validate: Some("YieldUpdateCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "yield:clone",
        ChannelFacts {
            shape: ChannelShape::Void,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "yield:clone-token-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldCloneTokenRequest",
            },
            validate: Some("YieldCloneTokenRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "yield:clone-resource-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldCloneResourceRequest",
            },
            validate: Some("YieldCloneResourceRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "yield:clone-create",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldCloneCreateCommand",
            },
            validate: Some("YieldCloneCreateCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "yield:create-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldCreateOk",
            },
            validate: Some("YieldCreateOk"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:create-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:clone-persist-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldClonePersistOk",
            },
            validate: Some("YieldClonePersistOk"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:clone-persist-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:update-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldUpdateOk",
            },
            validate: Some("YieldUpdateOk"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:update-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:clone-token-generated",
        ChannelFacts {
            shape: ChannelShape::Envelope {
                component: "CloneResourceWithTokenResponse",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:clone-token-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:clone-resource-result",
        ChannelFacts {
            shape: ChannelShape::Envelope {
                component: "GetResourceByTokenResponse",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:clone-resource-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:clone-created",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldCloneCreated",
            },
            validate: Some("YieldCloneCreated"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:clone-create-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:add-turn",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "YieldAddTurnCommand",
            },
            validate: Some("YieldAddTurnCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "yield:add-turn-ok",
        ChannelFacts {
            shape: ChannelShape::Empty,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "yield:add-turn-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:added",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "AnnotationAddedPayload",
                enriched: true,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "mark:removed",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "AnnotationRemovedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "mark:body-updated",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "AnnotationBodyUpdatedPayload",
                enriched: true,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "mark:entity-tag-added",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "EntityTagChangedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "mark:entity-tag-removed",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "EntityTagChangedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "mark:archived",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "ResourceArchivedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "mark:unarchived",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "ResourceUnarchivedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "mark:conversation-named",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "ConversationNamedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Conversation,
                    named_by: Some("/payload/conversationId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "mark:create-request",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkCreateRequest",
            },
            validate: Some("MarkCreateRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "mark:delete",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkDeleteCommand",
            },
            validate: Some("MarkDeleteCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "mark:update-body",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkUpdateBodyCommand",
            },
            validate: Some("MarkUpdateBodyCommand"),
            kind: Some(ChannelKind::Command),
            audience: Some(ChannelAudience::Declared),
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "mark:archive",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkArchiveCommand",
            },
            validate: Some("MarkArchiveCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "mark:unarchive",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkUnarchiveCommand",
            },
            validate: Some("MarkUnarchiveCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "mark:update-entity-types",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkUpdateEntityTypesCommand",
            },
            validate: Some("MarkUpdateEntityTypesCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "mark:create-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkCreateOk",
            },
            validate: Some("MarkCreateOk"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:create-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:commit",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkCommitCommand",
            },
            validate: Some("MarkCommitCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "mark:commit-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkCommitOk",
            },
            validate: Some("MarkCommitOk"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:commit-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:delete-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkDeleteOk",
            },
            validate: Some("MarkDeleteOk"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:delete-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:archive-ok",
        ChannelFacts {
            shape: ChannelShape::Empty,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:archive-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:unarchive-ok",
        ChannelFacts {
            shape: ChannelShape::Empty,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:unarchive-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:update-entity-types-ok",
        ChannelFacts {
            shape: ChannelShape::Empty,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:update-entity-types-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:name-conversation",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkNameConversationCommand",
            },
            validate: Some("MarkNameConversationCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "mark:name-conversation-ok",
        ChannelFacts {
            shape: ChannelShape::Empty,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:name-conversation-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "mark:body-update-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Declared),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "mark:requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkRequestedEvent",
            },
            validate: Some("MarkRequestedEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "mark:submit",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MarkSubmitEvent",
            },
            validate: Some("MarkSubmitEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "mark:create-error",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "ResourceErrorEvent",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "mark:delete-error",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "ResourceErrorEvent",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "bind:body-error",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "ResourceErrorEvent",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "frame:entity-type-added",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "EntityTypeAddedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Vocabulary,
                    named_by: None,
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "frame:tag-schema-added",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "TagSchemaAddedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Vocabulary,
                    named_by: None,
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "frame:add-entity-type",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "FrameAddEntityTypeCommand",
            },
            validate: Some("FrameAddEntityTypeCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "frame:add-tag-schema",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "FrameAddTagSchemaCommand",
            },
            validate: Some("FrameAddTagSchemaCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "frame:entity-type-add-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "FrameAddOk",
            },
            validate: Some("FrameAddOk"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "frame:entity-type-add-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "frame:tag-schema-add-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "FrameAddOk",
            },
            validate: Some("FrameAddOk"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "frame:tag-schema-add-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "principal:profiled",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "PrincipalProfiledPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Principal,
                    named_by: Some("/userId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Declared),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "principal:profile",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "PrincipalProfileCommand",
            },
            validate: None,
            kind: Some(ChannelKind::Command),
            audience: Some(ChannelAudience::Declared),
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "bind:initiate",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BindInitiateCommand",
            },
            validate: Some("BindInitiateCommand"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "bind:update-body",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BindUpdateBodyCommand",
            },
            validate: Some("BindUpdateBodyCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "bind:body-updated",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BindBodyUpdated",
            },
            validate: Some("BindBodyUpdated"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "bind:body-update-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "match:search-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MatchSearchRequest",
            },
            validate: Some("MatchSearchRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "match:search-results",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MatchSearchResult",
            },
            validate: Some("MatchSearchResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "match:search-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MatchSearchFailed",
            },
            validate: Some("MatchSearchFailed"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "match:resources-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MatchResourcesRequest",
            },
            validate: Some("MatchResourcesRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "match:resources-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "MatchResourcesResult",
            },
            validate: Some("MatchResourcesResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "match:resources-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "match:limits-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "InferenceLimitsRequest",
            },
            validate: Some("InferenceLimitsRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "match:limits-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "InferenceLimitsResult",
            },
            validate: Some("InferenceLimitsResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "match:limits-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "gather:requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "GatherAnnotationRequest",
            },
            validate: Some("GatherAnnotationRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "gather:complete",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "GatherAnnotationComplete",
            },
            validate: Some("GatherAnnotationComplete"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "gather:failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "GatherFailed",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "gather:resource-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "GatherResourceRequest",
            },
            validate: Some("GatherResourceRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "gather:resource-complete",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "GatherResourceComplete",
            },
            validate: Some("GatherResourceComplete"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "gather:resource-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "GatherResourceFailed",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "gather:summary-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "GatherSummaryRequest",
            },
            validate: Some("GatherSummaryRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "gather:summary-result",
        ChannelFacts {
            shape: ChannelShape::Envelope {
                component: "ContextualSummaryResponse",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "gather:summary-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "gather:referenced-by-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "GatherReferencedByRequest",
            },
            validate: Some("GatherReferencedByRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "gather:referenced-by-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "GatherReferencedByResult",
            },
            validate: Some("GatherReferencedByResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "gather:referenced-by-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "gather:limits-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "InferenceLimitsRequest",
            },
            validate: Some("InferenceLimitsRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "gather:limits-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "InferenceLimitsResult",
            },
            validate: Some("InferenceLimitsResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "gather:limits-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:resource-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseResourceRequest",
            },
            validate: Some("BrowseResourceRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:resource-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseResourceResult",
            },
            validate: Some("BrowseResourceResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:resource-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:resources-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseResourcesRequest",
            },
            validate: Some("BrowseResourcesRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:resources-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseResourcesResult",
            },
            validate: Some("BrowseResourcesResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:resources-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:annotation-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseAnnotationRequest",
            },
            validate: Some("BrowseAnnotationRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:annotation-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseAnnotationResult",
            },
            validate: Some("BrowseAnnotationResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:annotation-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:events-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseEventsRequest",
            },
            validate: Some("BrowseEventsRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:events-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseEventsResult",
            },
            validate: Some("BrowseEventsResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:events-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:annotation-history-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseAnnotationHistoryRequest",
            },
            validate: Some("BrowseAnnotationHistoryRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:annotation-history-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseAnnotationHistoryResult",
            },
            validate: Some("BrowseAnnotationHistoryResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:annotation-history-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:entity-types-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseEntityTypesRequest",
            },
            validate: Some("BrowseEntityTypesRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:entity-types-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseEntityTypesResult",
            },
            validate: Some("BrowseEntityTypesResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:entity-types-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:tag-schemas-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseTagSchemasRequest",
            },
            validate: Some("BrowseTagSchemasRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:tag-schemas-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseTagSchemasResult",
            },
            validate: Some("BrowseTagSchemasResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:tag-schemas-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:engines-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseEnginesRequest",
            },
            validate: Some("BrowseEnginesRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:engines-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseEnginesResult",
            },
            validate: Some("BrowseEnginesResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:engines-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:profiles-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseProfilesRequest",
            },
            validate: Some("BrowseProfilesRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:profiles-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseProfilesResult",
            },
            validate: Some("BrowseProfilesResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:profiles-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:kb-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseKbRequest",
            },
            validate: Some("BrowseKbRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:kb-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseKbResult",
            },
            validate: Some("BrowseKbResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:kb-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:directory-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseDirectoryRequest",
            },
            validate: Some("BrowseDirectoryRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:directory-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseDirectoryResult",
            },
            validate: Some("BrowseDirectoryResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:directory-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseDirectoryFailed",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:conversations-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseConversationsRequest",
            },
            validate: Some("BrowseConversationsRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:conversations-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseConversationsResult",
            },
            validate: Some("BrowseConversationsResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:conversations-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "browse:click",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseClickEvent",
            },
            validate: Some("BrowseClickEvent"),
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:resource-open",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseResourceOpenEvent",
            },
            validate: Some("BrowseResourceOpenEvent"),
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:resource-viewed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseResourceViewedEvent",
            },
            validate: Some("BrowseResourceViewedEvent"),
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "browse:entity-type-clicked",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseEntityTypeClickedEvent",
            },
            validate: Some("BrowseEntityTypeClickedEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "panel:toggle",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowsePanelToggleEvent",
            },
            validate: Some("BrowsePanelToggleEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "panel:open",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowsePanelOpenEvent",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "panel:close",
        ChannelFacts {
            shape: ChannelShape::Void,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "shell:sidebar-toggle",
        ChannelFacts {
            shape: ChannelShape::Void,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "tabs:close",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseResourceCloseEvent",
            },
            validate: Some("BrowseResourceCloseEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "tabs:reorder",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseResourceReorderEvent",
            },
            validate: Some("BrowseResourceReorderEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "nav:link-clicked",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseLinkClickedEvent",
            },
            validate: Some("BrowseLinkClickedEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "nav:push",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseRouterPushEvent",
            },
            validate: Some("BrowseRouterPushEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "nav:external",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BrowseExternalNavigateEvent",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "beckon:hover",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BeckonHoverEvent",
            },
            validate: Some("BeckonHoverEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "beckon:focus",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BeckonFocusEvent",
            },
            validate: Some("BeckonFocusEvent"),
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "beckon:sparkle",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BeckonSparkleEvent",
            },
            validate: Some("BeckonSparkleEvent"),
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "job:assigned",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "JobAssignedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "job:cancel-accepted",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "JobCancelAcceptedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "job:released",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "JobReleasedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "job:completed",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "JobCompletedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "job:failed",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "JobFailedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "job:cancelled",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "JobCancelledPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Resource,
                    named_by: Some("/resourceId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Scoped),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Positioned),
            stamps: &[],
        },
    ),
    (
        "job:append",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobAppendCommand",
            },
            validate: Some("JobAppendCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:append-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobAppendOk",
            },
            validate: Some("JobAppendOk"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:append-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:report-progress",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobReportProgressCommand",
            },
            validate: Some("JobReportProgressCommand"),
            kind: Some(ChannelKind::Command),
            audience: Some(ChannelAudience::Declared),
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:checkpoint",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobCheckpointCommand",
            },
            validate: Some("JobCheckpointCommand"),
            kind: Some(ChannelKind::Command),
            audience: Some(ChannelAudience::Declared),
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:announce",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobAnnouncement",
            },
            validate: Some("JobAnnouncement"),
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:status-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobStatusRequest",
            },
            validate: Some("JobStatusRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "job:list-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobListRequest",
            },
            validate: Some("JobListRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "job:create",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobCreateCommand",
            },
            validate: Some("JobCreateCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:ask",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobAskCommand",
            },
            validate: Some("JobAskCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:take",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobTakeCommand",
            },
            validate: Some("JobTakeCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:claim",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobClaimCommand",
            },
            validate: Some("JobClaimCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:settle",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobSettleCommand",
            },
            validate: Some("JobSettleCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:cancel-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobCancelRequest",
            },
            validate: Some("JobCancelRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:register-workers",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobRegisterWorkersCommand",
            },
            validate: Some("JobRegisterWorkersCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "job:workers-requested",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobWorkersRequest",
            },
            validate: Some("JobWorkersRequest"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Reads),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "job:status-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobStatusResult",
            },
            validate: Some("JobStatusResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:status-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:list-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobListResult",
            },
            validate: Some("JobListResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:list-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:created",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobCreatedResult",
            },
            validate: Some("JobCreatedResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:create-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:ask-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobCreatedResult",
            },
            validate: Some("JobCreatedResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:ask-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:take-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobTakeResult",
            },
            validate: Some("JobTakeResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:take-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:claimed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobClaimedResult",
            },
            validate: Some("JobClaimedResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:claim-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:settle-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobSettleResult",
            },
            validate: Some("JobSettleResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:settle-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:cancel-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobCancelResult",
            },
            validate: Some("JobCancelResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:cancel-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:register-workers-ok",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobRegisterWorkersResult",
            },
            validate: Some("JobRegisterWorkersResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:register-workers-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:workers-result",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "JobWorkersResult",
            },
            validate: Some("JobWorkersResult"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "job:workers-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "conversation:run-started",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "RunStartedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Conversation,
                    named_by: Some("/payload/conversationId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "conversation:tools-called",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "ToolsCalledPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Conversation,
                    named_by: Some("/payload/conversationId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Declared),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "conversation:tool-returned",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "ToolReturnedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Conversation,
                    named_by: Some("/payload/conversationId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Declared),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "conversation:run-ended",
        ChannelFacts {
            shape: ChannelShape::StoredEvent {
                payload: "RunEndedPayload",
                enriched: false,
                stream: RecordStream {
                    kind: RecordStreamKind::Conversation,
                    named_by: Some("/payload/conversationId"),
                },
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "conversation:start-run",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "ConversationStartRunCommand",
            },
            validate: Some("ConversationStartRunCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "conversation:start-run-ok",
        ChannelFacts {
            shape: ChannelShape::Empty,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "conversation:start-run-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "conversation:call-tools",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "ConversationCallToolsCommand",
            },
            validate: Some("ConversationCallToolsCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "conversation:call-tools-ok",
        ChannelFacts {
            shape: ChannelShape::Empty,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "conversation:call-tools-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "conversation:return-tool",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "ConversationReturnToolCommand",
            },
            validate: Some("ConversationReturnToolCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "conversation:return-tool-ok",
        ChannelFacts {
            shape: ChannelShape::Empty,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "conversation:return-tool-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "conversation:end-run",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "ConversationEndRunCommand",
            },
            validate: Some("ConversationEndRunCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: true,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "conversation:end-run-ok",
        ChannelFacts {
            shape: ChannelShape::Empty,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "conversation:end-run-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: Some("CommandError"),
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "weave:applied",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "WeaveApplied",
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Declared),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "smelt:settled",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "SmeltSettled",
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "weave:rebuild",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "WeaveRebuildCommand",
            },
            validate: Some("WeaveRebuildCommand"),
            kind: None,
            audience: None,
            effect: Some(ChannelEffect::Writes),
            in_process: false,
            may_emit: MayEmit::Anyone,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &["_userId"],
        },
    ),
    (
        "weave:rebuild-ok",
        ChannelFacts {
            shape: ChannelShape::Empty,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "weave:rebuild-failed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "CommandError",
            },
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: false,
            may_emit: MayEmit::Role("xynolog-service"),
            instrument: false,
            delivery: Some(ChannelDelivery::Correlated),
            stamps: &[],
        },
    ),
    (
        "settings:theme-changed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "SettingsThemeChangedEvent",
            },
            validate: Some("SettingsThemeChangedEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "settings:line-numbers-toggled",
        ChannelFacts {
            shape: ChannelShape::Void,
            validate: None,
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "settings:locale-changed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "SettingsLocaleChangedEvent",
            },
            validate: Some("SettingsLocaleChangedEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "settings:hover-delay-changed",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "SettingsHoverDelayChangedEvent",
            },
            validate: Some("SettingsHoverDelayChangedEvent"),
            kind: None,
            audience: None,
            effect: None,
            in_process: true,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: None,
            stamps: &[],
        },
    ),
    (
        "bus:resume-gap",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "BusResumeGap",
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "session:joined",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "SessionJoinedEvent",
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
    (
        "session:left",
        ChannelFacts {
            shape: ChannelShape::Schema {
                component: "SessionLeftEvent",
            },
            validate: None,
            kind: Some(ChannelKind::Event),
            audience: Some(ChannelAudience::Everyone),
            effect: None,
            in_process: false,
            may_emit: MayEmit::Nobody,
            instrument: false,
            delivery: Some(ChannelDelivery::Passing),
            stamps: &[],
        },
    ),
];
/// `yield:created`
pub struct YieldCreated;
impl Channel for YieldCreated {
    const NAME: &'static str = "yield:created";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for YieldCreated {}
impl Recorded for YieldCreated {
    type Event = crate::types::ResourceCreatedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `yield:cloned`
pub struct YieldCloned;
impl Channel for YieldCloned {
    const NAME: &'static str = "yield:cloned";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for YieldCloned {}
impl Recorded for YieldCloned {
    type Event = crate::types::ResourceClonedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `yield:updated`
pub struct YieldUpdated;
impl Channel for YieldUpdated {
    const NAME: &'static str = "yield:updated";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for YieldUpdated {}
impl Recorded for YieldUpdated {
    type Event = crate::types::ResourceUpdatedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `yield:moved`
pub struct YieldMoved;
impl Channel for YieldMoved {
    const NAME: &'static str = "yield:moved";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for YieldMoved {}
impl Recorded for YieldMoved {
    type Event = crate::types::ResourceMovedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `yield:representation-added`
pub struct YieldRepresentationAdded;
impl Channel for YieldRepresentationAdded {
    const NAME: &'static str = "yield:representation-added";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for YieldRepresentationAdded {}
impl Recorded for YieldRepresentationAdded {
    type Event = crate::types::RepresentationAddedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `yield:representation-removed`
pub struct YieldRepresentationRemoved;
impl Channel for YieldRepresentationRemoved {
    const NAME: &'static str = "yield:representation-removed";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for YieldRepresentationRemoved {}
impl Recorded for YieldRepresentationRemoved {
    type Event = crate::types::RepresentationRemovedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `yield:turn-added`
pub struct YieldTurnAdded;
impl Channel for YieldTurnAdded {
    const NAME: &'static str = "yield:turn-added";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for YieldTurnAdded {}
impl Recorded for YieldTurnAdded {
    type Event = crate::types::TurnAddedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `yield:create`
pub struct YieldCreate;
impl Channel for YieldCreate {
    const NAME: &'static str = "yield:create";
    type Payload = crate::types::YieldCreateCommand;
}
impl Unscoped for YieldCreate {}
/// `yield:clone-persist`
pub struct YieldClonePersist;
impl Channel for YieldClonePersist {
    const NAME: &'static str = "yield:clone-persist";
    type Payload = crate::types::YieldClonePersistCommand;
}
impl Unscoped for YieldClonePersist {}
/// `yield:update`
pub struct YieldUpdate;
impl Channel for YieldUpdate {
    const NAME: &'static str = "yield:update";
    type Payload = crate::types::YieldUpdateCommand;
}
impl Unscoped for YieldUpdate {}
/// `yield:clone`
pub struct YieldClone;
impl Channel for YieldClone {
    const NAME: &'static str = "yield:clone";
    type Payload = Empty;
}
impl Unscoped for YieldClone {}
/// `yield:clone-token-requested`
pub struct YieldCloneTokenRequested;
impl Channel for YieldCloneTokenRequested {
    const NAME: &'static str = "yield:clone-token-requested";
    type Payload = crate::types::YieldCloneTokenRequest;
}
impl Unscoped for YieldCloneTokenRequested {}
/// `yield:clone-resource-requested`
pub struct YieldCloneResourceRequested;
impl Channel for YieldCloneResourceRequested {
    const NAME: &'static str = "yield:clone-resource-requested";
    type Payload = crate::types::YieldCloneResourceRequest;
}
impl Unscoped for YieldCloneResourceRequested {}
/// `yield:clone-create`
pub struct YieldCloneCreate;
impl Channel for YieldCloneCreate {
    const NAME: &'static str = "yield:clone-create";
    type Payload = crate::types::YieldCloneCreateCommand;
}
impl Unscoped for YieldCloneCreate {}
/// `yield:create-ok`
pub struct YieldCreateOk;
impl Channel for YieldCreateOk {
    const NAME: &'static str = "yield:create-ok";
    type Payload = crate::types::YieldCreateOk;
}
impl Unscoped for YieldCreateOk {}
/// `yield:create-failed`
pub struct YieldCreateFailed;
impl Channel for YieldCreateFailed {
    const NAME: &'static str = "yield:create-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for YieldCreateFailed {}
/// `yield:clone-persist-ok`
pub struct YieldClonePersistOk;
impl Channel for YieldClonePersistOk {
    const NAME: &'static str = "yield:clone-persist-ok";
    type Payload = crate::types::YieldClonePersistOk;
}
impl Unscoped for YieldClonePersistOk {}
/// `yield:clone-persist-failed`
pub struct YieldClonePersistFailed;
impl Channel for YieldClonePersistFailed {
    const NAME: &'static str = "yield:clone-persist-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for YieldClonePersistFailed {}
/// `yield:update-ok`
pub struct YieldUpdateOk;
impl Channel for YieldUpdateOk {
    const NAME: &'static str = "yield:update-ok";
    type Payload = crate::types::YieldUpdateOk;
}
impl Unscoped for YieldUpdateOk {}
/// `yield:update-failed`
pub struct YieldUpdateFailed;
impl Channel for YieldUpdateFailed {
    const NAME: &'static str = "yield:update-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for YieldUpdateFailed {}
/// `yield:clone-token-generated`
pub struct YieldCloneTokenGenerated;
impl Channel for YieldCloneTokenGenerated {
    const NAME: &'static str = "yield:clone-token-generated";
    type Payload = Response<crate::types::CloneResourceWithTokenResponse>;
}
impl Unscoped for YieldCloneTokenGenerated {}
/// `yield:clone-token-failed`
pub struct YieldCloneTokenFailed;
impl Channel for YieldCloneTokenFailed {
    const NAME: &'static str = "yield:clone-token-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for YieldCloneTokenFailed {}
/// `yield:clone-resource-result`
pub struct YieldCloneResourceResult;
impl Channel for YieldCloneResourceResult {
    const NAME: &'static str = "yield:clone-resource-result";
    type Payload = Response<crate::types::GetResourceByTokenResponse>;
}
impl Unscoped for YieldCloneResourceResult {}
/// `yield:clone-resource-failed`
pub struct YieldCloneResourceFailed;
impl Channel for YieldCloneResourceFailed {
    const NAME: &'static str = "yield:clone-resource-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for YieldCloneResourceFailed {}
/// `yield:clone-created`
pub struct YieldCloneCreated;
impl Channel for YieldCloneCreated {
    const NAME: &'static str = "yield:clone-created";
    type Payload = crate::types::YieldCloneCreated;
}
impl Unscoped for YieldCloneCreated {}
/// `yield:clone-create-failed`
pub struct YieldCloneCreateFailed;
impl Channel for YieldCloneCreateFailed {
    const NAME: &'static str = "yield:clone-create-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for YieldCloneCreateFailed {}
/// `yield:add-turn`
pub struct YieldAddTurn;
impl Channel for YieldAddTurn {
    const NAME: &'static str = "yield:add-turn";
    type Payload = crate::types::YieldAddTurnCommand;
}
impl Unscoped for YieldAddTurn {}
/// `yield:add-turn-ok`
pub struct YieldAddTurnOk;
impl Channel for YieldAddTurnOk {
    const NAME: &'static str = "yield:add-turn-ok";
    type Payload = Empty;
}
impl Unscoped for YieldAddTurnOk {}
/// `yield:add-turn-failed`
pub struct YieldAddTurnFailed;
impl Channel for YieldAddTurnFailed {
    const NAME: &'static str = "yield:add-turn-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for YieldAddTurnFailed {}
/// `mark:added`
pub struct MarkAdded;
impl Channel for MarkAdded {
    const NAME: &'static str = "mark:added";
    type Payload = crate::types::EnrichedResourceEvent;
}
impl Scoped for MarkAdded {}
impl Recorded for MarkAdded {
    type Event = crate::types::AnnotationAddedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `mark:removed`
pub struct MarkRemoved;
impl Channel for MarkRemoved {
    const NAME: &'static str = "mark:removed";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for MarkRemoved {}
impl Recorded for MarkRemoved {
    type Event = crate::types::AnnotationRemovedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `mark:body-updated`
pub struct MarkBodyUpdated;
impl Channel for MarkBodyUpdated {
    const NAME: &'static str = "mark:body-updated";
    type Payload = crate::types::EnrichedResourceEvent;
}
impl Scoped for MarkBodyUpdated {}
impl Recorded for MarkBodyUpdated {
    type Event = crate::types::AnnotationBodyUpdatedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `mark:entity-tag-added`
pub struct MarkEntityTagAdded;
impl Channel for MarkEntityTagAdded {
    const NAME: &'static str = "mark:entity-tag-added";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for MarkEntityTagAdded {}
impl Recorded for MarkEntityTagAdded {
    type Event = crate::types::EntityTagChangedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `mark:entity-tag-removed`
pub struct MarkEntityTagRemoved;
impl Channel for MarkEntityTagRemoved {
    const NAME: &'static str = "mark:entity-tag-removed";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for MarkEntityTagRemoved {}
impl Recorded for MarkEntityTagRemoved {
    type Event = crate::types::EntityTagChangedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `mark:archived`
pub struct MarkArchived;
impl Channel for MarkArchived {
    const NAME: &'static str = "mark:archived";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for MarkArchived {}
impl Recorded for MarkArchived {
    type Event = crate::types::ResourceArchivedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `mark:unarchived`
pub struct MarkUnarchived;
impl Channel for MarkUnarchived {
    const NAME: &'static str = "mark:unarchived";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for MarkUnarchived {}
impl Recorded for MarkUnarchived {
    type Event = crate::types::ResourceUnarchivedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `mark:conversation-named`
pub struct MarkConversationNamed;
impl Channel for MarkConversationNamed {
    const NAME: &'static str = "mark:conversation-named";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for MarkConversationNamed {}
impl Recorded for MarkConversationNamed {
    type Event = crate::types::ConversationNamedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `mark:create-request`
pub struct MarkCreateRequest;
impl Channel for MarkCreateRequest {
    const NAME: &'static str = "mark:create-request";
    type Payload = crate::types::MarkCreateRequest;
}
impl Unscoped for MarkCreateRequest {}
/// `mark:delete`
pub struct MarkDelete;
impl Channel for MarkDelete {
    const NAME: &'static str = "mark:delete";
    type Payload = crate::types::MarkDeleteCommand;
}
impl Unscoped for MarkDelete {}
/// `mark:update-body`
pub struct MarkUpdateBody;
impl Channel for MarkUpdateBody {
    const NAME: &'static str = "mark:update-body";
    type Payload = crate::types::MarkUpdateBodyCommand;
}
impl Unscoped for MarkUpdateBody {}
/// `mark:archive`
pub struct MarkArchive;
impl Channel for MarkArchive {
    const NAME: &'static str = "mark:archive";
    type Payload = crate::types::MarkArchiveCommand;
}
impl Unscoped for MarkArchive {}
/// `mark:unarchive`
pub struct MarkUnarchive;
impl Channel for MarkUnarchive {
    const NAME: &'static str = "mark:unarchive";
    type Payload = crate::types::MarkUnarchiveCommand;
}
impl Unscoped for MarkUnarchive {}
/// `mark:update-entity-types`
pub struct MarkUpdateEntityTypes;
impl Channel for MarkUpdateEntityTypes {
    const NAME: &'static str = "mark:update-entity-types";
    type Payload = crate::types::MarkUpdateEntityTypesCommand;
}
impl Unscoped for MarkUpdateEntityTypes {}
/// `mark:create-ok`
pub struct MarkCreateOk;
impl Channel for MarkCreateOk {
    const NAME: &'static str = "mark:create-ok";
    type Payload = crate::types::MarkCreateOk;
}
impl Unscoped for MarkCreateOk {}
/// `mark:create-failed`
pub struct MarkCreateFailed;
impl Channel for MarkCreateFailed {
    const NAME: &'static str = "mark:create-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for MarkCreateFailed {}
/// `mark:commit`
///
/// Persist a detection unit's annotations as ONE acknowledged batch. Answered only after every
/// annotation is in the event log, so a worker can gate unit completion on durability instead of on
/// emission — which is what makes an Archivist outage a delay rather than silent data loss.
pub struct MarkCommit;
impl Channel for MarkCommit {
    const NAME: &'static str = "mark:commit";
    type Payload = crate::types::MarkCommitCommand;
}
impl Unscoped for MarkCommit {}
/// `mark:commit-ok`
pub struct MarkCommitOk;
impl Channel for MarkCommitOk {
    const NAME: &'static str = "mark:commit-ok";
    type Payload = crate::types::MarkCommitOk;
}
impl Unscoped for MarkCommitOk {}
/// `mark:commit-failed`
pub struct MarkCommitFailed;
impl Channel for MarkCommitFailed {
    const NAME: &'static str = "mark:commit-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for MarkCommitFailed {}
/// `mark:delete-ok`
pub struct MarkDeleteOk;
impl Channel for MarkDeleteOk {
    const NAME: &'static str = "mark:delete-ok";
    type Payload = crate::types::MarkDeleteOk;
}
impl Unscoped for MarkDeleteOk {}
/// `mark:delete-failed`
pub struct MarkDeleteFailed;
impl Channel for MarkDeleteFailed {
    const NAME: &'static str = "mark:delete-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for MarkDeleteFailed {}
/// `mark:archive-ok`
pub struct MarkArchiveOk;
impl Channel for MarkArchiveOk {
    const NAME: &'static str = "mark:archive-ok";
    type Payload = Empty;
}
impl Unscoped for MarkArchiveOk {}
/// `mark:archive-failed`
pub struct MarkArchiveFailed;
impl Channel for MarkArchiveFailed {
    const NAME: &'static str = "mark:archive-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for MarkArchiveFailed {}
/// `mark:unarchive-ok`
pub struct MarkUnarchiveOk;
impl Channel for MarkUnarchiveOk {
    const NAME: &'static str = "mark:unarchive-ok";
    type Payload = Empty;
}
impl Unscoped for MarkUnarchiveOk {}
/// `mark:unarchive-failed`
pub struct MarkUnarchiveFailed;
impl Channel for MarkUnarchiveFailed {
    const NAME: &'static str = "mark:unarchive-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for MarkUnarchiveFailed {}
/// `mark:update-entity-types-ok`
pub struct MarkUpdateEntityTypesOk;
impl Channel for MarkUpdateEntityTypesOk {
    const NAME: &'static str = "mark:update-entity-types-ok";
    type Payload = Empty;
}
impl Unscoped for MarkUpdateEntityTypesOk {}
/// `mark:update-entity-types-failed`
pub struct MarkUpdateEntityTypesFailed;
impl Channel for MarkUpdateEntityTypesFailed {
    const NAME: &'static str = "mark:update-entity-types-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for MarkUpdateEntityTypesFailed {}
/// `mark:name-conversation`
pub struct MarkNameConversation;
impl Channel for MarkNameConversation {
    const NAME: &'static str = "mark:name-conversation";
    type Payload = crate::types::MarkNameConversationCommand;
}
impl Unscoped for MarkNameConversation {}
/// `mark:name-conversation-ok`
pub struct MarkNameConversationOk;
impl Channel for MarkNameConversationOk {
    const NAME: &'static str = "mark:name-conversation-ok";
    type Payload = Empty;
}
impl Unscoped for MarkNameConversationOk {}
/// `mark:name-conversation-failed`
pub struct MarkNameConversationFailed;
impl Channel for MarkNameConversationFailed {
    const NAME: &'static str = "mark:name-conversation-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for MarkNameConversationFailed {}
/// `mark:body-update-failed`
pub struct MarkBodyUpdateFailed;
impl Channel for MarkBodyUpdateFailed {
    const NAME: &'static str = "mark:body-update-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for MarkBodyUpdateFailed {}
/// `mark:requested`
pub struct MarkRequested;
impl Channel for MarkRequested {
    const NAME: &'static str = "mark:requested";
    type Payload = crate::types::MarkRequestedEvent;
}
impl Unscoped for MarkRequested {}
/// `mark:submit`
pub struct MarkSubmit;
impl Channel for MarkSubmit {
    const NAME: &'static str = "mark:submit";
    type Payload = crate::types::MarkSubmitEvent;
}
impl Unscoped for MarkSubmit {}
/// `mark:create-error`
pub struct MarkCreateError;
impl Channel for MarkCreateError {
    const NAME: &'static str = "mark:create-error";
    type Payload = crate::types::ResourceErrorEvent;
}
impl Unscoped for MarkCreateError {}
/// `mark:delete-error`
pub struct MarkDeleteError;
impl Channel for MarkDeleteError {
    const NAME: &'static str = "mark:delete-error";
    type Payload = crate::types::ResourceErrorEvent;
}
impl Unscoped for MarkDeleteError {}
/// `bind:body-error`
pub struct BindBodyError;
impl Channel for BindBodyError {
    const NAME: &'static str = "bind:body-error";
    type Payload = crate::types::ResourceErrorEvent;
}
impl Unscoped for BindBodyError {}
/// `frame:entity-type-added`
pub struct FrameEntityTypeAdded;
impl Channel for FrameEntityTypeAdded {
    const NAME: &'static str = "frame:entity-type-added";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for FrameEntityTypeAdded {}
impl Recorded for FrameEntityTypeAdded {
    type Event = crate::types::EntityTypeAddedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `frame:tag-schema-added`
pub struct FrameTagSchemaAdded;
impl Channel for FrameTagSchemaAdded {
    const NAME: &'static str = "frame:tag-schema-added";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for FrameTagSchemaAdded {}
impl Recorded for FrameTagSchemaAdded {
    type Event = crate::types::TagSchemaAddedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `frame:add-entity-type`
pub struct FrameAddEntityType;
impl Channel for FrameAddEntityType {
    const NAME: &'static str = "frame:add-entity-type";
    type Payload = crate::types::FrameAddEntityTypeCommand;
}
impl Unscoped for FrameAddEntityType {}
/// `frame:add-tag-schema`
pub struct FrameAddTagSchema;
impl Channel for FrameAddTagSchema {
    const NAME: &'static str = "frame:add-tag-schema";
    type Payload = crate::types::FrameAddTagSchemaCommand;
}
impl Unscoped for FrameAddTagSchema {}
/// `frame:entity-type-add-ok`
pub struct FrameEntityTypeAddOk;
impl Channel for FrameEntityTypeAddOk {
    const NAME: &'static str = "frame:entity-type-add-ok";
    type Payload = crate::types::FrameAddOk;
}
impl Unscoped for FrameEntityTypeAddOk {}
/// `frame:entity-type-add-failed`
pub struct FrameEntityTypeAddFailed;
impl Channel for FrameEntityTypeAddFailed {
    const NAME: &'static str = "frame:entity-type-add-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for FrameEntityTypeAddFailed {}
/// `frame:tag-schema-add-ok`
pub struct FrameTagSchemaAddOk;
impl Channel for FrameTagSchemaAddOk {
    const NAME: &'static str = "frame:tag-schema-add-ok";
    type Payload = crate::types::FrameAddOk;
}
impl Unscoped for FrameTagSchemaAddOk {}
/// `frame:tag-schema-add-failed`
pub struct FrameTagSchemaAddFailed;
impl Channel for FrameTagSchemaAddFailed {
    const NAME: &'static str = "frame:tag-schema-add-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for FrameTagSchemaAddFailed {}
/// `principal:profiled`
pub struct PrincipalProfiled;
impl Channel for PrincipalProfiled {
    const NAME: &'static str = "principal:profiled";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for PrincipalProfiled {}
impl Recorded for PrincipalProfiled {
    type Event = crate::types::PrincipalProfiledPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `principal:profile`
pub struct PrincipalProfile;
impl Channel for PrincipalProfile {
    const NAME: &'static str = "principal:profile";
    type Payload = crate::types::PrincipalProfileCommand;
}
impl Unscoped for PrincipalProfile {}
/// `bind:initiate`
pub struct BindInitiate;
impl Channel for BindInitiate {
    const NAME: &'static str = "bind:initiate";
    type Payload = crate::types::BindInitiateCommand;
}
impl Unscoped for BindInitiate {}
/// `bind:update-body`
pub struct BindUpdateBody;
impl Channel for BindUpdateBody {
    const NAME: &'static str = "bind:update-body";
    type Payload = crate::types::BindUpdateBodyCommand;
}
impl Unscoped for BindUpdateBody {}
/// `bind:body-updated`
pub struct BindBodyUpdated;
impl Channel for BindBodyUpdated {
    const NAME: &'static str = "bind:body-updated";
    type Payload = crate::types::BindBodyUpdated;
}
impl Unscoped for BindBodyUpdated {}
/// `bind:body-update-failed`
pub struct BindBodyUpdateFailed;
impl Channel for BindBodyUpdateFailed {
    const NAME: &'static str = "bind:body-update-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BindBodyUpdateFailed {}
/// `match:search-requested`
pub struct MatchSearchRequested;
impl Channel for MatchSearchRequested {
    const NAME: &'static str = "match:search-requested";
    type Payload = crate::types::MatchSearchRequest;
}
impl Unscoped for MatchSearchRequested {}
/// `match:search-results`
pub struct MatchSearchResults;
impl Channel for MatchSearchResults {
    const NAME: &'static str = "match:search-results";
    type Payload = crate::types::MatchSearchResult;
}
impl Unscoped for MatchSearchResults {}
/// `match:search-failed`
pub struct MatchSearchFailed;
impl Channel for MatchSearchFailed {
    const NAME: &'static str = "match:search-failed";
    type Payload = crate::types::MatchSearchFailed;
}
impl Unscoped for MatchSearchFailed {}
/// `match:resources-requested`
pub struct MatchResourcesRequested;
impl Channel for MatchResourcesRequested {
    const NAME: &'static str = "match:resources-requested";
    type Payload = crate::types::MatchResourcesRequest;
}
impl Unscoped for MatchResourcesRequested {}
/// `match:resources-result`
pub struct MatchResourcesResult;
impl Channel for MatchResourcesResult {
    const NAME: &'static str = "match:resources-result";
    type Payload = crate::types::MatchResourcesResult;
}
impl Unscoped for MatchResourcesResult {}
/// `match:resources-failed`
pub struct MatchResourcesFailed;
impl Channel for MatchResourcesFailed {
    const NAME: &'static str = "match:resources-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for MatchResourcesFailed {}
/// `match:limits-requested`
pub struct MatchLimitsRequested;
impl Channel for MatchLimitsRequested {
    const NAME: &'static str = "match:limits-requested";
    type Payload = crate::types::InferenceLimitsRequest;
}
impl Unscoped for MatchLimitsRequested {}
/// `match:limits-result`
pub struct MatchLimitsResult;
impl Channel for MatchLimitsResult {
    const NAME: &'static str = "match:limits-result";
    type Payload = crate::types::InferenceLimitsResult;
}
impl Unscoped for MatchLimitsResult {}
/// `match:limits-failed`
pub struct MatchLimitsFailed;
impl Channel for MatchLimitsFailed {
    const NAME: &'static str = "match:limits-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for MatchLimitsFailed {}
/// `gather:requested`
pub struct GatherRequested;
impl Channel for GatherRequested {
    const NAME: &'static str = "gather:requested";
    type Payload = crate::types::GatherAnnotationRequest;
}
impl Unscoped for GatherRequested {}
/// `gather:complete`
pub struct GatherComplete;
impl Channel for GatherComplete {
    const NAME: &'static str = "gather:complete";
    type Payload = crate::types::GatherAnnotationComplete;
}
impl Unscoped for GatherComplete {}
/// `gather:failed`
pub struct GatherFailed;
impl Channel for GatherFailed {
    const NAME: &'static str = "gather:failed";
    type Payload = crate::types::GatherFailed;
}
impl Unscoped for GatherFailed {}
/// `gather:resource-requested`
pub struct GatherResourceRequested;
impl Channel for GatherResourceRequested {
    const NAME: &'static str = "gather:resource-requested";
    type Payload = crate::types::GatherResourceRequest;
}
impl Unscoped for GatherResourceRequested {}
/// `gather:resource-complete`
pub struct GatherResourceComplete;
impl Channel for GatherResourceComplete {
    const NAME: &'static str = "gather:resource-complete";
    type Payload = crate::types::GatherResourceComplete;
}
impl Unscoped for GatherResourceComplete {}
/// `gather:resource-failed`
pub struct GatherResourceFailed;
impl Channel for GatherResourceFailed {
    const NAME: &'static str = "gather:resource-failed";
    type Payload = crate::types::GatherResourceFailed;
}
impl Unscoped for GatherResourceFailed {}
/// `gather:summary-requested`
pub struct GatherSummaryRequested;
impl Channel for GatherSummaryRequested {
    const NAME: &'static str = "gather:summary-requested";
    type Payload = crate::types::GatherSummaryRequest;
}
impl Unscoped for GatherSummaryRequested {}
/// `gather:summary-result`
pub struct GatherSummaryResult;
impl Channel for GatherSummaryResult {
    const NAME: &'static str = "gather:summary-result";
    type Payload = Response<crate::types::ContextualSummaryResponse>;
}
impl Unscoped for GatherSummaryResult {}
/// `gather:summary-failed`
pub struct GatherSummaryFailed;
impl Channel for GatherSummaryFailed {
    const NAME: &'static str = "gather:summary-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for GatherSummaryFailed {}
/// `gather:referenced-by-requested`
pub struct GatherReferencedByRequested;
impl Channel for GatherReferencedByRequested {
    const NAME: &'static str = "gather:referenced-by-requested";
    type Payload = crate::types::GatherReferencedByRequest;
}
impl Unscoped for GatherReferencedByRequested {}
/// `gather:referenced-by-result`
pub struct GatherReferencedByResult;
impl Channel for GatherReferencedByResult {
    const NAME: &'static str = "gather:referenced-by-result";
    type Payload = crate::types::GatherReferencedByResult;
}
impl Unscoped for GatherReferencedByResult {}
/// `gather:referenced-by-failed`
pub struct GatherReferencedByFailed;
impl Channel for GatherReferencedByFailed {
    const NAME: &'static str = "gather:referenced-by-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for GatherReferencedByFailed {}
/// `gather:limits-requested`
pub struct GatherLimitsRequested;
impl Channel for GatherLimitsRequested {
    const NAME: &'static str = "gather:limits-requested";
    type Payload = crate::types::InferenceLimitsRequest;
}
impl Unscoped for GatherLimitsRequested {}
/// `gather:limits-result`
pub struct GatherLimitsResult;
impl Channel for GatherLimitsResult {
    const NAME: &'static str = "gather:limits-result";
    type Payload = crate::types::InferenceLimitsResult;
}
impl Unscoped for GatherLimitsResult {}
/// `gather:limits-failed`
pub struct GatherLimitsFailed;
impl Channel for GatherLimitsFailed {
    const NAME: &'static str = "gather:limits-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for GatherLimitsFailed {}
/// `browse:resource-requested`
pub struct BrowseResourceRequested;
impl Channel for BrowseResourceRequested {
    const NAME: &'static str = "browse:resource-requested";
    type Payload = crate::types::BrowseResourceRequest;
}
impl Unscoped for BrowseResourceRequested {}
/// `browse:resource-result`
pub struct BrowseResourceResult;
impl Channel for BrowseResourceResult {
    const NAME: &'static str = "browse:resource-result";
    type Payload = crate::types::BrowseResourceResult;
}
impl Unscoped for BrowseResourceResult {}
/// `browse:resource-failed`
pub struct BrowseResourceFailed;
impl Channel for BrowseResourceFailed {
    const NAME: &'static str = "browse:resource-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseResourceFailed {}
/// `browse:resources-requested`
pub struct BrowseResourcesRequested;
impl Channel for BrowseResourcesRequested {
    const NAME: &'static str = "browse:resources-requested";
    type Payload = crate::types::BrowseResourcesRequest;
}
impl Unscoped for BrowseResourcesRequested {}
/// `browse:resources-result`
pub struct BrowseResourcesResult;
impl Channel for BrowseResourcesResult {
    const NAME: &'static str = "browse:resources-result";
    type Payload = crate::types::BrowseResourcesResult;
}
impl Unscoped for BrowseResourcesResult {}
/// `browse:resources-failed`
pub struct BrowseResourcesFailed;
impl Channel for BrowseResourcesFailed {
    const NAME: &'static str = "browse:resources-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseResourcesFailed {}
/// `browse:annotation-requested`
pub struct BrowseAnnotationRequested;
impl Channel for BrowseAnnotationRequested {
    const NAME: &'static str = "browse:annotation-requested";
    type Payload = crate::types::BrowseAnnotationRequest;
}
impl Unscoped for BrowseAnnotationRequested {}
/// `browse:annotation-result`
pub struct BrowseAnnotationResult;
impl Channel for BrowseAnnotationResult {
    const NAME: &'static str = "browse:annotation-result";
    type Payload = crate::types::BrowseAnnotationResult;
}
impl Unscoped for BrowseAnnotationResult {}
/// `browse:annotation-failed`
pub struct BrowseAnnotationFailed;
impl Channel for BrowseAnnotationFailed {
    const NAME: &'static str = "browse:annotation-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseAnnotationFailed {}
/// `browse:events-requested`
pub struct BrowseEventsRequested;
impl Channel for BrowseEventsRequested {
    const NAME: &'static str = "browse:events-requested";
    type Payload = crate::types::BrowseEventsRequest;
}
impl Unscoped for BrowseEventsRequested {}
/// `browse:events-result`
pub struct BrowseEventsResult;
impl Channel for BrowseEventsResult {
    const NAME: &'static str = "browse:events-result";
    type Payload = crate::types::BrowseEventsResult;
}
impl Unscoped for BrowseEventsResult {}
/// `browse:events-failed`
pub struct BrowseEventsFailed;
impl Channel for BrowseEventsFailed {
    const NAME: &'static str = "browse:events-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseEventsFailed {}
/// `browse:annotation-history-requested`
pub struct BrowseAnnotationHistoryRequested;
impl Channel for BrowseAnnotationHistoryRequested {
    const NAME: &'static str = "browse:annotation-history-requested";
    type Payload = crate::types::BrowseAnnotationHistoryRequest;
}
impl Unscoped for BrowseAnnotationHistoryRequested {}
/// `browse:annotation-history-result`
pub struct BrowseAnnotationHistoryResult;
impl Channel for BrowseAnnotationHistoryResult {
    const NAME: &'static str = "browse:annotation-history-result";
    type Payload = crate::types::BrowseAnnotationHistoryResult;
}
impl Unscoped for BrowseAnnotationHistoryResult {}
/// `browse:annotation-history-failed`
pub struct BrowseAnnotationHistoryFailed;
impl Channel for BrowseAnnotationHistoryFailed {
    const NAME: &'static str = "browse:annotation-history-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseAnnotationHistoryFailed {}
/// `browse:entity-types-requested`
pub struct BrowseEntityTypesRequested;
impl Channel for BrowseEntityTypesRequested {
    const NAME: &'static str = "browse:entity-types-requested";
    type Payload = crate::types::BrowseEntityTypesRequest;
}
impl Unscoped for BrowseEntityTypesRequested {}
/// `browse:entity-types-result`
pub struct BrowseEntityTypesResult;
impl Channel for BrowseEntityTypesResult {
    const NAME: &'static str = "browse:entity-types-result";
    type Payload = crate::types::BrowseEntityTypesResult;
}
impl Unscoped for BrowseEntityTypesResult {}
/// `browse:entity-types-failed`
pub struct BrowseEntityTypesFailed;
impl Channel for BrowseEntityTypesFailed {
    const NAME: &'static str = "browse:entity-types-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseEntityTypesFailed {}
/// `browse:tag-schemas-requested`
pub struct BrowseTagSchemasRequested;
impl Channel for BrowseTagSchemasRequested {
    const NAME: &'static str = "browse:tag-schemas-requested";
    type Payload = crate::types::BrowseTagSchemasRequest;
}
impl Unscoped for BrowseTagSchemasRequested {}
/// `browse:tag-schemas-result`
pub struct BrowseTagSchemasResult;
impl Channel for BrowseTagSchemasResult {
    const NAME: &'static str = "browse:tag-schemas-result";
    type Payload = crate::types::BrowseTagSchemasResult;
}
impl Unscoped for BrowseTagSchemasResult {}
/// `browse:tag-schemas-failed`
pub struct BrowseTagSchemasFailed;
impl Channel for BrowseTagSchemasFailed {
    const NAME: &'static str = "browse:tag-schemas-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseTagSchemasFailed {}
/// `browse:engines-requested`
pub struct BrowseEnginesRequested;
impl Channel for BrowseEnginesRequested {
    const NAME: &'static str = "browse:engines-requested";
    type Payload = crate::types::BrowseEnginesRequest;
}
impl Unscoped for BrowseEnginesRequested {}
/// `browse:engines-result`
pub struct BrowseEnginesResult;
impl Channel for BrowseEnginesResult {
    const NAME: &'static str = "browse:engines-result";
    type Payload = crate::types::BrowseEnginesResult;
}
impl Unscoped for BrowseEnginesResult {}
/// `browse:engines-failed`
pub struct BrowseEnginesFailed;
impl Channel for BrowseEnginesFailed {
    const NAME: &'static str = "browse:engines-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseEnginesFailed {}
/// `browse:profiles-requested`
pub struct BrowseProfilesRequested;
impl Channel for BrowseProfilesRequested {
    const NAME: &'static str = "browse:profiles-requested";
    type Payload = crate::types::BrowseProfilesRequest;
}
impl Unscoped for BrowseProfilesRequested {}
/// `browse:profiles-result`
pub struct BrowseProfilesResult;
impl Channel for BrowseProfilesResult {
    const NAME: &'static str = "browse:profiles-result";
    type Payload = crate::types::BrowseProfilesResult;
}
impl Unscoped for BrowseProfilesResult {}
/// `browse:profiles-failed`
pub struct BrowseProfilesFailed;
impl Channel for BrowseProfilesFailed {
    const NAME: &'static str = "browse:profiles-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseProfilesFailed {}
/// `browse:kb-requested`
pub struct BrowseKbRequested;
impl Channel for BrowseKbRequested {
    const NAME: &'static str = "browse:kb-requested";
    type Payload = crate::types::BrowseKbRequest;
}
impl Unscoped for BrowseKbRequested {}
/// `browse:kb-result`
pub struct BrowseKbResult;
impl Channel for BrowseKbResult {
    const NAME: &'static str = "browse:kb-result";
    type Payload = crate::types::BrowseKbResult;
}
impl Unscoped for BrowseKbResult {}
/// `browse:kb-failed`
pub struct BrowseKbFailed;
impl Channel for BrowseKbFailed {
    const NAME: &'static str = "browse:kb-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseKbFailed {}
/// `browse:directory-requested`
pub struct BrowseDirectoryRequested;
impl Channel for BrowseDirectoryRequested {
    const NAME: &'static str = "browse:directory-requested";
    type Payload = crate::types::BrowseDirectoryRequest;
}
impl Unscoped for BrowseDirectoryRequested {}
/// `browse:directory-result`
pub struct BrowseDirectoryResult;
impl Channel for BrowseDirectoryResult {
    const NAME: &'static str = "browse:directory-result";
    type Payload = crate::types::BrowseDirectoryResult;
}
impl Unscoped for BrowseDirectoryResult {}
/// `browse:directory-failed`
pub struct BrowseDirectoryFailed;
impl Channel for BrowseDirectoryFailed {
    const NAME: &'static str = "browse:directory-failed";
    type Payload = crate::types::BrowseDirectoryFailed;
}
impl Unscoped for BrowseDirectoryFailed {}
/// `browse:conversations-requested`
pub struct BrowseConversationsRequested;
impl Channel for BrowseConversationsRequested {
    const NAME: &'static str = "browse:conversations-requested";
    type Payload = crate::types::BrowseConversationsRequest;
}
impl Unscoped for BrowseConversationsRequested {}
/// `browse:conversations-result`
pub struct BrowseConversationsResult;
impl Channel for BrowseConversationsResult {
    const NAME: &'static str = "browse:conversations-result";
    type Payload = crate::types::BrowseConversationsResult;
}
impl Unscoped for BrowseConversationsResult {}
/// `browse:conversations-failed`
pub struct BrowseConversationsFailed;
impl Channel for BrowseConversationsFailed {
    const NAME: &'static str = "browse:conversations-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for BrowseConversationsFailed {}
/// `browse:click`
pub struct BrowseClick;
impl Channel for BrowseClick {
    const NAME: &'static str = "browse:click";
    type Payload = crate::types::BrowseClickEvent;
}
impl Unscoped for BrowseClick {}
/// `browse:resource-open`
pub struct BrowseResourceOpen;
impl Channel for BrowseResourceOpen {
    const NAME: &'static str = "browse:resource-open";
    type Payload = crate::types::BrowseResourceOpenEvent;
}
impl Unscoped for BrowseResourceOpen {}
/// `browse:resource-viewed`
pub struct BrowseResourceViewed;
impl Channel for BrowseResourceViewed {
    const NAME: &'static str = "browse:resource-viewed";
    type Payload = crate::types::BrowseResourceViewedEvent;
}
impl Unscoped for BrowseResourceViewed {}
/// `browse:entity-type-clicked`
pub struct BrowseEntityTypeClicked;
impl Channel for BrowseEntityTypeClicked {
    const NAME: &'static str = "browse:entity-type-clicked";
    type Payload = crate::types::BrowseEntityTypeClickedEvent;
}
impl Unscoped for BrowseEntityTypeClicked {}
/// `panel:toggle`
pub struct PanelToggle;
impl Channel for PanelToggle {
    const NAME: &'static str = "panel:toggle";
    type Payload = crate::types::BrowsePanelToggleEvent;
}
impl Unscoped for PanelToggle {}
/// `panel:open`
pub struct PanelOpen;
impl Channel for PanelOpen {
    const NAME: &'static str = "panel:open";
    type Payload = crate::types::BrowsePanelOpenEvent;
}
impl Unscoped for PanelOpen {}
/// `panel:close`
pub struct PanelClose;
impl Channel for PanelClose {
    const NAME: &'static str = "panel:close";
    type Payload = Empty;
}
impl Unscoped for PanelClose {}
/// `shell:sidebar-toggle`
pub struct ShellSidebarToggle;
impl Channel for ShellSidebarToggle {
    const NAME: &'static str = "shell:sidebar-toggle";
    type Payload = Empty;
}
impl Unscoped for ShellSidebarToggle {}
/// `tabs:close`
pub struct TabsClose;
impl Channel for TabsClose {
    const NAME: &'static str = "tabs:close";
    type Payload = crate::types::BrowseResourceCloseEvent;
}
impl Unscoped for TabsClose {}
/// `tabs:reorder`
pub struct TabsReorder;
impl Channel for TabsReorder {
    const NAME: &'static str = "tabs:reorder";
    type Payload = crate::types::BrowseResourceReorderEvent;
}
impl Unscoped for TabsReorder {}
/// `nav:link-clicked`
pub struct NavLinkClicked;
impl Channel for NavLinkClicked {
    const NAME: &'static str = "nav:link-clicked";
    type Payload = crate::types::BrowseLinkClickedEvent;
}
impl Unscoped for NavLinkClicked {}
/// `nav:push`
pub struct NavPush;
impl Channel for NavPush {
    const NAME: &'static str = "nav:push";
    type Payload = crate::types::BrowseRouterPushEvent;
}
impl Unscoped for NavPush {}
/// `nav:external`
pub struct NavExternal;
impl Channel for NavExternal {
    const NAME: &'static str = "nav:external";
    type Payload = crate::types::BrowseExternalNavigateEvent;
}
impl Unscoped for NavExternal {}
/// `beckon:hover`
pub struct BeckonHover;
impl Channel for BeckonHover {
    const NAME: &'static str = "beckon:hover";
    type Payload = crate::types::BeckonHoverEvent;
}
impl Unscoped for BeckonHover {}
/// `beckon:focus`
pub struct BeckonFocus;
impl Channel for BeckonFocus {
    const NAME: &'static str = "beckon:focus";
    type Payload = crate::types::BeckonFocusEvent;
}
impl Unscoped for BeckonFocus {}
/// `beckon:sparkle`
pub struct BeckonSparkle;
impl Channel for BeckonSparkle {
    const NAME: &'static str = "beckon:sparkle";
    type Payload = crate::types::BeckonSparkleEvent;
}
impl Unscoped for BeckonSparkle {}
/// `job:assigned`
pub struct JobAssigned;
impl Channel for JobAssigned {
    const NAME: &'static str = "job:assigned";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for JobAssigned {}
impl Recorded for JobAssigned {
    type Event = crate::types::JobAssignedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `job:cancel-accepted`
pub struct JobCancelAccepted;
impl Channel for JobCancelAccepted {
    const NAME: &'static str = "job:cancel-accepted";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for JobCancelAccepted {}
impl Recorded for JobCancelAccepted {
    type Event = crate::types::JobCancelAcceptedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `job:released`
pub struct JobReleased;
impl Channel for JobReleased {
    const NAME: &'static str = "job:released";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for JobReleased {}
impl Recorded for JobReleased {
    type Event = crate::types::JobReleasedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `job:completed`
pub struct JobCompleted;
impl Channel for JobCompleted {
    const NAME: &'static str = "job:completed";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for JobCompleted {}
impl Recorded for JobCompleted {
    type Event = crate::types::JobCompletedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `job:failed`
pub struct JobFailed;
impl Channel for JobFailed {
    const NAME: &'static str = "job:failed";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for JobFailed {}
impl Recorded for JobFailed {
    type Event = crate::types::JobFailedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `job:cancelled`
pub struct JobCancelled;
impl Channel for JobCancelled {
    const NAME: &'static str = "job:cancelled";
    type Payload = crate::types::StoredEventResponse;
}
impl Scoped for JobCancelled {}
impl Recorded for JobCancelled {
    type Event = crate::types::JobCancelledPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `job:append`
pub struct JobAppend;
impl Channel for JobAppend {
    const NAME: &'static str = "job:append";
    type Payload = crate::types::JobAppendCommand;
}
impl Unscoped for JobAppend {}
/// `job:append-ok`
pub struct JobAppendOk;
impl Channel for JobAppendOk {
    const NAME: &'static str = "job:append-ok";
    type Payload = crate::types::JobAppendOk;
}
impl Unscoped for JobAppendOk {}
/// `job:append-failed`
pub struct JobAppendFailed;
impl Channel for JobAppendFailed {
    const NAME: &'static str = "job:append-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobAppendFailed {}
/// `job:report-progress`
pub struct JobReportProgress;
impl Channel for JobReportProgress {
    const NAME: &'static str = "job:report-progress";
    type Payload = crate::types::JobReportProgressCommand;
}
impl Unscoped for JobReportProgress {}
/// `job:checkpoint`
pub struct JobCheckpoint;
impl Channel for JobCheckpoint {
    const NAME: &'static str = "job:checkpoint";
    type Payload = crate::types::JobCheckpointCommand;
}
impl Unscoped for JobCheckpoint {}
/// `job:announce`
pub struct JobAnnounce;
impl Channel for JobAnnounce {
    const NAME: &'static str = "job:announce";
    type Payload = crate::types::JobAnnouncement;
}
impl Unscoped for JobAnnounce {}
/// `job:status-requested`
pub struct JobStatusRequested;
impl Channel for JobStatusRequested {
    const NAME: &'static str = "job:status-requested";
    type Payload = crate::types::JobStatusRequest;
}
impl Unscoped for JobStatusRequested {}
/// `job:list-requested`
pub struct JobListRequested;
impl Channel for JobListRequested {
    const NAME: &'static str = "job:list-requested";
    type Payload = crate::types::JobListRequest;
}
impl Unscoped for JobListRequested {}
/// `job:create`
pub struct JobCreate;
impl Channel for JobCreate {
    const NAME: &'static str = "job:create";
    type Payload = crate::types::JobCreateCommand;
}
impl Unscoped for JobCreate {}
/// `job:ask`
pub struct JobAsk;
impl Channel for JobAsk {
    const NAME: &'static str = "job:ask";
    type Payload = crate::types::JobAskCommand;
}
impl Unscoped for JobAsk {}
/// `job:take`
pub struct JobTake;
impl Channel for JobTake {
    const NAME: &'static str = "job:take";
    type Payload = crate::types::JobTakeCommand;
}
impl Unscoped for JobTake {}
/// `job:claim`
pub struct JobClaim;
impl Channel for JobClaim {
    const NAME: &'static str = "job:claim";
    type Payload = crate::types::JobClaimCommand;
}
impl Unscoped for JobClaim {}
/// `job:settle`
pub struct JobSettle;
impl Channel for JobSettle {
    const NAME: &'static str = "job:settle";
    type Payload = crate::types::JobSettleCommand;
}
impl Unscoped for JobSettle {}
/// `job:cancel-requested`
pub struct JobCancelRequested;
impl Channel for JobCancelRequested {
    const NAME: &'static str = "job:cancel-requested";
    type Payload = crate::types::JobCancelRequest;
}
impl Unscoped for JobCancelRequested {}
/// `job:register-workers`
pub struct JobRegisterWorkers;
impl Channel for JobRegisterWorkers {
    const NAME: &'static str = "job:register-workers";
    type Payload = crate::types::JobRegisterWorkersCommand;
}
impl Unscoped for JobRegisterWorkers {}
/// `job:workers-requested`
pub struct JobWorkersRequested;
impl Channel for JobWorkersRequested {
    const NAME: &'static str = "job:workers-requested";
    type Payload = crate::types::JobWorkersRequest;
}
impl Unscoped for JobWorkersRequested {}
/// `job:status-result`
pub struct JobStatusResult;
impl Channel for JobStatusResult {
    const NAME: &'static str = "job:status-result";
    type Payload = crate::types::JobStatusResult;
}
impl Unscoped for JobStatusResult {}
/// `job:status-failed`
pub struct JobStatusFailed;
impl Channel for JobStatusFailed {
    const NAME: &'static str = "job:status-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobStatusFailed {}
/// `job:list-result`
pub struct JobListResult;
impl Channel for JobListResult {
    const NAME: &'static str = "job:list-result";
    type Payload = crate::types::JobListResult;
}
impl Unscoped for JobListResult {}
/// `job:list-failed`
pub struct JobListFailed;
impl Channel for JobListFailed {
    const NAME: &'static str = "job:list-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobListFailed {}
/// `job:created`
pub struct JobCreated;
impl Channel for JobCreated {
    const NAME: &'static str = "job:created";
    type Payload = crate::types::JobCreatedResult;
}
impl Unscoped for JobCreated {}
/// `job:create-failed`
pub struct JobCreateFailed;
impl Channel for JobCreateFailed {
    const NAME: &'static str = "job:create-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobCreateFailed {}
/// `job:ask-ok`
pub struct JobAskOk;
impl Channel for JobAskOk {
    const NAME: &'static str = "job:ask-ok";
    type Payload = crate::types::JobCreatedResult;
}
impl Unscoped for JobAskOk {}
/// `job:ask-failed`
pub struct JobAskFailed;
impl Channel for JobAskFailed {
    const NAME: &'static str = "job:ask-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobAskFailed {}
/// `job:take-ok`
pub struct JobTakeOk;
impl Channel for JobTakeOk {
    const NAME: &'static str = "job:take-ok";
    type Payload = crate::types::JobTakeResult;
}
impl Unscoped for JobTakeOk {}
/// `job:take-failed`
pub struct JobTakeFailed;
impl Channel for JobTakeFailed {
    const NAME: &'static str = "job:take-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobTakeFailed {}
/// `job:claimed`
pub struct JobClaimed;
impl Channel for JobClaimed {
    const NAME: &'static str = "job:claimed";
    type Payload = crate::types::JobClaimedResult;
}
impl Unscoped for JobClaimed {}
/// `job:claim-failed`
pub struct JobClaimFailed;
impl Channel for JobClaimFailed {
    const NAME: &'static str = "job:claim-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobClaimFailed {}
/// `job:settle-ok`
pub struct JobSettleOk;
impl Channel for JobSettleOk {
    const NAME: &'static str = "job:settle-ok";
    type Payload = crate::types::JobSettleResult;
}
impl Unscoped for JobSettleOk {}
/// `job:settle-failed`
pub struct JobSettleFailed;
impl Channel for JobSettleFailed {
    const NAME: &'static str = "job:settle-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobSettleFailed {}
/// `job:cancel-ok`
pub struct JobCancelOk;
impl Channel for JobCancelOk {
    const NAME: &'static str = "job:cancel-ok";
    type Payload = crate::types::JobCancelResult;
}
impl Unscoped for JobCancelOk {}
/// `job:cancel-failed`
pub struct JobCancelFailed;
impl Channel for JobCancelFailed {
    const NAME: &'static str = "job:cancel-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobCancelFailed {}
/// `job:register-workers-ok`
pub struct JobRegisterWorkersOk;
impl Channel for JobRegisterWorkersOk {
    const NAME: &'static str = "job:register-workers-ok";
    type Payload = crate::types::JobRegisterWorkersResult;
}
impl Unscoped for JobRegisterWorkersOk {}
/// `job:register-workers-failed`
pub struct JobRegisterWorkersFailed;
impl Channel for JobRegisterWorkersFailed {
    const NAME: &'static str = "job:register-workers-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobRegisterWorkersFailed {}
/// `job:workers-result`
pub struct JobWorkersResult;
impl Channel for JobWorkersResult {
    const NAME: &'static str = "job:workers-result";
    type Payload = crate::types::JobWorkersResult;
}
impl Unscoped for JobWorkersResult {}
/// `job:workers-failed`
pub struct JobWorkersFailed;
impl Channel for JobWorkersFailed {
    const NAME: &'static str = "job:workers-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for JobWorkersFailed {}
/// `conversation:run-started`
pub struct ConversationRunStarted;
impl Channel for ConversationRunStarted {
    const NAME: &'static str = "conversation:run-started";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for ConversationRunStarted {}
impl Recorded for ConversationRunStarted {
    type Event = crate::types::RunStartedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `conversation:tools-called`
pub struct ConversationToolsCalled;
impl Channel for ConversationToolsCalled {
    const NAME: &'static str = "conversation:tools-called";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for ConversationToolsCalled {}
impl Recorded for ConversationToolsCalled {
    type Event = crate::types::ToolsCalledPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `conversation:tool-returned`
pub struct ConversationToolReturned;
impl Channel for ConversationToolReturned {
    const NAME: &'static str = "conversation:tool-returned";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for ConversationToolReturned {}
impl Recorded for ConversationToolReturned {
    type Event = crate::types::ToolReturnedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `conversation:run-ended`
pub struct ConversationRunEnded;
impl Channel for ConversationRunEnded {
    const NAME: &'static str = "conversation:run-ended";
    type Payload = crate::types::StoredEventResponse;
}
impl Unscoped for ConversationRunEnded {}
impl Recorded for ConversationRunEnded {
    type Event = crate::types::RunEndedPayload;
    fn event(stored: &Self::Payload) -> Result<Self::Event, serde_json::Error> {
        own(Self::NAME, &stored.r#type, &stored.id, &stored.payload)
    }
}
/// `conversation:start-run`
pub struct ConversationStartRun;
impl Channel for ConversationStartRun {
    const NAME: &'static str = "conversation:start-run";
    type Payload = crate::types::ConversationStartRunCommand;
}
impl Unscoped for ConversationStartRun {}
/// `conversation:start-run-ok`
pub struct ConversationStartRunOk;
impl Channel for ConversationStartRunOk {
    const NAME: &'static str = "conversation:start-run-ok";
    type Payload = Empty;
}
impl Unscoped for ConversationStartRunOk {}
/// `conversation:start-run-failed`
pub struct ConversationStartRunFailed;
impl Channel for ConversationStartRunFailed {
    const NAME: &'static str = "conversation:start-run-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for ConversationStartRunFailed {}
/// `conversation:call-tools`
pub struct ConversationCallTools;
impl Channel for ConversationCallTools {
    const NAME: &'static str = "conversation:call-tools";
    type Payload = crate::types::ConversationCallToolsCommand;
}
impl Unscoped for ConversationCallTools {}
/// `conversation:call-tools-ok`
pub struct ConversationCallToolsOk;
impl Channel for ConversationCallToolsOk {
    const NAME: &'static str = "conversation:call-tools-ok";
    type Payload = Empty;
}
impl Unscoped for ConversationCallToolsOk {}
/// `conversation:call-tools-failed`
pub struct ConversationCallToolsFailed;
impl Channel for ConversationCallToolsFailed {
    const NAME: &'static str = "conversation:call-tools-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for ConversationCallToolsFailed {}
/// `conversation:return-tool`
pub struct ConversationReturnTool;
impl Channel for ConversationReturnTool {
    const NAME: &'static str = "conversation:return-tool";
    type Payload = crate::types::ConversationReturnToolCommand;
}
impl Unscoped for ConversationReturnTool {}
/// `conversation:return-tool-ok`
pub struct ConversationReturnToolOk;
impl Channel for ConversationReturnToolOk {
    const NAME: &'static str = "conversation:return-tool-ok";
    type Payload = Empty;
}
impl Unscoped for ConversationReturnToolOk {}
/// `conversation:return-tool-failed`
pub struct ConversationReturnToolFailed;
impl Channel for ConversationReturnToolFailed {
    const NAME: &'static str = "conversation:return-tool-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for ConversationReturnToolFailed {}
/// `conversation:end-run`
pub struct ConversationEndRun;
impl Channel for ConversationEndRun {
    const NAME: &'static str = "conversation:end-run";
    type Payload = crate::types::ConversationEndRunCommand;
}
impl Unscoped for ConversationEndRun {}
/// `conversation:end-run-ok`
pub struct ConversationEndRunOk;
impl Channel for ConversationEndRunOk {
    const NAME: &'static str = "conversation:end-run-ok";
    type Payload = Empty;
}
impl Unscoped for ConversationEndRunOk {}
/// `conversation:end-run-failed`
pub struct ConversationEndRunFailed;
impl Channel for ConversationEndRunFailed {
    const NAME: &'static str = "conversation:end-run-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for ConversationEndRunFailed {}
/// `weave:applied`
///
/// Emitted by the Weaver after applying an event (or a batch's last event) for a resource to the
/// graph. `sequenceNumber` is the resource-stream sequence of the last applied event. Folded by the
/// Librarian's `WeaveProgress` into a process-local applied map that its `when_applied` barrier
/// awaits. The Weaver runs as its own process, so the signal reaches the fold over the bus.
pub struct WeaveApplied;
impl Channel for WeaveApplied {
    const NAME: &'static str = "weave:applied";
    type Payload = crate::types::WeaveApplied;
}
impl Unscoped for WeaveApplied {}
/// `smelt:settled`
pub struct SmeltSettled;
impl Channel for SmeltSettled {
    const NAME: &'static str = "smelt:settled";
    type Payload = crate::types::SmeltSettled;
}
impl Unscoped for SmeltSettled {}
/// `weave:rebuild`
pub struct WeaveRebuild;
impl Channel for WeaveRebuild {
    const NAME: &'static str = "weave:rebuild";
    type Payload = crate::types::WeaveRebuildCommand;
}
impl Unscoped for WeaveRebuild {}
/// `weave:rebuild-ok`
pub struct WeaveRebuildOk;
impl Channel for WeaveRebuildOk {
    const NAME: &'static str = "weave:rebuild-ok";
    type Payload = Empty;
}
impl Unscoped for WeaveRebuildOk {}
/// `weave:rebuild-failed`
pub struct WeaveRebuildFailed;
impl Channel for WeaveRebuildFailed {
    const NAME: &'static str = "weave:rebuild-failed";
    type Payload = crate::types::CommandError;
}
impl Unscoped for WeaveRebuildFailed {}
/// `settings:theme-changed`
pub struct SettingsThemeChanged;
impl Channel for SettingsThemeChanged {
    const NAME: &'static str = "settings:theme-changed";
    type Payload = crate::types::SettingsThemeChangedEvent;
}
impl Unscoped for SettingsThemeChanged {}
/// `settings:line-numbers-toggled`
pub struct SettingsLineNumbersToggled;
impl Channel for SettingsLineNumbersToggled {
    const NAME: &'static str = "settings:line-numbers-toggled";
    type Payload = Empty;
}
impl Unscoped for SettingsLineNumbersToggled {}
/// `settings:locale-changed`
pub struct SettingsLocaleChanged;
impl Channel for SettingsLocaleChanged {
    const NAME: &'static str = "settings:locale-changed";
    type Payload = crate::types::SettingsLocaleChangedEvent;
}
impl Unscoped for SettingsLocaleChanged {}
/// `settings:hover-delay-changed`
pub struct SettingsHoverDelayChanged;
impl Channel for SettingsHoverDelayChanged {
    const NAME: &'static str = "settings:hover-delay-changed";
    type Payload = crate::types::SettingsHoverDelayChangedEvent;
}
impl Unscoped for SettingsHoverDelayChanged {}
/// `bus:resume-gap`
///
/// Written by the `/bus/subscribe` handler when a scoped entry carries no `lastEventId`, and when
/// it cannot be honoured — the watermark is unparseable or names another scope, the record no
/// longer holds the events after it, or the record could not be read. The client falls back to
/// invalidating what it caches for that scope and re-reading it.
pub struct BusResumeGap;
impl Channel for BusResumeGap {
    const NAME: &'static str = "bus:resume-gap";
    type Payload = crate::types::BusResumeGap;
}
impl Unscoped for BusResumeGap {}
/// `session:joined`
pub struct SessionJoined;
impl Channel for SessionJoined {
    const NAME: &'static str = "session:joined";
    type Payload = crate::types::SessionJoinedEvent;
}
impl Unscoped for SessionJoined {}
/// `session:left`
pub struct SessionLeft;
impl Channel for SessionLeft {
    const NAME: &'static str = "session:left";
    type Payload = crate::types::SessionLeftEvent;
}
impl Unscoped for SessionLeft {}
impl Request for BindUpdateBody {
    type Result = BindBodyUpdated;
    type Failure = BindBodyUpdateFailed;
}
impl Request for BrowseResourceRequested {
    type Result = BrowseResourceResult;
    type Failure = BrowseResourceFailed;
}
impl Request for BrowseResourcesRequested {
    type Result = BrowseResourcesResult;
    type Failure = BrowseResourcesFailed;
}
impl Request for BrowseAnnotationRequested {
    type Result = BrowseAnnotationResult;
    type Failure = BrowseAnnotationFailed;
}
impl Request for BrowseAnnotationHistoryRequested {
    type Result = BrowseAnnotationHistoryResult;
    type Failure = BrowseAnnotationHistoryFailed;
}
impl Request for BrowseEventsRequested {
    type Result = BrowseEventsResult;
    type Failure = BrowseEventsFailed;
}
impl Request for BrowseEntityTypesRequested {
    type Result = BrowseEntityTypesResult;
    type Failure = BrowseEntityTypesFailed;
}
impl Request for BrowseTagSchemasRequested {
    type Result = BrowseTagSchemasResult;
    type Failure = BrowseTagSchemasFailed;
}
impl Request for BrowseEnginesRequested {
    type Result = BrowseEnginesResult;
    type Failure = BrowseEnginesFailed;
}
impl Request for BrowseProfilesRequested {
    type Result = BrowseProfilesResult;
    type Failure = BrowseProfilesFailed;
}
impl Request for BrowseKbRequested {
    type Result = BrowseKbResult;
    type Failure = BrowseKbFailed;
}
impl Request for BrowseDirectoryRequested {
    type Result = BrowseDirectoryResult;
    type Failure = BrowseDirectoryFailed;
}
impl Request for BrowseConversationsRequested {
    type Result = BrowseConversationsResult;
    type Failure = BrowseConversationsFailed;
}
impl Request for FrameAddEntityType {
    type Result = FrameEntityTypeAddOk;
    type Failure = FrameEntityTypeAddFailed;
}
impl Request for FrameAddTagSchema {
    type Result = FrameTagSchemaAddOk;
    type Failure = FrameTagSchemaAddFailed;
}
impl Request for GatherRequested {
    type Result = GatherComplete;
    type Failure = GatherFailed;
}
impl Request for GatherResourceRequested {
    type Result = GatherResourceComplete;
    type Failure = GatherResourceFailed;
}
impl Request for GatherSummaryRequested {
    type Result = GatherSummaryResult;
    type Failure = GatherSummaryFailed;
}
impl Request for GatherReferencedByRequested {
    type Result = GatherReferencedByResult;
    type Failure = GatherReferencedByFailed;
}
impl Request for GatherLimitsRequested {
    type Result = GatherLimitsResult;
    type Failure = GatherLimitsFailed;
}
impl Request for JobCreate {
    type Result = JobCreated;
    type Failure = JobCreateFailed;
}
impl Request for JobAsk {
    type Result = JobAskOk;
    type Failure = JobAskFailed;
}
impl Request for JobStatusRequested {
    type Result = JobStatusResult;
    type Failure = JobStatusFailed;
}
impl Request for JobListRequested {
    type Result = JobListResult;
    type Failure = JobListFailed;
}
impl Request for JobTake {
    type Result = JobTakeOk;
    type Failure = JobTakeFailed;
}
impl Request for JobClaim {
    type Result = JobClaimed;
    type Failure = JobClaimFailed;
}
impl Request for JobSettle {
    type Result = JobSettleOk;
    type Failure = JobSettleFailed;
}
impl Request for JobCancelRequested {
    type Result = JobCancelOk;
    type Failure = JobCancelFailed;
}
impl Request for JobRegisterWorkers {
    type Result = JobRegisterWorkersOk;
    type Failure = JobRegisterWorkersFailed;
}
impl Request for JobWorkersRequested {
    type Result = JobWorkersResult;
    type Failure = JobWorkersFailed;
}
impl Request for JobAppend {
    type Result = JobAppendOk;
    type Failure = JobAppendFailed;
}
impl Request for ConversationStartRun {
    type Result = ConversationStartRunOk;
    type Failure = ConversationStartRunFailed;
}
impl Request for ConversationCallTools {
    type Result = ConversationCallToolsOk;
    type Failure = ConversationCallToolsFailed;
}
impl Request for ConversationReturnTool {
    type Result = ConversationReturnToolOk;
    type Failure = ConversationReturnToolFailed;
}
impl Request for ConversationEndRun {
    type Result = ConversationEndRunOk;
    type Failure = ConversationEndRunFailed;
}
impl Request for MarkCreateRequest {
    type Result = MarkCreateOk;
    type Failure = MarkCreateFailed;
}
impl Request for MarkCommit {
    type Result = MarkCommitOk;
    type Failure = MarkCommitFailed;
}
impl Request for MarkDelete {
    type Result = MarkDeleteOk;
    type Failure = MarkDeleteFailed;
}
impl Request for MarkArchive {
    type Result = MarkArchiveOk;
    type Failure = MarkArchiveFailed;
}
impl Request for MarkUnarchive {
    type Result = MarkUnarchiveOk;
    type Failure = MarkUnarchiveFailed;
}
impl Request for MarkUpdateEntityTypes {
    type Result = MarkUpdateEntityTypesOk;
    type Failure = MarkUpdateEntityTypesFailed;
}
impl Request for MarkNameConversation {
    type Result = MarkNameConversationOk;
    type Failure = MarkNameConversationFailed;
}
impl Request for MatchSearchRequested {
    type Result = MatchSearchResults;
    type Failure = MatchSearchFailed;
}
impl Request for MatchResourcesRequested {
    type Result = MatchResourcesResult;
    type Failure = MatchResourcesFailed;
}
impl Request for MatchLimitsRequested {
    type Result = MatchLimitsResult;
    type Failure = MatchLimitsFailed;
}
impl Request for WeaveRebuild {
    type Result = WeaveRebuildOk;
    type Failure = WeaveRebuildFailed;
}
impl Request for YieldCreate {
    type Result = YieldCreateOk;
    type Failure = YieldCreateFailed;
}
impl Request for YieldClonePersist {
    type Result = YieldClonePersistOk;
    type Failure = YieldClonePersistFailed;
}
impl Request for YieldUpdate {
    type Result = YieldUpdateOk;
    type Failure = YieldUpdateFailed;
}
impl Request for YieldCloneCreate {
    type Result = YieldCloneCreated;
    type Failure = YieldCloneCreateFailed;
}
impl Request for YieldCloneResourceRequested {
    type Result = YieldCloneResourceResult;
    type Failure = YieldCloneResourceFailed;
}
impl Request for YieldCloneTokenRequested {
    type Result = YieldCloneTokenGenerated;
    type Failure = YieldCloneTokenFailed;
}
impl Request for YieldAddTurn {
    type Result = YieldAddTurnOk;
    type Failure = YieldAddTurnFailed;
}
/// What a payload on each channel must be, by the channel's name, as
/// `crate::required` holds a payload to it.
pub(crate) fn payload_shape(channel: &str) -> &'static crate::required::Shape {
    use crate::required::{Kind, NONE, Shape};
    match channel {
        "yield:created" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "yield:cloned" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "yield:updated" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "yield:moved" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "yield:representation-added" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "yield:representation-removed" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "yield:turn-added" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "yield:create" => &Shape {
            reference: Some("YieldCreateCommand"),
            ..NONE
        },
        "yield:clone-persist" => &Shape {
            reference: Some("YieldClonePersistCommand"),
            ..NONE
        },
        "yield:update" => &Shape {
            reference: Some("YieldUpdateCommand"),
            ..NONE
        },
        "yield:clone" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "yield:clone-token-requested" => &Shape {
            reference: Some("YieldCloneTokenRequest"),
            ..NONE
        },
        "yield:clone-resource-requested" => &Shape {
            reference: Some("YieldCloneResourceRequest"),
            ..NONE
        },
        "yield:clone-create" => &Shape {
            reference: Some("YieldCloneCreateCommand"),
            ..NONE
        },
        "yield:create-ok" => &Shape {
            reference: Some("YieldCreateOk"),
            ..NONE
        },
        "yield:create-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "yield:clone-persist-ok" => &Shape {
            reference: Some("YieldClonePersistOk"),
            ..NONE
        },
        "yield:clone-persist-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "yield:update-ok" => &Shape {
            reference: Some("YieldUpdateOk"),
            ..NONE
        },
        "yield:update-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "yield:clone-token-generated" => &Shape {
            kinds: Some(&[Kind::Object]),
            required: &["response"],
            members: &[(
                "response",
                Shape {
                    reference: Some("CloneResourceWithTokenResponse"),
                    ..NONE
                },
            )],
            ..NONE
        },
        "yield:clone-token-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "yield:clone-resource-result" => &Shape {
            kinds: Some(&[Kind::Object]),
            required: &["response"],
            members: &[(
                "response",
                Shape {
                    reference: Some("GetResourceByTokenResponse"),
                    ..NONE
                },
            )],
            ..NONE
        },
        "yield:clone-resource-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "yield:clone-created" => &Shape {
            reference: Some("YieldCloneCreated"),
            ..NONE
        },
        "yield:clone-create-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "yield:add-turn" => &Shape {
            reference: Some("YieldAddTurnCommand"),
            ..NONE
        },
        "yield:add-turn-ok" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "yield:add-turn-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "mark:added" => &Shape {
            reference: Some("EnrichedResourceEvent"),
            ..NONE
        },
        "mark:removed" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "mark:body-updated" => &Shape {
            reference: Some("EnrichedResourceEvent"),
            ..NONE
        },
        "mark:entity-tag-added" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "mark:entity-tag-removed" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "mark:archived" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "mark:unarchived" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "mark:conversation-named" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "mark:create-request" => &Shape {
            reference: Some("MarkCreateRequest"),
            ..NONE
        },
        "mark:delete" => &Shape {
            reference: Some("MarkDeleteCommand"),
            ..NONE
        },
        "mark:update-body" => &Shape {
            reference: Some("MarkUpdateBodyCommand"),
            ..NONE
        },
        "mark:archive" => &Shape {
            reference: Some("MarkArchiveCommand"),
            ..NONE
        },
        "mark:unarchive" => &Shape {
            reference: Some("MarkUnarchiveCommand"),
            ..NONE
        },
        "mark:update-entity-types" => &Shape {
            reference: Some("MarkUpdateEntityTypesCommand"),
            ..NONE
        },
        "mark:create-ok" => &Shape {
            reference: Some("MarkCreateOk"),
            ..NONE
        },
        "mark:create-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "mark:commit" => &Shape {
            reference: Some("MarkCommitCommand"),
            ..NONE
        },
        "mark:commit-ok" => &Shape {
            reference: Some("MarkCommitOk"),
            ..NONE
        },
        "mark:commit-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "mark:delete-ok" => &Shape {
            reference: Some("MarkDeleteOk"),
            ..NONE
        },
        "mark:delete-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "mark:archive-ok" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "mark:archive-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "mark:unarchive-ok" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "mark:unarchive-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "mark:update-entity-types-ok" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "mark:update-entity-types-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "mark:name-conversation" => &Shape {
            reference: Some("MarkNameConversationCommand"),
            ..NONE
        },
        "mark:name-conversation-ok" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "mark:name-conversation-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "mark:body-update-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "mark:requested" => &Shape {
            reference: Some("MarkRequestedEvent"),
            ..NONE
        },
        "mark:submit" => &Shape {
            reference: Some("MarkSubmitEvent"),
            ..NONE
        },
        "mark:create-error" => &Shape {
            reference: Some("ResourceErrorEvent"),
            ..NONE
        },
        "mark:delete-error" => &Shape {
            reference: Some("ResourceErrorEvent"),
            ..NONE
        },
        "bind:body-error" => &Shape {
            reference: Some("ResourceErrorEvent"),
            ..NONE
        },
        "frame:entity-type-added" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "frame:tag-schema-added" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "frame:add-entity-type" => &Shape {
            reference: Some("FrameAddEntityTypeCommand"),
            ..NONE
        },
        "frame:add-tag-schema" => &Shape {
            reference: Some("FrameAddTagSchemaCommand"),
            ..NONE
        },
        "frame:entity-type-add-ok" => &Shape {
            reference: Some("FrameAddOk"),
            ..NONE
        },
        "frame:entity-type-add-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "frame:tag-schema-add-ok" => &Shape {
            reference: Some("FrameAddOk"),
            ..NONE
        },
        "frame:tag-schema-add-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "principal:profiled" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "principal:profile" => &Shape {
            reference: Some("PrincipalProfileCommand"),
            ..NONE
        },
        "bind:initiate" => &Shape {
            reference: Some("BindInitiateCommand"),
            ..NONE
        },
        "bind:update-body" => &Shape {
            reference: Some("BindUpdateBodyCommand"),
            ..NONE
        },
        "bind:body-updated" => &Shape {
            reference: Some("BindBodyUpdated"),
            ..NONE
        },
        "bind:body-update-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "match:search-requested" => &Shape {
            reference: Some("MatchSearchRequest"),
            ..NONE
        },
        "match:search-results" => &Shape {
            reference: Some("MatchSearchResult"),
            ..NONE
        },
        "match:search-failed" => &Shape {
            reference: Some("MatchSearchFailed"),
            ..NONE
        },
        "match:resources-requested" => &Shape {
            reference: Some("MatchResourcesRequest"),
            ..NONE
        },
        "match:resources-result" => &Shape {
            reference: Some("MatchResourcesResult"),
            ..NONE
        },
        "match:resources-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "match:limits-requested" => &Shape {
            reference: Some("InferenceLimitsRequest"),
            ..NONE
        },
        "match:limits-result" => &Shape {
            reference: Some("InferenceLimitsResult"),
            ..NONE
        },
        "match:limits-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "gather:requested" => &Shape {
            reference: Some("GatherAnnotationRequest"),
            ..NONE
        },
        "gather:complete" => &Shape {
            reference: Some("GatherAnnotationComplete"),
            ..NONE
        },
        "gather:failed" => &Shape {
            reference: Some("GatherFailed"),
            ..NONE
        },
        "gather:resource-requested" => &Shape {
            reference: Some("GatherResourceRequest"),
            ..NONE
        },
        "gather:resource-complete" => &Shape {
            reference: Some("GatherResourceComplete"),
            ..NONE
        },
        "gather:resource-failed" => &Shape {
            reference: Some("GatherResourceFailed"),
            ..NONE
        },
        "gather:summary-requested" => &Shape {
            reference: Some("GatherSummaryRequest"),
            ..NONE
        },
        "gather:summary-result" => &Shape {
            kinds: Some(&[Kind::Object]),
            required: &["response"],
            members: &[(
                "response",
                Shape {
                    reference: Some("ContextualSummaryResponse"),
                    ..NONE
                },
            )],
            ..NONE
        },
        "gather:summary-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "gather:referenced-by-requested" => &Shape {
            reference: Some("GatherReferencedByRequest"),
            ..NONE
        },
        "gather:referenced-by-result" => &Shape {
            reference: Some("GatherReferencedByResult"),
            ..NONE
        },
        "gather:referenced-by-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "gather:limits-requested" => &Shape {
            reference: Some("InferenceLimitsRequest"),
            ..NONE
        },
        "gather:limits-result" => &Shape {
            reference: Some("InferenceLimitsResult"),
            ..NONE
        },
        "gather:limits-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:resource-requested" => &Shape {
            reference: Some("BrowseResourceRequest"),
            ..NONE
        },
        "browse:resource-result" => &Shape {
            reference: Some("BrowseResourceResult"),
            ..NONE
        },
        "browse:resource-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:resources-requested" => &Shape {
            reference: Some("BrowseResourcesRequest"),
            ..NONE
        },
        "browse:resources-result" => &Shape {
            reference: Some("BrowseResourcesResult"),
            ..NONE
        },
        "browse:resources-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:annotation-requested" => &Shape {
            reference: Some("BrowseAnnotationRequest"),
            ..NONE
        },
        "browse:annotation-result" => &Shape {
            reference: Some("BrowseAnnotationResult"),
            ..NONE
        },
        "browse:annotation-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:events-requested" => &Shape {
            reference: Some("BrowseEventsRequest"),
            ..NONE
        },
        "browse:events-result" => &Shape {
            reference: Some("BrowseEventsResult"),
            ..NONE
        },
        "browse:events-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:annotation-history-requested" => &Shape {
            reference: Some("BrowseAnnotationHistoryRequest"),
            ..NONE
        },
        "browse:annotation-history-result" => &Shape {
            reference: Some("BrowseAnnotationHistoryResult"),
            ..NONE
        },
        "browse:annotation-history-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:entity-types-requested" => &Shape {
            reference: Some("BrowseEntityTypesRequest"),
            ..NONE
        },
        "browse:entity-types-result" => &Shape {
            reference: Some("BrowseEntityTypesResult"),
            ..NONE
        },
        "browse:entity-types-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:tag-schemas-requested" => &Shape {
            reference: Some("BrowseTagSchemasRequest"),
            ..NONE
        },
        "browse:tag-schemas-result" => &Shape {
            reference: Some("BrowseTagSchemasResult"),
            ..NONE
        },
        "browse:tag-schemas-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:engines-requested" => &Shape {
            reference: Some("BrowseEnginesRequest"),
            ..NONE
        },
        "browse:engines-result" => &Shape {
            reference: Some("BrowseEnginesResult"),
            ..NONE
        },
        "browse:engines-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:profiles-requested" => &Shape {
            reference: Some("BrowseProfilesRequest"),
            ..NONE
        },
        "browse:profiles-result" => &Shape {
            reference: Some("BrowseProfilesResult"),
            ..NONE
        },
        "browse:profiles-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:kb-requested" => &Shape {
            reference: Some("BrowseKbRequest"),
            ..NONE
        },
        "browse:kb-result" => &Shape {
            reference: Some("BrowseKbResult"),
            ..NONE
        },
        "browse:kb-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:directory-requested" => &Shape {
            reference: Some("BrowseDirectoryRequest"),
            ..NONE
        },
        "browse:directory-result" => &Shape {
            reference: Some("BrowseDirectoryResult"),
            ..NONE
        },
        "browse:directory-failed" => &Shape {
            reference: Some("BrowseDirectoryFailed"),
            ..NONE
        },
        "browse:conversations-requested" => &Shape {
            reference: Some("BrowseConversationsRequest"),
            ..NONE
        },
        "browse:conversations-result" => &Shape {
            reference: Some("BrowseConversationsResult"),
            ..NONE
        },
        "browse:conversations-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "browse:click" => &Shape {
            reference: Some("BrowseClickEvent"),
            ..NONE
        },
        "browse:resource-open" => &Shape {
            reference: Some("BrowseResourceOpenEvent"),
            ..NONE
        },
        "browse:resource-viewed" => &Shape {
            reference: Some("BrowseResourceViewedEvent"),
            ..NONE
        },
        "browse:entity-type-clicked" => &Shape {
            reference: Some("BrowseEntityTypeClickedEvent"),
            ..NONE
        },
        "panel:toggle" => &Shape {
            reference: Some("BrowsePanelToggleEvent"),
            ..NONE
        },
        "panel:open" => &Shape {
            reference: Some("BrowsePanelOpenEvent"),
            ..NONE
        },
        "panel:close" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "shell:sidebar-toggle" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "tabs:close" => &Shape {
            reference: Some("BrowseResourceCloseEvent"),
            ..NONE
        },
        "tabs:reorder" => &Shape {
            reference: Some("BrowseResourceReorderEvent"),
            ..NONE
        },
        "nav:link-clicked" => &Shape {
            reference: Some("BrowseLinkClickedEvent"),
            ..NONE
        },
        "nav:push" => &Shape {
            reference: Some("BrowseRouterPushEvent"),
            ..NONE
        },
        "nav:external" => &Shape {
            reference: Some("BrowseExternalNavigateEvent"),
            ..NONE
        },
        "beckon:hover" => &Shape {
            reference: Some("BeckonHoverEvent"),
            ..NONE
        },
        "beckon:focus" => &Shape {
            reference: Some("BeckonFocusEvent"),
            ..NONE
        },
        "beckon:sparkle" => &Shape {
            reference: Some("BeckonSparkleEvent"),
            ..NONE
        },
        "job:assigned" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "job:cancel-accepted" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "job:released" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "job:completed" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "job:failed" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "job:cancelled" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "job:append" => &Shape {
            reference: Some("JobAppendCommand"),
            ..NONE
        },
        "job:append-ok" => &Shape {
            reference: Some("JobAppendOk"),
            ..NONE
        },
        "job:append-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "job:report-progress" => &Shape {
            reference: Some("JobReportProgressCommand"),
            ..NONE
        },
        "job:checkpoint" => &Shape {
            reference: Some("JobCheckpointCommand"),
            ..NONE
        },
        "job:announce" => &Shape {
            reference: Some("JobAnnouncement"),
            ..NONE
        },
        "job:status-requested" => &Shape {
            reference: Some("JobStatusRequest"),
            ..NONE
        },
        "job:list-requested" => &Shape {
            reference: Some("JobListRequest"),
            ..NONE
        },
        "job:create" => &Shape {
            reference: Some("JobCreateCommand"),
            ..NONE
        },
        "job:ask" => &Shape {
            reference: Some("JobAskCommand"),
            ..NONE
        },
        "job:take" => &Shape {
            reference: Some("JobTakeCommand"),
            ..NONE
        },
        "job:claim" => &Shape {
            reference: Some("JobClaimCommand"),
            ..NONE
        },
        "job:settle" => &Shape {
            reference: Some("JobSettleCommand"),
            ..NONE
        },
        "job:cancel-requested" => &Shape {
            reference: Some("JobCancelRequest"),
            ..NONE
        },
        "job:register-workers" => &Shape {
            reference: Some("JobRegisterWorkersCommand"),
            ..NONE
        },
        "job:workers-requested" => &Shape {
            reference: Some("JobWorkersRequest"),
            ..NONE
        },
        "job:status-result" => &Shape {
            reference: Some("JobStatusResult"),
            ..NONE
        },
        "job:status-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "job:list-result" => &Shape {
            reference: Some("JobListResult"),
            ..NONE
        },
        "job:list-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "job:created" => &Shape {
            reference: Some("JobCreatedResult"),
            ..NONE
        },
        "job:create-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "job:ask-ok" => &Shape {
            reference: Some("JobCreatedResult"),
            ..NONE
        },
        "job:ask-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "job:take-ok" => &Shape {
            reference: Some("JobTakeResult"),
            ..NONE
        },
        "job:take-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "job:claimed" => &Shape {
            reference: Some("JobClaimedResult"),
            ..NONE
        },
        "job:claim-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "job:settle-ok" => &Shape {
            reference: Some("JobSettleResult"),
            ..NONE
        },
        "job:settle-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "job:cancel-ok" => &Shape {
            reference: Some("JobCancelResult"),
            ..NONE
        },
        "job:cancel-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "job:register-workers-ok" => &Shape {
            reference: Some("JobRegisterWorkersResult"),
            ..NONE
        },
        "job:register-workers-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "job:workers-result" => &Shape {
            reference: Some("JobWorkersResult"),
            ..NONE
        },
        "job:workers-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "conversation:run-started" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "conversation:tools-called" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "conversation:tool-returned" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "conversation:run-ended" => &Shape {
            reference: Some("StoredEventResponse"),
            ..NONE
        },
        "conversation:start-run" => &Shape {
            reference: Some("ConversationStartRunCommand"),
            ..NONE
        },
        "conversation:start-run-ok" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "conversation:start-run-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "conversation:call-tools" => &Shape {
            reference: Some("ConversationCallToolsCommand"),
            ..NONE
        },
        "conversation:call-tools-ok" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "conversation:call-tools-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "conversation:return-tool" => &Shape {
            reference: Some("ConversationReturnToolCommand"),
            ..NONE
        },
        "conversation:return-tool-ok" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "conversation:return-tool-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "conversation:end-run" => &Shape {
            reference: Some("ConversationEndRunCommand"),
            ..NONE
        },
        "conversation:end-run-ok" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "conversation:end-run-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "weave:applied" => &Shape {
            reference: Some("WeaveApplied"),
            ..NONE
        },
        "smelt:settled" => &Shape {
            reference: Some("SmeltSettled"),
            ..NONE
        },
        "weave:rebuild" => &Shape {
            reference: Some("WeaveRebuildCommand"),
            ..NONE
        },
        "weave:rebuild-ok" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "weave:rebuild-failed" => &Shape {
            reference: Some("CommandError"),
            ..NONE
        },
        "settings:theme-changed" => &Shape {
            reference: Some("SettingsThemeChangedEvent"),
            ..NONE
        },
        "settings:line-numbers-toggled" => &Shape {
            kinds: Some(&[Kind::Object]),
            ..NONE
        },
        "settings:locale-changed" => &Shape {
            reference: Some("SettingsLocaleChangedEvent"),
            ..NONE
        },
        "settings:hover-delay-changed" => &Shape {
            reference: Some("SettingsHoverDelayChangedEvent"),
            ..NONE
        },
        "bus:resume-gap" => &Shape {
            reference: Some("BusResumeGap"),
            ..NONE
        },
        "session:joined" => &Shape {
            reference: Some("SessionJoinedEvent"),
            ..NONE
        },
        "session:left" => &Shape {
            reference: Some("SessionLeftEvent"),
            ..NONE
        },
        other => panic!("{other} is no channel of the registry"),
    }
}
