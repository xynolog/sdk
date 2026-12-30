(* Generated from every schema Protocol roots (codegen/lib/roots.ml), each record its tables state, each client type every SDK generates, and the sign-in store's entry (protocol/specs/src/sign-in-store/SignIn.json), through codegen/lib/required/shape.ml; do not edit.
   Regenerate: make generate (codegen/lib/required/ocaml.ml) *)

type 'schema t
type 'schema descriptor
type decode_error = Invalid_json of string | Invalid_payload of Fault.t
type packed = Descriptor : 'schema descriptor -> packed

val of_name : string -> packed option
val decode : 'schema descriptor -> string -> ('schema t, decode_error) result
val read : 'schema descriptor -> Yojson.Raw.t -> ('schema t, Fault.t) result
val encode : 'schema t -> string
val json : 'schema t -> Yojson.Raw.t
val name : 'schema descriptor -> string
val about_params : [ `AboutParams ] descriptor
val about_result : [ `AboutResult ] descriptor
val access_token : [ `AccessToken ] descriptor
val add_representation_response : [ `AddRepresentationResponse ] descriptor
val added_representation_role : [ `AddedRepresentationRole ] descriptor
val agent : [ `Agent ] descriptor
val agent_person : [ `AgentPerson ] descriptor
val agent_software : [ `AgentSoftware ] descriptor
val anchor_method : [ `AnchorMethod ] descriptor
val anchor_rect : [ `AnchorRect ] descriptor
val anchored_text : [ `AnchoredText ] descriptor
val anchored_text_absent : [ `AnchoredTextAbsent ] descriptor
val anchored_text_answer : [ `AnchoredTextAnswer ] descriptor
val anchored_text_fields : [ `AnchoredTextFields ] descriptor
val anchored_text_job_done : [ `AnchoredTextJobDone ] descriptor
val anchored_text_job_params : [ `AnchoredTextJobParams ] descriptor
val anchored_text_made : [ `AnchoredTextMade ] descriptor
val anchored_text_upload : [ `AnchoredTextUpload ] descriptor
val annotation : [ `Annotation ] descriptor
val annotation_added_payload : [ `AnnotationAddedPayload ] descriptor
val annotation_bodies : [ `AnnotationBodies ] descriptor
val annotation_body : [ `AnnotationBody ] descriptor

val annotation_body_updated_payload :
  [ `AnnotationBodyUpdatedPayload ] descriptor

val annotation_id : [ `AnnotationId ] descriptor
val annotation_reference : [ `AnnotationReference ] descriptor
val annotation_removed_payload : [ `AnnotationRemovedPayload ] descriptor
val annotation_selector : [ `AnnotationSelector ] descriptor
val annotation_target : [ `AnnotationTarget ] descriptor
val annotations_made : [ `AnnotationsMade ] descriptor
val api_version : [ `ApiVersion ] descriptor
val archivist_config : [ `ArchivistConfig ] descriptor
val archivist_engines : [ `ArchivistEngines ] descriptor
val archivist_events_response : [ `ArchivistEventsResponse ] descriptor
val archivist_health : [ `ArchivistHealth ] descriptor
val archivist_stream : [ `ArchivistStream ] descriptor
val archivist_stream_name : [ `ArchivistStreamName ] descriptor
val archivist_streams_response : [ `ArchivistStreamsResponse ] descriptor
val assessing_job_params : [ `AssessingJobParams ] descriptor
val assigned_job_append : [ `AssignedJobAppend ] descriptor
val attributed_event : [ `AttributedEvent ] descriptor
val auth_login_params : [ `AuthLoginParams ] descriptor
val auth_login_result : [ `AuthLoginResult ] descriptor
val auth_logout_params : [ `AuthLogoutParams ] descriptor
val auth_logout_result : [ `AuthLogoutResult ] descriptor
val beckon_focus_event : [ `BeckonFocusEvent ] descriptor
val beckon_hover_event : [ `BeckonHoverEvent ] descriptor
val beckon_sparkle_event : [ `BeckonSparkleEvent ] descriptor
val begin_authorization_options : [ `BeginAuthorizationOptions ] descriptor
val binary : [ `Binary ] descriptor
val bind_body_operation : [ `BindBodyOperation ] descriptor
val bind_body_updated : [ `BindBodyUpdated ] descriptor
val bind_initiate_command : [ `BindInitiateCommand ] descriptor
val bind_update_body_command : [ `BindUpdateBodyCommand ] descriptor
val body_operation : [ `BodyOperation ] descriptor
val body_operation_add : [ `BodyOperationAdd ] descriptor
val body_operation_remove : [ `BodyOperationRemove ] descriptor
val body_operation_replace : [ `BodyOperationReplace ] descriptor
val body_purpose : [ `BodyPurpose ] descriptor

val browse_annotation_history_request :
  [ `BrowseAnnotationHistoryRequest ] descriptor

val browse_annotation_history_result :
  [ `BrowseAnnotationHistoryResult ] descriptor

val browse_annotation_request : [ `BrowseAnnotationRequest ] descriptor
val browse_annotation_result : [ `BrowseAnnotationResult ] descriptor
val browse_click_event : [ `BrowseClickEvent ] descriptor
val browse_conversations_request : [ `BrowseConversationsRequest ] descriptor
val browse_conversations_result : [ `BrowseConversationsResult ] descriptor
val browse_directory_failed : [ `BrowseDirectoryFailed ] descriptor
val browse_directory_request : [ `BrowseDirectoryRequest ] descriptor
val browse_directory_result : [ `BrowseDirectoryResult ] descriptor

