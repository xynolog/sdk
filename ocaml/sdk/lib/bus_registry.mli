(* Generated from bus/registry.json and its OpenAPI components; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/bus_modules.ml) *)

type 'schema component
type 'schema envelope
type 'schemas recorded
type empty
type void

type record_stream_kind =
  | Resource [@ocaml.doc "One resource: its own stream."]
  | Vocabulary [@ocaml.doc "The knowledge base's vocabulary."]
  | Principal [@ocaml.doc "One principal: its own stream."]
  | Conversation [@ocaml.doc "One conversation: its own stream."]
[@@ocaml.doc "What a stream of the record is of."]

type record_stream = {
  kind : record_stream_kind; [@ocaml.doc "What it is of."]
  named_by : string option;
      [@ocaml.doc
        "The member of the stored event that says which one, as a JSON \
         Pointer; absent where the record has one stream of the kind."]
}
[@@ocaml.doc "The stream of the record that an event is in."]

type channel_shape =
  | Schema of { component : string } [@ocaml.doc "A component."]
  | Envelope of { component : string }
      [@ocaml.doc "An object whose `response` is a component."]
  | Stored_event of {
      payload : string; [@ocaml.doc "The component of the event's own payload."]
      enriched : bool;
          [@ocaml.doc
            "Whether it is published with the annotation it changed, as the \
             view then holds it, in the event's `annotation`. That may be \
             absent: one the view does not hold is left out, and an event sent \
             again never has it."]
      stream : record_stream; [@ocaml.doc "The stream it is recorded in."]
    } [@ocaml.doc "A stored event: the channel carries an event of the record."]
  | Void [@ocaml.doc "Nothing."]
  | Empty [@ocaml.doc "An empty object."]
[@@ocaml.doc
  "What a channel's payload is. A component is a schema of Protocol's."]

type channel_kind =
  | Command
      [@ocaml.doc "A directive to the one handler that owns it. No reply."]
  | Event [@ocaml.doc "A fact, announced after it happened. No reply."]
[@@ocaml.doc
  "What a channel that crosses the wire outside any operation is for."]

type channel_audience =
  | Everyone [@ocaml.doc "Every full client subscribes to it."]
  | Scoped
      [@ocaml.doc
        "The clients that hold its resource's scope. A client that names the \
         channel on no scope hears it too."]
  | Declared
      [@ocaml.doc
        "Only a client that names it: a worker, a service or the gateway."]
[@@ocaml.doc
  "Who receives a channel that crosses the wire outside any operation."]

type channel_effect =
  | Writes [@ocaml.doc "It changes it."]
  | Reads [@ocaml.doc "It only asks it something."]
[@@ocaml.doc "What emitting a channel does to the knowledge base."]

type channel_delivery =
  | Positioned
      [@ocaml.doc
        "An event of the record, to a subscriber that holds its resource's \
         scope. What it missed is sent again while the record holds it, and \
         where it cannot be, `bus:resume-gap` says so on that scope. The event \
         is published with no scope too, and nothing replays that copy."]
  | Correlated
      [@ocaml.doc
        "The reply to a request, routed to the client that asked, and sent \
         again while it is retained."]
  | Passing [@ocaml.doc "Every other frame. Nothing replays it."]
[@@ocaml.doc
  "What a subscriber is promised about a frame on a channel when its stream \
   drops (protocol/contract/TRANSPORT-CONTRACT.md \194\167 Delivery)."]

type may_emit =
  | Anyone [@ocaml.doc "Any principal."]
  | Role of string [@ocaml.doc "A principal whose token carries this role."]
  | Nobody
      [@ocaml.doc
        "No principal: the channel never leaves a process, or the gateway \
         publishes it itself."]
[@@ocaml.doc
  "Who may emit a channel through the gateway's `POST /bus/emit` \
   (protocol/contract/RBAC.md \194\167 Who may emit a channel)."]

