# Generated from the services' tables of protocol/specs/src; do not edit.
# Regenerate: make generate (codegen/lib/service_texts/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The texts of the tables the services keep to that are filled, each a function: its placeholders
are its keyword-only parameters, and it answers the text filled. A number a table states the
digits of, as an event file's, is written in them, with leading zeros.
"""

__all__ = [
    "archivist_derived_files_view_path",
    "archivist_derived_files_storage_uri_path",
    "archivist_layout_files_inference_path",
    "archivist_layout_files_resource_events_path",
    "archivist_layout_files_vocabulary_events_path",
    "archivist_layout_files_principal_events_path",
    "archivist_layout_files_conversation_events_path",
    "archivist_layout_files_message_path",
    "archivist_layout_files_given_text_path",
    "archivist_layout_files_anchored_text_path",
    "archivist_layout_streams_resource_name",
    "archivist_layout_streams_resource_directory",
    "archivist_layout_streams_principal_name",
    "archivist_layout_streams_principal_directory",
    "archivist_layout_streams_conversation_name",
    "archivist_layout_streams_conversation_directory",
    "archivist_layout_event_file_name",
    "archivist_messages_boot_no_project_file",
    "archivist_messages_boot_misplaced_events",
    "archivist_messages_boot_not_a_checkout",
    "archivist_messages_boot_gateway_silent",
    "archivist_messages_boot_gateway_elsewhere",
    "archivist_messages_unsent_too_large",
    "archivist_messages_unsent_not_sent",
    "archivist_messages_refusals_job_half_cited",
    "archivist_messages_refusals_unassigned_job",
    "archivist_messages_refusals_not_the_holder",
    "archivist_messages_refusals_attempt_not_open",
    "archivist_messages_refusals_job_not_for_this",
    "archivist_messages_refusals_job_made_another",
    "archivist_messages_refusals_annotation_elsewhere",
    "archivist_messages_refusals_sourceless_create",
    "archivist_messages_refusals_annotation_with_provenance",
    "archivist_messages_refusals_not_annotatable",
    "archivist_messages_refusals_update_not_the_display",
    "archivist_messages_refusals_storage_uri_scheme",
    "archivist_messages_refusals_storage_uri_outside",
    "archivist_messages_refusals_storage_uri_hidden",
    "archivist_messages_refusals_storage_uri_taken",
    "archivist_messages_refusals_checksum_mismatch",
    "archivist_messages_refusals_entity_type_not_registered",
    "archivist_messages_refusals_resource_not_found",
    "archivist_messages_refusals_annotated_resource_not_found",
    "archivist_messages_refusals_annotation_not_found",
    "archivist_messages_refusals_path_escapes",
    "archivist_messages_refusals_path_not_found",
    "archivist_messages_refusals_clone_source_not_found",
    "archivist_messages_refusals_clone_content_not_found",
    "archivist_messages_refusals_invalid_token",
    "archivist_messages_refusals_token_expired",
    "archivist_messages_refusals_token_source_not_found",
    "archivist_messages_refusals_conversation_not_found",
    "archivist_messages_refusals_run_not_found",
    "archivist_messages_refusals_turn_not_found",
    "archivist_messages_refusals_message_not_found",
    "archivist_messages_refusals_id_taken",
    "archivist_messages_refusals_run_over",
    "archivist_messages_refusals_answer_elsewhere",
    "archivist_messages_refusals_shown_elsewhere",
    "archivist_messages_refusals_not_a_given_text",
    "archivist_messages_refusals_call_not_found",
    "archivist_messages_refusals_content_fixed",
    "archivist_messages_http_stream_listing_failed",
    "archivist_messages_http_resource_events_bad_request",
    "archivist_messages_http_resource_events_read_failed",
    "archivist_messages_http_vocabulary_events_bad_request",
    "archivist_messages_http_vocabulary_events_read_failed",
    "archivist_messages_http_principal_events_bad_request",
    "archivist_messages_http_principal_events_read_failed",
    "archivist_messages_http_conversation_events_bad_request",
    "archivist_messages_http_conversation_events_read_failed",
    "archivist_messages_http_content_read_failed",
    "archivist_messages_http_content_no_resource",
    "archivist_messages_http_content_no_representation",
    "archivist_messages_http_content_no_checksum",
    "archivist_messages_http_content_text_not_yet",
    "archivist_messages_http_content_no_such_type",
    "archivist_messages_http_content_range_not_satisfiable",
    "archivist_messages_http_annotations_not_found",
    "archivist_messages_http_upload_unattributed",
    "archivist_messages_http_upload_not_multipart",
    "archivist_messages_http_upload_unsupported_media",
    "archivist_messages_http_upload_key_reused",
    "archivist_messages_http_upload_source_not_found",
    "archivist_messages_http_upload_job_not_held",
    "archivist_messages_http_upload_job_not_for_this",
    "archivist_messages_http_upload_job_made_another",
    "archivist_messages_http_upload_refused",
    "archivist_messages_http_representation_unattributed",
    "archivist_messages_http_representation_not_multipart",
    "archivist_messages_http_representation_unsupported_media",
    "archivist_messages_http_representation_not_an_anchored_text",
    "archivist_messages_http_representation_text_half_cited",
    "archivist_messages_http_representation_text_unassigned",
    "archivist_messages_http_representation_text_not_the_holder",
    "archivist_messages_http_representation_text_attempt_not_open",
    "archivist_messages_http_representation_text_of_another_job",
    "archivist_messages_http_representation_text_not_derived",
    "archivist_messages_http_representation_text_of_other_content",
    "archivist_messages_http_representation_text_replaced",
    "archivist_messages_http_representation_no_resource",
    "archivist_messages_http_representation_refused",
    "archivist_messages_http_message_unattributed",
    "archivist_messages_http_message_not_an_id",
    "archivist_messages_http_message_not_multipart",
    "archivist_messages_http_message_unsupported_media",
    "archivist_messages_http_message_misplaced",
    "archivist_messages_http_message_another",
    "archivist_messages_http_message_refused",
    "archivist_messages_http_given_unattributed",
    "archivist_messages_http_given_not_multipart",
    "archivist_messages_http_given_no_text",
    "archivist_messages_http_given_not_json",
    "archivist_messages_http_given_made_otherwise",
    "archivist_messages_http_given_refused",
    "archivist_messages_http_conversation_read_not_found",
    "archivist_messages_http_run_read_no_conversation",
    "archivist_messages_http_run_read_not_found",
    "archivist_messages_http_upload_anchored_text_type",
    "archivist_messages_http_upload_place_invalid",
    "archivist_messages_http_upload_place_taken",
    "archivist_messages_http_upload_place_empty",
    "archivist_messages_http_representation_anchored_text_type",
    "archivist_messages_http_message_anchored_text_type",
    "archivist_messages_http_representation_place_invalid",
    "archivist_messages_http_representation_place_taken",
    "archivist_messages_http_representation_place_empty",
    "archivist_messages_logged_not_an_event_fields_what",
    "archivist_messages_logged_directory_not_flushed_fields_directory",
    "dispatcher_messages_refusals_without_user",
    "dispatcher_messages_refusals_entity_type_not_registered",
    "dispatcher_messages_refusals_tag_schema_not_registered",
    "dispatcher_messages_refusals_yield_parameter",
    "dispatcher_messages_refusals_job_too_large",
    "dispatcher_messages_refusals_none_pending",
    "dispatcher_messages_refusals_not_registered",
    "dispatcher_messages_refusals_job_not_found",
    "dispatcher_messages_refusals_result_of_another",
    "dispatcher_messages_refusals_no_answer_in_time",
    "dispatcher_messages_refusals_list_not_sent",
    "gateway_media_token_claims_iss",
    "gateway_media_token_claims_sub",
    "gateway_media_token_claims_checksum",
    "gateway_messages_messages_no_credential",
    "gateway_messages_messages_refused_token",
    "gateway_messages_messages_refused_media_token",
    "gateway_messages_messages_refusal_rate",
    "gateway_messages_messages_not_json",
    "gateway_messages_messages_no_idempotency_key",
    "gateway_messages_messages_idempotency_key_not_text",
    "gateway_messages_messages_idempotency_key_length",
    "gateway_messages_messages_not_an_id",
    "gateway_messages_messages_unknown_channel",
    "gateway_messages_messages_not_emitted",
    "gateway_messages_messages_emit_forbidden",
    "gateway_messages_messages_invalid_payload",
    "gateway_messages_messages_correlation_without_client",
    "gateway_messages_messages_no_subscription",
    "gateway_messages_messages_duplicate_scope",
    "gateway_messages_messages_not_found",
    "gateway_messages_messages_resource_not_found",
    "gateway_messages_messages_conversation_not_found",
    "gateway_messages_messages_run_not_found",
    "gateway_messages_messages_representation_not_found",
    "gateway_messages_messages_correlation_claimed",
    "gateway_messages_messages_too_large",
    "gateway_messages_messages_idempotency_key_reused",
    "gateway_messages_messages_emit_rate",
    "gateway_messages_messages_unanswered_requests",
    "gateway_messages_messages_streams",
    "gateway_messages_messages_internal",
    "gateway_messages_messages_content_store_unavailable",
    "gateway_messages_messages_plane_unavailable",
    "gateway_messages_messages_capacity",
    "gateway_messages_failures_peer_unavailable",
    "gateway_messages_challenges_no_credential",
    "gateway_messages_challenges_refused",
    "librarian_messages_boot_graph_in_memory",
    "librarian_messages_boot_vectors_in_memory",
    "librarian_messages_boot_settle_too_long",
    "librarian_messages_boot_service_account_unset",
    "librarian_messages_boot_secret_unset",
    "librarian_messages_boot_api_key_unnamed",
    "librarian_messages_boot_catalogue_refused",
    "librarian_messages_boot_provider_unmade",
    "librarian_messages_boot_schema_unheld",
    "librarian_messages_failures_busy",
    "librarian_messages_logged_schema_unanswered_fields_actor",
    "librarian_messages_logged_schema_unanswered_fields_model",
    "librarian_messages_logged_request_malformed_fields_channel",
    "librarian_messages_logged_request_malformed_fields_fault",
    "librarian_messages_logged_signal_malformed_fields_channel",
    "librarian_messages_logged_signal_malformed_fields_fault",
    "librarian_messages_logged_view_unread_fields_resource_id",
    "librarian_messages_logged_preview_unread_fields_resource_id",
    "librarian_messages_logged_reply_unsent_fields_channel",
    "librarian_messages_logged_failure_unsent_fields_channel",
    "librarian_messages_logged_neighbours_from_views_fields_count",
    "librarian_messages_logged_vector_hits_from_views_fields_count",
    "librarian_messages_logged_text_hits_from_views_fields_count",
    "librarian_messages_logged_text_scores_fields_chunk_hits",
    "librarian_messages_logged_text_scores_fields_resources",
    "librarian_messages_logged_text_scores_fields_above_floor",
    "librarian_messages_logged_text_scores_fields_below_floor",
    "librarian_messages_logged_graph_behind_fields_resource_id",
    "librarian_messages_logged_graph_behind_fields_last_sequence",
    "librarian_messages_logged_index_unsettled_fields_resource_id",
    "librarian_messages_logged_citations_sought_fields_resource_id",
    "librarian_messages_logged_citations_sought_fields_motivation",
    "librarian_messages_logged_citing_from_view_fields_resource_id",
    "librarian_messages_logged_citing_undescribed_fields_resource_id",
    "librarian_messages_logged_conversations_untitled_fields_resource_id",
    "service_environment_boot_refusals_line",
    "service_environment_boot_refusals_refusals_unnamed",
    "service_environment_boot_refusals_refusals_unreadable",
    "service_environment_boot_refusals_refusals_not_json",
    "service_environment_boot_refusals_refusals_invalid",
    "service_environment_boot_refusals_refusals_no_service_account",
    "service_environment_boot_refusals_refusals_unset",
    "service_telemetry_log_lines_logger_simple",
    "service_telemetry_log_lines_supervisor_line",
    "service_telemetry_log_lines_supervisor_counted",
    "service_telemetry_messages_logged_confirmed_fields_domain",
    "service_telemetry_messages_logged_confirmed_fields_did",
    "service_telemetry_telemetry_resource_service_name",
    "smelter_messages_logged_not_indexed_fields_resource_id",
    "smelter_messages_logged_not_indexed_fields_reason",
    "smelter_messages_logged_not_indexed_fields_content_type",
    "smelter_messages_logged_not_indexed_fields_content_checksum",
    "smelter_messages_logged_content_unread_fields_resource_id",
    "smelter_messages_logged_event_failed_fields_resource_id",
    "smelter_messages_logged_event_failed_fields_provider",
    "smelter_messages_logged_event_failed_fields_model",
    "smelter_messages_logged_event_failed_fields_status",
    "weaver_messages_logged_frame_unrecorded_fields_channel",
    "weaver_messages_logged_divergent_missing_node_fields_resource_id",
    "weaver_messages_logged_divergent_archived_mismatch_fields_resource_id",
    "weaver_messages_logged_divergent_entity_types_mismatch_fields_resource_id",
    "weaver_messages_logged_divergent_annotation_set_mismatch_fields_resource_id",
    "weaver_messages_logged_divergent_annotation_creator_unrecorded_fields_resource_id",
    "weaver_messages_logged_divergent_annotation_content_mismatch_fields_resource_id",
    "weaver_messages_logged_divergent_missing_conversation_fields_conversation_id",
    "weaver_messages_logged_divergent_conversation_turns_mismatch_fields_conversation_id",
    "weaver_messages_logged_divergent_conversation_given_mismatch_fields_conversation_id",
    "weaver_messages_logged_rebuild_malformed_fields_error",
    "worker_messages_boot_key_unset",
    "worker_messages_boot_key_unreadable",
    "worker_messages_boot_key_not_rsa",
    "worker_messages_boot_api_key_unset",
    "worker_messages_boot_api_key_unnamed",
    "worker_messages_boot_catalogue_refused",
    "worker_messages_boot_provider_unmade",
    "worker_messages_boot_domain_twice",
    "worker_messages_boot_text_by_a_model",
    "worker_messages_boot_reader_unready",
    "worker_messages_boot_none_admits",
    "worker_messages_boot_cannot_listen",
    "worker_messages_job_mark",
    "worker_messages_job_yield",
    "worker_messages_errors_unextractable",
    "worker_messages_errors_text_not_yet",
    "worker_messages_errors_text_not_made",
    "worker_messages_errors_job_stalled",
    "worker_messages_errors_base_in_trouble",
    "worker_messages_errors_display_changed",
    "worker_messages_errors_reader_unstarted",
    "worker_messages_errors_reader_ended_again",
    "worker_messages_errors_document_overdue",
    "worker_messages_errors_not_served",
    "worker_messages_errors_no_processor",
    "worker_messages_errors_window_too_small",
    "worker_messages_errors_refused",
    "worker_messages_errors_generation_unanswered",
    "worker_messages_errors_generation_failed",
    "worker_messages_errors_unreadable",
    "worker_messages_errors_wait_stated",
    "worker_messages_errors_withheld",
    "worker_messages_errors_no_structured_outputs",
    "worker_messages_errors_catalogue_no_structured_outputs",
    "worker_messages_errors_limits_refused",
    "worker_messages_errors_limits_unanswered",
    "worker_messages_errors_limits_unstated",
    "worker_messages_errors_unsupported_output",
    "worker_messages_errors_over_window",
    "worker_messages_errors_pdf_cut_off",
    "worker_messages_errors_pdf_uncompiled",
    "worker_messages_errors_output_too_large",
    "worker_messages_factory_key_required",
    "worker_messages_factory_catalogue_unreadable",
    "worker_messages_factory_catalogue_lacks_model",
    "worker_messages_factory_effort_unsendable",
    "worker_messages_factory_not_made",
    "worker_messages_factory_unready",
    "worker_messages_details_not_json",
    "worker_messages_details_not_array",
    "worker_messages_details_empty",
    "worker_messages_details_not_an_object",
    "worker_messages_details_several",
    "worker_messages_details_no_elements",
    "worker_messages_waits_seconds",
    "worker_messages_waits_milliseconds",
    "worker_messages_waits_delay",
    "worker_messages_said_limits_from_ollama",
    "worker_messages_said_limits_from_anthropic",
    "worker_messages_said_limits_from_google",
    "worker_messages_said_limits_from_together",
    "worker_messages_said_compile_timed_out",
    "worker_messages_said_compile_outgrew",
    "worker_messages_stop_details_category",
    "worker_messages_stop_details_prompt_blocked",
    "worker_messages_stop_details_explanation",
    "worker_messages_logged_refused_fields_domain",
    "worker_messages_logged_trouble_fields_domain",
    "worker_messages_logged_ollama_asked_fields_model",
    "worker_messages_logged_ollama_asked_fields_prompt_length",
    "worker_messages_logged_ollama_asked_fields_max_tokens",
    "worker_messages_logged_ollama_thinking_fields_model",
    "worker_messages_logged_ollama_thinking_fields_thinking_chars",
    "worker_messages_logged_ollama_empty_fields_model",
    "worker_messages_logged_ollama_empty_fields_stop_reason",
    "worker_messages_logged_ollama_answered_fields_model",
    "worker_messages_logged_ollama_answered_fields_text_length",
    "worker_messages_logged_ollama_answered_fields_stop_reason",
    "worker_messages_logged_asked_fields_model",
    "worker_messages_logged_asked_fields_prompt_length",
    "worker_messages_logged_asked_fields_max_tokens",
    "worker_messages_logged_asked_structured_fields_model",
    "worker_messages_logged_asked_structured_fields_prompt_length",
    "worker_messages_logged_asked_structured_fields_max_tokens",
    "worker_messages_logged_answered_fields_model",
    "worker_messages_logged_answered_fields_text_length",
    "worker_messages_logged_answered_fields_stop_reason",
    "worker_messages_logged_answered_structured_fields_model",
    "worker_messages_logged_answered_structured_fields_items",
    "worker_messages_logged_answered_structured_fields_stop_reason",
    "worker_messages_logged_anthropic_empty_fields_model",
    "worker_messages_logged_anthropic_empty_fields_stop_reason",
    "worker_messages_logged_google_empty_fields_model",
    "worker_messages_logged_google_empty_fields_stop_reason",
    "worker_messages_logged_openai_empty_fields_model",
    "worker_messages_logged_openai_empty_fields_stop_reason",
    "worker_messages_logged_together_empty_fields_model",
    "worker_messages_logged_together_empty_fields_stop_reason",
    "worker_messages_logged_together_thinking_fields_model",
    "worker_messages_logged_together_thinking_fields_thinking_chars",
    "worker_messages_logged_together_window_fields_model",
    "worker_messages_logged_together_window_fields_context_tokens",
    "worker_messages_logged_generation_refused_fields_provider",
    "worker_messages_logged_generation_refused_fields_model",
    "worker_messages_logged_generation_refused_fields_status",
    "worker_messages_logged_generation_refused_fields_said",
    "worker_messages_logged_generation_unanswered_fields_provider",
    "worker_messages_logged_generation_unanswered_fields_model",
    "worker_messages_logged_generation_failed_fields_provider",
    "worker_messages_logged_generation_failed_fields_model",
    "worker_messages_logged_generation_failed_fields_code",
    "worker_messages_logged_not_an_object_fields_provider",
    "worker_messages_logged_not_an_object_fields_model",
    "worker_messages_logged_several_fields_provider",
    "worker_messages_logged_several_fields_model",
    "worker_messages_logged_several_fields_stop_reason",
    "worker_messages_logged_several_fields_answers",
    "worker_messages_logged_withheld_fields_model",
    "worker_messages_logged_withheld_fields_stop_reason",
    "worker_messages_logged_unreadable_fields_model",
    "worker_messages_logged_unreadable_fields_text_length",
    "worker_messages_logged_unreadable_fields_stop_reason",
    "worker_messages_logged_limits_unlearned_fields_engine",
    "worker_messages_logged_limits_late_fields_engine",
    "worker_messages_logged_limits_late_fields_budget_ms",
    "worker_messages_logged_limits_missed_fields_missed",
    "worker_messages_logged_limits_unsent_fields_operation",
    "worker_messages_logged_pdf_repaired_fields_attempt",
    "worker_messages_logged_citations_unmarked_fields_citations",
    "worker_messages_logged_citation_unlanded_fields_cited_resource_id",
    "worker_messages_logged_pdf_text_absent_fields_job_id",
    "worker_messages_logged_pdf_text_absent_fields_resource_id",
    "worker_messages_logged_pdf_text_absent_fields_citations",
    "worker_messages_logged_reader_ended_fields_program",
    "worker_messages_logged_reader_ended_fields_job_id",
    "worker_messages_logged_reader_ended_fields_resource_id",
    "worker_messages_logged_citation_unfound_fields_job_id",
    "worker_messages_logged_citation_unfound_fields_resource_id",
    "worker_messages_logged_citation_unfound_fields_cited_resource_id",
    "worker_messages_logged_citation_unfound_fields_landed_page",
    "worker_messages_logged_claim_declined_fields_domain",
    "worker_messages_logged_cancel_requested_fields_job_id",
    "worker_messages_logged_job_failed_fields_job_id",
    "worker_messages_logged_failure_unsent_fields_job_id",
    "worker_messages_logged_generation_out_of_time_fields_provider",
    "worker_messages_logged_generation_out_of_time_fields_model",
    "worker_messages_logged_generation_out_of_time_fields_label",
    "worker_messages_logged_generation_out_of_time_fields_bound_ms",
    "worker_messages_logged_piece_halved_fields_depth",
    "worker_messages_logged_piece_halved_fields_piece_chars",
    "worker_messages_logged_piece_halved_fields_next_chunk_size_tokens",
    "worker_messages_logged_piece_asked_again_fields_piece_chars",
    "worker_messages_logged_piece_asked_again_fields_piece_tokens",
    "worker_messages_logged_piece_kept_fields_piece_chars",
    "worker_messages_logged_piece_kept_fields_piece_tokens",
    "worker_messages_logged_piece_kept_fields_salvaged",
    "worker_messages_logged_extraction_asked_fields_entity_types",
    "worker_messages_logged_extraction_asked_fields_chars",
    "worker_messages_logged_extraction_asked_fields_opening_chunk_size_tokens",
    "worker_messages_logged_extraction_asked_fields_ceiling_chunk_size_tokens",
    "worker_messages_logged_extraction_asked_fields_output_budget",
    "worker_messages_logged_extraction_answered_fields_at",
    "worker_messages_logged_extraction_answered_fields_total_chars",
    "worker_messages_logged_extraction_answered_fields_chunk_size_tokens",
    "worker_messages_logged_extraction_answered_fields_piece_chars",
    "worker_messages_logged_extraction_answered_fields_items",
    "worker_messages_logged_count_failed_fields_piece_chars",
    "worker_messages_logged_count_unanswered_fields_piece_chars",
    "worker_messages_logged_count_unanswered_fields_stop_reason",
    "worker_messages_logged_count_unanswered_fields_elements",
    "worker_messages_logged_proposals_read_fields_motivation",
    "worker_messages_logged_proposals_read_fields_proposals",
    "worker_messages_logged_proposals_read_fields_elements",
    "worker_messages_logged_mention_of_another_type_fields_text",
    "worker_messages_logged_mention_of_another_type_fields_entity_type",
    "worker_messages_logged_mention_unfound_fields_text",
    "worker_messages_logged_mention_unfound_fields_entity_type",
    "worker_messages_logged_proposal_unfound_fields_motivation",
    "worker_messages_logged_proposal_unfound_fields_text",
    "worker_messages_logged_tag_unfound_fields_motivation",
    "worker_messages_logged_tag_unfound_fields_category",
    "worker_messages_logged_tag_unfound_fields_text",
    "worker_messages_logged_anchored_in_doubt_fields_label",
    "worker_messages_logged_anchored_in_doubt_fields_text",
    "worker_messages_logged_anchored_in_doubt_fields_anchor_method",
    "worker_messages_logged_task_unknown_fields_task",
    "worker_messages_logged_structure_unknown_fields_structure",
    "worker_messages_logged_citation_unshown_fields_resource_id",
    "worker_messages_logged_citation_annotation_unshown_fields_resource_id",
    "worker_messages_logged_citation_annotation_unshown_fields_annotation_id",
    "worker_messages_logged_citation_unnamed_fields_resource_id",
    "worker_messages_logged_citation_repeated_fields_resource_id",
    "worker_messages_logged_citation_passage_unread_fields_resource_id",
    "worker_messages_logged_citation_passage_unread_fields_annotation_id",
    "worker_messages_logged_extension_of_another_format_fields_job_id",
    "worker_messages_logged_extension_of_another_format_fields_storage_uri",
    "worker_messages_logged_extension_of_another_format_fields_format",
    "worker_messages_logged_extension_of_another_format_fields_expected_extension",
]


def archivist_derived_files_view_path(*, shard: str, resource_id: str) -> str:
    """Each kind of derived file, by its name. One kind of file the Archivist makes of the record
    and can make again, as definitions/tables/archivist/derived.ml lists them. Each is JSON
    indented by two spaces. Its whole path from the state directory, `/`-separated. What fills
    each part in braces is in the table's `holes`. protocol/specs/src/archivist/derived.json,
    /files/view/path.
    """
    return "resources/" + shard + "/" + resource_id + ".json"


def archivist_derived_files_storage_uri_path(*, shard: str, uri_hash: str) -> str:
    """Each kind of derived file, by its name. One kind of file the Archivist makes of the record
    and can make again, as definitions/tables/archivist/derived.ml lists them. Each is JSON
    indented by two spaces. Its whole path from the state directory, `/`-separated. What fills
    each part in braces is in the table's `holes`. protocol/specs/src/archivist/derived.json,
    /files/storageUri/path.
    """
    return "projections/storage-uri/" + shard + "/" + uri_hash + ".json"


def archivist_layout_files_inference_path(*, inference_name: str) -> str:
    """Every kind of file in the folder, by its name. A file there that is of none of them is no
    part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in
    definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it
    holds, who writes it, and whether it may change. Its whole path from the root of the working
    tree, `/`-separated. What fills each part in braces is in the table's `holes`.
    protocol/specs/src/archivist/layout.json, /files/inference/path.
    """
    return ".xyno/stack/inference/" + inference_name + ".yaml"


def archivist_layout_files_resource_events_path(*, shard: str, resource_id: str, event_file: str) -> str:
    """Every kind of file in the folder, by its name. A file there that is of none of them is no
    part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in
    definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it
    holds, who writes it, and whether it may change. Its whole path from the root of the working
    tree, `/`-separated. What fills each part in braces is in the table's `holes`.
    protocol/specs/src/archivist/layout.json, /files/resourceEvents/path.
    """
    return ".xyno/resources/" + shard + "/" + resource_id + "/" + event_file


def archivist_layout_files_vocabulary_events_path(*, event_file: str) -> str:
    """Every kind of file in the folder, by its name. A file there that is of none of them is no
    part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in
    definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it
    holds, who writes it, and whether it may change. Its whole path from the root of the working
    tree, `/`-separated. What fills each part in braces is in the table's `holes`.
    protocol/specs/src/archivist/layout.json, /files/vocabularyEvents/path.
    """
    return ".xyno/vocabulary/" + event_file


def archivist_layout_files_principal_events_path(*, shard: str, did_hash: str, event_file: str) -> str:
    """Every kind of file in the folder, by its name. A file there that is of none of them is no
    part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in
    definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it
    holds, who writes it, and whether it may change. Its whole path from the root of the working
    tree, `/`-separated. What fills each part in braces is in the table's `holes`.
    protocol/specs/src/archivist/layout.json, /files/principalEvents/path.
    """
    return ".xyno/principals/" + shard + "/" + did_hash + "/" + event_file


def archivist_layout_files_conversation_events_path(*, shard: str, conversation_id: str, event_file: str) -> str:
    """Every kind of file in the folder, by its name. A file there that is of none of them is no
    part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in
    definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it
    holds, who writes it, and whether it may change. Its whole path from the root of the working
    tree, `/`-separated. What fills each part in braces is in the table's `holes`.
    protocol/specs/src/archivist/layout.json, /files/conversationEvents/path.
    """
    return ".xyno/conversations/" + shard + "/" + conversation_id + "/" + event_file


def archivist_layout_files_message_path(*, shard: str, conversation_id: str, resource_id: str) -> str:
    """Every kind of file in the folder, by its name. A file there that is of none of them is no
    part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in
    definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it
    holds, who writes it, and whether it may change. Its whole path from the root of the working
    tree, `/`-separated. What fills each part in braces is in the table's `holes`.
    protocol/specs/src/archivist/layout.json, /files/message/path.
    """
    return ".xyno/conversations/" + shard + "/" + conversation_id + "/" + resource_id


def archivist_layout_files_given_text_path(*, content_checksum: str) -> str:
    """Every kind of file in the folder, by its name. A file there that is of none of them is no
    part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in
    definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it
    holds, who writes it, and whether it may change. Its whole path from the root of the working
    tree, `/`-separated. What fills each part in braces is in the table's `holes`.
    protocol/specs/src/archivist/layout.json, /files/givenText/path.
    """
    return ".xyno/conversations/given/" + content_checksum


def archivist_layout_files_anchored_text_path(*, shard: str, resource_id: str, content_checksum: str) -> str:
    """Every kind of file in the folder, by its name. A file there that is of none of them is no
    part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in
    definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it
    holds, who writes it, and whether it may change. Its whole path from the root of the working
    tree, `/`-separated. What fills each part in braces is in the table's `holes`.
    protocol/specs/src/archivist/layout.json, /files/anchoredText/path.
    """
    return ".xyno/resources/" + shard + "/" + resource_id + "/" + content_checksum + ".json"


def archivist_layout_streams_resource_name(*, resource_id: str) -> str:
    """Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an
    event is in: what a stream of it is called, and its directory. A resource's stream. The
    stream's name: what follows the knowledge base's DID and a `/` in a link to what it is of.
    protocol/specs/src/archivist/layout.json, /streams/resource/name.
    """
    return "resources/" + resource_id


def archivist_layout_streams_resource_directory(*, shard: str, resource_id: str) -> str:
    """Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an
    event is in: what a stream of it is called, and its directory. A resource's stream. Its
    directory, from the root of the working tree. protocol/specs/src/archivist/layout.json,
    /streams/resource/directory.
    """
    return ".xyno/resources/" + shard + "/" + resource_id


def archivist_layout_streams_principal_name(*, principal_did: str) -> str:
    """Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an
    event is in: what a stream of it is called, and its directory. A person's stream, or an
    agent's. The stream's name, as a resource's is. protocol/specs/src/archivist/layout.json,
    /streams/principal/name.
    """
    return "principals/" + principal_did


def archivist_layout_streams_principal_directory(*, shard: str, did_hash: str) -> str:
    """Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an
    event is in: what a stream of it is called, and its directory. A person's stream, or an
    agent's. Its directory, from the root of the working tree.
    protocol/specs/src/archivist/layout.json, /streams/principal/directory.
    """
    return ".xyno/principals/" + shard + "/" + did_hash


def archivist_layout_streams_conversation_name(*, conversation_id: str) -> str:
    """Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an
    event is in: what a stream of it is called, and its directory. A conversation's stream. Its
    directory also holds the files of the conversation's messages, each named by its resource's
    id, which is no event file's name. The stream's name, as a resource's is.
    protocol/specs/src/archivist/layout.json, /streams/conversation/name.
    """
    return "conversations/" + conversation_id


def archivist_layout_streams_conversation_directory(*, shard: str, conversation_id: str) -> str:
    """Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an
    event is in: what a stream of it is called, and its directory. A conversation's stream. Its
    directory also holds the files of the conversation's messages, each named by its resource's
    id, which is no event file's name. Its directory, from the root of the working tree.
    protocol/specs/src/archivist/layout.json, /streams/conversation/directory.
    """
    return ".xyno/conversations/" + shard + "/" + conversation_id


def archivist_layout_event_file_name(*, number: int) -> str:
    """The files of a stream. A file's name, `{number}` its number in `digits` decimal digits.
    protocol/specs/src/archivist/layout.json, /eventFile/name.
    """
    return "events-" + format(number, "06d") + ".jsonl"


def archivist_messages_boot_no_project_file() -> str:
    """The working tree commits no project file, so it declares no `site.domain` (step 3).
    protocol/specs/src/archivist/messages.json, /boot/0/refusal.
    """
    return "The knowledge base commits no .xyno/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for"


def archivist_messages_boot_misplaced_events(*, root: str, file: str) -> str:
    """The tree holds an event file, one named as `eventFile` in
    definitions/tables/archivist/layout.ml says, somewhere in the knowledge base's folder where
    no stream is (step 3): `{root}` is the document's `root`, and `{file}` the file's path from
    it, `/`-separated. Of several, any one is named. protocol/specs/src/archivist/messages.json,
    /boot/1/refusal.
    """
    return (
        "The knowledge base at "
        + root
        + " holds events where no log is kept, in "
        + file
        + ". Nothing was changed. Move that log to its place, or delete it, and start again."
    )


def archivist_messages_boot_not_a_checkout(*, root: str, why: str) -> str:
    """The project file says `git.sync` is true, and git cannot be run in the root or says it is
    not inside a work tree (step 6): `{root}` is the document's `root`, and `{why}` git's or the
    system's reason, which varies. protocol/specs/src/archivist/messages.json, /boot/2/refusal.
    """
    return (
        "The knowledge base's project file says git.sync is true, and "
        + root
        + " is not a git checkout ("
        + why
        + "). Make it one (git init), or set git.sync to false."
    )


def archivist_messages_boot_gateway_silent(*, gateway: str, reason: str) -> str:
    """The gateway does not answer its protected-resource metadata (step 5): `{gateway}` is the
    document's `gatewayUrl`, and `{reason}` why, which varies.
    protocol/specs/src/archivist/messages.json, /boot/3/refusal.
    """
    return "The gateway at " + gateway + " did not say which knowledge base it serves (/.well-known/oauth-protected-resource): " + reason


def archivist_messages_boot_gateway_elsewhere(*, gateway: str, served: str, root: str, tree: str, did: str) -> str:
    """The gateway serves another knowledge base than the tree (step 5): `{gateway}` is the
    document's `gatewayUrl`, `{served}` the `resource` its metadata names, `{root}` the
    document's `root`, `{tree}` the tree's audience (`https://<domain>`, each `:` written `/`),
    and `{did}` the tree's DID. protocol/specs/src/archivist/messages.json, /boot/4/refusal.
    """
    return "The gateway at " + gateway + " serves " + served + ", and the tree at " + root + " is " + tree + " (" + did + ")"


def archivist_messages_unsent_too_large(*, bytes: str, max_body_bytes: str) -> str:
    """A reply whose JSON is larger than a bus message may be: `{bytes}` is its size in bytes, and
    `{maxBodyBytes}` `POST /bus/emit`'s `x-xynolog-limits.maxBodyBytes` in the gateway's API.
    protocol/specs/src/archivist/messages.json, /unsent/0/message.
    """
    return "The answer could not be sent: it is " + bytes + " bytes, and a bus message may be " + max_body_bytes


def archivist_messages_unsent_not_sent(*, why: str) -> str:
    """Any other reply that cannot be sent, once the transport gives up, but a `mark:commit-ok`,
    which is logged and not answered (ARCHIVIST.md § Commands): `{why}` is why, which varies.
    protocol/specs/src/archivist/messages.json, /unsent/1/message.
    """
    return "The answer could not be sent: " + why


def archivist_messages_refusals_job_half_cited(*, channel: str) -> str:
    """A command that has one of `jobId` and `attempt` and not the other.
    protocol/specs/src/archivist/messages.json, /refusals/0/message.
    """
    return channel + " refused: a write for a job names both `jobId` and `attempt`"


def archivist_messages_refusals_unassigned_job(*, channel: str, job_id: str, resource_id: str) -> str:
    """A command citing a job that the log of the resource it is checked against holds no
    `job:assigned` of, and that did not make the resource: `{jobId}` is the cited job, and
    `{resourceId}` that resource. protocol/specs/src/archivist/messages.json,
    /refusals/1/message.
    """
    return (
        channel
        + " refused: cites job "
        + job_id
        + ", but the log of "
        + resource_id
        + " holds no assignment of it, and the job did not make it"
    )


def archivist_messages_refusals_not_the_holder(*, channel: str, job_id: str, holder: str, writer: str) -> str:
    """A command citing a job that its sender was not the last to take: `{jobId}` is the cited job,
    `{holder}` the `holder` of its last `job:assigned`, and `{writer}` the command's sender.
    protocol/specs/src/archivist/messages.json, /refusals/2/message.
    """
    return channel + " refused: job " + job_id + "'s recorded holder is " + holder + ", not the writer " + writer


def archivist_messages_refusals_attempt_not_open(*, channel: str, attempt: str, job_id: str) -> str:
    """A command citing an attempt of its sender's that is not the job's last, or is over:
    `{attempt}` is the attempt, and `{jobId}` the cited job.
    protocol/specs/src/archivist/messages.json, /refusals/3/message.
    """
    return channel + " refused: attempt " + attempt + " of job " + job_id + " is not open"


def archivist_messages_refusals_job_not_for_this(*, channel: str, job_id: str, resource_id: str) -> str:
    """A command that writes what the cited job is not for (ARCHIVIST.md § What a job is for):
    `{jobId}` is the cited job, and `{resourceId}` the resource the command writes on, or, for
    `yield:create`, names in `generatedFrom`. protocol/specs/src/archivist/messages.json,
    /refusals/4/message.
    """
    return channel + " refused: job " + job_id + " does not ask for this of " + resource_id


def archivist_messages_refusals_job_made_another(*, channel: str, job_id: str, resource_id: str) -> str:
    """A command citing a job that has made its resource, and that would record another than the
    one there: `{jobId}` is the cited job, and `{resourceId}` the resource it made.
    protocol/specs/src/archivist/messages.json, /refusals/5/message.
    """
    return channel + " refused: job " + job_id + " has made " + resource_id + ", from other fields or other content"


def archivist_messages_refusals_annotation_elsewhere(*, channel: str, source: str, resource_id: str) -> str:
    """An annotation whose target is not the resource the command names: `{source}` is the
    target's, and `{resourceId}` the command's. protocol/specs/src/archivist/messages.json,
    /refusals/6/message.
    """
    return channel + " refused: an annotation is recorded on the resource it targets, " + source + ", and not on " + resource_id


def archivist_messages_refusals_sourceless_create() -> str:
    """A `yield:create` that cites a job and names no `generatedFrom.resourceId`.
    protocol/specs/src/archivist/messages.json, /refusals/7/message.
    """
    return "yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)"


def archivist_messages_refusals_annotation_with_provenance(*, channel: str, member: str, annotation_id: str) -> str:
    """An annotation that arrives with a member the knowledge base sets: `{member}` is the first it
    has of `creator`, `generator`, `wasAttributedTo`, `instrument`, in that order, and
    `{annotationId}` is its `id`. What it was made with is said beside it, in the command's own
    `instrument`. protocol/specs/src/archivist/messages.json, /refusals/8/message.
    """
    return (
        channel + " refused: `" + member + "` on annotation " + annotation_id + " is set by the knowledge base, never sent on an annotation"
    )


def archivist_messages_refusals_not_annotatable(*, media_type: str) -> str:
    """A target whose resource's content cannot be annotated: `{mediaType}` is its media type.
    protocol/specs/src/archivist/messages.json, /refusals/9/message.
    """
    return '"' + media_type + '" cannot be annotated'


def archivist_messages_refusals_update_not_the_display(*, uri: str) -> str:
    """New content at a place the resource's display is not at, or for a resource the record holds
    no display of: `{uri}` is the URI. protocol/specs/src/archivist/messages.json,
    /refusals/10/message.
    """
    return "The resource's display is not at this storage URI: " + uri


def archivist_messages_refusals_storage_uri_scheme(*, uri: str) -> str:
    """A storage URI that does not begin `file://`: `{uri}` is the URI.
    protocol/specs/src/archivist/messages.json, /refusals/11/message.
    """
    return "Invalid storage URI (must start with file://): " + uri


def archivist_messages_refusals_storage_uri_outside(*, uri: str) -> str:
    """A storage URI that begins `file://` and either names the working tree's root or has a `..`
    part: `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /refusals/12/message.
    """
    return "Invalid storage URI (must name a file inside the working tree): " + uri


def archivist_messages_refusals_storage_uri_hidden(*, uri: str) -> str:
    """A storage URI that is neither `storage-uri-scheme`'s nor `storage-uri-outside`'s and has a
    part that begins `.`, what prints nothing passed over, and is not `.` alone: the event log,
    the project file and git's own files are in such places. `{uri}` is the URI.
    protocol/specs/src/archivist/messages.json, /refusals/13/message.
    """
    return "Invalid storage URI (must not name a hidden file or directory): " + uri


def archivist_messages_refusals_storage_uri_taken(*, uri: str) -> str:
    """A new resource at a place a resource holds, by whatever name of the place, though that
    resource be archived or its file be gone: `{uri}` is the URI the command names.
    protocol/specs/src/archivist/messages.json, /refusals/14/message.
    """
    return "Another resource is at this storage URI: " + uri


def archivist_messages_refusals_checksum_mismatch(*, uri: str, expected: str, actual: str) -> str:
    """Content registered whose file is not the checksum expected: `{uri}` is the URI, `{expected}`
    the first 8 characters of the checksum expected, and `{actual}` the first 8 of the file's.
    protocol/specs/src/archivist/messages.json, /refusals/15/message.
    """
    return (
        "Checksum mismatch for "
        + uri
        + ": expected "
        + expected
        + "... but got "
        + actual
        + "...\nThe file on disk differs from the recorded checksum. Has it been modified since staging?"
    )


def archivist_messages_refusals_entity_type_not_registered(*, types: str) -> str:
    """Types to add that are not in the vocabulary: `{types}` is each that is not, in the order the
    command names them, joined by `, `. protocol/specs/src/archivist/messages.json,
    /refusals/16/message.
    """
    return "Entity type not registered: " + types


def archivist_messages_refusals_resource_not_found() -> str:
    """A resource with no events; for `mark:create-request`, also one whose view holds no display,
    so names no media type to annotate; and for `yield:create`, one whose annotation
    `generatedFrom` names, which the new resource would be linked from.
    protocol/specs/src/archivist/messages.json, /refusals/17/message.
    """
    return "Resource not found"


def archivist_messages_refusals_annotated_resource_not_found(*, resource_id: str) -> str:
    """An annotation asked for on a resource the Archivist holds no view of: `{resourceId}` is the
    resource's id. protocol/specs/src/archivist/messages.json, /refusals/18/message.
    """
    return "Resource " + resource_id + " not found in view storage"


def archivist_messages_refusals_annotation_not_found() -> str:
    """An annotation the resource's view does not hold. protocol/specs/src/archivist/messages.json,
    /refusals/19/message.
    """
    return "Annotation not found"


def archivist_messages_refusals_path_escapes() -> str:
    """A path outside the working tree. protocol/specs/src/archivist/messages.json,
    /refusals/20/message.
    """
    return "path escapes project root"


def archivist_messages_refusals_path_not_found() -> str:
    """A path of the working tree that is not there. protocol/specs/src/archivist/messages.json,
    /refusals/21/message.
    """
    return "path not found"


def archivist_messages_refusals_clone_source_not_found() -> str:
    """A token asked for a resource with no view. protocol/specs/src/archivist/messages.json,
    /refusals/22/message.
    """
    return "Resource not found"


def archivist_messages_refusals_clone_content_not_found() -> str:
    """A token asked for a resource whose content is not in the working tree.
    protocol/specs/src/archivist/messages.json, /refusals/23/message.
    """
    return "Resource content not found"


def archivist_messages_refusals_invalid_token() -> str:
    """A token the Archivist did not issue, or has forgotten or spent.
    protocol/specs/src/archivist/messages.json, /refusals/24/message.
    """
    return "Invalid or expired token"


def archivist_messages_refusals_token_expired() -> str:
    """A token issued more than fifteen minutes before. protocol/specs/src/archivist/messages.json,
    /refusals/25/message.
    """
    return "Token expired"


def archivist_messages_refusals_token_source_not_found() -> str:
    """A token whose resource is no longer held. protocol/specs/src/archivist/messages.json,
    /refusals/26/message.
    """
    return "Source resource not found"


def archivist_messages_refusals_conversation_not_found() -> str:
    """A conversation that has no turn: only a turn begins one.
    protocol/specs/src/archivist/messages.json, /refusals/27/message.
    """
    return "Conversation not found"


def archivist_messages_refusals_run_not_found(*, run_id: str) -> str:
    """A run the conversation does not have: `{runId}` is the run.
    protocol/specs/src/archivist/messages.json, /refusals/28/message.
    """
    return "Run " + run_id + " is not in the conversation"


def archivist_messages_refusals_turn_not_found(*, turn_id: str) -> str:
    """A turn to come after, to answer or to show from that the conversation does not have:
    `{turnId}` is the turn. A conversation that has no turn yet has none to come after.
    protocol/specs/src/archivist/messages.json, /refusals/29/message.
    """
    return "Turn " + turn_id + " is not in the conversation"


def archivist_messages_refusals_message_not_found() -> str:
    """A turn whose message is a resource with no view, or with no display.
    protocol/specs/src/archivist/messages.json, /refusals/30/message.
    """
    return "Resource not found"


def archivist_messages_refusals_id_taken(*, kind: str, id: str) -> str:
    """An id the conversation has for something else, or for what another principal sent: `{kind}`
    is `turn`, `run` or `call`, and `{id}` the id. For `conversation:return-tool` it is a call
    that has another result. For `conversation:call-tools` it is the first call, in the
    command's order, whose id its run has, where the command is not the very one recorded; or
    whose id the command has twice. protocol/specs/src/archivist/messages.json,
    /refusals/31/message.
    """
    return "Another " + kind + " is recorded under this id: " + id


def archivist_messages_refusals_run_over(*, run_id: str) -> str:
    """A run that is over, by its turn or by its end, and whose ending is not this command:
    `{runId}` is the run. protocol/specs/src/archivist/messages.json, /refusals/32/message.
    """
    return "Run " + run_id + " is over"


def archivist_messages_refusals_answer_elsewhere(*, turn_id: str, run_id: str) -> str:
    """A turn made by a run that does not come after the turn the run answers, next or further on:
    `{turnId}` is the turn the run answers, and `{runId}` the run.
    protocol/specs/src/archivist/messages.json, /refusals/33/message.
    """
    return "The turn does not come after turn " + turn_id + ", which run " + run_id + " answers"


def archivist_messages_refusals_shown_elsewhere(*, turn_id: str, answers_turn_id: str) -> str:
    """A turn to show from that is not the turn the run answers, nor on the way back from it:
    `{turnId}` is the turn to show from, and `{answersTurnId}` the one the run answers.
    protocol/specs/src/archivist/messages.json, /refusals/34/message.
    """
    return "Turn " + turn_id + " is not on the way back from turn " + answers_turn_id


def archivist_messages_refusals_not_a_given_text(*, resource_id: str) -> str:
    """A text the model is given by a resource that is not there, or was made as neither
    instructions nor tool definitions: `{resourceId}` is the resource.
    protocol/specs/src/archivist/messages.json, /refusals/35/message.
    """
    return "Resource " + resource_id + " holds no text given to a model"


def archivist_messages_refusals_call_not_found(*, run_id: str, call_id: str) -> str:
    """A result of a call the run did not make: `{callId}` is the call, and `{runId}` the run.
    protocol/specs/src/archivist/messages.json, /refusals/36/message.
    """
    return "Run " + run_id + " made no call " + call_id


def archivist_messages_refusals_content_fixed(*, resource_id: str, made_as: str) -> str:
    """New content for a resource made for a conversation: `{resourceId}` is the resource, and
    `{madeAs}` what it was made as. protocol/specs/src/archivist/messages.json,
    /refusals/37/message.
    """
    return "The content of resource " + resource_id + " does not change: it was made as " + made_as


def archivist_messages_http_stream_listing_failed() -> str:
    """A listing of the log's streams that failed. protocol/specs/src/archivist/messages.json,
    /http/0/error.
    """
    return "stream listing failed"


def archivist_messages_http_resource_events_bad_request() -> str:
    """A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is
    not one. protocol/specs/src/archivist/messages.json, /http/1/error.
    """
    return "resourceId path segment and integer fromSequence >= 1 are required"


def archivist_messages_http_resource_events_read_failed() -> str:
    """A read of the stream that failed. protocol/specs/src/archivist/messages.json, /http/2/error."""
    return "event read failed"


def archivist_messages_http_vocabulary_events_bad_request() -> str:
    """A `fromSequence` that is not an integer of at least 1 in decimal digits.
    protocol/specs/src/archivist/messages.json, /http/3/error.
    """
    return "integer fromSequence >= 1 is required"


def archivist_messages_http_vocabulary_events_read_failed() -> str:
    """A read of the stream that failed. protocol/specs/src/archivist/messages.json, /http/4/error."""
    return "event read failed"


def archivist_messages_http_principal_events_bad_request() -> str:
    """A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is
    not one. protocol/specs/src/archivist/messages.json, /http/5/error.
    """
    return "principalDid path segment and integer fromSequence >= 1 are required"


def archivist_messages_http_principal_events_read_failed() -> str:
    """A read of the stream that failed. protocol/specs/src/archivist/messages.json, /http/6/error."""
    return "event read failed"


def archivist_messages_http_conversation_events_bad_request() -> str:
    """A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is
    not one. protocol/specs/src/archivist/messages.json, /http/7/error.
    """
    return "conversationId path segment and integer fromSequence >= 1 are required"


def archivist_messages_http_conversation_events_read_failed() -> str:
    """A read of the stream that failed. protocol/specs/src/archivist/messages.json, /http/8/error."""
    return "event read failed"


def archivist_messages_http_content_read_failed() -> str:
    """A file missing from the working tree. protocol/specs/src/archivist/messages.json,
    /http/9/error.
    """
    return "content read failed"


def archivist_messages_http_content_no_resource(*, id: str) -> str:
    """No view of the resource: `{id}` is the path's id.
    protocol/specs/src/archivist/messages.json, /http/10/error.
    """
    return "Resource not found: " + id


def archivist_messages_http_content_no_representation(*, id: str) -> str:
    """A view with no display, or one with no storage URI, and a read whose `Accept` does not name
    `application/ld+json`: `{id}` is the path's id. protocol/specs/src/archivist/messages.json,
    /http/11/error.
    """
    return "Resource representation not found: no storageUri for " + id


def archivist_messages_http_content_no_checksum(*, id: str, checksum: str) -> str:
    """A `checksum` that none of the resource's representations has: `{id}` is the path's id, and
    `{checksum}` the checksum as it was asked. protocol/specs/src/archivist/messages.json,
    /http/12/error.
    """
    return "Resource representation not found: " + id + " holds none with checksum " + checksum


def archivist_messages_http_content_text_not_yet(*, id: str) -> str:
    """A read with no `checksum` whose `Accept` allows an anchored text and nothing the resource
    has, where the text of its display's type is derived and none has been read from its present
    bytes: `{id}` is the path's id. protocol/specs/src/archivist/messages.json, /http/13/error.
    """
    return "Not acceptable: no anchored text of " + id + " has been read from its present content"


def archivist_messages_http_content_no_such_type(*, id: str) -> str:
    """Any other read with no `checksum` whose `Accept` allows nothing the resource has: `{id}` is
    the path's id. protocol/specs/src/archivist/messages.json, /http/14/error.
    """
    return "Not acceptable: " + id + " holds no representation of a media type that Accept allows"


def archivist_messages_http_content_range_not_satisfiable(*, length: str) -> str:
    """A `Range` that is answered 416 by contract/TRANSPORT-HTTP.md § A range of a resource's
    bytes: `{length}` is how many bytes the representation holds.
    protocol/specs/src/archivist/messages.json, /http/15/error.
    """
    return "Range not satisfiable: the representation holds " + length + " bytes"


def archivist_messages_http_annotations_not_found() -> str:
    """No view of the resource, or an id that is not one.
    protocol/specs/src/archivist/messages.json, /http/16/error.
    """
    return "Resource not found"


def archivist_messages_http_upload_unattributed() -> str:
    """An upload without `Xynolog-Principal`. protocol/specs/src/archivist/messages.json,
    /http/17/error.
    """
    return "Xynolog-Principal is required: the record attributes every resource to someone"


def archivist_messages_http_upload_not_multipart() -> str:
    """A body that is not `multipart/form-data`. protocol/specs/src/archivist/messages.json,
    /http/18/error.
    """
    return "The body is not multipart/form-data"


def archivist_messages_http_upload_unsupported_media(*, type: str) -> str:
    """A `format`, the display's or a further file's, whose media type is not one Xynolog knows:
    `{type}` is the media type. protocol/specs/src/archivist/messages.json, /http/19/error.
    """
    return "Unsupported media type: " + type


def archivist_messages_http_upload_key_reused() -> str:
    """An `Idempotency-Key` whose resource was recorded from other fields or other bytes of the
    display, a copy's key sent with no clone token, or a new resource's sent with one.
    protocol/specs/src/archivist/messages.json, /http/20/error.
    """
    return "This Idempotency-Key names a resource recorded from other fields or other bytes"


def archivist_messages_http_upload_source_not_found() -> str:
    """An upload that names an annotation it was made for, on a resource with no events.
    protocol/specs/src/archivist/messages.json, /http/21/error.
    """
    return "Resource not found"


def archivist_messages_http_upload_job_not_held(*, refusal: str) -> str:
    """An upload for a job in an attempt that its sender does not hold or that is over: `{refusal}`
    is the refusal's message, as `refusals` states it of `yield:create` for `unassigned-job`,
    `not-the-holder` or `attempt-not-open`. protocol/specs/src/archivist/messages.json,
    /http/22/error.
    """
    return refusal


def archivist_messages_http_upload_job_not_for_this(*, refusal: str) -> str:
    """An upload that cites a job by one of `jobId` and `attempt`, cites one and names no resource
    it was made from, or is not what the job is for: `{refusal}` is the refusal's message, as
    `refusals` states it of `yield:create` for `job-half-cited`, `sourceless-create` or
    `job-not-for-this`. protocol/specs/src/archivist/messages.json, /http/23/error.
    """
    return refusal


def archivist_messages_http_upload_job_made_another(*, refusal: str) -> str:
    """An upload for a job that has made its resource, from other fields or other bytes of the
    display: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for
    `job-made-another`. protocol/specs/src/archivist/messages.json, /http/24/error.
    """
    return refusal


def archivist_messages_http_upload_refused(*, refusal: str) -> str:
    """Bytes that could not be stored, the display's or a further file's, or a record that could
    not be written or is refused, a further file's or a link's among them: `{refusal}` says why.
    For a file that could not be stored it has the file's `storageUri`, and for a refused copy
    it is as `refusals` states it for `yield:clone-create`.
    protocol/specs/src/archivist/messages.json, /http/25/error.
    """
    return refusal


def archivist_messages_http_representation_unattributed() -> str:
    """A file added without `Xynolog-Principal`. protocol/specs/src/archivist/messages.json,
    /http/26/error.
    """
    return "Xynolog-Principal is required: the record attributes every resource to someone"


def archivist_messages_http_representation_not_multipart() -> str:
    """A body that is not `multipart/form-data`. protocol/specs/src/archivist/messages.json,
    /http/27/error.
    """
    return "The body is not multipart/form-data"


def archivist_messages_http_representation_unsupported_media(*, type: str) -> str:
    """A `format` whose media type is not one Xynolog knows: `{type}` is the media type.
    protocol/specs/src/archivist/messages.json, /http/28/error.
    """
    return "Unsupported media type: " + type


def archivist_messages_http_representation_not_an_anchored_text(*, why: str) -> str:
    """An anchored text whose bytes do not unpack, as definitions/tables/text/unpack_cases.ml says:
    `{why}` is why, which varies. protocol/specs/src/archivist/messages.json, /http/29/error.
    """
    return "The file is not an anchored text: " + why


def archivist_messages_http_representation_text_half_cited() -> str:
    """An anchored text whose upload has one of `jobId` and `attempt` and not the other.
    protocol/specs/src/archivist/messages.json, /http/30/error.
    """
    return "A text for a job names both `jobId` and `attempt`"


def archivist_messages_http_representation_text_unassigned(*, resource_id: str, job_id: str) -> str:
    """An anchored text citing a job that the resource's log holds no `job:assigned` of, and that
    did not make the resource: `{jobId}` is the cited job, and `{resourceId}` the resource.
    protocol/specs/src/archivist/messages.json, /http/31/error.
    """
    return "The log of " + resource_id + " holds no assignment of job " + job_id + ", and the job did not make it"


def archivist_messages_http_representation_text_not_the_holder(*, job_id: str, holder: str, writer: str) -> str:
    """An anchored text citing a job that its sender was not the last to take: `{jobId}` is the
    cited job, `{holder}` the `holder` of its last `job:assigned`, and `{writer}` the upload's
    sender. protocol/specs/src/archivist/messages.json, /http/32/error.
    """
    return "Job " + job_id + "'s recorded holder is " + holder + ", not " + writer


def archivist_messages_http_representation_text_attempt_not_open(*, attempt: str, job_id: str) -> str:
    """An anchored text citing an attempt of its sender's that is not the job's last, or is over:
    `{attempt}` is the attempt, and `{jobId}` the cited job.
    protocol/specs/src/archivist/messages.json, /http/33/error.
    """
    return "Attempt " + attempt + " of job " + job_id + " is not open"


def archivist_messages_http_representation_text_of_another_job(*, job_id: str, resource_id: str) -> str:
    """An anchored text citing a job that is not for the text of this resource (ARCHIVIST.md § What
    a job is for): `{jobId}` is the cited job, and `{resourceId}` the resource.
    protocol/specs/src/archivist/messages.json, /http/34/error.
    """
    return "Job " + job_id + " does not ask for the text of " + resource_id


def archivist_messages_http_representation_text_not_derived(*, type: str) -> str:
    """An anchored text for a resource whose display has none: `{type}` is the display's media
    type, or `no display`. protocol/specs/src/archivist/messages.json, /http/35/error.
    """
    return "This resource's text is not derived: " + type


def archivist_messages_http_representation_text_of_other_content() -> str:
    """An anchored text whose `contentChecksum` is that of no content the resource's log has given
    its display. protocol/specs/src/archivist/messages.json, /http/36/error.
    """
    return "This text was read from content the resource never had"


def archivist_messages_http_representation_text_replaced(*, checksum: str) -> str:
    """An anchored text whose `replaces` is not the checksum of the one its content has, or that
    has none where its content has one: `{checksum}` is the checksum of the one that content
    has, or `none`. protocol/specs/src/archivist/messages.json, /http/37/error.
    """
    return "This content has another anchored text: " + checksum


def archivist_messages_http_representation_no_resource() -> str:
    """No view of the resource, or an id that is not one.
    protocol/specs/src/archivist/messages.json, /http/38/error.
    """
    return "Resource not found"


def archivist_messages_http_representation_refused(*, refusal: str) -> str:
    """Bytes that could not be stored, or a record that is refused: `{refusal}` says why, and has
    the `storageUri` of a file that could not be stored.
    protocol/specs/src/archivist/messages.json, /http/39/error.
    """
    return refusal


def archivist_messages_http_message_unattributed() -> str:
    """A message without `Xynolog-Principal`. protocol/specs/src/archivist/messages.json,
    /http/40/error.
    """
    return "Xynolog-Principal is required: the record attributes every resource to someone"


def archivist_messages_http_message_not_an_id(*, name: str) -> str:
    """An id of the path that is not one: `{name}` is the path's parameter, `conversationId` or
    `turnId`. protocol/specs/src/archivist/messages.json, /http/41/error.
    """
    return name + " is not an id"


def archivist_messages_http_message_not_multipart() -> str:
    """A body that is not `multipart/form-data`. protocol/specs/src/archivist/messages.json,
    /http/42/error.
    """
    return "The body is not multipart/form-data"


def archivist_messages_http_message_unsupported_media(*, type: str) -> str:
    """A `format` whose media type is not one Xynolog knows: `{type}` is the media type.
    protocol/specs/src/archivist/messages.json, /http/43/error.
    """
    return "Unsupported media type: " + type


def archivist_messages_http_message_misplaced(*, refusal: str) -> str:
    """A turn the conversation cannot take: `{refusal}` is as `refusals` states it for
    `yield:add-turn`, where that is `turn-not-found`, `run-not-found`, `run-over` or
    `answer-elsewhere`. protocol/specs/src/archivist/messages.json, /http/44/error.
    """
    return refusal


def archivist_messages_http_message_another(*, turn_id: str) -> str:
    """A turn the conversation has, sent by another principal, with other fields or with other
    bytes: `{turnId}` is the turn. What was sent with the same two ids and recorded without its
    turn is held to the same. protocol/specs/src/archivist/messages.json, /http/45/error.
    """
    return "Another turn is recorded under this id: " + turn_id


def archivist_messages_http_message_refused(*, refusal: str) -> str:
    """Bytes that could not be stored, or a record that is refused: `{refusal}` says why.
    protocol/specs/src/archivist/messages.json, /http/46/error.
    """
    return refusal


def archivist_messages_http_given_unattributed() -> str:
    """A text without `Xynolog-Principal`. protocol/specs/src/archivist/messages.json,
    /http/47/error.
    """
    return "Xynolog-Principal is required: the record attributes every resource to someone"


def archivist_messages_http_given_not_multipart() -> str:
    """A body that is not `multipart/form-data`. protocol/specs/src/archivist/messages.json,
    /http/48/error.
    """
    return "The body is not multipart/form-data"


def archivist_messages_http_given_no_text() -> str:
    """A text that is empty or not UTF-8. protocol/specs/src/archivist/messages.json,
    /http/49/error.
    """
    return "The text is empty, or is not UTF-8"


def archivist_messages_http_given_not_json() -> str:
    """Tool definitions that are not JSON. protocol/specs/src/archivist/messages.json,
    /http/50/error.
    """
    return "The tool definitions are not JSON"


def archivist_messages_http_given_made_otherwise(*, made_as: str) -> str:
    """A text the record holds as the other kind: `{madeAs}` is what it was made as.
    protocol/specs/src/archivist/messages.json, /http/51/error.
    """
    return "This text is recorded as another kind: " + made_as


def archivist_messages_http_given_refused(*, refusal: str) -> str:
    """A text that could not be stored, or a record that is refused: `{refusal}` says why.
    protocol/specs/src/archivist/messages.json, /http/52/error.
    """
    return refusal


def archivist_messages_http_conversation_read_not_found() -> str:
    """A conversation that has no turn, or an id that is not one.
    protocol/specs/src/archivist/messages.json, /http/53/error.
    """
    return "Conversation not found"


def archivist_messages_http_run_read_no_conversation() -> str:
    """A conversation that has no turn, or an id that is not one.
    protocol/specs/src/archivist/messages.json, /http/54/error.
    """
    return "Conversation not found"


def archivist_messages_http_run_read_not_found() -> str:
    """A run the conversation does not have, or an id that is not one.
    protocol/specs/src/archivist/messages.json, /http/55/error.
    """
    return "Run not found"


def archivist_messages_http_upload_anchored_text_type(*, type: str) -> str:
    """The display, or a further, file whose `format` is the media type of an anchored text, and
    which is not added as one: `{type}` is the media type.
    protocol/specs/src/archivist/messages.json, /http/56/error.
    """
    return "This media type is an anchored text's: " + type


def archivist_messages_http_upload_place_invalid(*, refusal: str) -> str:
    """The display's, or a `representation` part's, `storageUri` that names no place an upload may:
    `{refusal}` is the refusal's message, as `refusals` states it for `storage-uri-scheme`,
    `storage-uri-outside` or `storage-uri-hidden`. protocol/specs/src/archivist/messages.json,
    /http/57/error.
    """
    return refusal


def archivist_messages_http_upload_place_taken(*, uri: str) -> str:
    """The display's, or a `representation` part's, `storageUri` where another file is, by whatever
    name of the place: the storage-uri index has an entry for it, or the working tree has
    something there that is neither a file of these bytes nor an empty one, or a file or a link
    to nothing where one of its directories would be. Another file of the same upload that is to
    be there, inside it or around it, is such a file too. `{uri}` is the URI.
    protocol/specs/src/archivist/messages.json, /http/58/error.
    """
    return "Another file is at this storage URI: " + uri


def archivist_messages_http_upload_place_empty(*, uri: str) -> str:
    """The display's, or a `representation` part's, `storageUri` where an empty file is that no
    resource holds, and the bytes sent are not empty. `{uri}` is the URI.
    protocol/specs/src/archivist/messages.json, /http/59/error.
    """
    return "An empty file is at this storage URI: " + uri


def archivist_messages_http_representation_anchored_text_type(*, type: str) -> str:
    """A file whose `format` is the media type of an anchored text, and which is not added as one:
    `{type}` is the media type. protocol/specs/src/archivist/messages.json, /http/60/error.
    """
    return "This media type is an anchored text's: " + type


def archivist_messages_http_message_anchored_text_type(*, type: str) -> str:
    """A message's file whose `format` is the media type of an anchored text, and which is not
    added as one: `{type}` is the media type. protocol/specs/src/archivist/messages.json,
    /http/61/error.
    """
    return "This media type is an anchored text's: " + type


def archivist_messages_http_representation_place_invalid(*, refusal: str) -> str:
    """A `storageUri` that names no place an upload may: `{refusal}` is the refusal's message, as
    `refusals` states it for `storage-uri-scheme`, `storage-uri-outside` or
    `storage-uri-hidden`. protocol/specs/src/archivist/messages.json, /http/62/error.
    """
    return refusal


def archivist_messages_http_representation_place_taken(*, uri: str) -> str:
    """A `storageUri` where another file is, by whatever name of the place: the storage-uri index
    has an entry for it, or the working tree has something there that is neither a file of these
    bytes nor an empty one, or a file or a link to nothing where one of its directories would
    be. `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /http/63/error.
    """
    return "Another file is at this storage URI: " + uri


def archivist_messages_http_representation_place_empty(*, uri: str) -> str:
    """A `storageUri` where an empty file is that no resource holds, and the bytes sent are not
    empty. `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /http/64/error.
    """
    return "An empty file is at this storage URI: " + uri


def archivist_messages_logged_not_an_event_fields_what(*, path: str, line: str) -> str:
    """A line of the log that is not an event, found when the views are rebuilt: `{path}` is its
    event file's path, and `{line}` its line number, counted from 1.
    protocol/specs/src/archivist/messages.json, /logged/0/fields/what.
    """
    return path + " line " + line + " is not an event"


def archivist_messages_logged_directory_not_flushed_fields_directory(*, directory: str) -> str:
    """The first directory in the life of the process that the storage under it cannot flush, as
    the system says with `EINVAL`: `{directory}` is its path. The Archivist flushes the root
    when it starts, so each start on such storage logs this.
    protocol/specs/src/archivist/messages.json, /logged/1/fields/directory.
    """
    return directory


def dispatcher_messages_refusals_without_user(*, operation: str) -> str:
    """A request with no `_userId`, refused before anything else is looked at: each of these says
    who asks. The gateway stamps `_userId` on every frame it accepts, so only a frame that
    reached the bus around it is refused so. `{operation}` is the request's channel.
    protocol/specs/src/dispatcher/messages.json, /refusals/0/message.
    """
    return operation + " missing _userId (gateway injection)"


def dispatcher_messages_refusals_entity_type_not_registered(*, types: str) -> str:
    """A `mark` linking job, or a `yield` job, naming entity types that are not registered (checks
    2 and 5): `{types}` is each that is not, in the order the job names them, joined by `, `.
    protocol/specs/src/dispatcher/messages.json, /refusals/1/message.
    """
    return "Entity type not registered: " + types


def dispatcher_messages_refusals_tag_schema_not_registered(*, schema_id: str) -> str:
    """A `mark` tagging job whose `schemaId` names no registered tag schema (check 3): `{schemaId}`
    is the `schemaId`. protocol/specs/src/dispatcher/messages.json, /refusals/2/message.
    """
    return "Tag schema not registered: " + schema_id


def dispatcher_messages_refusals_yield_parameter(*, params: str) -> str:
    """A `yield` job that yields a resource, given parameters GenerationJobParams does not name
    (check 4): `{params}` is each, in the order the job gives them, joined by `, `.
    protocol/specs/src/dispatcher/messages.json, /refusals/3/message.
    """
    return "a yield job takes no parameter " + params


def dispatcher_messages_refusals_job_too_large() -> str:
    """A job that no message could carry to its holder, with its `context` and with all it can gain
    by its end (check 6). And a `job:settle` that says a job is completed, with a result that
    the job has no room for. protocol/specs/src/dispatcher/messages.json, /refusals/4/message.
    """
    return "The job is too large to be told of"


def dispatcher_messages_refusals_none_pending() -> str:
    """A `job:claim` for a worker that takes none of the jobs that wait: a decline, not an error.
    protocol/specs/src/dispatcher/messages.json, /refusals/5/message.
    """
    return "No pending job matches the claim"


def dispatcher_messages_refusals_not_registered() -> str:
    """A `job:claim` for a worker that its account has not registered, or no longer.
    protocol/specs/src/dispatcher/messages.json, /refusals/6/message.
    """
    return "The worker is not registered"


def dispatcher_messages_refusals_job_not_found() -> str:
    """A request naming a job the queue holds no record of, never created or let go of, or one it
    keeps no longer and has yet to delete. protocol/specs/src/dispatcher/messages.json,
    /refusals/7/message.
    """
    return "Job not found"


def dispatcher_messages_refusals_result_of_another() -> str:
    """A `job:settle` that says a job is completed, with the result of another kind of job than it
    is. protocol/specs/src/dispatcher/messages.json, /refusals/8/message.
    """
    return "The result is another kind of job's"


def dispatcher_messages_refusals_no_answer_in_time(*, who: str) -> str:
    """The Archivist did not answer in time, or the queue's own store did not: `{who}` is
    `Archivist` or `queue's store`. Where the Archivist answers that it cannot write, the
    refusal has this code and the Archivist's words.
    protocol/specs/src/dispatcher/messages.json, /refusals/9/message.
    """
    return "The " + who + " did not answer in time"


def dispatcher_messages_refusals_list_not_sent(*, why: str) -> str:
    """A page of a `job:list-requested` that could not be sent, once the transport gives up:
    `{why}` is why. protocol/specs/src/dispatcher/messages.json, /refusals/10/message.
    """
    return "The page could not be sent: " + why


def gateway_media_token_claims_iss(*, domain: str) -> str:
    """Its claims beside `iat` and `exp`, each filled as the table says.
    protocol/specs/src/gateway/media-token.json, /claims/iss.
    """
    return domain


def gateway_media_token_claims_sub(*, resource_id: str) -> str:
    """Its claims beside `iat` and `exp`, each filled as the table says.
    protocol/specs/src/gateway/media-token.json, /claims/sub.
    """
    return resource_id


def gateway_media_token_claims_checksum(*, checksum: str) -> str:
    """Its claims beside `iat` and `exp`, each filled as the table says.
    protocol/specs/src/gateway/media-token.json, /claims/checksum.
    """
    return checksum


def gateway_messages_messages_no_credential() -> str:
    """A protected operation, asked with no credential: no `Authorization` header, a scheme that is
    not `Bearer`, a `Bearer` with no token, or a media token anywhere it is not accepted.
    protocol/specs/src/gateway/messages.json, /messages/0/error.
    """
    return "Unauthorized"


def gateway_messages_messages_refused_token() -> str:
    """A bearer token the gateway does not accept. protocol/specs/src/gateway/messages.json,
    /messages/1/error.
    """
    return "Invalid token"


def gateway_messages_messages_refused_media_token() -> str:
    """A media token `GET /api/resources/{id}` does not accept: expired, of another knowledge base,
    of another resource, of another file than the read names or on a read that names none, or
    not one. protocol/specs/src/gateway/messages.json, /messages/2/error.
    """
    return "Invalid media token"


def gateway_messages_messages_refusal_rate() -> str:
    """Any of the 401s above, once the refusals its holder has had have used their allowance.
    protocol/specs/src/gateway/messages.json, /messages/3/error.
    """
    return "The credential was refused, and its holder's refused requests have used their allowance"


def gateway_messages_messages_not_json() -> str:
    """An operation whose body is JSON, given one that is not.
    protocol/specs/src/gateway/messages.json, /messages/4/error.
    """
    return "The body is not JSON"


def gateway_messages_messages_no_idempotency_key() -> str:
    """An operation that requires an `Idempotency-Key`, asked without one.
    protocol/specs/src/gateway/messages.json, /messages/5/error.
    """
    return "The request carries no Idempotency-Key"


def gateway_messages_messages_idempotency_key_not_text() -> str:
    """An `Idempotency-Key` with a character that is not visible ASCII.
    protocol/specs/src/gateway/messages.json, /messages/6/error.
    """
    return "The Idempotency-Key is not text: only visible ASCII characters"


def gateway_messages_messages_idempotency_key_length(*, min_length: str, max_length: str) -> str:
    """An `Idempotency-Key` shorter or longer than its parameter allows: `{minLength}` and
    `{maxLength}` are its schema's. protocol/specs/src/gateway/messages.json, /messages/7/error.
    """
    return "The Idempotency-Key must be " + min_length + " to " + max_length + " characters"


def gateway_messages_messages_not_an_id(*, name: str) -> str:
    """An upload to a conversation or a turn whose id in the path is not one: `{name}` is the
    path's parameter, `conversationId` or `turnId`. The Archivist is not asked.
    protocol/specs/src/gateway/messages.json, /messages/8/error.
    """
    return name + " is not an id"


def gateway_messages_messages_unknown_channel(*, channel: str) -> str:
    """An emit on a channel the bus registry does not register: `{channel}` is the one it named.
    protocol/specs/src/gateway/messages.json, /messages/9/error.
    """
    return "Unknown channel: " + channel


def gateway_messages_messages_not_emitted(*, channel: str) -> str:
    """An emit on a channel no principal may emit through the gateway: one that never leaves a
    process, or one the gateway publishes itself (the bus registry's `mayEmit`). `{channel}` is
    the one it named. protocol/specs/src/gateway/messages.json, /messages/10/error.
    """
    return channel + " is not emitted through the gateway"


def gateway_messages_messages_emit_forbidden(*, role: str, channel: str) -> str:
    """An emit on a channel only a principal holding a role may emit, by one whose token does not
    carry it (the bus registry's `mayEmit`): `{channel}` is the channel, and `{role}` the role.
    protocol/specs/src/gateway/messages.json, /messages/11/error.
    """
    return "Only a principal holding " + role + " may emit " + channel


def gateway_messages_messages_invalid_payload(*, channel: str, problems: str) -> str:
    """An emit whose payload its channel's schema refuses: `{channel}` is the channel, and
    `{problems}` each refusal, as `<the JSON Pointer of what is refused, or root>: <the
    refusal>`, joined by `; `. A member that is missing, or that its object may not have, is
    refused of the object, and the refusal names the member. Where a schema is one of several,
    the refusals are those of the one the value says it is. An object says it by the member the
    schema's `discriminator` names; where that member is missing, or says none of them, that is
    the one refusal. Any other value says it by what it is and holds: one of the several is
    ruled out by the value's JSON type, by a member of the value that it has not and another
    has, and by what a member holds, where it refuses that and another takes it. Where none is
    left, or more than one, the one refusal is that the value is none of them.
    protocol/specs/src/gateway/messages.json, /messages/12/error.
    """
    return "Invalid payload for " + channel + ": " + problems


def gateway_messages_messages_correlation_without_client(*, channel: str) -> str:
    """An emit that carries a `correlationId` and no `clientId`: `{channel}` is its channel.
    protocol/specs/src/gateway/messages.json, /messages/13/error.
    """
    return "clientId is required to emit " + channel + " with a correlationId"


def gateway_messages_messages_no_subscription() -> str:
    """A subscription with no global channel and no scoped entry.
    protocol/specs/src/gateway/messages.json, /messages/14/error.
    """
    return "At least one global channel or scoped entry is required"


def gateway_messages_messages_duplicate_scope(*, scope: str) -> str:
    """A subscription whose `scoped` names one scope twice: `{scope}` is that scope.
    protocol/specs/src/gateway/messages.json, /messages/15/error.
    """
    return 'duplicate scope "' + scope + '" in matrix'


def gateway_messages_messages_not_found() -> str:
    """A path the gateway does not serve, or a method a path it serves does not take.
    protocol/specs/src/gateway/messages.json, /messages/16/error.
    """
    return "Not found"


def gateway_messages_messages_resource_not_found() -> str:
    """A resource the knowledge base does not hold: an `{id}` that is no ResourceId, one the
    Archivist holds no view of, or one whose bytes the Archivist answers it does not hold the
    resource of. protocol/specs/src/gateway/messages.json, /messages/17/error.
    """
    return "Resource not found"


def gateway_messages_messages_conversation_not_found() -> str:
    """A conversation the knowledge base does not hold: a `{conversationId}` that is no
    ConversationId, or one the Archivist answers it does not hold.
    protocol/specs/src/gateway/messages.json, /messages/18/error.
    """
    return "Conversation not found"


def gateway_messages_messages_run_not_found() -> str:
    """A run a conversation the knowledge base holds does not have: a `{runId}` that is no RunId,
    or one the Archivist answers the conversation does not have.
    protocol/specs/src/gateway/messages.json, /messages/19/error.
    """
    return "Run not found"


def gateway_messages_messages_representation_not_found() -> str:
    """A resource the knowledge base holds, whose bytes the Archivist answers it does not hold, or
    which has no representation with the `checksum` asked for.
    protocol/specs/src/gateway/messages.json, /messages/20/error.
    """
    return "Resource representation not found"


def gateway_messages_messages_correlation_claimed(*, correlation_id: str) -> str:
    """An emit whose `correlationId` another client has claimed: `{correlationId}` is it.
    protocol/specs/src/gateway/messages.json, /messages/21/error.
    """
    return "correlationId " + correlation_id + " is already claimed"


def gateway_messages_messages_too_large(*, max_body_bytes: str) -> str:
    """A body larger than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is.
    protocol/specs/src/gateway/messages.json, /messages/22/error.
    """
    return "The body is larger than " + max_body_bytes + " bytes, this operation's maxBodyBytes"


def gateway_messages_messages_idempotency_key_reused() -> str:
    """An emit sent again under its `Idempotency-Key` with another body.
    protocol/specs/src/gateway/messages.json, /messages/23/error.
    """
    return "This Idempotency-Key was first sent with another body"


def gateway_messages_messages_emit_rate() -> str:
    """An emit past its principal's emit-rate bucket. protocol/specs/src/gateway/messages.json,
    /messages/24/error.
    """
    return "This principal's emits have used its bucket"


def gateway_messages_messages_unanswered_requests(*, max: str) -> str:
    """A request on the bus past its client's unanswered requests: `{max}` is the most it may hold.
    protocol/specs/src/gateway/messages.json, /messages/25/error.
    """
    return "client has " + max + " unanswered requests; retry when one settles"


def gateway_messages_messages_streams() -> str:
    """A subscription past the streams its principal may hold.
    protocol/specs/src/gateway/messages.json, /messages/26/error.
    """
    return "This principal holds as many streams as it may"


def gateway_messages_messages_internal() -> str:
    """A fault of the gateway's own; its log says what. protocol/specs/src/gateway/messages.json,
    /messages/27/error.
    """
    return "Internal server error"


def gateway_messages_messages_content_store_unavailable() -> str:
    """A read or an upload the Archivist did not answer as its API states: it could not be reached,
    it did not answer in time, it refused the gateway, or it answered what its API does not; or
    the gateway could not get its own service token to ask it with.
    protocol/specs/src/gateway/messages.json, /messages/28/error.
    """
    return "Content store unavailable"


def gateway_messages_messages_plane_unavailable() -> str:
    """An emit, or anything that reads or writes a table the replicas share, while the signal
    plane's broker is not connected. protocol/specs/src/gateway/messages.json,
    /messages/29/error.
    """
    return "The signal plane is unavailable: its broker is not connected"


def gateway_messages_messages_capacity() -> str:
    """A subscription past the queued bytes the gateway can hold.
    protocol/specs/src/gateway/messages.json, /messages/30/error.
    """
    return "The gateway holds as many queued bytes as it can"


def gateway_messages_failures_peer_unavailable(*, channel: str) -> str:
    """A request on the bus that no subscriber answers: `{channel}` is the request's channel. Its
    payload carries no stamp. protocol/specs/src/gateway/messages.json, /failures/0/message.
    """
    return "No subscriber for " + channel + ": the service that answers it is not connected"


def gateway_messages_challenges_no_credential(*, origin: str) -> str:
    """The `WWW-Authenticate` of a 401. For a request that presents no credential. The challenge.
    `{origin}` is the origin the Unauthorized response names: `http://` and the request's
    `Host`, or, for a request that names none, the gateway's `publicUrl`.
    protocol/specs/src/gateway/messages.json, /challenges/noCredential.
    """
    return 'Bearer resource_metadata="' + origin + '/.well-known/oauth-protected-resource"'


def gateway_messages_challenges_refused(*, origin: str) -> str:
    """The `WWW-Authenticate` of a 401. For a request whose credential, a bearer token or a media
    token, is refused. The challenge. `{origin}` is the origin the Unauthorized response names:
    `http://` and the request's `Host`, or, for a request that names none, the gateway's
    `publicUrl`. protocol/specs/src/gateway/messages.json, /challenges/refused.
    """
    return 'Bearer error="invalid_token", resource_metadata="' + origin + '/.well-known/oauth-protected-resource"'


def librarian_messages_boot_graph_in_memory() -> str:
    """A graph whose `type` is `memory`. protocol/specs/src/librarian/messages.json,
    /boot/4/refusal.
    """
    return "graph.type is memory: a graph held in the librarian's own memory is not the graph the Weaver writes"


def librarian_messages_boot_vectors_in_memory() -> str:
    """A vector index whose `type` is `memory`. protocol/specs/src/librarian/messages.json,
    /boot/5/refusal.
    """
    return "vectors.type is memory: an index held in the librarian's own memory is not the index the Smelter writes"


def librarian_messages_boot_settle_too_long(*, bound: str, graph_wait_ms: str, held_job_stall_ms: str) -> str:
    """A `gather.settleTimeoutMs` that, with the milliseconds a gather can wait for the graph
    (LIBRARIAN.md § The knowledge graph), is not less than `heldJobStallMs` of
    definitions/tables/client/timing.ml: `{heldJobStallMs}` is that, `{graphWaitMs}` the wait
    for the graph, and `{bound}` the first less the second, each in decimal digits.
    protocol/specs/src/librarian/messages.json, /boot/6/refusal.
    """
    return (
        "gather.settleTimeoutMs must be less than "
        + bound
        + ": with the "
        + graph_wait_ms
        + " milliseconds a gather can wait for the graph, it is to end before a held job is called stalled (heldJobStallMs, "
        + held_job_stall_ms
        + ")"
    )


def librarian_messages_boot_service_account_unset(*, variable: str) -> str:
    """`XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{variable}` is
    the first of the two that is, in that order. protocol/specs/src/librarian/messages.json,
    /boot/7/refusal.
    """
    return variable + " is not set in the librarian's environment: a librarian signs in as a service account"


def librarian_messages_boot_secret_unset(*, member: str) -> str:
    """A member of the document names a variable that is unset or empty: `{member}` is that member,
    `graph.passwordEnv`, `embedding.apiKeyEnv`, `vectors.tokenEnv`, `matcher.apiKeyEnv` or
    `gatherer.apiKeyEnv`. protocol/specs/src/librarian/messages.json, /boot/8/refusal.
    """
    return member + " names a variable that is not set in the librarian's environment"


def librarian_messages_boot_api_key_unnamed(*, actor: str, provider: str, refused: str) -> str:
    """An actor whose provider always takes a key (definitions/tables/inference/provider_keys.ml)
    names no variable for one by its `apiKeyEnv`: `{actor}` is the actor, `matcher` or
    `gatherer`, `{provider}` its provider, and `{refused}`
    definitions/tables/worker/messages.ml's `factory` row `key-required`.
    protocol/specs/src/librarian/messages.json, /boot/9/refusal.
    """
    return actor + ".apiKeyEnv is not stated, and " + actor + ".engine.provider is " + provider + ": " + refused


def librarian_messages_boot_catalogue_refused(*, catalogue: str, actor: str, refused: str) -> str:
    """An actor whose client is made with what the model catalogue says of its model, where the
    file `modelCatalogue` names cannot be read, states nothing of the model, or names a least
    reasoning effort the provider has no level for: `{catalogue}` is `modelCatalogue`, `{actor}`
    the actor, `matcher` or `gatherer`, and `{refused}` definitions/tables/worker/messages.ml's
    `factory` row `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`.
    protocol/specs/src/librarian/messages.json, /boot/10/refusal.
    """
    return "modelCatalogue names " + catalogue + ", which does not serve the " + actor + ": " + refused


def librarian_messages_boot_provider_unmade(*, actor: str, provider: str, refused: str) -> str:
    """An actor of a provider the implementation makes no client of, or can make none of: `{actor}`
    is the actor, `matcher` or `gatherer`, `{provider}` its provider, and `{refused}`
    definitions/tables/worker/messages.ml's `factory` row `not-made` or `unready`.
    protocol/specs/src/librarian/messages.json, /boot/11/refusal.
    """
    return actor + ".engine.provider is " + provider + ": " + refused


def librarian_messages_boot_schema_unheld(*, actor: str, model: str, refused: str) -> str:
    """An actor whose model's provider says that it does not hold a reply to a schema, or does not
    say that it does (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`,
    `{model}` its model, and `{refused}` definitions/tables/worker/messages.ml's `errors` row
    `no-structured-outputs` or `catalogue-no-structured-outputs`.
    protocol/specs/src/librarian/messages.json, /boot/12/refusal.
    """
    return actor + ".engine.model is " + model + ": " + refused


def librarian_messages_failures_busy(*, waiting: str, channel: str) -> str:
    """A request that arrives while as many of its channel wait as
    definitions/tables/librarian/places.ml lets wait: `{channel}` is the channel, and
    `{waiting}` how many wait, in decimal digits. protocol/specs/src/librarian/messages.json,
    /failures/0/message.
    """
    return "The librarian is busy: " + waiting + " requests on " + channel + " already wait to be answered. Ask again later"


def librarian_messages_logged_schema_unanswered_fields_actor(*, actor: str) -> str:
    """An actor whose model's provider did not say, within `inferenceSchemaTimeoutMs` of
    definitions/tables/client/timing.ml, whether the model holds a reply to a schema, or failed
    to (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its
    model. `error` says why. protocol/specs/src/librarian/messages.json, /logged/0/fields/actor.
    """
    return actor


def librarian_messages_logged_schema_unanswered_fields_model(*, model: str) -> str:
    """An actor whose model's provider did not say, within `inferenceSchemaTimeoutMs` of
    definitions/tables/client/timing.ml, whether the model holds a reply to a schema, or failed
    to (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its
    model. `error` says why. protocol/specs/src/librarian/messages.json, /logged/0/fields/model.
    """
    return model


def librarian_messages_logged_request_malformed_fields_channel(*, channel: str) -> str:
    """A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or
    not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of
    definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json,
    /logged/1/fields/channel.
    """
    return channel


def librarian_messages_logged_request_malformed_fields_fault(*, fault: str) -> str:
    """A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or
    not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of
    definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json,
    /logged/1/fields/fault.
    """
    return fault


def librarian_messages_logged_signal_malformed_fields_channel(*, channel: str) -> str:
    """A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its
    channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words
    of definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json,
    /logged/2/fields/channel.
    """
    return channel


def librarian_messages_logged_signal_malformed_fields_fault(*, fault: str) -> str:
    """A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its
    channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words
    of definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json,
    /logged/2/fields/fault.
    """
    return fault


def librarian_messages_logged_view_unread_fields_resource_id(*, resource_id: str) -> str:
    """A view that only adds to an answer and cannot be read (LIBRARIAN.md § What a failed read
    does): `{resourceId}` is the resource it is the view of. `error` says why.
    protocol/specs/src/librarian/messages.json, /logged/3/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_preview_unread_fields_resource_id(*, resource_id: str) -> str:
    """A resource of a lexical page whose bytes, which are its text, cannot be read or decoded
    (LIBRARIAN.md § Text search): `{resourceId}` is the resource. `error` says why.
    protocol/specs/src/librarian/messages.json, /logged/5/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_reply_unsent_fields_channel(*, channel: str) -> str:
    """A reply that cannot be sent, once the transport gives up (LIBRARIAN.md § Order): `{channel}`
    is the channel of the request. `correlationId` is the request's, and `error` says why.
    protocol/specs/src/librarian/messages.json, /logged/6/fields/channel.
    """
    return channel


def librarian_messages_logged_failure_unsent_fields_channel(*, channel: str) -> str:
    """The failure that tells whoever asked of a `reply-unsent`, where it cannot be sent either:
    `{channel}` is the channel of the request. `correlationId` is the request's, and `error`
    says why. protocol/specs/src/librarian/messages.json, /logged/7/fields/channel.
    """
    return channel


def librarian_messages_logged_neighbours_from_views_fields_count(*, count: str) -> str:
    """A reference search (LIBRARIAN.md § Reference search) that had neighbours the graph does not
    hold, or could not read, and the views do, so that each is described from its view:
    `{count}` is how many, in decimal digits. protocol/specs/src/librarian/messages.json,
    /logged/10/fields/count.
    """
    return count


def librarian_messages_logged_vector_hits_from_views_fields_count(*, count: str) -> str:
    """A reference search (LIBRARIAN.md § Reference search) that had resources the vector index
    answered the graph does not hold, or could not read, and the views do, so that each is
    described from its view: `{count}` is how many, in decimal digits.
    protocol/specs/src/librarian/messages.json, /logged/11/fields/count.
    """
    return count


def librarian_messages_logged_text_hits_from_views_fields_count(*, count: str) -> str:
    """A text search answered by meaning (LIBRARIAN.md § Text search) that had resources on its
    page the graph does not hold, or could not read, and the views do, so that each is described
    from its view: `{count}` is how many, in decimal digits.
    protocol/specs/src/librarian/messages.json, /logged/12/fields/count.
    """
    return count


def librarian_messages_logged_text_scores_fields_chunk_hits(*, chunk_hits: str) -> str:
    """A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how
    many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}`
    and `{belowFloor}` how many of those are kept and are not, each in decimal digits.
    `topScore` and `bottomScore` are the highest and the lowest score of those resources, each
    null where there are none, and `floor` the semantic floor: three numbers.
    protocol/specs/src/librarian/messages.json, /logged/13/fields/chunkHits.
    """
    return chunk_hits


def librarian_messages_logged_text_scores_fields_resources(*, resources: str) -> str:
    """A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how
    many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}`
    and `{belowFloor}` how many of those are kept and are not, each in decimal digits.
    `topScore` and `bottomScore` are the highest and the lowest score of those resources, each
    null where there are none, and `floor` the semantic floor: three numbers.
    protocol/specs/src/librarian/messages.json, /logged/13/fields/resources.
    """
    return resources


def librarian_messages_logged_text_scores_fields_above_floor(*, above_floor: str) -> str:
    """A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how
    many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}`
    and `{belowFloor}` how many of those are kept and are not, each in decimal digits.
    `topScore` and `bottomScore` are the highest and the lowest score of those resources, each
    null where there are none, and `floor` the semantic floor: three numbers.
    protocol/specs/src/librarian/messages.json, /logged/13/fields/aboveFloor.
    """
    return above_floor


def librarian_messages_logged_text_scores_fields_below_floor(*, below_floor: str) -> str:
    """A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how
    many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}`
    and `{belowFloor}` how many of those are kept and are not, each in decimal digits.
    `topScore` and `bottomScore` are the highest and the lowest score of those resources, each
    null where there are none, and `floor` the semantic floor: three numbers.
    protocol/specs/src/librarian/messages.json, /logged/13/fields/belowFloor.
    """
    return below_floor


def librarian_messages_logged_graph_behind_fields_resource_id(*, resource_id: str) -> str:
    """A gather of a resource the views hold, and the graph did not come to hold within the wait
    for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}`
    the sequence number its view states, in decimal digits.
    protocol/specs/src/librarian/messages.json, /logged/15/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_graph_behind_fields_last_sequence(*, last_sequence: str) -> str:
    """A gather of a resource the views hold, and the graph did not come to hold within the wait
    for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}`
    the sequence number its view states, in decimal digits.
    protocol/specs/src/librarian/messages.json, /logged/15/fields/lastSequence.
    """
    return last_sequence


def librarian_messages_logged_index_unsettled_fields_resource_id(*, resource_id: str) -> str:
    """A gather of a resource whose bytes the Smelter decided nothing of within the settle bound
    (LIBRARIAN.md § The waits): `{resourceId}` is the resource.
    protocol/specs/src/librarian/messages.json, /logged/16/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_citations_sought_fields_resource_id(*, resource_id: str) -> str:
    """A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers
    to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the
    request names, or `all` where it names none. protocol/specs/src/librarian/messages.json,
    /logged/17/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_citations_sought_fields_motivation(*, motivation: str) -> str:
    """A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers
    to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the
    request names, or `all` where it names none. protocol/specs/src/librarian/messages.json,
    /logged/17/fields/motivation.
    """
    return motivation


def librarian_messages_logged_citing_from_view_fields_resource_id(*, resource_id: str) -> str:
    """A resource a page's annotations are on (LIBRARIAN.md § What refers to a resource) that the
    graph does not hold, or could not read, and the views do: `{resourceId}` is the resource.
    protocol/specs/src/librarian/messages.json, /logged/18/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_citing_undescribed_fields_resource_id(*, resource_id: str) -> str:
    """A resource a page's annotations are on that neither the graph nor a view that can be read
    describes, so that its entries state no name (LIBRARIAN.md § What refers to a resource):
    `{resourceId}` is the resource. Where its view could not be read, `view-unread` is logged
    too. protocol/specs/src/librarian/messages.json, /logged/19/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_conversations_untitled_fields_resource_id(*, resource_id: str) -> str:
    """What a page's conversations are called could not be read from the Archivist, so that their
    entries state no title (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the
    resource they refer to. `error` says why. protocol/specs/src/librarian/messages.json,
    /logged/20/fields/resourceId.
    """
    return resource_id


def service_environment_boot_refusals_line(*, refusal: str) -> str:
    """The one line the service writes to stderr, its refusal in place of `{refusal}`, before it
    exits. protocol/specs/src/service-environment/boot-refusals.json, /line.
    """
    return "[fatal] " + refusal


def service_environment_boot_refusals_refusals_unnamed(*, service: str) -> str:
    """Started without `--config <path>` or `--config=<path>` naming a path.
    protocol/specs/src/service-environment/boot-refusals.json, /refusals/0/refusal.
    """
    return "The " + service + "'s configuration document is not named: start it with --config <path>"


def service_environment_boot_refusals_refusals_unreadable(*, service: str, path: str, reason: str, schema: str) -> str:
    """The path names no file the service can read: `{path}` is the path as it was given, and
    `{reason}` the system's reason, which varies.
    protocol/specs/src/service-environment/boot-refusals.json, /refusals/1/refusal.
    """
    return (
        "Cannot read the "
        + service
        + "'s configuration document at "
        + path
        + " ("
        + reason
        + "). The launcher writes it; a "
        + service
        + " started another way is given one ("
        + schema
        + " in protocol/specs/)."
    )


def service_environment_boot_refusals_refusals_not_json(*, path: str, reason: str) -> str:
    """The file is not JSON: `{path}` is the path as it was given, and `{reason}` the parser's
    reason, which varies. protocol/specs/src/service-environment/boot-refusals.json,
    /refusals/2/refusal.
    """
    return path + " is not JSON: " + reason


def service_environment_boot_refusals_refusals_invalid(*, path: str, service: str, schema: str, fault: str) -> str:
    """The document is not its schema's: `{path}` is the path as it was given, and `{fault}` the
    document's first fault, named as a payload's is (TRANSPORT-CONTRACT.md § Identity), in the
    words definitions/tables/client/fault_words.ml says one in. A Gateway's `signal` of `nats`
    with no `servers`, which its schema does not refuse, `lacks` `signal.servers`.
    protocol/specs/src/service-environment/boot-refusals.json, /refusals/3/refusal.
    """
    return path + " is not a " + service + " configuration document (" + schema + "): " + fault


def service_environment_boot_refusals_refusals_no_service_account(*, missing: str, service: str) -> str:
    """`XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{missing}` is
    each that is, in that order, joined by ` and `.
    protocol/specs/src/service-environment/boot-refusals.json, /refusals/4/refusal.
    """
    return (
        missing
        + " not set — this "
        + service
        + " has no service account to sign in with.\nThe launcher passes both for each service it starts; a "
        + service
        + " started another way needs the client its realm registers for it (XYNOLOG_OIDC_CLIENT_ID=xynolog-"
        + service
        + ")."
    )


def service_environment_boot_refusals_refusals_unset(*, field: str, name: str) -> str:
    """A member of the document names an environment variable that is unset or empty: `{field}` is
    the member's JSON pointer, and `{name}` the variable.
    protocol/specs/src/service-environment/boot-refusals.json, /refusals/5/refusal.
    """
    return field + " names the environment variable " + name + ", which is not set"


def service_telemetry_log_lines_logger_simple(*, timestamp: str, level: str, message: str) -> str:
    """The lines of a service's logger. A line of the `simple` format.
    protocol/specs/src/service-telemetry/log-lines.json, /logger/simple.
    """
    return timestamp + " [" + level + "] " + message


def service_telemetry_log_lines_supervisor_line(*, time: str, name: str, count: str) -> str:
    """The line the supervisor writes when it starts a service. The line.
    protocol/specs/src/service-telemetry/log-lines.json, /supervisor/line.
    """
    return "[supervise " + time + "] starting " + name + " (rapid failures so far: " + count + ")"


def service_telemetry_log_lines_supervisor_counted(*, name: str) -> str:
    """The line the supervisor writes when it starts a service. What a service counts the lines
    that hold of, for each of its lives. protocol/specs/src/service-telemetry/log-lines.json,
    /supervisor/counted.
    """
    return "starting " + name


def service_telemetry_messages_logged_confirmed_fields_domain(*, domain: str) -> str:
    """A knowledge base that answered `browse:kb-requested` with the domain the service's document
    names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot,
    WEAVER.md § Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID the
    knowledge base names the service's agent by.
    protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/domain.
    """
    return domain


def service_telemetry_messages_logged_confirmed_fields_did(*, did: str) -> str:
    """A knowledge base that answered `browse:kb-requested` with the domain the service's document
    names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot,
    WEAVER.md § Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID the
    knowledge base names the service's agent by.
    protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/did.
    """
    return did


def service_telemetry_telemetry_resource_service_name(*, service: str) -> str:
    """An attribute of the resource the services' spans and metrics are exported under. Its value
    when nothing says another, with `{service}` the service's name.
    protocol/specs/src/service-telemetry/telemetry.json, /resource/0/default.
    """
    return "xynolog-" + service


def smelter_messages_logged_not_indexed_fields_resource_id(*, resource_id: str) -> str:
    """A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}`
    is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the
    media type its bytes were read as, and `{checksum}` the checksum of those bytes.
    protocol/specs/src/smelter/messages.json, /logged/0/fields/resourceId.
    """
    return resource_id


def smelter_messages_logged_not_indexed_fields_reason(*, reason: str) -> str:
    """A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}`
    is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the
    media type its bytes were read as, and `{checksum}` the checksum of those bytes.
    protocol/specs/src/smelter/messages.json, /logged/0/fields/reason.
    """
    return reason


def smelter_messages_logged_not_indexed_fields_content_type(*, media_type: str) -> str:
    """A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}`
    is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the
    media type its bytes were read as, and `{checksum}` the checksum of those bytes.
    protocol/specs/src/smelter/messages.json, /logged/0/fields/contentType.
    """
    return media_type


def smelter_messages_logged_not_indexed_fields_content_checksum(*, checksum: str) -> str:
    """A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}`
    is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the
    media type its bytes were read as, and `{checksum}` the checksum of those bytes.
    protocol/specs/src/smelter/messages.json, /logged/0/fields/contentChecksum.
    """
    return checksum


def smelter_messages_logged_content_unread_fields_resource_id(*, resource_id: str) -> str:
    """A resource whose bytes the Smelter could not read (SMELTER.md § What it decides):
    `{resourceId}` is the resource. `error` says why. protocol/specs/src/smelter/messages.json,
    /logged/1/fields/resourceId.
    """
    return resource_id


def smelter_messages_logged_event_failed_fields_resource_id(*, resource_id: str) -> str:
    """An event the Smelter could not apply because its embedding provider failed a request
    (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}`
    the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and
    `{status}` the status it answered with. `slice` is which request of the batch it was, and
    `error` says why. protocol/specs/src/smelter/messages.json, /logged/2/fields/resourceId.
    """
    return resource_id


def smelter_messages_logged_event_failed_fields_provider(*, provider: str) -> str:
    """An event the Smelter could not apply because its embedding provider failed a request
    (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}`
    the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and
    `{status}` the status it answered with. `slice` is which request of the batch it was, and
    `error` says why. protocol/specs/src/smelter/messages.json, /logged/2/fields/provider.
    """
    return provider


def smelter_messages_logged_event_failed_fields_model(*, model: str) -> str:
    """An event the Smelter could not apply because its embedding provider failed a request
    (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}`
    the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and
    `{status}` the status it answered with. `slice` is which request of the batch it was, and
    `error` says why. protocol/specs/src/smelter/messages.json, /logged/2/fields/model.
    """
    return model


def smelter_messages_logged_event_failed_fields_status(*, status: str) -> str:
    """An event the Smelter could not apply because its embedding provider failed a request
    (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}`
    the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and
    `{status}` the status it answered with. `slice` is which request of the batch it was, and
    `error` says why. protocol/specs/src/smelter/messages.json, /logged/2/fields/status.
    """
    return status


def weaver_messages_logged_frame_unrecorded_fields_channel(*, channel: str) -> str:
    """A frame on a channel of the record that carries no recorded event (WEAVER.md § What it
    follows): `{channel}` is the channel. `error` says why it carries none.
    protocol/specs/src/weaver/messages.json, /logged/0/fields/channel.
    """
    return channel


def weaver_messages_logged_divergent_missing_node_fields_resource_id(*, resource_id: str) -> str:
    """A resource of the catalog that the graph does not have (WEAVER.md § Reconcile), before it is
    healed: `{resourceId}` is the resource. protocol/specs/src/weaver/messages.json,
    /logged/1/fields/resourceId.
    """
    return resource_id


def weaver_messages_logged_divergent_archived_mismatch_fields_resource_id(*, resource_id: str) -> str:
    """A resource of the catalog whose archived flag in the graph is not the record's (WEAVER.md §
    Reconcile), before it is healed: `{resourceId}` is the resource.
    protocol/specs/src/weaver/messages.json, /logged/2/fields/resourceId.
    """
    return resource_id


def weaver_messages_logged_divergent_entity_types_mismatch_fields_resource_id(*, resource_id: str) -> str:
    """A resource of the catalog whose entity types in the graph are not the record's (WEAVER.md §
    Reconcile), before it is healed: `{resourceId}` is the resource.
    protocol/specs/src/weaver/messages.json, /logged/3/fields/resourceId.
    """
    return resource_id


def weaver_messages_logged_divergent_annotation_set_mismatch_fields_resource_id(*, resource_id: str) -> str:
    """A resource of the catalog of which the graph and the record do not hold the same annotations
    (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
    protocol/specs/src/weaver/messages.json, /logged/4/fields/resourceId.
    """
    return resource_id


def weaver_messages_logged_divergent_annotation_creator_unrecorded_fields_resource_id(*, resource_id: str) -> str:
    """A resource of the catalog with an annotation in the graph whose creator the record does not
    state (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
    protocol/specs/src/weaver/messages.json, /logged/5/fields/resourceId.
    """
    return resource_id


def weaver_messages_logged_divergent_annotation_content_mismatch_fields_resource_id(*, resource_id: str) -> str:
    """A resource of the catalog with an annotation in the graph that is not what the graph is to
    hold of the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the
    resource. protocol/specs/src/weaver/messages.json, /logged/6/fields/resourceId.
    """
    return resource_id


def weaver_messages_logged_divergent_missing_conversation_fields_conversation_id(*, conversation_id: str) -> str:
    """A conversation of the knowledge base that the graph does not have (WEAVER.md § Reconcile),
    before it is healed: `{conversationId}` is the conversation.
    protocol/specs/src/weaver/messages.json, /logged/7/fields/conversationId.
    """
    return conversation_id


def weaver_messages_logged_divergent_conversation_turns_mismatch_fields_conversation_id(*, conversation_id: str) -> str:
    """A conversation of the knowledge base of which the graph and the record do not hold the same
    turns, each after the same one and with the same message (WEAVER.md § Reconcile), before it
    is healed: `{conversationId}` is the conversation. protocol/specs/src/weaver/messages.json,
    /logged/8/fields/conversationId.
    """
    return conversation_id


def weaver_messages_logged_divergent_conversation_given_mismatch_fields_conversation_id(*, conversation_id: str) -> str:
    """A conversation of the knowledge base in which the graph and the record do not say a model
    was given the same texts (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is
    the conversation. protocol/specs/src/weaver/messages.json, /logged/9/fields/conversationId.
    """
    return conversation_id


def weaver_messages_logged_rebuild_malformed_fields_error(*, fault: str) -> str:
    """A `weave:rebuild` whose payload is not its channel's (WEAVER.md § Rebuild): `{fault}` is the
    payload's first fault, in the words TRANSPORT-CONTRACT.md § Identity says a fault in.
    protocol/specs/src/weaver/messages.json, /logged/10/fields/error.
    """
    return fault


def worker_messages_boot_key_unset() -> str:
    """`XYNOLOG_OIDC_CLIENT_KEY` is unset or empty. protocol/specs/src/worker/messages.json,
    /boot/4/refusal.
    """
    return "XYNOLOG_OIDC_CLIENT_KEY is not set in the worker's environment: a worker signs in as a service account"


def worker_messages_boot_key_unreadable() -> str:
    """`XYNOLOG_OIDC_CLIENT_KEY` is not a PEM private key the service can read without a
    passphrase. protocol/specs/src/worker/messages.json, /boot/5/refusal.
    """
    return "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an unencrypted PEM private key"


def worker_messages_boot_key_not_rsa() -> str:
    """`XYNOLOG_OIDC_CLIENT_KEY` is a private key that is not RSA.
    protocol/specs/src/worker/messages.json, /boot/6/refusal.
    """
    return "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an RSA key: a worker signs its assertions with RS256"


def worker_messages_boot_api_key_unset(*, knowledge_base: str, engine: str) -> str:
    """An engine names, by its `apiKeyEnv`, a variable that is unset or empty: `{knowledgeBase}` is
    the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's
    `engines`, each in decimal digits. protocol/specs/src/worker/messages.json, /boot/7/refusal.
    """
    return (
        "knowledgeBases["
        + knowledge_base
        + "].engines["
        + engine
        + "].apiKeyEnv names a variable that is not set in the worker's environment"
    )


def worker_messages_boot_api_key_unnamed(*, knowledge_base: str, engine: str, provider: str, refused: str) -> str:
    """An engine whose provider always takes a key (definitions/tables/inference/provider_keys.ml)
    names no variable for one by its `apiKeyEnv`: `{knowledgeBase}` is the index of its
    knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each
    in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `key-required`.
    protocol/specs/src/worker/messages.json, /boot/8/refusal.
    """
    return (
        "knowledgeBases["
        + knowledge_base
        + "].engines["
        + engine
        + "].apiKeyEnv is not stated, and knowledgeBases["
        + knowledge_base
        + "].engines["
        + engine
        + "].engine.provider is "
        + provider
        + ": "
        + refused
    )


def worker_messages_boot_catalogue_refused(*, catalogue: str, knowledge_base: str, engine: str, refused: str) -> str:
    """An engine whose client is made with what the model catalogue says of its model, where the
    file `modelCatalogue` names cannot be read, states nothing of the model, or names a least
    reasoning effort the provider has no level for: `{catalogue}` is `modelCatalogue`,
    `{knowledgeBase}` the index of the engine's knowledge base in `knowledgeBases`, and
    `{engine}` its index in that one's `engines`, each in decimal digits, and `{refused}`
    `factory`'s `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`.
    protocol/specs/src/worker/messages.json, /boot/9/refusal.
    """
    return (
        "modelCatalogue names "
        + catalogue
        + ", which does not serve knowledgeBases["
        + knowledge_base
        + "].engines["
        + engine
        + "]: "
        + refused
    )


def worker_messages_boot_provider_unmade(*, knowledge_base: str, engine: str, provider: str, refused: str) -> str:
    """An engine of a provider the implementation makes no client of, or can make none of:
    `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its
    index in that one's `engines`, each in decimal digits, `{provider}` its provider, and
    `{refused}` `factory`'s `not-made` or `unready`. protocol/specs/src/worker/messages.json,
    /boot/10/refusal.
    """
    return "knowledgeBases[" + knowledge_base + "].engines[" + engine + "].engine.provider is " + provider + ": " + refused


def worker_messages_boot_domain_twice(*, later: str, earlier: str) -> str:
    """Two of `knowledgeBases` name one `domain`: `{later}` is the index of the later, and
    `{earlier}` of the earlier, each in decimal digits. protocol/specs/src/worker/messages.json,
    /boot/11/refusal.
    """
    return "knowledgeBases[" + later + "].domain is the domain of knowledgeBases[" + earlier + "]: a worker serves a knowledge base once"


def worker_messages_boot_text_by_a_model(*, knowledge_base: str, engine: str, filter: str) -> str:
    """An engine with a model whose `jobs` name one that yields an anchored text: `{knowledgeBase}`
    is the index of its knowledge base in `knowledgeBases`, `{engine}` its index in that one's
    `engines`, and `{filter}` that of the first such filter in its `jobs`, each in decimal
    digits. protocol/specs/src/worker/messages.json, /boot/12/refusal.
    """
    return (
        "knowledgeBases["
        + knowledge_base
        + "].engines["
        + engine
        + "].jobs["
        + filter
        + "] is for an anchored text, which is read from a file and not asked of a model: an engine that `reads` that type of file gives it"
    )


def worker_messages_boot_reader_unready(*, knowledge_base: str, engine: str, program: str, why: str) -> str:
    """An engine that reads files, where a process the service opens them in cannot be started, or
    its program does not say its version: `{knowledgeBase}` is the index of its knowledge base
    in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal
    digits, `{program}` the program's name, and `{why}` the system's reason, which varies.
    protocol/specs/src/worker/messages.json, /boot/13/refusal.
    """
    return "knowledgeBases[" + knowledge_base + "].engines[" + engine + "] reads files with " + program + ", which cannot be run: " + why


def worker_messages_boot_none_admits() -> str:
    """Every knowledge base refused the service before any was confirmed.
    protocol/specs/src/worker/messages.json, /boot/14/refusal.
    """
    return "No knowledge base admits this worker: each of its knowledgeBases refused it"


def worker_messages_boot_cannot_listen(*, port: str, why: str) -> str:
    """The service cannot listen on its `port`: `{port}` is the port, in decimal digits, and
    `{why}` the system's reason, which varies. protocol/specs/src/worker/messages.json,
    /boot/15/refusal.
    """
    return "Cannot listen on port " + port + ": " + why


def worker_messages_job_mark(*, motivation: str) -> str:
    """How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's
    motivation, and `{yields}` what a yield job yields. protocol/specs/src/worker/messages.json,
    /job/mark.
    """
    return "mark (" + motivation + ")"


def worker_messages_job_yield(*, yields: str) -> str:
    """How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's
    motivation, and `{yields}` what a yield job yields. protocol/specs/src/worker/messages.json,
    /job/yield.
    """
    return "yield (" + yields + ")"


def worker_messages_errors_unextractable(*, job: str, resource_id: str, media_type: str) -> str:
    """A job on a resource whose media type has no text the worker can read: `{resourceId}` is the
    resource, and `{mediaType}` its media type. protocol/specs/src/worker/messages.json,
    /errors/0/error.
    """
    return "Cannot run " + job + " on resource " + resource_id + ": media type '" + media_type + "' has no extractable text to analyze"


def worker_messages_errors_text_not_yet(*, job: str, resource_id: str) -> str:
    """A mark job on a resource whose text is derived, and that has no text read from its display's
    bytes: `{resourceId}` is the resource. protocol/specs/src/worker/messages.json,
    /errors/1/error.
    """
    return "Cannot run " + job + " on resource " + resource_id + ": it has no anchored text yet"


def worker_messages_errors_text_not_made(*, job: str, resource_id: str, why: str) -> str:
    """Such a job, where the job for that text that ended last has failed (WORKER-SERVICE.md N4):
    `{resourceId}` is the resource, and `{why}` that job's `error`.
    protocol/specs/src/worker/messages.json, /errors/2/error.
    """
    return "Cannot run " + job + " on resource " + resource_id + ": its text could not be made: " + why


def worker_messages_errors_job_stalled(*, minutes: str) -> str:
    """A job a worker held that showed no activity for `heldJobStallMs` of
    definitions/tables/client/timing.ml (WORKER-SERVICE.md R3): `{minutes}` is that, in minutes,
    in decimal digits. protocol/specs/src/worker/messages.json, /errors/3/error.
    """
    return "The job stalled: nothing was heard of it for " + minutes + " minutes"


def worker_messages_errors_base_in_trouble(*, why: str) -> str:
    """A job a worker held when its work at the knowledge base ended for any other trouble
    (WORKER-SERVICE.md R3): `{why}` is what the trouble was.
    protocol/specs/src/worker/messages.json, /errors/4/error.
    """
    return "The worker had to start again while it did the job: " + why


def worker_messages_errors_display_changed(*, job: str, resource_id: str) -> str:
    """A mark job on a resource whose text is derived by the description the job read, and that has
    no derived text (`no-map`) by the time the job asks for it: `{resourceId}` is the resource.
    protocol/specs/src/worker/messages.json, /errors/5/error.
    """
    return "Cannot run " + job + " on resource " + resource_id + ": its content was replaced while the job was reading it"


def worker_messages_errors_reader_unstarted(*, job: str, resource_id: str, program: str, why: str) -> str:
    """A job for a resource's anchored text, where a process that reads the file cannot be started
    (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the program's name, and
    `{why}` the system's reason, which varies. protocol/specs/src/worker/messages.json,
    /errors/6/error.
    """
    return "Cannot run " + job + " on resource " + resource_id + ": " + program + " could not be started: " + why


def worker_messages_errors_reader_ended_again(*, job: str, resource_id: str, program: str, why: str) -> str:
    """A job for a resource's anchored text, where a process that reads the file ended before its
    answer was whole, or was ended, and so did the one started after it (WORKER-SERVICE.md W6):
    `{resourceId}` is the resource, `{program}` the program's name, and `{why}` how the second
    ended, which varies. protocol/specs/src/worker/messages.json, /errors/7/error.
    """
    return "Cannot run " + job + " on resource " + resource_id + ": " + program + " ended twice before its answer was whole: " + why


def worker_messages_errors_document_overdue(*, job: str, resource_id: str, pages: str) -> str:
    """A job for a resource's anchored text, where the document was not read to its end in the time
    it has, which goes by its pages and by the size of its images (WORKER-SERVICE.md W6):
    `{resourceId}` is the resource, and `{pages}` how many pages it has, in decimal digits.
    protocol/specs/src/worker/messages.json, /errors/8/error.
    """
    return (
        "Cannot run " + job + " on resource " + resource_id + ": it was not read to its end in the time that its " + pages + " pages have"
    )


def worker_messages_errors_not_served(*, job: str) -> str:
    """A job the filters of the engine that took it do not take.
    protocol/specs/src/worker/messages.json, /errors/9/error.
    """
    return "Worker not configured for job: " + job


def worker_messages_errors_no_processor(*, job: str) -> str:
    """A tagging job handed over without the schema it names.
    protocol/specs/src/worker/messages.json, /errors/10/error.
    """
    return "No processor for job: " + job


def worker_messages_errors_window_too_small(*, context_tokens: str, scaffold_tokens: str, input_budget: str) -> str:
    """A model whose window leaves a piece 64 tokens or fewer: `{contextTokens}` is the window,
    `{scaffoldTokens}` the tokens of the prompt without its piece, and `{inputBudget}` what is
    left, each in decimal digits. protocol/specs/src/worker/messages.json, /errors/11/error.
    """
    return (
        "Inference window too small for detection: context "
        + context_tokens
        + " tokens minus scaffold "
        + scaffold_tokens
        + " leaves an input budget of "
        + input_budget
        + " (need > 64). Use a model with a larger context window or reduce the prompt scaffold."
    )


def worker_messages_errors_refused(*, called: str, status: str, message: str) -> str:
    """A generation the provider refused: `{called}` is the provider's `called` in
    definitions/tables/inference/provider_keys.ml, `{status}` the refusal's status, in decimal
    digits, and `{message}` the words of its body's `error.message`, or the body as it was sent
    where it is not JSON whose `error` has a `message` that is a text.
    protocol/specs/src/worker/messages.json, /errors/12/error.
    """
    return called + " API error (" + status + "): " + message


def worker_messages_errors_generation_unanswered(*, model: str, called: str) -> str:
    """A generation that ended with no status and no whole answer, on every asking it was given
    (WORKER-SERVICE.md F10): its connection was not made, or ended first, as one that ends part
    of the way through a stream does, or with no message in it, or it held an event that is not
    JSON. `{model}` is the model, and `{called}` is the provider's `called` in
    definitions/tables/inference/provider_keys.ml. protocol/specs/src/worker/messages.json,
    /errors/13/error.
    """
    return "Failed to generate with '" + model + "' from " + called + ": no whole answer came"


def worker_messages_errors_generation_failed(*, called: str, code: str, why: str) -> str:
    """A generation the provider says failed, for a reason that withholds nothing
    (WORKER-SERVICE.md F15): an OpenAI answer with a `status` of `failed`, or an `error` event
    in the stream an Anthropic answer is. `{called}` is the provider's `called` in
    definitions/tables/inference/provider_keys.ml, `{code}` the OpenAI answer's `error.code` or
    the Anthropic event's `error.type`, or `unknown` where it states none, and `{why}`
    `stopDetails`' `explanation`, where its situation holds.
    protocol/specs/src/worker/messages.json, /errors/14/error.
    """
    return called + " reported that the generation failed: " + code + why


def worker_messages_errors_unreadable(*, detail: str, stop_reason: str) -> str:
    """An answer that cannot be read: `{detail}` is one of `details`, and `{stopReason}` why the
    model stopped: `end_turn` where it finished, `max_tokens` where it was cut off, the
    provider's own word for any other reason, and `unknown` where the provider states none.
    protocol/specs/src/worker/messages.json, /errors/15/error.
    """
    return "Structured response could not be read: " + detail + " (stop_reason: " + stop_reason + ")"


def worker_messages_errors_wait_stated(*, failure: str, said: str) -> str:
    """A refusal whose stated wait is over 120 seconds: `{failure}` is the refusal's error,
    `refused` or `limits-refused`, and `{said}` one of `waits`.
    protocol/specs/src/worker/messages.json, /errors/16/error.
    """
    return failure + "; the provider said to wait (" + said + "), which is longer than the 120 seconds this driver waits"


def worker_messages_errors_withheld(*, reason: str, why: str) -> str:
    """An answer the provider withheld (WORKER-SERVICE.md F12): `{reason}` is the provider's word
    for why, and `{why}` is made of `stopDetails`' parts, each where its situation holds. The
    word is `refusal` of an Anthropic answer whose `stop_reason` is that, and of an OpenAI
    answer that holds a part of `type` `refusal`; `content_filter` of an OpenAI answer that is
    incomplete for that reason, and the `error.code` of one that failed for what was asked; and
    of a Google answer its `promptFeedback.blockReason`, or its candidate's `finishReason`. A
    streamed Anthropic answer states its `stop_details` on its `message_delta` event, beside its
    `stop_reason`. protocol/specs/src/worker/messages.json, /errors/17/error.
    """
    return "The provider withheld its answer: " + reason + why


def worker_messages_errors_no_structured_outputs(*, model: str) -> str:
    """A mark job on an Anthropic model the Models API does not report strict structured outputs
    for: `{model}` is the model. protocol/specs/src/worker/messages.json, /errors/18/error.
    """
    return (
        "Model '"
        + model
        + "' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true."
    )


def worker_messages_errors_catalogue_no_structured_outputs(*, model: str) -> str:
    """A generation of an array of objects on a Google, an OpenAI or a Together engine whose model
    the model catalogue does not say holds a reply to a schema, whether it says that it does not
    or says nothing of it: `{model}` is the model. protocol/specs/src/worker/messages.json,
    /errors/19/error.
    """
    return (
        "Model '"
        + model
        + "' is not known to hold a reply to a JSON Schema: the model catalogue does not say that it does. It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model the catalogue says holds a reply to a schema."
    )


def worker_messages_errors_limits_refused(*, model: str, source: str, status: str, message: str) -> str:
    """A request that learns a model's limits refused: `{model}` is the model, `{source}` what was
    asked, `said`'s row for the provider, `{status}` the status, in decimal digits, and
    `{message}` what `refused` fills its `{message}` with.
    protocol/specs/src/worker/messages.json, /errors/20/error.
    """
    return "Failed to discover model limits for '" + model + "' from " + source + ": refused with status " + status + ": " + message


def worker_messages_errors_limits_unanswered(*, model: str, source: str) -> str:
    """A request that learns a model's limits that ended with no status and no whole answer, on
    every asking it was given: `{model}` is the model, and `{source}` what was asked, `said`'s
    row for the provider. protocol/specs/src/worker/messages.json, /errors/21/error.
    """
    return "Failed to discover model limits for '" + model + "' from " + source + ": no whole answer came"


def worker_messages_errors_limits_unstated(*, model: str, source: str) -> str:
    """A request that learns a model's limits answered without them: `{model}` is the model, and
    `{source}` what was asked, `said`'s row for the provider. An Ollama's `/api/show` states no
    context length (WORKER-SERVICE.md M2). Anthropic's Models API states no `max_input_tokens`
    or no `max_tokens`, or either as null (M5). Google's `models.get` states no
    `inputTokenLimit` or no `outputTokenLimit` (M6). Together's model list is no array, or has
    no entry for the model (M8). protocol/specs/src/worker/messages.json, /errors/22/error.
    """
    return "Failed to discover model limits for '" + model + "' from " + source + ": its answer states none"


def worker_messages_errors_unsupported_output(*, media_type: str, generatable: str) -> str:
    """A yield job for a media type the worker does not generate: `{mediaType}` is the job's
    `outputMediaType`, and `{generatable}` each media type
    definitions/tables/media_types/registry.ml says is generatable, in its order, joined by ` or
    `. protocol/specs/src/worker/messages.json, /errors/23/error.
    """
    return "Unsupported outputMediaType for generation: " + media_type + ". Generation produces " + generatable + "."


def worker_messages_errors_over_window(*, prompt_tokens: str, max_tokens: str, model: str, context_tokens: str) -> str:
    """A generation on an Ollama engine whose prompt and length are together over its model's
    window, in tokens as WORKER-SERVICE.md D3 counts them, refused before it is asked: a yield
    job's (Y2), and any other the engine's driver is asked for, a Librarian's among them.
    `{promptTokens}` is the tokens of the prompt, `{maxTokens}` the tokens asked for, a yield
    job's `maxTokens`, `{model}` the model, and `{contextTokens}` its window, each number in
    decimal digits. protocol/specs/src/worker/messages.json, /errors/24/error.
    """
    return (
        "The prompt (~"
        + prompt_tokens
        + " tokens) and the "
        + max_tokens
        + " tokens asked for are together over the context window of '"
        + model
        + "' ("
        + context_tokens
        + " tokens)"
    )


def worker_messages_errors_pdf_cut_off(*, max_tokens: str, said: str) -> str:
    """A yield job to PDF whose model was cut off in a source that does not compile (Y12):
    `{maxTokens}` is the tokens asked for, in decimal digits, and `{said}` what the compiler
    said, which varies, or `said`'s `compile-timed-out` or `compile-outgrew`.
    protocol/specs/src/worker/messages.json, /errors/25/error.
    """
    return (
        "Generation stopped at the maxTokens ceiling ("
        + max_tokens
        + " tokens) and the cut-off Typst source does not compile — repair cannot help; raise maxTokens. Compile error: "
        + said
    )


def worker_messages_errors_pdf_uncompiled(*, said: str) -> str:
    """A yield job to PDF whose source did not compile, and neither did either repair of it (Y12):
    `{said}` is what the compiler said of the last, which varies, or `said`'s
    `compile-timed-out` or `compile-outgrew`. protocol/specs/src/worker/messages.json,
    /errors/26/error.
    """
    return "Typst compilation failed after 2 repair attempts: " + said


def worker_messages_errors_output_too_large(*, bytes: str) -> str:
    """A yield job that made a document of more than 209715200 bytes (Y14): `{bytes}` is how many
    it is, in decimal digits. protocol/specs/src/worker/messages.json, /errors/27/error.
    """
    return "Generated artifact exceeds the output byte budget: " + bytes + " bytes > 209715200. Refusing a runaway generation."


def worker_messages_factory_key_required(*, called: str) -> str:
    """A provider that always takes a key, given none: `{called}` is the provider's `called` in
    definitions/tables/inference/provider_keys.ml. protocol/specs/src/worker/messages.json,
    /factory/0/refused.
    """
    return "api_key is required for the " + called + " inference client"


def worker_messages_factory_catalogue_unreadable(*, why: str) -> str:
    """A provider whose client is made with what the model catalogue says of its model, where the
    catalogue's file cannot be read as one: `{why}` is the reader's reason, which varies.
    protocol/specs/src/worker/messages.json, /factory/1/refused.
    """
    return "the model catalogue cannot be read: " + why


def worker_messages_factory_catalogue_lacks_model(*, generated_at: str, model: str, provider: str) -> str:
    """A provider whose client is made with what the model catalogue says of its model, where the
    catalogue states nothing of that model: `{generatedAt}` is when the catalogue says it was
    made, as it says it, `{model}` the model, and `{provider}` the provider.
    protocol/specs/src/worker/messages.json, /factory/2/refused.
    """
    return "the model catalogue (models.dev, " + generated_at + ") states nothing of the model " + model + " of the provider " + provider


def worker_messages_factory_effort_unsendable(*, effort: str, model: str, called: str) -> str:
    """A provider whose client is made with what the model catalogue says of its model, where the
    least reasoning effort the catalogue names is one the provider's API has no level for:
    `{effort}` is the effort, `{model}` the model, and `{called}` is the provider's `called` in
    definitions/tables/inference/provider_keys.ml. protocol/specs/src/worker/messages.json,
    /factory/3/refused.
    """
    return (
        "the model catalogue names "
        + effort
        + " as the least reasoning effort of the model "
        + model
        + ", which "
        + called
        + "'s API has no level for"
    )


def worker_messages_factory_not_made(*, provider: str) -> str:
    """A provider the implementation makes no client of: `{provider}` is the provider.
    protocol/specs/src/worker/messages.json, /factory/4/refused.
    """
    return "this implementation makes no client of the provider " + provider


def worker_messages_factory_unready(*, called: str, why: str) -> str:
    """A process that can make no client to send the provider's requests with, as one on a machine
    with no certificates to trust: `{called}` is the provider's `called` in
    definitions/tables/inference/provider_keys.ml, and `{why}` is the reason, which varies.
    protocol/specs/src/worker/messages.json, /factory/5/refused.
    """
    return "no client can be made to ask " + called + " with: " + why


def worker_messages_details_not_json() -> str:
    """An answer that is not JSON. protocol/specs/src/worker/messages.json, /details/0/detail."""
    return "response is not valid JSON"


def worker_messages_details_not_array(*, kind: str) -> str:
    """An answer that is JSON and not an array: `{kind}` is what it is, `object`, `string`,
    `number`, `boolean` or `null`. protocol/specs/src/worker/messages.json, /details/1/detail.
    """
    return "parsed to " + kind + ", not an array"


def worker_messages_details_empty() -> str:
    """An answer with no text. protocol/specs/src/worker/messages.json, /details/2/detail."""
    return "response is empty"


def worker_messages_details_not_an_object() -> str:
    """An answer given whole, and not as a stream, whose body is not a JSON object, so that it
    states no text and no reason the model stopped, which is then `unknown`.
    protocol/specs/src/worker/messages.json, /details/3/detail.
    """
    return "the provider's answer is not a JSON object"


def worker_messages_details_several(*, count: str) -> str:
    """An answer that holds more than the one asked for, none of which is chosen: `{count}` is how
    many, in decimal digits: a Google answer's candidates, an OpenAI answer's final texts, or a
    Together answer's choices. protocol/specs/src/worker/messages.json, /details/4/detail.
    """
    return "the reply holds " + count + " answers, not one"


def worker_messages_details_no_elements() -> str:
    """An OpenAI engine's answer that is JSON, and is not an object whose `elements` is an array
    (WORKER-SERVICE.md D24). protocol/specs/src/worker/messages.json, /details/5/detail.
    """
    return "the reply is no object whose `elements` is an array"


def worker_messages_waits_seconds(*, seconds: str) -> str:
    """A `retry-after` of `{seconds}`, as it was sent. protocol/specs/src/worker/messages.json,
    /waits/0/said.
    """
    return "retry-after: " + seconds


def worker_messages_waits_milliseconds(*, milliseconds: str) -> str:
    """A `retry-after-ms` of `{milliseconds}`, as it was sent.
    protocol/specs/src/worker/messages.json, /waits/1/said.
    """
    return "retry-after-ms: " + milliseconds


def worker_messages_waits_delay(*, delay: str) -> str:
    """A `retryDelay` of `{delay}`, as it was sent, in the `google.rpc.RetryInfo` of a Google
    refusal's body. protocol/specs/src/worker/messages.json, /waits/2/said.
    """
    return "retryDelay: " + delay


def worker_messages_said_limits_from_ollama() -> str:
    """What is asked of an Ollama model's limits (WORKER-SERVICE.md M2): the `{source}` of each
    error of learning them. protocol/specs/src/worker/messages.json, /said/0/said.
    """
    return "Ollama's /api/show"


def worker_messages_said_limits_from_anthropic() -> str:
    """What is asked of an Anthropic model's limits (WORKER-SERVICE.md M5): the `{source}` of each
    error of learning them. protocol/specs/src/worker/messages.json, /said/1/said.
    """
    return "the Models API"


def worker_messages_said_limits_from_google() -> str:
    """What is asked of a Google model's limits (WORKER-SERVICE.md M6): the `{source}` of each
    error of learning them. protocol/specs/src/worker/messages.json, /said/2/said.
    """
    return "Google's models.get"


def worker_messages_said_limits_from_together() -> str:
    """What is asked of a Together model's limits (WORKER-SERVICE.md M8): the `{source}` of each
    error of learning them. protocol/specs/src/worker/messages.json, /said/3/said.
    """
    return "Together's model list"


def worker_messages_said_compile_timed_out(*, seconds: str) -> str:
    """A PDF's source whose compile was ended for its time (Y19), in the place of what the compiler
    says of one it refuses, wherever that is said: `{seconds}` is `pdfCompileTimeoutMs` in
    definitions/tables/client/timing.ml, in seconds, in decimal digits.
    protocol/specs/src/worker/messages.json, /said/4/said.
    """
    return "error: the source was still compiling after " + seconds + " seconds and was stopped. Look for a loop that runs too long"


def worker_messages_said_compile_outgrew() -> str:
    """A PDF's source whose compile was ended for the memory it took or for how much it wrote, or
    that ended by itself before it had said whether the source compiles (Y19), in the place of
    what the compiler says of one it refuses, wherever that is said.
    protocol/specs/src/worker/messages.json, /said/5/said.
    """
    return "error: compiling the source took more memory, or wrote more, than a compile may, and it was stopped. Look for a loop that builds too much"


def worker_messages_stop_details_category(*, category: str) -> str:
    """The withheld answer's `stop_details.category` is a text that is not empty, as an Anthropic
    one's can be: `{category}` is that text. It is null or absent where the refusal maps to no
    category the provider names. protocol/specs/src/worker/messages.json, /stopDetails/0/said.
    """
    return " (" + category + ")"


def worker_messages_stop_details_prompt_blocked() -> str:
    """What a Google engine's provider withheld it withheld for its prompt: the answer's
    `promptFeedback` states a `blockReason`. protocol/specs/src/worker/messages.json,
    /stopDetails/1/said.
    """
    return " (the prompt was blocked)"


def worker_messages_stop_details_explanation(*, explanation: str) -> str:
    """The provider explains why in a text that is not empty: `{explanation}` is that text. It is
    an Anthropic answer's `stop_details.explanation`, a Google candidate's `finishMessage`, the
    `refusal` of an OpenAI answer's part of that `type`, or the `error.message` of an OpenAI
    answer that failed or of an `error` event in an Anthropic stream.
    protocol/specs/src/worker/messages.json, /stopDetails/2/said.
    """
    return ": " + explanation


def worker_messages_logged_refused_fields_domain(*, domain: str) -> str:
    """A knowledge base that refused the worker: `{domain}` is its domain. `reason` says why.
    protocol/specs/src/worker/messages.json, /logged/0/fields/domain.
    """
    return domain


def worker_messages_logged_trouble_fields_domain(*, domain: str) -> str:
    """A knowledge base in trouble, which the worker starts again: `{domain}` is its domain.
    `error` says what the trouble was, and `waitMs` how long it waits, in milliseconds.
    protocol/specs/src/worker/messages.json, /logged/1/fields/domain.
    """
    return domain


def worker_messages_logged_ollama_asked_fields_model(*, model: str) -> str:
    """An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the
    model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens
    asked for, each number in decimal digits. `temperature` is the temperature asked for, and
    `structured` whether the answer is to be an array of objects.
    protocol/specs/src/worker/messages.json, /logged/2/fields/model.
    """
    return model


def worker_messages_logged_ollama_asked_fields_prompt_length(*, prompt_length: str) -> str:
    """An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the
    model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens
    asked for, each number in decimal digits. `temperature` is the temperature asked for, and
    `structured` whether the answer is to be an array of objects.
    protocol/specs/src/worker/messages.json, /logged/2/fields/promptLength.
    """
    return prompt_length


def worker_messages_logged_ollama_asked_fields_max_tokens(*, max_tokens: str) -> str:
    """An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the
    model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens
    asked for, each number in decimal digits. `temperature` is the temperature asked for, and
    `structured` whether the answer is to be an array of objects.
    protocol/specs/src/worker/messages.json, /logged/2/fields/maxTokens.
    """
    return max_tokens


def worker_messages_logged_ollama_thinking_fields_model(*, model: str) -> str:
    """An Ollama engine's answer that carries a `thinking` although it was asked with `think:
    false`, said once for the answer: `{model}` is the model, and `{thinkingChars}` the length
    of its `thinking` in code points, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/3/fields/model.
    """
    return model


def worker_messages_logged_ollama_thinking_fields_thinking_chars(*, thinking_chars: str) -> str:
    """An Ollama engine's answer that carries a `thinking` although it was asked with `think:
    false`, said once for the answer: `{model}` is the model, and `{thinkingChars}` the length
    of its `thinking` in code points, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/3/fields/thinkingChars.
    """
    return thinking_chars


def worker_messages_logged_ollama_empty_fields_model(*, model: str) -> str:
    """An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and
    `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length
    of its `thinking` in code points, or null where it carries none.
    protocol/specs/src/worker/messages.json, /logged/4/fields/model.
    """
    return model


def worker_messages_logged_ollama_empty_fields_stop_reason(*, stop_reason: str) -> str:
    """An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and
    `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length
    of its `thinking` in code points, or null where it carries none.
    protocol/specs/src/worker/messages.json, /logged/4/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_ollama_answered_fields_model(*, model: str) -> str:
    """An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the
    text's length in code points, in decimal digits, and `{stopReason}` why the model stopped,
    as `unreadable` says it. protocol/specs/src/worker/messages.json, /logged/5/fields/model.
    """
    return model


def worker_messages_logged_ollama_answered_fields_text_length(*, text_length: str) -> str:
    """An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the
    text's length in code points, in decimal digits, and `{stopReason}` why the model stopped,
    as `unreadable` says it. protocol/specs/src/worker/messages.json,
    /logged/5/fields/textLength.
    """
    return text_length


def worker_messages_logged_ollama_answered_fields_stop_reason(*, stop_reason: str) -> str:
    """An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the
    text's length in code points, in decimal digits, and `{stopReason}` why the model stopped,
    as `unreadable` says it. protocol/specs/src/worker/messages.json,
    /logged/5/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_asked_fields_model(*, model: str) -> str:
    """A generation of text on an engine of any provider but Ollama, before it is asked
    (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's
    length in code points, and `{maxTokens}` the tokens asked for, each number in decimal
    digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
    protocol/specs/src/worker/messages.json, /logged/6/fields/model.
    """
    return model


def worker_messages_logged_asked_fields_prompt_length(*, prompt_length: str) -> str:
    """A generation of text on an engine of any provider but Ollama, before it is asked
    (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's
    length in code points, and `{maxTokens}` the tokens asked for, each number in decimal
    digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
    protocol/specs/src/worker/messages.json, /logged/6/fields/promptLength.
    """
    return prompt_length


def worker_messages_logged_asked_fields_max_tokens(*, max_tokens: str) -> str:
    """A generation of text on an engine of any provider but Ollama, before it is asked
    (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's
    length in code points, and `{maxTokens}` the tokens asked for, each number in decimal
    digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
    protocol/specs/src/worker/messages.json, /logged/6/fields/maxTokens.
    """
    return max_tokens


def worker_messages_logged_asked_structured_fields_model(*, model: str) -> str:
    """A generation of an array of objects on an engine of any provider but Ollama, once its model
    is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is
    the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens
    asked for, each number in decimal digits. `temperature` is the temperature the caller asked
    for, whether or not it is sent. protocol/specs/src/worker/messages.json,
    /logged/7/fields/model.
    """
    return model


def worker_messages_logged_asked_structured_fields_prompt_length(*, prompt_length: str) -> str:
    """A generation of an array of objects on an engine of any provider but Ollama, once its model
    is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is
    the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens
    asked for, each number in decimal digits. `temperature` is the temperature the caller asked
    for, whether or not it is sent. protocol/specs/src/worker/messages.json,
    /logged/7/fields/promptLength.
    """
    return prompt_length


def worker_messages_logged_asked_structured_fields_max_tokens(*, max_tokens: str) -> str:
    """A generation of an array of objects on an engine of any provider but Ollama, once its model
    is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is
    the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens
    asked for, each number in decimal digits. `temperature` is the temperature the caller asked
    for, whether or not it is sent. protocol/specs/src/worker/messages.json,
    /logged/7/fields/maxTokens.
    """
    return max_tokens


def worker_messages_logged_answered_fields_model(*, model: str) -> str:
    """A generation of text answered, whether asked for as a stream or not, on an engine of any
    provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code
    points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says
    it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's
    `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's
    `responseId`, or a Together answer's `id`; or null where it has none.
    protocol/specs/src/worker/messages.json, /logged/8/fields/model.
    """
    return model


def worker_messages_logged_answered_fields_text_length(*, text_length: str) -> str:
    """A generation of text answered, whether asked for as a stream or not, on an engine of any
    provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code
    points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says
    it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's
    `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's
    `responseId`, or a Together answer's `id`; or null where it has none.
    protocol/specs/src/worker/messages.json, /logged/8/fields/textLength.
    """
    return text_length


def worker_messages_logged_answered_fields_stop_reason(*, stop_reason: str) -> str:
    """A generation of text answered, whether asked for as a stream or not, on an engine of any
    provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code
    points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says
    it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's
    `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's
    `responseId`, or a Together answer's `id`; or null where it has none.
    protocol/specs/src/worker/messages.json, /logged/8/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_answered_structured_fields_model(*, model: str) -> str:
    """A generation of an array of objects answered with one, on an engine of any provider but
    Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and
    `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what
    the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI
    answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`;
    or null where it has none. protocol/specs/src/worker/messages.json, /logged/9/fields/model.
    """
    return model


def worker_messages_logged_answered_structured_fields_items(*, items: str) -> str:
    """A generation of an array of objects answered with one, on an engine of any provider but
    Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and
    `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what
    the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI
    answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`;
    or null where it has none. protocol/specs/src/worker/messages.json, /logged/9/fields/items.
    """
    return items


def worker_messages_logged_answered_structured_fields_stop_reason(*, stop_reason: str) -> str:
    """A generation of an array of objects answered with one, on an engine of any provider but
    Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and
    `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what
    the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI
    answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`;
    or null where it has none. protocol/specs/src/worker/messages.json,
    /logged/9/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_anthropic_empty_fields_model(*, model: str) -> str:
    """An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`):
    `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it.
    `contentTypes` is the `type` of each block of its `content`, in order.
    protocol/specs/src/worker/messages.json, /logged/10/fields/model.
    """
    return model


def worker_messages_logged_anthropic_empty_fields_stop_reason(*, stop_reason: str) -> str:
    """An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`):
    `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it.
    `contentTypes` is the `type` of each block of its `content`, in order.
    protocol/specs/src/worker/messages.json, /logged/10/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_google_empty_fields_model(*, model: str) -> str:
    """A Google engine's answer with no text but the model's thoughts, or none (`details`'
    `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable`
    says it. `thoughtsTokens` is the answer's `thoughtsTokenCount`, or null where it states
    none. protocol/specs/src/worker/messages.json, /logged/11/fields/model.
    """
    return model


def worker_messages_logged_google_empty_fields_stop_reason(*, stop_reason: str) -> str:
    """A Google engine's answer with no text but the model's thoughts, or none (`details`'
    `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable`
    says it. `thoughtsTokens` is the answer's `thoughtsTokenCount`, or null where it states
    none. protocol/specs/src/worker/messages.json, /logged/11/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_openai_empty_fields_model(*, model: str) -> str:
    """An OpenAI engine's answer with no final text, or an empty one (`details`' `empty`):
    `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it.
    `outputTypes` is the `type` of each item of its `output`, in order.
    protocol/specs/src/worker/messages.json, /logged/12/fields/model.
    """
    return model


def worker_messages_logged_openai_empty_fields_stop_reason(*, stop_reason: str) -> str:
    """An OpenAI engine's answer with no final text, or an empty one (`details`' `empty`):
    `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it.
    `outputTypes` is the `type` of each item of its `output`, in order.
    protocol/specs/src/worker/messages.json, /logged/12/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_together_empty_fields_model(*, model: str) -> str:
    """A Together engine's answer with no `content`, or an empty one (`details`' `empty`):
    `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it.
    `thinkingChars` is the length of its `reasoning`, or of its `reasoning_content`, in code
    points, or null where it carries neither. protocol/specs/src/worker/messages.json,
    /logged/13/fields/model.
    """
    return model


def worker_messages_logged_together_empty_fields_stop_reason(*, stop_reason: str) -> str:
    """A Together engine's answer with no `content`, or an empty one (`details`' `empty`):
    `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it.
    `thinkingChars` is the length of its `reasoning`, or of its `reasoning_content`, in code
    points, or null where it carries neither. protocol/specs/src/worker/messages.json,
    /logged/13/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_together_thinking_fields_model(*, model: str) -> str:
    """A Together engine's answer that carries a `reasoning` or a `reasoning_content` although it
    was asked with `reasoning.enabled` false, said once for the answer: `{model}` is the model,
    and `{thinkingChars}` its length in code points, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/14/fields/model.
    """
    return model


def worker_messages_logged_together_thinking_fields_thinking_chars(*, thinking_chars: str) -> str:
    """A Together engine's answer that carries a `reasoning` or a `reasoning_content` although it
    was asked with `reasoning.enabled` false, said once for the answer: `{model}` is the model,
    and `{thinkingChars}` its length in code points, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/14/fields/thinkingChars.
    """
    return thinking_chars


def worker_messages_logged_together_window_fields_model(*, model: str) -> str:
    """A Together model whose entry in the model list states no context length, so that its window
    is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is the model, and
    `{contextTokens}` that window, in decimal digits. protocol/specs/src/worker/messages.json,
    /logged/15/fields/model.
    """
    return model


def worker_messages_logged_together_window_fields_context_tokens(*, context_tokens: str) -> str:
    """A Together model whose entry in the model list states no context length, so that its window
    is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is the model, and
    `{contextTokens}` that window, in decimal digits. protocol/specs/src/worker/messages.json,
    /logged/15/fields/contextTokens.
    """
    return context_tokens


def worker_messages_logged_generation_refused_fields_provider(*, provider: str) -> str:
    """A generation the provider refused, once it is not to be asked again (`refused`):
    `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits,
    and `{message}` what `refused` fills its `{message}` with.
    protocol/specs/src/worker/messages.json, /logged/16/fields/provider.
    """
    return provider


def worker_messages_logged_generation_refused_fields_model(*, model: str) -> str:
    """A generation the provider refused, once it is not to be asked again (`refused`):
    `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits,
    and `{message}` what `refused` fills its `{message}` with.
    protocol/specs/src/worker/messages.json, /logged/16/fields/model.
    """
    return model


def worker_messages_logged_generation_refused_fields_status(*, status: str) -> str:
    """A generation the provider refused, once it is not to be asked again (`refused`):
    `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits,
    and `{message}` what `refused` fills its `{message}` with.
    protocol/specs/src/worker/messages.json, /logged/16/fields/status.
    """
    return status


def worker_messages_logged_generation_refused_fields_said(*, message: str) -> str:
    """A generation the provider refused, once it is not to be asked again (`refused`):
    `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits,
    and `{message}` what `refused` fills its `{message}` with.
    protocol/specs/src/worker/messages.json, /logged/16/fields/said.
    """
    return message


def worker_messages_logged_generation_unanswered_fields_provider(*, provider: str) -> str:
    """A generation that ended with no status and no whole answer, once it is not to be asked again
    (`generation-unanswered`): `{provider}` is the provider, and `{model}` the model. `reason`
    is the failure's words and those of what caused it. protocol/specs/src/worker/messages.json,
    /logged/17/fields/provider.
    """
    return provider


def worker_messages_logged_generation_unanswered_fields_model(*, model: str) -> str:
    """A generation that ended with no status and no whole answer, once it is not to be asked again
    (`generation-unanswered`): `{provider}` is the provider, and `{model}` the model. `reason`
    is the failure's words and those of what caused it. protocol/specs/src/worker/messages.json,
    /logged/17/fields/model.
    """
    return model


def worker_messages_logged_generation_failed_fields_provider(*, provider: str) -> str:
    """A generation the provider answered as failed (`generation-failed`): `{provider}` is the
    provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states
    none. protocol/specs/src/worker/messages.json, /logged/18/fields/provider.
    """
    return provider


def worker_messages_logged_generation_failed_fields_model(*, model: str) -> str:
    """A generation the provider answered as failed (`generation-failed`): `{provider}` is the
    provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states
    none. protocol/specs/src/worker/messages.json, /logged/18/fields/model.
    """
    return model


def worker_messages_logged_generation_failed_fields_code(*, code: str) -> str:
    """A generation the provider answered as failed (`generation-failed`): `{provider}` is the
    provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states
    none. protocol/specs/src/worker/messages.json, /logged/18/fields/code.
    """
    return code


def worker_messages_logged_not_an_object_fields_provider(*, provider: str) -> str:
    """An answer given whole, and not as a stream, whose body is not a JSON object (`details`'
    `not-an-object`): `{provider}` is the provider, and `{model}` the model.
    protocol/specs/src/worker/messages.json, /logged/19/fields/provider.
    """
    return provider


def worker_messages_logged_not_an_object_fields_model(*, model: str) -> str:
    """An answer given whole, and not as a stream, whose body is not a JSON object (`details`'
    `not-an-object`): `{provider}` is the provider, and `{model}` the model.
    protocol/specs/src/worker/messages.json, /logged/19/fields/model.
    """
    return model


def worker_messages_logged_several_fields_provider(*, provider: str) -> str:
    """An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the
    provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says
    it, and `{count}` how many it holds, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/20/fields/provider.
    """
    return provider


def worker_messages_logged_several_fields_model(*, model: str) -> str:
    """An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the
    provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says
    it, and `{count}` how many it holds, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/20/fields/model.
    """
    return model


def worker_messages_logged_several_fields_stop_reason(*, stop_reason: str) -> str:
    """An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the
    provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says
    it, and `{count}` how many it holds, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/20/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_several_fields_answers(*, count: str) -> str:
    """An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the
    provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says
    it, and `{count}` how many it holds, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/20/fields/answers.
    """
    return count


def worker_messages_logged_withheld_fields_model(*, model: str) -> str:
    """An answer the provider withheld (`withheld`): `{model}` is the model, and `{reason}` the
    provider's word for why, as `withheld` fills it. `category` is an Anthropic answer's
    `stop_details.category`, or null where it states none or is another provider's.
    protocol/specs/src/worker/messages.json, /logged/21/fields/model.
    """
    return model


def worker_messages_logged_withheld_fields_stop_reason(*, reason: str) -> str:
    """An answer the provider withheld (`withheld`): `{model}` is the model, and `{reason}` the
    provider's word for why, as `withheld` fills it. `category` is an Anthropic answer's
    `stop_details.category`, or null where it states none or is another provider's.
    protocol/specs/src/worker/messages.json, /logged/21/fields/stopReason.
    """
    return reason


def worker_messages_logged_unreadable_fields_model(*, model: str) -> str:
    """An answer asked for as an array of objects that has a text and cannot be read as one
    (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code
    points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says
    it. `reason` is the failure's words. protocol/specs/src/worker/messages.json,
    /logged/22/fields/model.
    """
    return model


def worker_messages_logged_unreadable_fields_text_length(*, text_length: str) -> str:
    """An answer asked for as an array of objects that has a text and cannot be read as one
    (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code
    points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says
    it. `reason` is the failure's words. protocol/specs/src/worker/messages.json,
    /logged/22/fields/textLength.
    """
    return text_length


def worker_messages_logged_unreadable_fields_stop_reason(*, stop_reason: str) -> str:
    """An answer asked for as an array of objects that has a text and cannot be read as one
    (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code
    points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says
    it. `reason` is the failure's words. protocol/specs/src/worker/messages.json,
    /logged/22/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_limits_unlearned_fields_engine(*, provider: str, model: str) -> str:
    """An engine whose limits could not be learned, and are not stated (WORKER-SERVICE.md M3,
    LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model. `reason` is
    the failure's words. protocol/specs/src/worker/messages.json, /logged/23/fields/engine.
    """
    return provider + " " + model


def worker_messages_logged_limits_late_fields_engine(*, provider: str, model: str) -> str:
    """An engine left out of a limits answer because its limits were not learned in time
    (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model, and
    `{budgetMs}` is `inferenceLimitsTimeoutMs` of definitions/tables/client/timing.ml, in
    decimal digits. protocol/specs/src/worker/messages.json, /logged/24/fields/engine.
    """
    return provider + " " + model


def worker_messages_logged_limits_late_fields_budget_ms(*, budget_ms: str) -> str:
    """An engine left out of a limits answer because its limits were not learned in time
    (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model, and
    `{budgetMs}` is `inferenceLimitsTimeoutMs` of definitions/tables/client/timing.ml, in
    decimal digits. protocol/specs/src/worker/messages.json, /logged/24/fields/budgetMs.
    """
    return budget_ms


def worker_messages_logged_limits_missed_fields_missed(*, missed: str) -> str:
    """Requests a service never read, because it fell behind the stream that carries them, where it
    answers limits (LIBRARIAN.md § Limits): `{missed}` is how many, in decimal digits. Which
    they were is not known, so none is answered, and each asker's own wait ends its request.
    protocol/specs/src/worker/messages.json, /logged/25/fields/missed.
    """
    return missed


def worker_messages_logged_limits_unsent_fields_operation(*, operation: str) -> str:
    """A limits answer the bus did not take, after which the service goes on answering:
    `{operation}` is the request's channel, `match:limits-requested` or
    `gather:limits-requested`. `error` is the failure's words.
    protocol/specs/src/worker/messages.json, /logged/26/fields/operation.
    """
    return operation


def worker_messages_logged_pdf_repaired_fields_attempt(*, attempt: str) -> str:
    """A PDF's source the compiler refused, handed back to the model (Y12): `{attempt}` is which
    repair it is, `1` or `2`. `error` is what the compiler said, or its first 500 code points.
    protocol/specs/src/worker/messages.json, /logged/27/fields/attempt.
    """
    return attempt


def worker_messages_logged_citations_unmarked_fields_citations(*, citations: str) -> str:
    """A PDF whose source compiles, and does not with each claim's end marked, so that it is
    uploaded without its citations (Y13): `{citations}` is how many there were, in decimal
    digits. `error` is what the compiler said, or its first 500 code points.
    protocol/specs/src/worker/messages.json, /logged/28/fields/citations.
    """
    return citations


def worker_messages_logged_citation_unlanded_fields_cited_resource_id(*, cited_resource_id: str) -> str:
    """A citation of a PDF the compiler gives no point for (Y13): `{citedResourceId}` is the
    resource it cites. `exactPreview` is its claim, or the claim's first 80 code points.
    protocol/specs/src/worker/messages.json, /logged/29/fields/citedResourceId.
    """
    return cited_resource_id


def worker_messages_logged_pdf_text_absent_fields_job_id(*, job_id: str) -> str:
    """A PDF the job made whose text is not to be had, so that none of its citations is made (Y15):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there
    were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the
    failure's words where the text could not be made, added or read.
    protocol/specs/src/worker/messages.json, /logged/30/fields/jobId.
    """
    return job_id


def worker_messages_logged_pdf_text_absent_fields_resource_id(*, resource_id: str) -> str:
    """A PDF the job made whose text is not to be had, so that none of its citations is made (Y15):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there
    were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the
    failure's words where the text could not be made, added or read.
    protocol/specs/src/worker/messages.json, /logged/30/fields/resourceId.
    """
    return resource_id


def worker_messages_logged_pdf_text_absent_fields_citations(*, citations: str) -> str:
    """A PDF the job made whose text is not to be had, so that none of its citations is made (Y15):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there
    were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the
    failure's words where the text could not be made, added or read.
    protocol/specs/src/worker/messages.json, /logged/30/fields/citations.
    """
    return citations


def worker_messages_logged_reader_ended_fields_program(*, program: str) -> str:
    """A process that reads a file for its text ended before its answer was whole, or was ended,
    and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}`
    the job, and `{resourceId}` the resource. `error` is how it ended.
    protocol/specs/src/worker/messages.json, /logged/31/fields/program.
    """
    return program


def worker_messages_logged_reader_ended_fields_job_id(*, job_id: str) -> str:
    """A process that reads a file for its text ended before its answer was whole, or was ended,
    and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}`
    the job, and `{resourceId}` the resource. `error` is how it ended.
    protocol/specs/src/worker/messages.json, /logged/31/fields/jobId.
    """
    return job_id


def worker_messages_logged_reader_ended_fields_resource_id(*, resource_id: str) -> str:
    """A process that reads a file for its text ended before its answer was whole, or was ended,
    and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}`
    the job, and `{resourceId}` the resource. `error` is how it ended.
    protocol/specs/src/worker/messages.json, /logged/31/fields/resourceId.
    """
    return resource_id


def worker_messages_logged_citation_unfound_fields_job_id(*, job_id: str) -> str:
    """A citation whose claim is not in the PDF's text where the compiler says it ended (Y16):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it
    cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is
    the claim, or its first 80 code points. protocol/specs/src/worker/messages.json,
    /logged/32/fields/jobId.
    """
    return job_id


def worker_messages_logged_citation_unfound_fields_resource_id(*, resource_id: str) -> str:
    """A citation whose claim is not in the PDF's text where the compiler says it ended (Y16):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it
    cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is
    the claim, or its first 80 code points. protocol/specs/src/worker/messages.json,
    /logged/32/fields/resourceId.
    """
    return resource_id


def worker_messages_logged_citation_unfound_fields_cited_resource_id(*, cited_resource_id: str) -> str:
    """A citation whose claim is not in the PDF's text where the compiler says it ended (Y16):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it
    cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is
    the claim, or its first 80 code points. protocol/specs/src/worker/messages.json,
    /logged/32/fields/citedResourceId.
    """
    return cited_resource_id


def worker_messages_logged_citation_unfound_fields_landed_page(*, landed_page: str) -> str:
    """A citation whose claim is not in the PDF's text where the compiler says it ended (Y16):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it
    cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is
    the claim, or its first 80 code points. protocol/specs/src/worker/messages.json,
    /logged/32/fields/landedPage.
    """
    return landed_page


def worker_messages_logged_claim_declined_fields_domain(*, domain: str) -> str:
    """A claim, or a list of the workers, refused for any reason but `none-pending` (P3):
    `{domain}` is the knowledge base's domain. `code` is the refusal's code as the SDK says it,
    or null where the refusal was the worker's own, and `refusal` what it said.
    protocol/specs/src/worker/messages.json, /logged/33/fields/domain.
    """
    return domain


def worker_messages_logged_cancel_requested_fields_job_id(*, job_id: str) -> str:
    """A stop asked for of the job an engine holds, as the engine hears of it (Q4): `{jobId}` is
    the job. protocol/specs/src/worker/messages.json, /logged/34/fields/jobId.
    """
    return job_id


def worker_messages_logged_job_failed_fields_job_id(*, job_id: str) -> str:
    """What stopped a job's work, or the settling of it (F1): `{jobId}` is the job. `error` is the
    failure's words, and `failureClass` its class, or null where it has none.
    protocol/specs/src/worker/messages.json, /logged/35/fields/jobId.
    """
    return job_id


def worker_messages_logged_failure_unsent_fields_job_id(*, job_id: str) -> str:
    """An end of a job that the dispatcher did not take, or that nobody answered while the client
    was open (F1): `{jobId}` is the job. `error` is why, in words.
    protocol/specs/src/worker/messages.json, /logged/36/fields/jobId.
    """
    return job_id


def worker_messages_logged_generation_out_of_time_fields_provider(*, provider: str) -> str:
    """A generation ended because it was not answered in its time (F9): `{provider}` is the
    engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in
    definitions/tables/client/timing.ml, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/37/fields/provider.
    """
    return provider


def worker_messages_logged_generation_out_of_time_fields_model(*, model: str) -> str:
    """A generation ended because it was not answered in its time (F9): `{provider}` is the
    engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in
    definitions/tables/client/timing.ml, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/37/fields/model.
    """
    return model


def worker_messages_logged_generation_out_of_time_fields_label(*, provider: str, model: str) -> str:
    """A generation ended because it was not answered in its time (F9): `{provider}` is the
    engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in
    definitions/tables/client/timing.ml, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/37/fields/label.
    """
    return provider + ":" + model


def worker_messages_logged_generation_out_of_time_fields_bound_ms(*, bound_ms: str) -> str:
    """A generation ended because it was not answered in its time (F9): `{provider}` is the
    engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in
    definitions/tables/client/timing.ml, in decimal digits.
    protocol/specs/src/worker/messages.json, /logged/37/fields/boundMs.
    """
    return bound_ms


def worker_messages_logged_piece_halved_fields_depth(*, depth: str) -> str:
    """A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a
    half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code
    points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits.
    `error` is why, in words. protocol/specs/src/worker/messages.json, /logged/38/fields/depth.
    """
    return depth


def worker_messages_logged_piece_halved_fields_piece_chars(*, piece_chars: str) -> str:
    """A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a
    half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code
    points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits.
    `error` is why, in words. protocol/specs/src/worker/messages.json,
    /logged/38/fields/pieceChars.
    """
    return piece_chars


def worker_messages_logged_piece_halved_fields_next_chunk_size_tokens(*, size: str) -> str:
    """A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a
    half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code
    points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits.
    `error` is why, in words. protocol/specs/src/worker/messages.json,
    /logged/38/fields/nextChunkSizeTokens.
    """
    return size


def worker_messages_logged_piece_asked_again_fields_piece_chars(*, piece_chars: str) -> str:
    """A piece that cannot be cut smaller, whose answer was cut off and which is asked about once
    more (F5): `{pieceChars}` is its length in code points, and `{pieceTokens}` its tokens (D3),
    each in decimal digits. `error` is why, in words. protocol/specs/src/worker/messages.json,
    /logged/39/fields/pieceChars.
    """
    return piece_chars


def worker_messages_logged_piece_asked_again_fields_piece_tokens(*, piece_tokens: str) -> str:
    """A piece that cannot be cut smaller, whose answer was cut off and which is asked about once
    more (F5): `{pieceChars}` is its length in code points, and `{pieceTokens}` its tokens (D3),
    each in decimal digits. `error` is why, in words. protocol/specs/src/worker/messages.json,
    /logged/39/fields/pieceTokens.
    """
    return piece_tokens


def worker_messages_logged_piece_kept_fields_piece_chars(*, piece_chars: str) -> str:
    """A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is
    kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its
    tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error`
    says what was found and what was counted. protocol/specs/src/worker/messages.json,
    /logged/40/fields/pieceChars.
    """
    return piece_chars


def worker_messages_logged_piece_kept_fields_piece_tokens(*, piece_tokens: str) -> str:
    """A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is
    kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its
    tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error`
    says what was found and what was counted. protocol/specs/src/worker/messages.json,
    /logged/40/fields/pieceTokens.
    """
    return piece_tokens


def worker_messages_logged_piece_kept_fields_salvaged(*, mentions: str) -> str:
    """A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is
    kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its
    tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error`
    says what was found and what was counted. protocol/specs/src/worker/messages.json,
    /logged/40/fields/salvaged.
    """
    return mentions


def worker_messages_logged_extraction_asked_fields_entity_types(*, entity_type: str) -> str:
    """An entity type of a linking job, before its first piece is asked about (K4): `{entityType}`
    is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces
    open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer
    is given (D3, D21), each number in decimal digits. protocol/specs/src/worker/messages.json,
    /logged/41/fields/entityTypes.
    """
    return entity_type


def worker_messages_logged_extraction_asked_fields_chars(*, text_length: str) -> str:
    """An entity type of a linking job, before its first piece is asked about (K4): `{entityType}`
    is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces
    open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer
    is given (D3, D21), each number in decimal digits. protocol/specs/src/worker/messages.json,
    /logged/41/fields/chars.
    """
    return text_length


def worker_messages_logged_extraction_asked_fields_opening_chunk_size_tokens(*, size: str) -> str:
    """An entity type of a linking job, before its first piece is asked about (K4): `{entityType}`
    is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces
    open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer
    is given (D3, D21), each number in decimal digits. protocol/specs/src/worker/messages.json,
    /logged/41/fields/openingChunkSizeTokens.
    """
    return size


def worker_messages_logged_extraction_asked_fields_ceiling_chunk_size_tokens(*, ceiling: str) -> str:
    """An entity type of a linking job, before its first piece is asked about (K4): `{entityType}`
    is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces
    open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer
    is given (D3, D21), each number in decimal digits. protocol/specs/src/worker/messages.json,
    /logged/41/fields/ceilingChunkSizeTokens.
    """
    return ceiling


def worker_messages_logged_extraction_asked_fields_output_budget(*, output: str) -> str:
    """An entity type of a linking job, before its first piece is asked about (K4): `{entityType}`
    is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces
    open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer
    is given (D3, D21), each number in decimal digits. protocol/specs/src/worker/messages.json,
    /logged/41/fields/outputBudget.
    """
    return output


def worker_messages_logged_extraction_answered_fields_at(*, at: str) -> str:
    """An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the
    text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in
    tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and
    `{items}` how many elements the answer holds, each in decimal digits, and each length and
    place in code points. protocol/specs/src/worker/messages.json, /logged/42/fields/at.
    """
    return at


def worker_messages_logged_extraction_answered_fields_total_chars(*, text_length: str) -> str:
    """An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the
    text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in
    tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and
    `{items}` how many elements the answer holds, each in decimal digits, and each length and
    place in code points. protocol/specs/src/worker/messages.json, /logged/42/fields/totalChars.
    """
    return text_length


def worker_messages_logged_extraction_answered_fields_chunk_size_tokens(*, size: str) -> str:
    """An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the
    text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in
    tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and
    `{items}` how many elements the answer holds, each in decimal digits, and each length and
    place in code points. protocol/specs/src/worker/messages.json,
    /logged/42/fields/chunkSizeTokens.
    """
    return size


def worker_messages_logged_extraction_answered_fields_piece_chars(*, piece_chars: str) -> str:
    """An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the
    text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in
    tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and
    `{items}` how many elements the answer holds, each in decimal digits, and each length and
    place in code points. protocol/specs/src/worker/messages.json, /logged/42/fields/pieceChars.
    """
    return piece_chars


def worker_messages_logged_extraction_answered_fields_items(*, items: str) -> str:
    """An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the
    text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in
    tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and
    `{items}` how many elements the answer holds, each in decimal digits, and each length and
    place in code points. protocol/specs/src/worker/messages.json, /logged/42/fields/items.
    """
    return items


def worker_messages_logged_count_failed_fields_piece_chars(*, piece_chars: str) -> str:
    """A count that failed, and so checked nothing (K6): `{pieceChars}` is the length of its piece
    in code points, in decimal digits. `error` is why, in words.
    protocol/specs/src/worker/messages.json, /logged/43/fields/pieceChars.
    """
    return piece_chars


def worker_messages_logged_count_unanswered_fields_piece_chars(*, piece_chars: str) -> str:
    """A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the
    length of its piece in code points, and `{elements}` how many elements the answer holds,
    each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
    protocol/specs/src/worker/messages.json, /logged/44/fields/pieceChars.
    """
    return piece_chars


def worker_messages_logged_count_unanswered_fields_stop_reason(*, stop_reason: str) -> str:
    """A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the
    length of its piece in code points, and `{elements}` how many elements the answer holds,
    each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
    protocol/specs/src/worker/messages.json, /logged/44/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_count_unanswered_fields_elements(*, elements: str) -> str:
    """A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the
    length of its piece in code points, and `{elements}` how many elements the answer holds,
    each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
    protocol/specs/src/worker/messages.json, /logged/44/fields/elements.
    """
    return elements


def worker_messages_logged_proposals_read_fields_motivation(*, motivation: str) -> str:
    """A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation,
    `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it
    holds, each number in decimal digits. protocol/specs/src/worker/messages.json,
    /logged/45/fields/motivation.
    """
    return motivation


def worker_messages_logged_proposals_read_fields_proposals(*, proposals: str) -> str:
    """A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation,
    `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it
    holds, each number in decimal digits. protocol/specs/src/worker/messages.json,
    /logged/45/fields/proposals.
    """
    return proposals


def worker_messages_logged_proposals_read_fields_elements(*, elements: str) -> str:
    """A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation,
    `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it
    holds, each number in decimal digits. protocol/specs/src/worker/messages.json,
    /logged/45/fields/elements.
    """
    return elements


def worker_messages_logged_mention_of_another_type_fields_text(*, exact: str) -> str:
    """A mention of another entity type than the one asked for (K4): `{exact}` is its text as the
    model quoted it, and `{entityType}` the type the model gave it.
    protocol/specs/src/worker/messages.json, /logged/47/fields/text.
    """
    return exact


def worker_messages_logged_mention_of_another_type_fields_entity_type(*, entity_type: str) -> str:
    """A mention of another entity type than the one asked for (K4): `{exact}` is its text as the
    model quoted it, and `{entityType}` the type the model gave it.
    protocol/specs/src/worker/messages.json, /logged/47/fields/entityType.
    """
    return entity_type


def worker_messages_logged_mention_unfound_fields_text(*, exact: str) -> str:
    """A mention whose text is nowhere in the resource (D8): `{exact}` is its text as the model
    quoted it, and `{entityType}` its type. protocol/specs/src/worker/messages.json,
    /logged/48/fields/text.
    """
    return exact


def worker_messages_logged_mention_unfound_fields_entity_type(*, entity_type: str) -> str:
    """A mention whose text is nowhere in the resource (D8): `{exact}` is its text as the model
    quoted it, and `{entityType}` its type. protocol/specs/src/worker/messages.json,
    /logged/48/fields/entityType.
    """
    return entity_type


def worker_messages_logged_proposal_unfound_fields_motivation(*, motivation: str) -> str:
    """A proposal of a highlighting, a commenting or an assessing job whose text is nowhere in the
    resource (D8): `{motivation}` is the job's motivation, and `{exact}` the text as the model
    quoted it. protocol/specs/src/worker/messages.json, /logged/49/fields/motivation.
    """
    return motivation


def worker_messages_logged_proposal_unfound_fields_text(*, exact: str) -> str:
    """A proposal of a highlighting, a commenting or an assessing job whose text is nowhere in the
    resource (D8): `{motivation}` is the job's motivation, and `{exact}` the text as the model
    quoted it. protocol/specs/src/worker/messages.json, /logged/49/fields/text.
    """
    return exact


def worker_messages_logged_tag_unfound_fields_motivation() -> str:
    """A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the
    category asked for, and `{exact}` the text as the model quoted it.
    protocol/specs/src/worker/messages.json, /logged/50/fields/motivation.
    """
    return "tagging"


def worker_messages_logged_tag_unfound_fields_category(*, category: str) -> str:
    """A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the
    category asked for, and `{exact}` the text as the model quoted it.
    protocol/specs/src/worker/messages.json, /logged/50/fields/category.
    """
    return category


def worker_messages_logged_tag_unfound_fields_text(*, exact: str) -> str:
    """A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the
    category asked for, and `{exact}` the text as the model quoted it.
    protocol/specs/src/worker/messages.json, /logged/50/fields/text.
    """
    return exact


def worker_messages_logged_anchored_in_doubt_fields_label(*, label: str) -> str:
    """A span whose place may not be the one the model meant (D8): `{label}` is what it is, as
    `xynolog.detection.anchors` counts it under `detection.label`
    (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted
    it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match`
    (definitions/tables/annotations/reconcile_cases.ml).
    protocol/specs/src/worker/messages.json, /logged/51/fields/label.
    """
    return label


def worker_messages_logged_anchored_in_doubt_fields_text(*, exact: str) -> str:
    """A span whose place may not be the one the model meant (D8): `{label}` is what it is, as
    `xynolog.detection.anchors` counts it under `detection.label`
    (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted
    it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match`
    (definitions/tables/annotations/reconcile_cases.ml).
    protocol/specs/src/worker/messages.json, /logged/51/fields/text.
    """
    return exact


def worker_messages_logged_anchored_in_doubt_fields_anchor_method(*, anchor_method: str) -> str:
    """A span whose place may not be the one the model meant (D8): `{label}` is what it is, as
    `xynolog.detection.anchors` counts it under `detection.label`
    (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted
    it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match`
    (definitions/tables/annotations/reconcile_cases.ml).
    protocol/specs/src/worker/messages.json, /logged/51/fields/anchorMethod.
    """
    return anchor_method


def worker_messages_logged_task_unknown_fields_task(*, task: str) -> str:
    """A yield job whose `task` is none of the `tasks` of
    definitions/tables/worker/generation_choices.ml, and is the instruction its prompt gives, as
    it is written (Y2): `{task}` is the task. protocol/specs/src/worker/messages.json,
    /logged/52/fields/task.
    """
    return task


def worker_messages_logged_structure_unknown_fields_structure(*, structure: str) -> str:
    """A yield job whose `structure` is not empty and none of the `structures` of
    definitions/tables/worker/generation_choices.ml, and is what its prompt asks the document to
    be organized as, as it is written (Y2): `{structure}` is the structure.
    protocol/specs/src/worker/messages.json, /logged/53/fields/structure.
    """
    return structure


def worker_messages_logged_citation_unshown_fields_resource_id(*, resource_id: str) -> str:
    """A citation of a resource the context did not show (Y4): `{resourceId}` is the id the model
    wrote. protocol/specs/src/worker/messages.json, /logged/54/fields/resourceId.
    """
    return resource_id


def worker_messages_logged_citation_annotation_unshown_fields_resource_id(*, resource_id: str) -> str:
    """A citation of a resource the context showed, by an annotation it did not (Y4):
    `{resourceId}` is the resource, and `{annotationId}` the annotation's id as the model wrote
    it. protocol/specs/src/worker/messages.json, /logged/55/fields/resourceId.
    """
    return resource_id


def worker_messages_logged_citation_annotation_unshown_fields_annotation_id(*, annotation_id: str) -> str:
    """A citation of a resource the context showed, by an annotation it did not (Y4):
    `{resourceId}` is the resource, and `{annotationId}` the annotation's id as the model wrote
    it. protocol/specs/src/worker/messages.json, /logged/55/fields/annotationId.
    """
    return annotation_id


def worker_messages_logged_citation_unnamed_fields_resource_id(*, resource_id: str) -> str:
    """A mark without a claim whose source the context named only by its id (Y4): `{resourceId}` is
    the source. protocol/specs/src/worker/messages.json, /logged/56/fields/resourceId.
    """
    return resource_id


def worker_messages_logged_citation_repeated_fields_resource_id(*, resource_id: str) -> str:
    """A citation that comes to the annotation another of the document's citations made, as where a
    claim names one source twice (Y7): `{resourceId}` is the resource it cites.
    protocol/specs/src/worker/messages.json, /logged/57/fields/resourceId.
    """
    return resource_id


def worker_messages_logged_citation_passage_unread_fields_resource_id(*, resource_id: str) -> str:
    """A citation of an annotation that was not to be read when the citations were made, so that
    its body names the cited resource alone (Y7): `{resourceId}` is the resource, and
    `{annotationId}` the annotation. `reason` is the failure's words.
    protocol/specs/src/worker/messages.json, /logged/58/fields/resourceId.
    """
    return resource_id


def worker_messages_logged_citation_passage_unread_fields_annotation_id(*, annotation_id: str) -> str:
    """A citation of an annotation that was not to be read when the citations were made, so that
    its body names the cited resource alone (Y7): `{resourceId}` is the resource, and
    `{annotationId}` the annotation. `reason` is the failure's words.
    protocol/specs/src/worker/messages.json, /logged/58/fields/annotationId.
    """
    return annotation_id


def worker_messages_logged_extension_of_another_format_fields_job_id(*, job_id: str) -> str:
    """A document whose `storageUri` does not end in its media type's `extension`
    (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is
    the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and
    `{extension}` that extension. protocol/specs/src/worker/messages.json,
    /logged/59/fields/jobId.
    """
    return job_id


def worker_messages_logged_extension_of_another_format_fields_storage_uri(*, storage_uri: str) -> str:
    """A document whose `storageUri` does not end in its media type's `extension`
    (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is
    the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and
    `{extension}` that extension. protocol/specs/src/worker/messages.json,
    /logged/59/fields/storageUri.
    """
    return storage_uri


def worker_messages_logged_extension_of_another_format_fields_format(*, media_type: str) -> str:
    """A document whose `storageUri` does not end in its media type's `extension`
    (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is
    the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and
    `{extension}` that extension. protocol/specs/src/worker/messages.json,
    /logged/59/fields/format.
    """
    return media_type


def worker_messages_logged_extension_of_another_format_fields_expected_extension(*, extension: str) -> str:
    """A document whose `storageUri` does not end in its media type's `extension`
    (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is
    the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and
    `{extension}` that extension. protocol/specs/src/worker/messages.json,
    /logged/59/fields/expectedExtension.
    """
    return extension