val browse_directory_result_response :
  [ `BrowseDirectoryResultResponse ] descriptor

val browse_engines_request : [ `BrowseEnginesRequest ] descriptor
val browse_engines_result : [ `BrowseEnginesResult ] descriptor

val browse_entity_type_clicked_event :
  [ `BrowseEntityTypeClickedEvent ] descriptor

val browse_entity_types_request : [ `BrowseEntityTypesRequest ] descriptor
val browse_entity_types_result : [ `BrowseEntityTypesResult ] descriptor
val browse_events_request : [ `BrowseEventsRequest ] descriptor
val browse_events_result : [ `BrowseEventsResult ] descriptor
val browse_external_navigate_event : [ `BrowseExternalNavigateEvent ] descriptor
val browse_kb_request : [ `BrowseKbRequest ] descriptor
val browse_kb_result : [ `BrowseKbResult ] descriptor
val browse_link_clicked_event : [ `BrowseLinkClickedEvent ] descriptor
val browse_panel_open_event : [ `BrowsePanelOpenEvent ] descriptor
val browse_panel_toggle_event : [ `BrowsePanelToggleEvent ] descriptor
val browse_profiles_request : [ `BrowseProfilesRequest ] descriptor
val browse_profiles_result : [ `BrowseProfilesResult ] descriptor
val browse_resource_close_event : [ `BrowseResourceCloseEvent ] descriptor
val browse_resource_open_event : [ `BrowseResourceOpenEvent ] descriptor
val browse_resource_reorder_event : [ `BrowseResourceReorderEvent ] descriptor
val browse_resource_request : [ `BrowseResourceRequest ] descriptor
val browse_resource_result : [ `BrowseResourceResult ] descriptor
val browse_resource_viewed_event : [ `BrowseResourceViewedEvent ] descriptor
val browse_resources_request : [ `BrowseResourcesRequest ] descriptor
val browse_resources_result : [ `BrowseResourcesResult ] descriptor
val browse_router_push_event : [ `BrowseRouterPushEvent ] descriptor
val browse_tag_schemas_request : [ `BrowseTagSchemasRequest ] descriptor
val browse_tag_schemas_result : [ `BrowseTagSchemasResult ] descriptor
val bus_emit_accepted : [ `BusEmitAccepted ] descriptor
val bus_emit_request : [ `BusEmitRequest ] descriptor
val bus_event_message : [ `BusEventMessage ] descriptor
val bus_frame : [ `BusFrame ] descriptor
val bus_ping_message : [ `BusPingMessage ] descriptor
val bus_resume_gap : [ `BusResumeGap ] descriptor
val bus_stream_message : [ `BusStreamMessage ] descriptor
val bus_subscribe_request : [ `BusSubscribeRequest ] descriptor
val cache_status : [ `CacheStatus ] descriptor
val call_id : [ `CallId ] descriptor
val cancel_accepted_job_append : [ `CancelAcceptedJobAppend ] descriptor
val cancelled : [ `Cancelled ] descriptor
val cancelled_job_append : [ `CancelledJobAppend ] descriptor
val channel_name : [ `ChannelName ] descriptor
val claim_options : [ `ClaimOptions ] descriptor
val claim_refusal : [ `ClaimRefusal ] descriptor
val client_connection_states : [ `ClientConnectionStates ] descriptor
val client_option_defaults : [ `ClientOptionDefaults ] descriptor
val client_refresh : [ `ClientRefresh ] descriptor
val client_secret_form : [ `ClientSecretForm ] descriptor
val client_testing : [ `ClientTesting ] descriptor

val clone_resource_with_token_response :
  [ `CloneResourceWithTokenResponse ] descriptor

val codespace_root : [ `CodespaceRoot ] descriptor
val command_error : [ `CommandError ] descriptor
val commenting_job_params : [ `CommentingJobParams ] descriptor
val completed_job_append : [ `CompletedJobAppend ] descriptor
val completed_job_settle_command : [ `CompletedJobSettleCommand ] descriptor
val conformance_bus_fetch : [ `ConformanceBusFetch ] descriptor
val conformance_case : [ `ConformanceCase ] descriptor
val conformance_driver_line : [ `ConformanceDriverLine ] descriptor
val conformance_failure : [ `ConformanceFailure ] descriptor
val conformance_held_job : [ `ConformanceHeldJob ] descriptor
val conformance_http_fetch : [ `ConformanceHttpFetch ] descriptor
val conformance_implementations : [ `ConformanceImplementations ] descriptor
val conformance_step : [ `ConformanceStep ] descriptor
val connection_identity : [ `ConnectionIdentity ] descriptor
val connection_state : [ `ConnectionState ] descriptor
val content_format : [ `ContentFormat ] descriptor
val contextual_summary_response : [ `ContextualSummaryResponse ] descriptor
val control_cli : [ `ControlCli ] descriptor
val control_rpc_codes : [ `ControlRpcCodes ] descriptor
val control_sender : [ `ControlSender ] descriptor
val conversation : [ `Conversation ] descriptor

val conversation_call_tools_command :
  [ `ConversationCallToolsCommand ] descriptor

val conversation_end_run_command : [ `ConversationEndRunCommand ] descriptor
val conversation_id : [ `ConversationId ] descriptor
val conversation_named_payload : [ `ConversationNamedPayload ] descriptor
val conversation_reference : [ `ConversationReference ] descriptor

val conversation_return_tool_command :
  [ `ConversationReturnToolCommand ] descriptor