type channel_facts = {
  shape : channel_shape; [@ocaml.doc "What its payload is."]
  validate : string option;
      [@ocaml.doc
        "The component a payload emitted on it is validated against; absent \
         where it is validated against none. Having one does not say that it \
         may be emitted: the gateway asks who may emit it first."]
  kind : channel_kind option;
      [@ocaml.doc
        "Absent on an operation's channel, and on one that never crosses the \
         wire."]
  audience : channel_audience option;
      [@ocaml.doc
        "Absent on an operation's channel, and on one that never crosses the \
         wire. Absent does not mean one receiver."]
  effect_ : channel_effect option;
      [@ocaml.doc
        "Absent on every channel but a request and a command, which ask the \
         knowledge base to act: a reply and an event report what has already \
         happened. Absent does not mean it only reads."]
  in_process : bool; [@ocaml.doc "Whether it never crosses the wire."]
  may_emit : may_emit;
      [@ocaml.doc
        "Who may emit it through the gateway, as the registry's `mayEmit` \
         decides. The gateway refuses an emit from anyone else, before it \
         reads the payload. Whether one request is granted is the answering \
         service's, which may still refuse it."]
  instrument : bool;
      [@ocaml.doc
        "Whether its emitter may say what they did it with, in the payload's \
         `instrument`. A stored event has an instrument of its own, which this \
         is not about."]
  delivery : channel_delivery option;
      [@ocaml.doc "Absent exactly when the channel never crosses the wire."]
  stamps : string list;
      [@ocaml.doc
        "The stamp a gateway puts on a payload (`_userId`), where its \
         payload's schema declares it. Elsewhere it is the bus's, not the \
         payload's, and is left out of what a reader is given."]
}
[@@ocaml.doc
  "The facts of a channel: what Protocol's bus registry states of it, how it \
   is delivered, and the stamps its payload declares. What is absent is None."]

type 'a decoded
type decode_error = Invalid_json of string | Invalid_payload of Fault.t

val encode : 'a decoded -> string
val json : 'a decoded -> Yojson.Raw.t