val conversation_run : [ `ConversationRun ] descriptor
val conversation_run_detail : [ `ConversationRunDetail ] descriptor
val conversation_run_state : [ `ConversationRunState ] descriptor
val conversation_start_run_command : [ `ConversationStartRunCommand ] descriptor
val conversation_summary : [ `ConversationSummary ] descriptor
val conversation_turn : [ `ConversationTurn ] descriptor
val create_annotation_request : [ `CreateAnnotationRequest ] descriptor
val create_from_token_options : [ `CreateFromTokenOptions ] descriptor
val create_resource_response : [ `CreateResourceResponse ] descriptor
val cursors_path : [ `CursorsPath ] descriptor
val delegation_failure_code : [ `DelegationFailureCode ] descriptor
val delivered : [ `Delivered ] descriptor
val derived_file : [ `DerivedFile ] descriptor
val derived_text_media_type : [ `DerivedTextMediaType ] descriptor
val device_code : [ `DeviceCode ] descriptor
val dir_entry : [ `DirEntry ] descriptor
val directory_entry : [ `DirectoryEntry ] descriptor
val discovered_kb : [ `DiscoveredKB ] descriptor
val dispatcher_config : [ `DispatcherConfig ] descriptor
val dispatcher_health : [ `DispatcherHealth ] descriptor
val embedding_config : [ `EmbeddingConfig ] descriptor
val engine : [ `Engine ] descriptor
val engine_entry : [ `EngineEntry ] descriptor
val engine_limits : [ `EngineLimits ] descriptor
val engine_with_limits : [ `EngineWithLimits ] descriptor
val engines_with_limits : [ `EnginesWithLimits ] descriptor
val enriched_resource_event : [ `EnrichedResourceEvent ] descriptor
val entity_tag_changed_payload : [ `EntityTagChangedPayload ] descriptor
val entity_type_added_payload : [ `EntityTypeAddedPayload ] descriptor
val entity_types_projection : [ `EntityTypesProjection ] descriptor
val envelope : [ `Envelope ] descriptor
val ephemeral_event_id : [ `EphemeralEventId ] descriptor
val error_data : [ `ErrorData ] descriptor
val error_response : [ `ErrorResponse ] descriptor
val errors_codes : [ `ErrorsCodes ] descriptor
val event_metadata : [ `EventMetadata ] descriptor
val expected : [ `Expected ] descriptor
val extracted_text : [ `ExtractedText ] descriptor
val extraction_declined : [ `ExtractionDeclined ] descriptor
val extraction_declined_reason : [ `ExtractionDeclinedReason ] descriptor
val extraction_method : [ `ExtractionMethod ] descriptor
val extraction_outcome : [ `ExtractionOutcome ] descriptor
val failed_job_append : [ `FailedJobAppend ] descriptor
val failed_job_settle_command : [ `FailedJobSettleCommand ] descriptor
val failure_class : [ `FailureClass ] descriptor
val fault : [ `Fault ] descriptor
val field_fault : [ `FieldFault ] descriptor
val file_entry : [ `FileEntry ] descriptor
val follower_following : [ `FollowerFollowing ] descriptor
val fragment_selector : [ `FragmentSelector ] descriptor
val frame_add_entity_type_command : [ `FrameAddEntityTypeCommand ] descriptor
val frame_add_ok : [ `FrameAddOk ] descriptor
val frame_add_ok_response : [ `FrameAddOkResponse ] descriptor
val frame_add_tag_schema_command : [ `FrameAddTagSchemaCommand ] descriptor
val frame_refusal : [ `FrameRefusal ] descriptor
val frame_refusal_reason : [ `FrameRefusalReason ] descriptor
val gateway_config : [ `GatewayConfig ] descriptor
val gather_annotation_complete : [ `GatherAnnotationComplete ] descriptor
val gather_annotation_options : [ `GatherAnnotationOptions ] descriptor
val gather_annotation_request : [ `GatherAnnotationRequest ] descriptor
val gather_failed : [ `GatherFailed ] descriptor
val gather_referenced_by_request : [ `GatherReferencedByRequest ] descriptor
val gather_referenced_by_result : [ `GatherReferencedByResult ] descriptor
val gather_resource_complete : [ `GatherResourceComplete ] descriptor
val gather_resource_failed : [ `GatherResourceFailed ] descriptor
val gather_resource_options : [ `GatherResourceOptions ] descriptor
val gather_resource_request : [ `GatherResourceRequest ] descriptor

val gather_resource_request_options :
  [ `GatherResourceRequestOptions ] descriptor

val gather_summary_request : [ `GatherSummaryRequest ] descriptor
val gathered_context : [ `GatheredContext ] descriptor
val generation_job_params : [ `GenerationJobParams ] descriptor
val generation_job_request : [ `GenerationJobRequest ] descriptor

val get_annotation_history_response :
  [ `GetAnnotationHistoryResponse ] descriptor

val get_annotation_response : [ `GetAnnotationResponse ] descriptor
val get_annotations_response : [ `GetAnnotationsResponse ] descriptor
val get_entity_types_response : [ `GetEntityTypesResponse ] descriptor
val get_events_response : [ `GetEventsResponse ] descriptor
val get_referenced_by_response : [ `GetReferencedByResponse ] descriptor
val get_resource_by_token_response : [ `GetResourceByTokenResponse ] descriptor
val get_resource_response : [ `GetResourceResponse ] descriptor
val get_tag_schemas_response : [ `GetTagSchemasResponse ] descriptor
val given_text_kind : [ `GivenTextKind ] descriptor
val given_text_upload : [ `GivenTextUpload ] descriptor
val graph_annotation_node : [ `GraphAnnotationNode ] descriptor
val graph_citer : [ `GraphCiter ] descriptor
val graph_config : [ `GraphConfig ] descriptor
val graph_connection : [ `GraphConnection ] descriptor
val graph_resource_node : [ `GraphResourceNode ] descriptor
val health_response : [ `HealthResponse ] descriptor
val held_job_record : [ `HeldJobRecord ] descriptor
val held_job_stall : [ `HeldJobStall ] descriptor
val highlighting_job_params : [ `HighlightingJobParams ] descriptor
val host_port : [ `HostPort ] descriptor
val http_endpoint : [ `HttpEndpoint ] descriptor
val http_status : [ `HttpStatus ] descriptor
val identifiers_kinds : [ `IdentifiersKinds ] descriptor
val identity_user : [ `IdentityUser ] descriptor
val identity_useradd_params : [ `IdentityUseraddParams ] descriptor
val identity_useradd_result : [ `IdentityUseraddResult ] descriptor
val identity_users_list_params : [ `IdentityUsersListParams ] descriptor
val identity_users_list_result : [ `IdentityUsersListResult ] descriptor
val identity_worker : [ `IdentityWorker ] descriptor
val identity_workers_grant_params : [ `IdentityWorkersGrantParams ] descriptor
val identity_workers_grant_result : [ `IdentityWorkersGrantResult ] descriptor
val identity_workers_list_params : [ `IdentityWorkersListParams ] descriptor
val identity_workers_list_result : [ `IdentityWorkersListResult ] descriptor
val identity_workers_revoke_params : [ `IdentityWorkersRevokeParams ] descriptor
val image : [ `Image ] descriptor
val incoming_reference : [ `IncomingReference ] descriptor
val inference : [ `Inference ] descriptor
val inference_limits : [ `InferenceLimits ] descriptor
val inference_limits_request : [ `InferenceLimitsRequest ] descriptor
val inference_limits_result : [ `InferenceLimitsResult ] descriptor
val inference_provider : [ `InferenceProvider ] descriptor
val instrument : [ `Instrument ] descriptor
val issued_tokens : [ `IssuedTokens ] descriptor
val issuer : [ `Issuer ] descriptor
val janus_graph_config : [ `JanusGraphConfig ] descriptor
val job : [ `Job ] descriptor
val job_announcement : [ `JobAnnouncement ] descriptor
val job_append_command : [ `JobAppendCommand ] descriptor
val job_append_event : [ `JobAppendEvent ] descriptor
val job_append_ok : [ `JobAppendOk ] descriptor
val job_append_ok_response : [ `JobAppendOkResponse ] descriptor
val job_ask_command : [ `JobAskCommand ] descriptor
val job_assigned_payload : [ `JobAssignedPayload ] descriptor
val job_attempt : [ `JobAttempt ] descriptor
val job_cancel_accepted_payload : [ `JobCancelAcceptedPayload ] descriptor
val job_cancel_request : [ `JobCancelRequest ] descriptor
val job_cancel_result : [ `JobCancelResult ] descriptor
val job_cancelled : [ `JobCancelled ] descriptor
val job_cancelled_payload : [ `JobCancelledPayload ] descriptor
val job_checkpoint : [ `JobCheckpoint ] descriptor
val job_checkpoint_command : [ `JobCheckpointCommand ] descriptor
val job_claim_command : [ `JobClaimCommand ] descriptor
val job_claim_reply : [ `JobClaimReply ] descriptor
val job_claimed_result : [ `JobClaimedResult ] descriptor
val job_complete : [ `JobComplete ] descriptor
val job_completed_payload : [ `JobCompletedPayload ] descriptor
val job_create_command : [ `JobCreateCommand ] descriptor
val job_created_result : [ `JobCreatedResult ] descriptor
val job_declined : [ `JobDeclined ] descriptor
val job_description : [ `JobDescription ] descriptor
val job_engines : [ `JobEngines ] descriptor
val job_error : [ `JobError ] descriptor
val job_failed : [ `JobFailed ] descriptor
val job_failed_payload : [ `JobFailedPayload ] descriptor
val job_failure : [ `JobFailure ] descriptor
val job_filter : [ `JobFilter ] descriptor
val job_held : [ `JobHeld ] descriptor
val job_id : [ `JobId ] descriptor
val job_last_attempt : [ `JobLastAttempt ] descriptor
val job_list_request : [ `JobListRequest ] descriptor
val job_list_response : [ `JobListResponse ] descriptor
val job_list_result : [ `JobListResult ] descriptor
val job_made : [ `JobMade ] descriptor
val job_metadata : [ `JobMetadata ] descriptor
val job_params : [ `JobParams ] descriptor
val job_pending : [ `JobPending ] descriptor
val job_position : [ `JobPosition ] descriptor
val job_progress : [ `JobProgress ] descriptor
val job_progress_analyzing : [ `JobProgressAnalyzing ] descriptor
val job_progress_analyzing_tags : [ `JobProgressAnalyzingTags ] descriptor
val job_progress_complete_created : [ `JobProgressCompleteCreated ] descriptor

val job_progress_complete_generated :
  [ `JobProgressCompleteGenerated ] descriptor

val job_progress_creating_annotations :
  [ `JobProgressCreatingAnnotations ] descriptor

val job_progress_creating_resource : [ `JobProgressCreatingResource ] descriptor

val job_progress_creating_tag_annotations :
  [ `JobProgressCreatingTagAnnotations ] descriptor