type 'a channel
type ('request, 'result, 'failure) operation
type packed_channel = Channel : 'a channel -> packed_channel

type packed_operation =
  | Operation : ('request, 'result, 'failure) operation -> packed_operation

val decode : 'a channel -> string -> ('a decoded, decode_error) result
val decode_received : 'a channel -> string -> ('a decoded, decode_error) result
val name : 'a channel -> string
val facts : 'a channel -> channel_facts
val request : ('request, 'result, 'failure) operation -> 'request channel
val result : ('request, 'result, 'failure) operation -> 'result channel
val failure : ('request, 'result, 'failure) operation -> 'failure channel
val reply_names : ('request, 'result, 'failure) operation -> string list
val failure_names : ('request, 'result, 'failure) operation -> string list
val trace_field : string

val user_field : string
[@@ocaml.doc
  "The member of a payload that a gateway stamps with who emitted it."]

val stream_event : string

val channels : packed_channel list
[@@ocaml.doc "Every channel, in the order of the registry's event map."]

val operations : packed_operation list

val bridged_channels : packed_channel list
[@@ocaml.doc
  "The global channels a full client subscribes to: the replies to its \
   requests, and what every client is told."]

val scoped_channels : packed_channel list
[@@ocaml.doc
  "The channels a subscriber hears by holding their resource's scope."]

val persisted_event_types : string list
[@@ocaml.doc "The types of the events of the record."]

val limits_operations : packed_operation list
[@@ocaml.doc "The operations that ask what an inference engine's limits are."]

val channel_facts : (string * channel_facts) list
[@@ocaml.doc "Every channel's facts, by its name."]

module Channels : sig
  val yield_created :
    ([ `StoredEventResponse ] * [ `ResourceCreatedPayload ]) recorded channel

  val yield_cloned :
    ([ `StoredEventResponse ] * [ `ResourceClonedPayload ]) recorded channel

  val yield_updated :
    ([ `StoredEventResponse ] * [ `ResourceUpdatedPayload ]) recorded channel

  val yield_moved :
    ([ `StoredEventResponse ] * [ `ResourceMovedPayload ]) recorded channel

  val yield_representation_added :
    ([ `StoredEventResponse ] * [ `RepresentationAddedPayload ]) recorded
    channel

  val yield_representation_removed :
    ([ `StoredEventResponse ] * [ `RepresentationRemovedPayload ]) recorded
    channel

  val yield_turn_added :
    ([ `StoredEventResponse ] * [ `TurnAddedPayload ]) recorded channel

  val yield_create : [ `YieldCreateCommand ] component channel
  val yield_clone_persist : [ `YieldClonePersistCommand ] component channel
  val yield_update : [ `YieldUpdateCommand ] component channel
  val yield_clone : void channel

  val yield_clone_token_requested :
    [ `YieldCloneTokenRequest ] component channel

  val yield_clone_resource_requested :
    [ `YieldCloneResourceRequest ] component channel

  val yield_clone_create : [ `YieldCloneCreateCommand ] component channel
  val yield_create_ok : [ `YieldCreateOk ] component channel
  val yield_create_failed : [ `CommandError ] component channel
  val yield_clone_persist_ok : [ `YieldClonePersistOk ] component channel
  val yield_clone_persist_failed : [ `CommandError ] component channel
  val yield_update_ok : [ `YieldUpdateOk ] component channel
  val yield_update_failed : [ `CommandError ] component channel

  val yield_clone_token_generated :
    [ `CloneResourceWithTokenResponse ] envelope channel

  val yield_clone_token_failed : [ `CommandError ] component channel

  val yield_clone_resource_result :
    [ `GetResourceByTokenResponse ] envelope channel

  val yield_clone_resource_failed : [ `CommandError ] component channel
  val yield_clone_created : [ `YieldCloneCreated ] component channel
  val yield_clone_create_failed : [ `CommandError ] component channel
  val yield_add_turn : [ `YieldAddTurnCommand ] component channel
  val yield_add_turn_ok : empty channel
  val yield_add_turn_failed : [ `CommandError ] component channel

  val mark_added :
    ([ `EnrichedResourceEvent ] * [ `AnnotationAddedPayload ]) recorded channel

  val mark_removed :
    ([ `StoredEventResponse ] * [ `AnnotationRemovedPayload ]) recorded channel

  val mark_body_updated :
    ([ `EnrichedResourceEvent ] * [ `AnnotationBodyUpdatedPayload ]) recorded
    channel

  val mark_entity_tag_added :
    ([ `StoredEventResponse ] * [ `EntityTagChangedPayload ]) recorded channel

  val mark_entity_tag_removed :
    ([ `StoredEventResponse ] * [ `EntityTagChangedPayload ]) recorded channel

  val mark_archived :
    ([ `StoredEventResponse ] * [ `ResourceArchivedPayload ]) recorded channel

  val mark_unarchived :
    ([ `StoredEventResponse ] * [ `ResourceUnarchivedPayload ]) recorded channel

  val mark_conversation_named :
    ([ `StoredEventResponse ] * [ `ConversationNamedPayload ]) recorded channel

  val mark_create_request : [ `MarkCreateRequest ] component channel
  val mark_delete : [ `MarkDeleteCommand ] component channel
  val mark_update_body : [ `MarkUpdateBodyCommand ] component channel
  val mark_archive : [ `MarkArchiveCommand ] component channel
  val mark_unarchive : [ `MarkUnarchiveCommand ] component channel

  val mark_update_entity_types :
    [ `MarkUpdateEntityTypesCommand ] component channel

  val mark_create_ok : [ `MarkCreateOk ] component channel
  val mark_create_failed : [ `CommandError ] component channel

  val mark_commit : [ `MarkCommitCommand ] component channel
  [@@ocaml.doc
    "Persist a detection unit's annotations as ONE acknowledged batch. \
     Answered only after every annotation is in the event log, so a worker can \
     gate unit completion on durability instead of on emission \226\128\148 \
     which is what makes an Archivist outage a delay rather than silent data \
     loss."]

  val mark_commit_ok : [ `MarkCommitOk ] component channel
  val mark_commit_failed : [ `CommandError ] component channel
  val mark_delete_ok : [ `MarkDeleteOk ] component channel
  val mark_delete_failed : [ `CommandError ] component channel
  val mark_archive_ok : empty channel
  val mark_archive_failed : [ `CommandError ] component channel
  val mark_unarchive_ok : empty channel
  val mark_unarchive_failed : [ `CommandError ] component channel
  val mark_update_entity_types_ok : empty channel
  val mark_update_entity_types_failed : [ `CommandError ] component channel

  val mark_name_conversation :
    [ `MarkNameConversationCommand ] component channel

  val mark_name_conversation_ok : empty channel
  val mark_name_conversation_failed : [ `CommandError ] component channel
  val mark_body_update_failed : [ `CommandError ] component channel
  val mark_requested : [ `MarkRequestedEvent ] component channel
  val mark_submit : [ `MarkSubmitEvent ] component channel
  val mark_create_error : [ `ResourceErrorEvent ] component channel
  val mark_delete_error : [ `ResourceErrorEvent ] component channel
  val bind_body_error : [ `ResourceErrorEvent ] component channel

  val frame_entity_type_added :
    ([ `StoredEventResponse ] * [ `EntityTypeAddedPayload ]) recorded channel

  val frame_tag_schema_added :
    ([ `StoredEventResponse ] * [ `TagSchemaAddedPayload ]) recorded channel

  val frame_add_entity_type : [ `FrameAddEntityTypeCommand ] component channel
  val frame_add_tag_schema : [ `FrameAddTagSchemaCommand ] component channel
  val frame_entity_type_add_ok : [ `FrameAddOk ] component channel
  val frame_entity_type_add_failed : [ `CommandError ] component channel
  val frame_tag_schema_add_ok : [ `FrameAddOk ] component channel
  val frame_tag_schema_add_failed : [ `CommandError ] component channel

  val principal_profiled :
    ([ `StoredEventResponse ] * [ `PrincipalProfiledPayload ]) recorded channel

  val principal_profile : [ `PrincipalProfileCommand ] component channel
  val bind_initiate : [ `BindInitiateCommand ] component channel
  val bind_update_body : [ `BindUpdateBodyCommand ] component channel
  val bind_body_updated : [ `BindBodyUpdated ] component channel
  val bind_body_update_failed : [ `CommandError ] component channel
  val match_search_requested : [ `MatchSearchRequest ] component channel
  val match_search_results : [ `MatchSearchResult ] component channel
  val match_search_failed : [ `MatchSearchFailed ] component channel
  val match_resources_requested : [ `MatchResourcesRequest ] component channel
  val match_resources_result : [ `MatchResourcesResult ] component channel
  val match_resources_failed : [ `CommandError ] component channel
  val match_limits_requested : [ `InferenceLimitsRequest ] component channel
  val match_limits_result : [ `InferenceLimitsResult ] component channel
  val match_limits_failed : [ `CommandError ] component channel
  val gather_requested : [ `GatherAnnotationRequest ] component channel
  val gather_complete : [ `GatherAnnotationComplete ] component channel
  val gather_failed : [ `GatherFailed ] component channel
  val gather_resource_requested : [ `GatherResourceRequest ] component channel
  val gather_resource_complete : [ `GatherResourceComplete ] component channel
  val gather_resource_failed : [ `GatherResourceFailed ] component channel
  val gather_summary_requested : [ `GatherSummaryRequest ] component channel
  val gather_summary_result : [ `ContextualSummaryResponse ] envelope channel
  val gather_summary_failed : [ `CommandError ] component channel

  val gather_referenced_by_requested :
    [ `GatherReferencedByRequest ] component channel

  val gather_referenced_by_result :
    [ `GatherReferencedByResult ] component channel

  val gather_referenced_by_failed : [ `CommandError ] component channel
  val gather_limits_requested : [ `InferenceLimitsRequest ] component channel
  val gather_limits_result : [ `InferenceLimitsResult ] component channel
  val gather_limits_failed : [ `CommandError ] component channel
  val browse_resource_requested : [ `BrowseResourceRequest ] component channel
  val browse_resource_result : [ `BrowseResourceResult ] component channel
  val browse_resource_failed : [ `CommandError ] component channel
  val browse_resources_requested : [ `BrowseResourcesRequest ] component channel
  val browse_resources_result : [ `BrowseResourcesResult ] component channel
  val browse_resources_failed : [ `CommandError ] component channel

  val browse_annotation_requested :
    [ `BrowseAnnotationRequest ] component channel

  val browse_annotation_result : [ `BrowseAnnotationResult ] component channel
  val browse_annotation_failed : [ `CommandError ] component channel
  val browse_events_requested : [ `BrowseEventsRequest ] component channel
  val browse_events_result : [ `BrowseEventsResult ] component channel
  val browse_events_failed : [ `CommandError ] component channel

  val browse_annotation_history_requested :
    [ `BrowseAnnotationHistoryRequest ] component channel

  val browse_annotation_history_result :
    [ `BrowseAnnotationHistoryResult ] component channel

  val browse_annotation_history_failed : [ `CommandError ] component channel

  val browse_entity_types_requested :
    [ `BrowseEntityTypesRequest ] component channel

  val browse_entity_types_result :
    [ `BrowseEntityTypesResult ] component channel

  val browse_entity_types_failed : [ `CommandError ] component channel

  val browse_tag_schemas_requested :
    [ `BrowseTagSchemasRequest ] component channel

  val browse_tag_schemas_result : [ `BrowseTagSchemasResult ] component channel
  val browse_tag_schemas_failed : [ `CommandError ] component channel
  val browse_engines_requested : [ `BrowseEnginesRequest ] component channel
  val browse_engines_result : [ `BrowseEnginesResult ] component channel
  val browse_engines_failed : [ `CommandError ] component channel
  val browse_profiles_requested : [ `BrowseProfilesRequest ] component channel
  val browse_profiles_result : [ `BrowseProfilesResult ] component channel
  val browse_profiles_failed : [ `CommandError ] component channel
  val browse_kb_requested : [ `BrowseKbRequest ] component channel
  val browse_kb_result : [ `BrowseKbResult ] component channel
  val browse_kb_failed : [ `CommandError ] component channel
  val browse_directory_requested : [ `BrowseDirectoryRequest ] component channel
  val browse_directory_result : [ `BrowseDirectoryResult ] component channel
  val browse_directory_failed : [ `BrowseDirectoryFailed ] component channel

  val browse_conversations_requested :
    [ `BrowseConversationsRequest ] component channel

  val browse_conversations_result :
    [ `BrowseConversationsResult ] component channel

  val browse_conversations_failed : [ `CommandError ] component channel
  val browse_click : [ `BrowseClickEvent ] component channel
  val browse_resource_open : [ `BrowseResourceOpenEvent ] component channel
  val browse_resource_viewed : [ `BrowseResourceViewedEvent ] component channel

  val browse_entity_type_clicked :
    [ `BrowseEntityTypeClickedEvent ] component channel

  val panel_toggle : [ `BrowsePanelToggleEvent ] component channel
  val panel_open : [ `BrowsePanelOpenEvent ] component channel
  val panel_close : void channel
  val shell_sidebar_toggle : void channel
  val tabs_close : [ `BrowseResourceCloseEvent ] component channel
  val tabs_reorder : [ `BrowseResourceReorderEvent ] component channel
  val nav_link_clicked : [ `BrowseLinkClickedEvent ] component channel
  val nav_push : [ `BrowseRouterPushEvent ] component channel
  val nav_external : [ `BrowseExternalNavigateEvent ] component channel
  val beckon_hover : [ `BeckonHoverEvent ] component channel
  val beckon_focus : [ `BeckonFocusEvent ] component channel
  val beckon_sparkle : [ `BeckonSparkleEvent ] component channel

  val job_assigned :
    ([ `StoredEventResponse ] * [ `JobAssignedPayload ]) recorded channel

  val job_cancel_accepted :
    ([ `StoredEventResponse ] * [ `JobCancelAcceptedPayload ]) recorded channel

  val job_released :
    ([ `StoredEventResponse ] * [ `JobReleasedPayload ]) recorded channel

  val job_completed :
    ([ `StoredEventResponse ] * [ `JobCompletedPayload ]) recorded channel

  val job_failed :
    ([ `StoredEventResponse ] * [ `JobFailedPayload ]) recorded channel

  val job_cancelled :
    ([ `StoredEventResponse ] * [ `JobCancelledPayload ]) recorded channel

  val job_append : [ `JobAppendCommand ] component channel
  val job_append_ok : [ `JobAppendOk ] component channel
  val job_append_failed : [ `CommandError ] component channel
  val job_report_progress : [ `JobReportProgressCommand ] component channel
  val job_checkpoint : [ `JobCheckpointCommand ] component channel
  val job_announce : [ `JobAnnouncement ] component channel
  val job_status_requested : [ `JobStatusRequest ] component channel
  val job_list_requested : [ `JobListRequest ] component channel
  val job_create : [ `JobCreateCommand ] component channel
  val job_ask : [ `JobAskCommand ] component channel
  val job_take : [ `JobTakeCommand ] component channel
  val job_claim : [ `JobClaimCommand ] component channel
  val job_settle : [ `JobSettleCommand ] component channel
  val job_cancel_requested : [ `JobCancelRequest ] component channel
  val job_register_workers : [ `JobRegisterWorkersCommand ] component channel
  val job_workers_requested : [ `JobWorkersRequest ] component channel
  val job_status_result : [ `JobStatusResult ] component channel
  val job_status_failed : [ `CommandError ] component channel
  val job_list_result : [ `JobListResult ] component channel
  val job_list_failed : [ `CommandError ] component channel
  val job_created : [ `JobCreatedResult ] component channel
  val job_create_failed : [ `CommandError ] component channel
  val job_ask_ok : [ `JobCreatedResult ] component channel
  val job_ask_failed : [ `CommandError ] component channel
  val job_take_ok : [ `JobTakeResult ] component channel
  val job_take_failed : [ `CommandError ] component channel
  val job_claimed : [ `JobClaimedResult ] component channel
  val job_claim_failed : [ `CommandError ] component channel
  val job_settle_ok : [ `JobSettleResult ] component channel
  val job_settle_failed : [ `CommandError ] component channel
  val job_cancel_ok : [ `JobCancelResult ] component channel
  val job_cancel_failed : [ `CommandError ] component channel
  val job_register_workers_ok : [ `JobRegisterWorkersResult ] component channel
  val job_register_workers_failed : [ `CommandError ] component channel
  val job_workers_result : [ `JobWorkersResult ] component channel
  val job_workers_failed : [ `CommandError ] component channel

  val conversation_run_started :
    ([ `StoredEventResponse ] * [ `RunStartedPayload ]) recorded channel

  val conversation_tools_called :
    ([ `StoredEventResponse ] * [ `ToolsCalledPayload ]) recorded channel

  val conversation_tool_returned :
    ([ `StoredEventResponse ] * [ `ToolReturnedPayload ]) recorded channel

  val conversation_run_ended :
    ([ `StoredEventResponse ] * [ `RunEndedPayload ]) recorded channel

  val conversation_start_run :
    [ `ConversationStartRunCommand ] component channel

  val conversation_start_run_ok : empty channel
  val conversation_start_run_failed : [ `CommandError ] component channel

  val conversation_call_tools :
    [ `ConversationCallToolsCommand ] component channel

  val conversation_call_tools_ok : empty channel
  val conversation_call_tools_failed : [ `CommandError ] component channel

  val conversation_return_tool :
    [ `ConversationReturnToolCommand ] component channel

  val conversation_return_tool_ok : empty channel
  val conversation_return_tool_failed : [ `CommandError ] component channel
  val conversation_end_run : [ `ConversationEndRunCommand ] component channel
  val conversation_end_run_ok : empty channel
  val conversation_end_run_failed : [ `CommandError ] component channel

  val weave_applied : [ `WeaveApplied ] component channel
  [@@ocaml.doc
    "Emitted by the Weaver after applying an event (or a batch's last event) \
     for a resource to the graph. `sequenceNumber` is the resource-stream \
     sequence of the last applied event. Folded by the Librarian's \
     `WeaveProgress` into a process-local applied map that its `when_applied` \
     barrier awaits. The Weaver runs as its own process, so the signal reaches \
     the fold over the bus."]

  val smelt_settled : [ `SmeltSettled ] component channel
  val weave_rebuild : [ `WeaveRebuildCommand ] component channel
  val weave_rebuild_ok : empty channel
  val weave_rebuild_failed : [ `CommandError ] component channel
  val settings_theme_changed : [ `SettingsThemeChangedEvent ] component channel
  val settings_line_numbers_toggled : void channel

  val settings_locale_changed :
    [ `SettingsLocaleChangedEvent ] component channel

  val settings_hover_delay_changed :
    [ `SettingsHoverDelayChangedEvent ] component channel

  val bus_resume_gap : [ `BusResumeGap ] component channel
  [@@ocaml.doc
    "Written by the `/bus/subscribe` handler when a scoped entry carries no \
     `lastEventId`, and when it cannot be honoured \226\128\148 the watermark \
     is unparseable or names another scope, the record no longer holds the \
     events after it, or the record could not be read. The client falls back \
     to invalidating what it caches for that scope and re-reading it."]

  val session_joined : [ `SessionJoinedEvent ] component channel
  val session_left : [ `SessionLeftEvent ] component channel
end

module Operations : sig
  val bind_update_body :
    ( [ `BindUpdateBodyCommand ] component,
      [ `BindBodyUpdated ] component,
      [ `CommandError ] component )
    operation

  val browse_resource_requested :
    ( [ `BrowseResourceRequest ] component,
      [ `BrowseResourceResult ] component,
      [ `CommandError ] component )
    operation

  val browse_resources_requested :
    ( [ `BrowseResourcesRequest ] component,
      [ `BrowseResourcesResult ] component,
      [ `CommandError ] component )
    operation

  val browse_annotation_requested :
    ( [ `BrowseAnnotationRequest ] component,
      [ `BrowseAnnotationResult ] component,
      [ `CommandError ] component )
    operation

  val browse_annotation_history_requested :
    ( [ `BrowseAnnotationHistoryRequest ] component,
      [ `BrowseAnnotationHistoryResult ] component,
      [ `CommandError ] component )
    operation

  val browse_events_requested :
    ( [ `BrowseEventsRequest ] component,
      [ `BrowseEventsResult ] component,
      [ `CommandError ] component )
    operation

  val browse_entity_types_requested :
    ( [ `BrowseEntityTypesRequest ] component,
      [ `BrowseEntityTypesResult ] component,
      [ `CommandError ] component )
    operation

  val browse_tag_schemas_requested :
    ( [ `BrowseTagSchemasRequest ] component,
      [ `BrowseTagSchemasResult ] component,
      [ `CommandError ] component )
    operation

  val browse_engines_requested :
    ( [ `BrowseEnginesRequest ] component,
      [ `BrowseEnginesResult ] component,
      [ `CommandError ] component )
    operation

  val browse_profiles_requested :
    ( [ `BrowseProfilesRequest ] component,
      [ `BrowseProfilesResult ] component,
      [ `CommandError ] component )
    operation

  val browse_kb_requested :
    ( [ `BrowseKbRequest ] component,
      [ `BrowseKbResult ] component,
      [ `CommandError ] component )
    operation

  val browse_directory_requested :
    ( [ `BrowseDirectoryRequest ] component,
      [ `BrowseDirectoryResult ] component,
      [ `BrowseDirectoryFailed ] component )
    operation

  val browse_conversations_requested :
    ( [ `BrowseConversationsRequest ] component,
      [ `BrowseConversationsResult ] component,
      [ `CommandError ] component )
    operation

  val frame_add_entity_type :
    ( [ `FrameAddEntityTypeCommand ] component,
      [ `FrameAddOk ] component,
      [ `CommandError ] component )
    operation

  val frame_add_tag_schema :
    ( [ `FrameAddTagSchemaCommand ] component,
      [ `FrameAddOk ] component,
      [ `CommandError ] component )
    operation

  val gather_requested :
    ( [ `GatherAnnotationRequest ] component,
      [ `GatherAnnotationComplete ] component,
      [ `GatherFailed ] component )
    operation

  val gather_resource_requested :
    ( [ `GatherResourceRequest ] component,
      [ `GatherResourceComplete ] component,
      [ `GatherResourceFailed ] component )
    operation

  val gather_summary_requested :
    ( [ `GatherSummaryRequest ] component,
      [ `ContextualSummaryResponse ] envelope,
      [ `CommandError ] component )
    operation

  val gather_referenced_by_requested :
    ( [ `GatherReferencedByRequest ] component,
      [ `GatherReferencedByResult ] component,
      [ `CommandError ] component )
    operation

  val gather_limits_requested :
    ( [ `InferenceLimitsRequest ] component,
      [ `InferenceLimitsResult ] component,
      [ `CommandError ] component )
    operation

  val job_create :
    ( [ `JobCreateCommand ] component,
      [ `JobCreatedResult ] component,
      [ `CommandError ] component )
    operation

  val job_ask :
    ( [ `JobAskCommand ] component,
      [ `JobCreatedResult ] component,
      [ `CommandError ] component )
    operation

  val job_status_requested :
    ( [ `JobStatusRequest ] component,
      [ `JobStatusResult ] component,
      [ `CommandError ] component )
    operation

  val job_list_requested :
    ( [ `JobListRequest ] component,
      [ `JobListResult ] component,
      [ `CommandError ] component )
    operation

  val job_take :
    ( [ `JobTakeCommand ] component,
      [ `JobTakeResult ] component,
      [ `CommandError ] component )
    operation

  val job_claim :
    ( [ `JobClaimCommand ] component,
      [ `JobClaimedResult ] component,
      [ `CommandError ] component )
    operation

  val job_settle :
    ( [ `JobSettleCommand ] component,
      [ `JobSettleResult ] component,
      [ `CommandError ] component )
    operation

  val job_cancel_requested :
    ( [ `JobCancelRequest ] component,
      [ `JobCancelResult ] component,
      [ `CommandError ] component )
    operation

  val job_register_workers :
    ( [ `JobRegisterWorkersCommand ] component,
      [ `JobRegisterWorkersResult ] component,
      [ `CommandError ] component )
    operation

  val job_workers_requested :
    ( [ `JobWorkersRequest ] component,
      [ `JobWorkersResult ] component,
      [ `CommandError ] component )
    operation

  val job_append :
    ( [ `JobAppendCommand ] component,
      [ `JobAppendOk ] component,
      [ `CommandError ] component )
    operation

  val conversation_start_run :
    ( [ `ConversationStartRunCommand ] component,
      empty,
      [ `CommandError ] component )
    operation

  val conversation_call_tools :
    ( [ `ConversationCallToolsCommand ] component,
      empty,
      [ `CommandError ] component )
    operation

  val conversation_return_tool :
    ( [ `ConversationReturnToolCommand ] component,
      empty,
      [ `CommandError ] component )
    operation

  val conversation_end_run :
    ( [ `ConversationEndRunCommand ] component,
      empty,
      [ `CommandError ] component )
    operation

  val mark_create_request :
    ( [ `MarkCreateRequest ] component,
      [ `MarkCreateOk ] component,
      [ `CommandError ] component )
    operation

  val mark_commit :
    ( [ `MarkCommitCommand ] component,
      [ `MarkCommitOk ] component,
      [ `CommandError ] component )
    operation

  val mark_delete :
    ( [ `MarkDeleteCommand ] component,
      [ `MarkDeleteOk ] component,
      [ `CommandError ] component )
    operation

  val mark_archive :
    ( [ `MarkArchiveCommand ] component,
      empty,
      [ `CommandError ] component )
    operation

  val mark_unarchive :
    ( [ `MarkUnarchiveCommand ] component,
      empty,
      [ `CommandError ] component )
    operation

  val mark_update_entity_types :
    ( [ `MarkUpdateEntityTypesCommand ] component,
      empty,
      [ `CommandError ] component )
    operation

  val mark_name_conversation :
    ( [ `MarkNameConversationCommand ] component,
      empty,
      [ `CommandError ] component )
    operation

  val match_search_requested :
    ( [ `MatchSearchRequest ] component,
      [ `MatchSearchResult ] component,
      [ `MatchSearchFailed ] component )
    operation

  val match_resources_requested :
    ( [ `MatchResourcesRequest ] component,
      [ `MatchResourcesResult ] component,
      [ `CommandError ] component )
    operation

  val match_limits_requested :
    ( [ `InferenceLimitsRequest ] component,
      [ `InferenceLimitsResult ] component,
      [ `CommandError ] component )
    operation

  val weave_rebuild :
    ( [ `WeaveRebuildCommand ] component,
      empty,
      [ `CommandError ] component )
    operation

  val yield_create :
    ( [ `YieldCreateCommand ] component,
      [ `YieldCreateOk ] component,
      [ `CommandError ] component )
    operation

  val yield_clone_persist :
    ( [ `YieldClonePersistCommand ] component,
      [ `YieldClonePersistOk ] component,
      [ `CommandError ] component )
    operation

  val yield_update :
    ( [ `YieldUpdateCommand ] component,
      [ `YieldUpdateOk ] component,
      [ `CommandError ] component )
    operation

  val yield_clone_create :
    ( [ `YieldCloneCreateCommand ] component,
      [ `YieldCloneCreated ] component,
      [ `CommandError ] component )
    operation

  val yield_clone_resource_requested :
    ( [ `YieldCloneResourceRequest ] component,
      [ `GetResourceByTokenResponse ] envelope,
      [ `CommandError ] component )
    operation

  val yield_clone_token_requested :
    ( [ `YieldCloneTokenRequest ] component,
      [ `CloneResourceWithTokenResponse ] envelope,
      [ `CommandError ] component )
    operation

  val yield_add_turn :
    ( [ `YieldAddTurnCommand ] component,
      empty,
      [ `CommandError ] component )
    operation
end