val job_progress_detecting_entities :
  [ `JobProgressDetectingEntities ] descriptor

val job_progress_generating_resource :
  [ `JobProgressGeneratingResource ] descriptor

val job_progress_loading : [ `JobProgressLoading ] descriptor
val job_progress_message : [ `JobProgressMessage ] descriptor
val job_reached : [ `JobReached ] descriptor
val job_record : [ `JobRecord ] descriptor
val job_register_workers_command : [ `JobRegisterWorkersCommand ] descriptor
val job_register_workers_result : [ `JobRegisterWorkersResult ] descriptor
val job_released_payload : [ `JobReleasedPayload ] descriptor
val job_reply : [ `JobReply ] descriptor
val job_report_progress_command : [ `JobReportProgressCommand ] descriptor
val job_result : [ `JobResult ] descriptor
val job_rule : [ `JobRule ] descriptor
val job_running : [ `JobRunning ] descriptor
val job_settle_command : [ `JobSettleCommand ] descriptor
val job_settle_result : [ `JobSettleResult ] descriptor
val job_status_request : [ `JobStatusRequest ] descriptor
val job_status_result : [ `JobStatusResult ] descriptor
val job_stop_requested : [ `JobStopRequested ] descriptor
val job_stored_progress : [ `JobStoredProgress ] descriptor
val job_take_command : [ `JobTakeCommand ] descriptor
val job_take_reply : [ `JobTakeReply ] descriptor
val job_take_result : [ `JobTakeResult ] descriptor
val job_type : [ `JobType ] descriptor
val job_worker : [ `JobWorker ] descriptor
val job_worker_id : [ `JobWorkerId ] descriptor
val job_workers_of_account : [ `JobWorkersOfAccount ] descriptor
val job_workers_record : [ `JobWorkersRecord ] descriptor
val job_workers_request : [ `JobWorkersRequest ] descriptor
val job_workers_result : [ `JobWorkersResult ] descriptor
val job_yield : [ `JobYield ] descriptor
val kb_description : [ `KbDescription ] descriptor
val kb_did : [ `KbDid ] descriptor
val kb_endpoint : [ `KbEndpoint ] descriptor
val kb_identity : [ `KbIdentity ] descriptor
val kb_identity_conflict : [ `KbIdentityConflict ] descriptor
val kb_placement : [ `KbPlacement ] descriptor
val kb_read : [ `KbRead ] descriptor
val kb_read_kind : [ `KbReadKind ] descriptor
val kb_read_verdict : [ `KbReadVerdict ] descriptor
val kb_session_status : [ `KbSessionStatus ] descriptor
val kb_target : [ `KbTarget ] descriptor
val knowledge_base : [ `KnowledgeBase ] descriptor
val knowledge_base_file : [ `KnowledgeBaseFile ] descriptor
val knowledge_base_status : [ `KnowledgeBaseStatus ] descriptor
val knowledge_graph : [ `KnowledgeGraph ] descriptor
val knowledge_graph_views : [ `KnowledgeGraphViews ] descriptor
val knowledge_index : [ `KnowledgeIndex ] descriptor
val last_event_ids : [ `LastEventIds ] descriptor
val lean_axioms : [ `LeanAxioms ] descriptor
val librarian_config : [ `LibrarianConfig ] descriptor
val librarian_engine_config : [ `LibrarianEngineConfig ] descriptor
val librarian_health : [ `LibrarianHealth ] descriptor
val librarian_model_asked : [ `LibrarianModelAsked ] descriptor
val librarian_prompt_score : [ `LibrarianPromptScore ] descriptor
val librarian_prompt_suggestion : [ `LibrarianPromptSuggestion ] descriptor
val librarian_store_asked : [ `LibrarianStoreAsked ] descriptor
val limit_refusal : [ `LimitRefusal ] descriptor
val linking_job_params : [ `LinkingJobParams ] descriptor
val list_conversations_response : [ `ListConversationsResponse ] descriptor
val list_resources_response : [ `ListResourcesResponse ] descriptor
val local_endpoint : [ `LocalEndpoint ] descriptor
val local_root : [ `LocalRoot ] descriptor
val local_target : [ `LocalTarget ] descriptor
val log_format : [ `LogFormat ] descriptor
val log_level : [ `LogLevel ] descriptor
val log_record : [ `LogRecord ] descriptor
val logs_follow_params : [ `LogsFollowParams ] descriptor
val logs_follow_result : [ `LogsFollowResult ] descriptor
val machine_worker : [ `MachineWorker ] descriptor
val made_as : [ `MadeAs ] descriptor
val mark_annotation_request : [ `MarkAnnotationRequest ] descriptor
val mark_archive_command : [ `MarkArchiveCommand ] descriptor
val mark_commit_command : [ `MarkCommitCommand ] descriptor
val mark_commit_ok : [ `MarkCommitOk ] descriptor
val mark_create_ok : [ `MarkCreateOk ] descriptor
val mark_create_ok_response : [ `MarkCreateOkResponse ] descriptor
val mark_create_request : [ `MarkCreateRequest ] descriptor
val mark_delete_command : [ `MarkDeleteCommand ] descriptor
val mark_delete_ok : [ `MarkDeleteOk ] descriptor
val mark_job_description : [ `MarkJobDescription ] descriptor
val mark_job_done : [ `MarkJobDone ] descriptor
val mark_job_filter : [ `MarkJobFilter ] descriptor
val mark_job_params : [ `MarkJobParams ] descriptor
val mark_job_result : [ `MarkJobResult ] descriptor
val mark_name_conversation_command : [ `MarkNameConversationCommand ] descriptor
val mark_requested_event : [ `MarkRequestedEvent ] descriptor
val mark_submit_event : [ `MarkSubmitEvent ] descriptor
val mark_unarchive_command : [ `MarkUnarchiveCommand ] descriptor
val mark_update_body_command : [ `MarkUpdateBodyCommand ] descriptor

val mark_update_entity_types_command :
  [ `MarkUpdateEntityTypesCommand ] descriptor

val match_quality : [ `MatchQuality ] descriptor
val match_resources_request : [ `MatchResourcesRequest ] descriptor
val match_resources_response : [ `MatchResourcesResponse ] descriptor
val match_resources_result : [ `MatchResourcesResult ] descriptor
val match_search_failed : [ `MatchSearchFailed ] descriptor
val match_search_options : [ `MatchSearchOptions ] descriptor
val match_search_request : [ `MatchSearchRequest ] descriptor
val match_search_result : [ `MatchSearchResult ] descriptor
val mcp_tools : [ `McpTools ] descriptor
val media_token_request : [ `MediaTokenRequest ] descriptor
val media_token_response : [ `MediaTokenResponse ] descriptor
val media_types_registry : [ `MediaTypesRegistry ] descriptor
val media_url : [ `MediaUrl ] descriptor
val memory_graph_config : [ `MemoryGraphConfig ] descriptor
val memory_limit : [ `MemoryLimit ] descriptor
val memory_vectors_config : [ `MemoryVectorsConfig ] descriptor
val message_upload : [ `MessageUpload ] descriptor
val metadata : [ `Metadata ] descriptor
val motivation : [ `Motivation ] descriptor
val neo4j_graph_config : [ `Neo4jGraphConfig ] descriptor
val neo4j_uri : [ `Neo4jUri ] descriptor
val new_knowledge_base : [ `NewKnowledgeBase ] descriptor
val ocr_confidence : [ `OcrConfidence ] descriptor
val ollama_embedding_config : [ `OllamaEmbeddingConfig ] descriptor
val one_or_more_agents : [ `OneOrMoreAgents ] descriptor
val one_or_more_strings : [ `OneOrMoreStrings ] descriptor
val one_or_more_uris : [ `OneOrMoreUris ] descriptor
val open_resource : [ `OpenResource ] descriptor
val operation_name : [ `OperationName ] descriptor
val origin_learned : [ `OriginLearned ] descriptor
val output_stream : [ `OutputStream ] descriptor
val page_anchored_text : [ `PageAnchoredText ] descriptor
val page_anchored_text_declined : [ `PageAnchoredTextDeclined ] descriptor
val page_anchored_text_extracted : [ `PageAnchoredTextExtracted ] descriptor
val path_hole : [ `PathHole ] descriptor
val pdf_class : [ `PdfClass ] descriptor
val pdf_coordinate : [ `PdfCoordinate ] descriptor
val pdf_text_item : [ `PdfTextItem ] descriptor
val pending_annotation : [ `PendingAnnotation ] descriptor
val pending_authorization : [ `PendingAuthorization ] descriptor
val permission_denied : [ `PermissionDenied ] descriptor
val persisted_event_id : [ `PersistedEventId ] descriptor
val principal_did : [ `PrincipalDid ] descriptor
val principal_profile_command : [ `PrincipalProfileCommand ] descriptor
val principal_profiled_payload : [ `PrincipalProfiledPayload ] descriptor
val principals_roles : [ `PrincipalsRoles ] descriptor
val profile : [ `Profile ] descriptor
val profiles_projection : [ `ProfilesProjection ] descriptor
val progress : [ `Progress ] descriptor
val project_config : [ `ProjectConfig ] descriptor
val protected_resource_metadata : [ `ProtectedResourceMetadata ] descriptor
val provider : [ `Provider ] descriptor
val qdrant_vectors_config : [ `QdrantVectorsConfig ] descriptor
val quoted_text : [ `QuotedText ] descriptor
val reconciled_span : [ `ReconciledSpan ] descriptor
val referenced_by_filters : [ `ReferencedByFilters ] descriptor
val released_job_append : [ `ReleasedJobAppend ] descriptor
val released_job_settle_command : [ `ReleasedJobSettleCommand ] descriptor
val reply_event_id : [ `ReplyEventId ] descriptor
val representation : [ `Representation ] descriptor
val representation_added_payload : [ `RepresentationAddedPayload ] descriptor
val representation_fields : [ `RepresentationFields ] descriptor
val representation_not_acceptable : [ `RepresentationNotAcceptable ] descriptor
val representation_not_found : [ `RepresentationNotFound ] descriptor

val representation_removed_payload :
  [ `RepresentationRemovedPayload ] descriptor

val representation_upload : [ `RepresentationUpload ] descriptor
val request_failure_code : [ `RequestFailureCode ] descriptor
val request_id : [ `RequestId ] descriptor
val resource_annotations : [ `ResourceAnnotations ] descriptor
val resource_archived_payload : [ `ResourceArchivedPayload ] descriptor
val resource_at_checksum : [ `ResourceAtChecksum ] descriptor
val resource_cloned_payload : [ `ResourceClonedPayload ] descriptor
val resource_created_payload : [ `ResourceCreatedPayload ] descriptor
val resource_descriptor : [ `ResourceDescriptor ] descriptor
val resource_error_event : [ `ResourceErrorEvent ] descriptor
val resource_id : [ `ResourceId ] descriptor
val resource_made : [ `ResourceMade ] descriptor
val resource_moved_payload : [ `ResourceMovedPayload ] descriptor
val resource_origin : [ `ResourceOrigin ] descriptor
val resource_representation : [ `ResourceRepresentation ] descriptor
val resource_search_filters : [ `ResourceSearchFilters ] descriptor
val resource_unarchived_payload : [ `ResourceUnarchivedPayload ] descriptor
val resource_updated_payload : [ `ResourceUpdatedPayload ] descriptor
val resource_upload : [ `ResourceUpload ] descriptor
val resource_view : [ `ResourceView ] descriptor
val resources : [ `Resources ] descriptor
val retry_budget : [ `RetryBudget ] descriptor
val root : [ `Root ] descriptor
val roots_forget_params : [ `RootsForgetParams ] descriptor
val roots_forget_result : [ `RootsForgetResult ] descriptor
val roots_init_params : [ `RootsInitParams ] descriptor
val roots_init_result : [ `RootsInitResult ] descriptor
val roots_list_params : [ `RootsListParams ] descriptor
val roots_list_result : [ `RootsListResult ] descriptor
val run_end : [ `RunEnd ] descriptor
val run_ended_payload : [ `RunEndedPayload ] descriptor
val run_id : [ `RunId ] descriptor
val run_instance : [ `RunInstance ] descriptor
val run_service : [ `RunService ] descriptor
val run_started_payload : [ `RunStartedPayload ] descriptor
val runner : [ `Runner ] descriptor
val runtime : [ `Runtime ] descriptor
val runtime_start_params : [ `RuntimeStartParams ] descriptor
val runtime_start_result : [ `RuntimeStartResult ] descriptor
val runtime_state : [ `RuntimeState ] descriptor
val runtime_verdict : [ `RuntimeVerdict ] descriptor
val runtimes_status_params : [ `RuntimesStatusParams ] descriptor
val runtimes_status_result : [ `RuntimesStatusResult ] descriptor
val scoped_channel_name : [ `ScopedChannelName ] descriptor
val scored_resource : [ `ScoredResource ] descriptor
val sdk_telemetry_telemetry : [ `SdkTelemetryTelemetry ] descriptor
val search_state : [ `SearchState ] descriptor
val secret_ref : [ `SecretRef ] descriptor
val selector : [ `Selector ] descriptor
val semantic_match : [ `SemanticMatch ] descriptor
val service_address : [ `ServiceAddress ] descriptor
val service_container : [ `ServiceContainer ] descriptor
val service_group : [ `ServiceGroup ] descriptor
val service_host_params : [ `ServiceHostParams ] descriptor
val service_host_result : [ `ServiceHostResult ] descriptor
val service_identity : [ `ServiceIdentity ] descriptor
val service_output : [ `ServiceOutput ] descriptor
val service_role : [ `ServiceRole ] descriptor
val service_run_params : [ `ServiceRunParams ] descriptor
val service_run_result : [ `ServiceRunResult ] descriptor
val service_signal_params : [ `ServiceSignalParams ] descriptor
val service_signal_result : [ `ServiceSignalResult ] descriptor
val service_started : [ `ServiceStarted ] descriptor
val service_status : [ `ServiceStatus ] descriptor
val session : [ `Session ] descriptor
val session_end_reason : [ `SessionEndReason ] descriptor
val session_ended : [ `SessionEnded ] descriptor
val session_joined_event : [ `SessionJoinedEvent ] descriptor
val session_left_event : [ `SessionLeftEvent ] descriptor
val session_oauth : [ `SessionOauth ] descriptor
val setting : [ `Setting ] descriptor
val setting_line : [ `SettingLine ] descriptor
val settings_get_params : [ `SettingsGetParams ] descriptor

val settings_hover_delay_changed_event :
  [ `SettingsHoverDelayChangedEvent ] descriptor

val settings_list_params : [ `SettingsListParams ] descriptor
val settings_list_result : [ `SettingsListResult ] descriptor
val settings_locale_changed_event : [ `SettingsLocaleChangedEvent ] descriptor
val settings_path_params : [ `SettingsPathParams ] descriptor
val settings_path_result : [ `SettingsPathResult ] descriptor
val settings_set_params : [ `SettingsSetParams ] descriptor
val settings_theme_changed_event : [ `SettingsThemeChangedEvent ] descriptor
val settings_unset_params : [ `SettingsUnsetParams ] descriptor
val sign_in : [ `SignIn ] descriptor
val sign_in_outcome : [ `SignInOutcome ] descriptor
val sign_in_store_names : [ `SignInStoreNames ] descriptor
val sign_in_store_owner_only : [ `SignInStoreOwnerOnly ] descriptor
val signed_in : [ `SignedIn ] descriptor
val smelt_settled : [ `SmeltSettled ] descriptor
val smelter_chunking : [ `SmelterChunking ] descriptor
val smelter_config : [ `SmelterConfig ] descriptor
val smelter_health : [ `SmelterHealth ] descriptor
val smelter_reconcile_summary : [ `SmelterReconcileSummary ] descriptor
val specific_resource : [ `SpecificResource ] descriptor
val stack_api_version : [ `StackApiVersion ] descriptor
val stack_knowledge_base : [ `StackKnowledgeBase ] descriptor
val stack_start_params : [ `StackStartParams ] descriptor
val stack_start_result : [ `StackStartResult ] descriptor
val stack_stop_params : [ `StackStopParams ] descriptor
val stack_stop_result : [ `StackStopResult ] descriptor
val status_response : [ `StatusResponse ] descriptor
val status_snapshot_params : [ `StatusSnapshotParams ] descriptor
val status_snapshot_result : [ `StatusSnapshotResult ] descriptor
val steward_rule_part : [ `StewardRulePart ] descriptor
val storage_uri_entry : [ `StorageUriEntry ] descriptor
val stored_event_response : [ `StoredEventResponse ] descriptor
val stored_session : [ `StoredSession ] descriptor
val supported_media_type : [ `SupportedMediaType ] descriptor
val svg_selector : [ `SvgSelector ] descriptor
val system : [ `System ] descriptor
val tab_check : [ `TabCheck ] descriptor
val tab_verdict : [ `TabVerdict ] descriptor
val tag_category : [ `TagCategory ] descriptor
val tag_schema : [ `TagSchema ] descriptor
val tag_schema_added_payload : [ `TagSchemaAddedPayload ] descriptor
val tag_schemas_projection : [ `TagSchemasProjection ] descriptor
val tagging_job_params : [ `TaggingJobParams ] descriptor
val target : [ `Target ] descriptor
val text_position_selector : [ `TextPositionSelector ] descriptor
val text_quote_selector : [ `TextQuoteSelector ] descriptor
val text_span : [ `TextSpan ] descriptor
val textual_body : [ `TextualBody ] descriptor
val tool_argument : [ `ToolArgument ] descriptor
val tool_arguments : [ `ToolArguments ] descriptor
val tool_call : [ `ToolCall ] descriptor
val tool_call_made : [ `ToolCallMade ] descriptor
val tool_call_outcome : [ `ToolCallOutcome ] descriptor
val tool_call_result : [ `ToolCallResult ] descriptor
val tool_calls_made : [ `ToolCallsMade ] descriptor
val tool_returned_payload : [ `ToolReturnedPayload ] descriptor
val tools_called_payload : [ `ToolsCalledPayload ] descriptor
val trace_carrier : [ `TraceCarrier ] descriptor
val turn_added_payload : [ `TurnAddedPayload ] descriptor
val turn_id : [ `TurnId ] descriptor
val unit_cursor : [ `UnitCursor ] descriptor
val unscoped_channel_name : [ `UnscopedChannelName ] descriptor
val update_annotation_body_request : [ `UpdateAnnotationBodyRequest ] descriptor
val upload_progress : [ `UploadProgress ] descriptor
val user_action : [ `UserAction ] descriptor
val user_id : [ `UserId ] descriptor
val user_response : [ `UserResponse ] descriptor
val vector_store : [ `VectorStore ] descriptor
val vectors_config : [ `VectorsConfig ] descriptor
val voyage_embedding_config : [ `VoyageEmbeddingConfig ] descriptor
val weave_applied : [ `WeaveApplied ] descriptor
val weave_rebuild_command : [ `WeaveRebuildCommand ] descriptor
val weaver_config : [ `WeaverConfig ] descriptor
val weaver_health : [ `WeaverHealth ] descriptor
val worker_active_job : [ `WorkerActiveJob ] descriptor
val worker_config : [ `WorkerConfig ] descriptor
val worker_engine_config : [ `WorkerEngineConfig ] descriptor
val worker_engine_health : [ `WorkerEngineHealth ] descriptor
val worker_health : [ `WorkerHealth ] descriptor
val worker_knowledge_base : [ `WorkerKnowledgeBase ] descriptor
val worker_knowledge_base_config : [ `WorkerKnowledgeBaseConfig ] descriptor
val worker_knowledge_base_health : [ `WorkerKnowledgeBaseHealth ] descriptor
val worker_model_engine_config : [ `WorkerModelEngineConfig ] descriptor
val worker_name : [ `WorkerName ] descriptor
val worker_pool : [ `WorkerPool ] descriptor
val worker_reader_engine_config : [ `WorkerReaderEngineConfig ] descriptor
val worker_vitals : [ `WorkerVitals ] descriptor
val workers_add_params : [ `WorkersAddParams ] descriptor
val workers_give_params : [ `WorkersGiveParams ] descriptor
val workers_list_params : [ `WorkersListParams ] descriptor
val workers_list_result : [ `WorkersListResult ] descriptor
val workers_remove_params : [ `WorkersRemoveParams ] descriptor
val workers_withdraw_params : [ `WorkersWithdrawParams ] descriptor
val workload_status : [ `WorkloadStatus ] descriptor
val yield_add_turn_command : [ `YieldAddTurnCommand ] descriptor
val yield_clone_create_command : [ `YieldCloneCreateCommand ] descriptor
val yield_clone_created : [ `YieldCloneCreated ] descriptor
val yield_clone_persist_command : [ `YieldClonePersistCommand ] descriptor
val yield_clone_persist_ok : [ `YieldClonePersistOk ] descriptor
val yield_clone_resource_request : [ `YieldCloneResourceRequest ] descriptor
val yield_clone_token_request : [ `YieldCloneTokenRequest ] descriptor
val yield_create_command : [ `YieldCreateCommand ] descriptor
val yield_create_ok : [ `YieldCreateOk ] descriptor
val yield_job_description : [ `YieldJobDescription ] descriptor
val yield_job_done : [ `YieldJobDone ] descriptor
val yield_job_filter : [ `YieldJobFilter ] descriptor
val yield_job_params : [ `YieldJobParams ] descriptor
val yield_job_request : [ `YieldJobRequest ] descriptor
val yield_job_result : [ `YieldJobResult ] descriptor
val yield_update_command : [ `YieldUpdateCommand ] descriptor
val yield_update_ok : [ `YieldUpdateOk ] descriptor
val yielded_resource : [ `YieldedResource ] descriptor
