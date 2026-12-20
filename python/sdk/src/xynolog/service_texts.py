# Generated from the services' tables of protocol/specs/src; do not edit.
# Regenerate: make generate (codegen/lib/service_texts/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The texts of the tables the services keep to that are filled, each a function: its placeholders
are its keyword-only parameters, and it answers the text filled. A number a table states the
digits of, as an event file's, is written in them, with leading zeros.
"""

__all__ = [
    "archivist_layout_event_stream_path",
    "archivist_layout_event_file_name",
    "archivist_layout_view_path",
    "archivist_layout_storage_uri_index_path",
    "archivist_layout_anchored_text_entry_path",
    "archivist_messages_boot_no_project_file",
    "archivist_messages_boot_not_a_checkout",
    "archivist_messages_boot_gateway_silent",
    "archivist_messages_boot_gateway_elsewhere",
    "archivist_messages_unsent_too_large",
    "archivist_messages_unsent_not_sent",
    "archivist_messages_refusals_uncited_worker",
    "archivist_messages_refusals_unassigned_job",
    "archivist_messages_refusals_not_the_holder",
    "archivist_messages_refusals_sourceless_create",
    "archivist_messages_refusals_multi_agent_create",
    "archivist_messages_refusals_generator_not_executor",
    "archivist_messages_refusals_executor_not_software",
    "archivist_messages_refusals_annotation_with_creator",
    "archivist_messages_refusals_multi_agent_annotation",
    "archivist_messages_refusals_not_annotatable",
    "archivist_messages_refusals_storage_uri_scheme",
    "archivist_messages_refusals_storage_uri_outside",
    "archivist_messages_refusals_checksum_mismatch",
    "archivist_messages_refusals_unarchive_without_file",
    "archivist_messages_refusals_entity_type_not_registered",
    "archivist_messages_refusals_resource_not_found",
    "archivist_messages_refusals_annotation_not_found",
    "archivist_messages_refusals_path_escapes",
    "archivist_messages_refusals_path_not_found",
    "archivist_messages_refusals_clone_source_not_found",
    "archivist_messages_refusals_clone_content_not_found",
    "archivist_messages_refusals_invalid_token",
    "archivist_messages_refusals_token_expired",
    "archivist_messages_refusals_token_source_not_found",
    "archivist_messages_http_stream_listing_failed",
    "archivist_messages_http_events_bad_request",
    "archivist_messages_http_event_read_failed",
    "archivist_messages_http_content_read_failed",
    "archivist_messages_http_content_no_resource",
    "archivist_messages_http_content_no_representation",
    "archivist_messages_http_jsonld_not_found",
    "archivist_messages_http_annotations_not_found",
    "archivist_messages_http_anchored_text_read_failed",
    "archivist_messages_http_anchored_text_not_a_write",
    "archivist_messages_http_anchored_text_write_not_found",
    "archivist_messages_http_anchored_text_stored_not_found",
    "archivist_messages_http_anchored_text_no_entry",
    "archivist_messages_http_upload_unattributed",
    "archivist_messages_http_upload_not_multipart",
    "archivist_messages_http_upload_unsupported_media",
    "archivist_messages_http_upload_key_reused",
    "archivist_messages_http_upload_refused",
    "archivist_messages_logged_not_an_event_fields_what",
    "dispatcher_messages_refusals_create_without_user",
    "dispatcher_messages_refusals_entity_type_not_registered",
    "dispatcher_messages_refusals_tag_schema_not_registered",
    "dispatcher_messages_refusals_yield_parameter",
    "dispatcher_messages_refusals_not_a_worker",
    "dispatcher_messages_refusals_none_pending",
    "dispatcher_messages_refusals_claim_without_user",
    "dispatcher_messages_refusals_job_not_found",
    "dispatcher_messages_errors_presumed_dead",
    "gateway_media_token_claims_iss",
    "gateway_media_token_claims_sub",
    "gateway_messages_messages_no_credential",
    "gateway_messages_messages_refused_token",
    "gateway_messages_messages_refused_media_token",
    "gateway_messages_messages_refusal_rate",
    "gateway_messages_messages_not_json",
    "gateway_messages_messages_no_idempotency_key",
    "gateway_messages_messages_idempotency_key_not_text",
    "gateway_messages_messages_idempotency_key_length",
    "gateway_messages_messages_unknown_channel",
    "gateway_messages_messages_not_emitted",
    "gateway_messages_messages_emit_forbidden",
    "gateway_messages_messages_invalid_payload",
    "gateway_messages_messages_correlation_without_client",
    "gateway_messages_messages_no_subscription",
    "gateway_messages_messages_duplicate_scope",
    "gateway_messages_messages_not_found",
    "gateway_messages_messages_resource_not_found",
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
    "librarian_messages_logged_request_malformed_fields_channel",
    "librarian_messages_logged_request_malformed_fields_fault",
    "librarian_messages_logged_signal_malformed_fields_channel",
    "librarian_messages_logged_signal_malformed_fields_fault",
    "librarian_messages_logged_view_unread_fields_resource_id",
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
    "smelter_messages_refusals_rebuild_incomplete",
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
    "weaver_messages_logged_rebuild_malformed_fields_error",
    "worker_messages_boot_key_unset",
    "worker_messages_boot_key_unreadable",
    "worker_messages_boot_key_not_rsa",
    "worker_messages_boot_api_key_unset",
    "worker_messages_boot_api_key_unnamed",
    "worker_messages_boot_catalogue_refused",
    "worker_messages_boot_provider_unmade",
    "worker_messages_boot_domain_twice",
    "worker_messages_boot_none_admits",
    "worker_messages_boot_cannot_listen",
    "worker_messages_job_mark",
    "worker_messages_errors_unextractable",
    "worker_messages_errors_not_settled",
    "worker_messages_errors_anchored_declined",
    "worker_messages_errors_not_served",
    "worker_messages_errors_no_processor",
    "worker_messages_errors_window_too_small",
    "worker_messages_errors_ollama_refused",
    "worker_messages_errors_anthropic_refused",
    "worker_messages_errors_unreadable",
    "worker_messages_errors_wait_stated",
    "worker_messages_errors_withheld",
    "worker_messages_errors_no_structured_outputs",
    "worker_messages_errors_ollama_limits_refused",
    "worker_messages_errors_anthropic_limits_refused",
    "worker_messages_errors_no_context_length",
    "worker_messages_errors_no_ceilings",
    "worker_messages_errors_anthropic_limits_unanswered",
    "worker_messages_errors_unsupported_output",
    "worker_messages_errors_over_window",
    "worker_messages_errors_pdf_cut_off",
    "worker_messages_errors_pdf_uncompiled",
    "worker_messages_errors_output_too_large",
    "worker_messages_factory_key_required",
    "worker_messages_factory_catalogue_unreadable",
    "worker_messages_factory_catalogue_lacks_model",
    "worker_messages_factory_not_made",
    "worker_messages_details_not_json",
    "worker_messages_details_not_array",
    "worker_messages_details_empty",
    "worker_messages_details_not_an_object",
    "worker_messages_waits_seconds",
    "worker_messages_waits_milliseconds",
    "worker_messages_said_anthropic",
    "worker_messages_said_compile_timed_out",
    "worker_messages_stop_details_category",
    "worker_messages_stop_details_explanation",
    "worker_messages_logged_refused_fields_domain",
    "worker_messages_logged_trouble_fields_domain",
    "worker_messages_logged_ollama_asked_fields_model",
    "worker_messages_logged_ollama_asked_fields_prompt_length",
    "worker_messages_logged_ollama_asked_fields_max_tokens",
    "worker_messages_logged_ollama_thinking_fields_model",
    "worker_messages_logged_ollama_thinking_fields_thinking_chars",
    "worker_messages_logged_ollama_refused_fields_model",
    "worker_messages_logged_ollama_refused_fields_status",
    "worker_messages_logged_ollama_refused_fields_body",
    "worker_messages_logged_ollama_empty_fields_model",
    "worker_messages_logged_ollama_empty_fields_stop_reason",
    "worker_messages_logged_ollama_answered_fields_model",
    "worker_messages_logged_ollama_answered_fields_text_length",
    "worker_messages_logged_ollama_answered_fields_stop_reason",
    "worker_messages_logged_anthropic_asked_fields_model",
    "worker_messages_logged_anthropic_asked_fields_prompt_length",
    "worker_messages_logged_anthropic_asked_fields_max_tokens",
    "worker_messages_logged_anthropic_asked_structured_fields_model",
    "worker_messages_logged_anthropic_asked_structured_fields_prompt_length",
    "worker_messages_logged_anthropic_asked_structured_fields_max_tokens",
    "worker_messages_logged_anthropic_answered_fields_model",
    "worker_messages_logged_anthropic_answered_fields_text_length",
    "worker_messages_logged_anthropic_answered_fields_stop_reason",
    "worker_messages_logged_anthropic_answered_structured_fields_model",
    "worker_messages_logged_anthropic_answered_structured_fields_items",
    "worker_messages_logged_anthropic_answered_structured_fields_stop_reason",
    "worker_messages_logged_anthropic_empty_fields_model",
    "worker_messages_logged_anthropic_empty_fields_stop_reason",
    "worker_messages_logged_withheld_fields_model",
    "worker_messages_logged_withheld_fields_stop_reason",
    "worker_messages_logged_unreadable_fields_model",
    "worker_messages_logged_unreadable_fields_text_length",
    "worker_messages_logged_unreadable_fields_stop_reason",
    "worker_messages_logged_limits_unlearned_fields_engine",
    "worker_messages_logged_limits_late_fields_engine",
    "worker_messages_logged_limits_unsent_fields_operation",
    "worker_messages_logged_pdf_repaired_fields_attempt",
    "worker_messages_logged_citations_unmarked_fields_citations",
    "worker_messages_logged_citation_unlanded_fields_cited_resource_id",
    "worker_messages_logged_pdf_text_absent_fields_job_id",
    "worker_messages_logged_pdf_text_absent_fields_resource_id",
    "worker_messages_logged_pdf_text_absent_fields_citations",
    "worker_messages_logged_citation_unfound_fields_job_id",
    "worker_messages_logged_citation_unfound_fields_resource_id",
    "worker_messages_logged_citation_unfound_fields_cited_resource_id",
    "worker_messages_logged_citation_unfound_fields_landed_page",
]


def archivist_layout_event_stream_path(*, shard: str, resource_id: str) -> str:
    """A resource's event stream: a directory of event files. Its path in its tree, `/`-separated.
    protocol/specs/src/archivist/layout.json, /eventStream/path.
    """
    return ".xynolog/events/" + shard + "/" + resource_id


def archivist_layout_event_file_name(*, number: int) -> str:
    """The files of a stream. A file's name, `{number}` its number in `digits` decimal digits.
    protocol/specs/src/archivist/layout.json, /eventFile/name.
    """
    return "events-" + format(number, "06d") + ".jsonl"


def archivist_layout_view_path(*, shard: str, resource_id: str) -> str:
    """A resource's view, in the state directory. Its path in its tree, `/`-separated.
    protocol/specs/src/archivist/layout.json, /view/path.
    """
    return "resources/" + shard + "/" + resource_id + ".json"


def archivist_layout_storage_uri_index_path(*, shard: str, uri_hash: str) -> str:
    """An entry of the storage-uri index, which names the resource whose content is at a storage
    URI. Its path in its tree, `/`-separated. protocol/specs/src/archivist/layout.json,
    /storageUriIndex/path.
    """
    return "projections/storage-uri/" + shard + "/" + uri_hash + ".json"


def archivist_layout_anchored_text_entry_path(*, shard: str, content_checksum: str) -> str:
    """An entry of the anchored-text store, keyed by the checksum of the content it was extracted
    from. Its path in its tree, `/`-separated. protocol/specs/src/archivist/layout.json,
    /anchoredTextEntry/path.
    """
    return shard + "/" + content_checksum + ".json"


def archivist_messages_boot_no_project_file() -> str:
    """The working tree commits no `.xynolog/config.yaml`, so it declares no `site.domain` (step
    3). protocol/specs/src/archivist/messages.json, /boot/0/refusal.
    """
    return "The knowledge base commits no .xynolog/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for"


def archivist_messages_boot_not_a_checkout(*, root: str, why: str) -> str:
    """The project file says `git.sync` is true, and git cannot be run in the root or says it is
    not inside a work tree (step 6): `{root}` is the document's `root`, and `{why}` git's or the
    system's reason, which varies. protocol/specs/src/archivist/messages.json, /boot/1/refusal.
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
    protocol/specs/src/archivist/messages.json, /boot/2/refusal.
    """
    return "The gateway at " + gateway + " did not say which knowledge base it serves (/.well-known/oauth-protected-resource): " + reason


def archivist_messages_boot_gateway_elsewhere(*, gateway: str, served: str, root: str, tree: str, did: str) -> str:
    """The gateway serves another knowledge base than the tree (step 5): `{gateway}` is the
    document's `gatewayUrl`, `{served}` the `resource` its metadata names, `{root}` the
    document's `root`, `{tree}` the tree's audience (`https://<domain>`, each `:` written `/`),
    and `{did}` the tree's DID. protocol/specs/src/archivist/messages.json, /boot/3/refusal.
    """
    return "The gateway at " + gateway + " serves " + served + ", and the tree at " + root + " is " + tree + " (" + did + ")"


def archivist_messages_unsent_too_large(*, bytes: str, max_body_bytes: str) -> str:
    """A reply whose JSON is larger than a bus message may be: `{bytes}` is its size in bytes, and
    `{maxBodyBytes}` `POST /bus/emit`'s `x-xynolog-limits.maxBodyBytes` in the gateway's API.
    protocol/specs/src/archivist/messages.json, /unsent/0/message.
    """
    return "The answer could not be sent: it is " + bytes + " bytes, and a bus message may be " + max_body_bytes


def archivist_messages_unsent_not_sent(*, why: str) -> str:
    """Any other reply that cannot be sent, once the transport gives up: `{why}` is why, which
    varies. protocol/specs/src/archivist/messages.json, /unsent/1/message.
    """
    return "The answer could not be sent: " + why


def archivist_messages_refusals_uncited_worker(*, channel: str) -> str:
    """A sender holding the worker role whose command cites no `jobId`.
    protocol/specs/src/archivist/messages.json, /refusals/0/message.
    """
    return channel + " refused: a worker-role emitter must cite the job it fulfils in `jobId`"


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
    """A command citing a job whose recorded holder is not its sender: `{jobId}` is the cited job,
    `{holder}` the assignment's `holder` or the sender of the `yield:created` the job made, and
    `{writer}` the command's sender. protocol/specs/src/archivist/messages.json,
    /refusals/2/message.
    """
    return channel + " refused: job " + job_id + "'s recorded holder is " + holder + ", not the writer " + writer


def archivist_messages_refusals_sourceless_create() -> str:
    """A `yield:create` that cites a job and names no `generatedFrom.resourceId`.
    protocol/specs/src/archivist/messages.json, /refusals/3/message.
    """
    return "yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)"


def archivist_messages_refusals_multi_agent_create() -> str:
    """A `yield:create` whose `generator` is a list. protocol/specs/src/archivist/messages.json,
    /refusals/4/message.
    """
    return "yield:create refused: a multi-agent generator is not supported; derivation binds one generator to the executor"


def archivist_messages_refusals_generator_not_executor(*, channel: str, generator: str, executor: str) -> str:
    """A supplied generator that is not the command's sender: `{generator}` is the generator's
    `@id`, and `{executor}` the sender. protocol/specs/src/archivist/messages.json,
    /refusals/5/message.
    """
    return channel + " refused: generator " + generator + " is not the executor " + executor


def archivist_messages_refusals_executor_not_software(*, channel: str, executor: str) -> str:
    """A supplied generator from a sender that is not software: `{executor}` is the sender.
    protocol/specs/src/archivist/messages.json, /refusals/6/message.
    """
    return channel + " refused: a generator was supplied, but the executor " + executor + " is not software"


def archivist_messages_refusals_annotation_with_creator(*, channel: str, annotation_id: str) -> str:
    """An annotation that arrives with a `creator`: `{annotationId}` is its `id`.
    protocol/specs/src/archivist/messages.json, /refusals/7/message.
    """
    return channel + " refused: `creator` on annotation " + annotation_id + " is derived by the knowledge base, never sent"


def archivist_messages_refusals_multi_agent_annotation(*, channel: str, annotation_id: str) -> str:
    """An annotation whose `generator` is a list: `{annotationId}` is its `id`.
    protocol/specs/src/archivist/messages.json, /refusals/8/message.
    """
    return (
        channel
        + " refused: annotation "
        + annotation_id
        + " carries a multi-agent generator; derivation binds one generator to the executor"
    )


def archivist_messages_refusals_not_annotatable(*, media_type: str) -> str:
    """A target whose resource's content cannot be annotated: `{mediaType}` is its media type.
    protocol/specs/src/archivist/messages.json, /refusals/9/message.
    """
    return '"' + media_type + '" cannot be annotated'


def archivist_messages_refusals_storage_uri_scheme(*, uri: str) -> str:
    """A storage URI that does not begin `file://`: `{uri}` is the URI.
    protocol/specs/src/archivist/messages.json, /refusals/10/message.
    """
    return "Invalid storage URI (must start with file://): " + uri


def archivist_messages_refusals_storage_uri_outside(*, uri: str) -> str:
    """A storage URI naming a place outside the working tree: `{uri}` is the URI.
    protocol/specs/src/archivist/messages.json, /refusals/11/message.
    """
    return "Invalid storage URI (must name a file inside the working tree): " + uri


def archivist_messages_refusals_checksum_mismatch(*, uri: str, expected: str, actual: str) -> str:
    """Content registered whose file is not the checksum expected: `{uri}` is the URI, `{expected}`
    the first 8 characters of the checksum expected, and `{actual}` the first 8 of the file's.
    protocol/specs/src/archivist/messages.json, /refusals/12/message.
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


def archivist_messages_refusals_unarchive_without_file(*, uri: str) -> str:
    """A `mark:unarchive` naming a storage URI with no file at it: `{uri}` is the URI.
    protocol/specs/src/archivist/messages.json, /refusals/13/message.
    """
    return "Cannot unarchive: file not found at " + uri


def archivist_messages_refusals_entity_type_not_registered(*, types: str) -> str:
    """Types to add that are not in the vocabulary: `{types}` is each that is not, in the order the
    command names them, joined by `, `. protocol/specs/src/archivist/messages.json,
    /refusals/14/message.
    """
    return "Entity type not registered: " + types


def archivist_messages_refusals_resource_not_found() -> str:
    """A resource the Archivist holds no view of, one with no events; and, for
    `mark:create-request`, a target whose resource's view holds no representation, so names no
    media type to annotate. protocol/specs/src/archivist/messages.json, /refusals/15/message.
    """
    return "Resource not found"


def archivist_messages_refusals_annotation_not_found() -> str:
    """An annotation the resource's view does not hold. protocol/specs/src/archivist/messages.json,
    /refusals/16/message.
    """
    return "Annotation not found"


def archivist_messages_refusals_path_escapes() -> str:
    """A path outside the working tree. protocol/specs/src/archivist/messages.json,
    /refusals/17/message.
    """
    return "path escapes project root"


def archivist_messages_refusals_path_not_found() -> str:
    """A path of the working tree that is not there. protocol/specs/src/archivist/messages.json,
    /refusals/18/message.
    """
    return "path not found"


def archivist_messages_refusals_clone_source_not_found() -> str:
    """A token asked for a resource with no view. protocol/specs/src/archivist/messages.json,
    /refusals/19/message.
    """
    return "Resource not found"


def archivist_messages_refusals_clone_content_not_found() -> str:
    """A token asked for a resource whose content is not in the working tree.
    protocol/specs/src/archivist/messages.json, /refusals/20/message.
    """
    return "Resource content not found"


def archivist_messages_refusals_invalid_token() -> str:
    """A token the Archivist did not issue, or has forgotten or spent.
    protocol/specs/src/archivist/messages.json, /refusals/21/message.
    """
    return "Invalid or expired token"


def archivist_messages_refusals_token_expired() -> str:
    """A token issued more than fifteen minutes before. protocol/specs/src/archivist/messages.json,
    /refusals/22/message.
    """
    return "Token expired"


def archivist_messages_refusals_token_source_not_found() -> str:
    """A token whose resource is no longer held. protocol/specs/src/archivist/messages.json,
    /refusals/23/message.
    """
    return "Source resource not found"


def archivist_messages_http_stream_listing_failed() -> str:
    """A listing of the log's streams that failed. protocol/specs/src/archivist/messages.json,
    /http/0/error.
    """
    return "stream listing failed"


def archivist_messages_http_events_bad_request() -> str:
    """A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is
    not one. protocol/specs/src/archivist/messages.json, /http/1/error.
    """
    return "resourceId path segment and integer fromSequence >= 1 are required"


def archivist_messages_http_event_read_failed() -> str:
    """A read of the stream that failed. protocol/specs/src/archivist/messages.json, /http/2/error."""
    return "event read failed"


def archivist_messages_http_content_read_failed() -> str:
    """A file missing from the working tree. protocol/specs/src/archivist/messages.json,
    /http/3/error.
    """
    return "content read failed"


def archivist_messages_http_content_no_resource(*, id: str) -> str:
    """No view of the resource: `{id}` is the path's id.
    protocol/specs/src/archivist/messages.json, /http/4/error.
    """
    return "Resource not found: " + id


def archivist_messages_http_content_no_representation(*, id: str) -> str:
    """A view with no storage URI: `{id}` is the path's id.
    protocol/specs/src/archivist/messages.json, /http/5/error.
    """
    return "Resource representation not found: no storageUri for " + id


def archivist_messages_http_jsonld_not_found() -> str:
    """A resource with no events. protocol/specs/src/archivist/messages.json, /http/6/error."""
    return "Resource not found"


def archivist_messages_http_annotations_not_found() -> str:
    """No view of the resource, or an id that is not one.
    protocol/specs/src/archivist/messages.json, /http/7/error.
    """
    return "Resource not found"


def archivist_messages_http_anchored_text_read_failed() -> str:
    """A read of the store that failed. protocol/specs/src/archivist/messages.json, /http/8/error."""
    return "anchored-text read failed"


def archivist_messages_http_anchored_text_not_a_write(*, why: str) -> str:
    """A body that is not an AnchoredTextWrite: `{why}` is why, which varies.
    protocol/specs/src/archivist/messages.json, /http/9/error.
    """
    return "The body is no AnchoredTextWrite: " + why


def archivist_messages_http_anchored_text_write_not_found() -> str:
    """No view of the resource, or an id that is not one.
    protocol/specs/src/archivist/messages.json, /http/10/error.
    """
    return "Resource not found"


def archivist_messages_http_anchored_text_stored_not_found() -> str:
    """No view of the resource, or an id that is not one.
    protocol/specs/src/archivist/messages.json, /http/11/error.
    """
    return "Resource not found"


def archivist_messages_http_anchored_text_no_entry() -> str:
    """No entry stored for the resource's content under the stamp stated.
    protocol/specs/src/archivist/messages.json, /http/12/error.
    """
    return "No entry is stored for this content"


def archivist_messages_http_upload_unattributed() -> str:
    """An upload without `Xynolog-Principal`. protocol/specs/src/archivist/messages.json,
    /http/13/error.
    """
    return "Xynolog-Principal is required: the record attributes every resource to someone"


def archivist_messages_http_upload_not_multipart() -> str:
    """A body that is not `multipart/form-data`. protocol/specs/src/archivist/messages.json,
    /http/14/error.
    """
    return "The body is not multipart/form-data"


def archivist_messages_http_upload_unsupported_media(*, type: str) -> str:
    """A `format` whose media type is not one Xynolog knows: `{type}` is the media type.
    protocol/specs/src/archivist/messages.json, /http/15/error.
    """
    return "Unsupported media type: " + type


def archivist_messages_http_upload_key_reused() -> str:
    """An `Idempotency-Key` whose resource was recorded from other fields or other bytes, a copy's
    key sent with no clone token, or a new resource's sent with one.
    protocol/specs/src/archivist/messages.json, /http/16/error.
    """
    return "This Idempotency-Key names a resource recorded from other fields or other bytes"


def archivist_messages_http_upload_refused(*, refusal: str) -> str:
    """A record that is refused: `{refusal}` is the refusal's message, as `refusals` states it for
    `yield:create`, or `yield:clone-create` with a clone token.
    protocol/specs/src/archivist/messages.json, /http/17/error.
    """
    return refusal


def archivist_messages_logged_not_an_event_fields_what(*, path: str, line: str) -> str:
    """A line of the log that is not an event, found when the views are rebuilt: `{path}` is its
    event file's path, and `{line}` its line number, counted from 1.
    protocol/specs/src/archivist/messages.json, /logged/0/fields/what.
    """
    return path + " line " + line + " is not an event"


def dispatcher_messages_refusals_create_without_user() -> str:
    """A `job:create` with no `_userId` (check 1). The gateway stamps `_userId` on every frame it
    accepts, so only a frame that reached the bus around it is refused so.
    protocol/specs/src/dispatcher/messages.json, /refusals/0/message.
    """
    return "_userId is required (injected by bus gateway)"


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
    """A `yield` job given parameters GenerationJobParams does not name (check 4): `{params}` is
    each, in the order the job gives them, joined by `, `.
    protocol/specs/src/dispatcher/messages.json, /refusals/3/message.
    """
    return "a yield job takes no parameter " + params


def dispatcher_messages_refusals_not_a_worker() -> str:
    """A `job:claim` whose `_roles` does not hold the worker role, checked before the queue is
    consulted. protocol/specs/src/dispatcher/messages.json, /refusals/4/message.
    """
    return "job:claim refused: the caller is not a worker for this knowledge base"


def dispatcher_messages_refusals_none_pending() -> str:
    """A `job:claim` from a worker that no pending job matches: a decline, not an error.
    protocol/specs/src/dispatcher/messages.json, /refusals/5/message.
    """
    return "No pending job matches the claim"


def dispatcher_messages_refusals_claim_without_user() -> str:
    """A `job:claim` from a worker with no `_userId`, checked after the transition, which leaves
    the job `running`. The gateway stamps `_userId` on every frame it accepts, so only a frame
    that reached the bus around it is refused so. protocol/specs/src/dispatcher/messages.json,
    /refusals/6/message.
    """
    return "job:claim missing _userId (gateway injection)"


def dispatcher_messages_refusals_job_not_found() -> str:
    """A `job:status-requested` naming a job the queue holds no record of: never created, or
    deleted by retention. protocol/specs/src/dispatcher/messages.json, /refusals/7/message.
    """
    return "Job not found"


def dispatcher_messages_errors_presumed_dead(*, minutes: str) -> str:
    """The dead-worker sweep's, for a running job with no write for `staleRunningMs`: `{minutes}`
    is `staleRunningMs` divided by 60000, as the shortest decimal that reads back as that
    number, with no `.0` when it is whole. protocol/specs/src/dispatcher/messages.json,
    /errors/0/error.
    """
    return "worker presumed dead — no progress within " + minutes + " minutes"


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
    of another resource, or not one. protocol/specs/src/gateway/messages.json,
    /messages/2/error.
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


def gateway_messages_messages_unknown_channel(*, channel: str) -> str:
    """An emit on a channel the bus registry does not register: `{channel}` is the one it named.
    protocol/specs/src/gateway/messages.json, /messages/8/error.
    """
    return "Unknown channel: " + channel


def gateway_messages_messages_not_emitted(*, channel: str) -> str:
    """An emit on a channel no principal may emit through the gateway: one that never leaves a
    process, or one the gateway publishes itself (the bus registry's `mayEmit`). `{channel}` is
    the one it named. protocol/specs/src/gateway/messages.json, /messages/9/error.
    """
    return channel + " is not emitted through the gateway"


def gateway_messages_messages_emit_forbidden(*, role: str, channel: str) -> str:
    """An emit on a channel only a principal holding a role may emit, by one whose token does not
    carry it (the bus registry's `mayEmit`): `{channel}` is the channel, and `{role}` the role.
    protocol/specs/src/gateway/messages.json, /messages/10/error.
    """
    return "Only a principal holding " + role + " may emit " + channel


def gateway_messages_messages_invalid_payload(*, channel: str, problems: str) -> str:
    """An emit whose payload its channel's schema refuses: `{channel}` is the channel, and
    `{problems}` each refusal, as `<the member's JSON Pointer, or root>: <the refusal>`, joined
    by `; `. protocol/specs/src/gateway/messages.json, /messages/11/error.
    """
    return "Invalid payload for " + channel + ": " + problems


def gateway_messages_messages_correlation_without_client(*, channel: str) -> str:
    """An emit that carries a `correlationId` and no `clientId`: `{channel}` is its channel.
    protocol/specs/src/gateway/messages.json, /messages/12/error.
    """
    return "clientId is required to emit " + channel + " with a correlationId"


def gateway_messages_messages_no_subscription() -> str:
    """A subscription with no global channel and no scoped entry.
    protocol/specs/src/gateway/messages.json, /messages/13/error.
    """
    return "At least one global channel or scoped entry is required"


def gateway_messages_messages_duplicate_scope(*, scope: str) -> str:
    """A subscription whose `scoped` names one scope twice: `{scope}` is that scope.
    protocol/specs/src/gateway/messages.json, /messages/14/error.
    """
    return 'duplicate scope "' + scope + '" in matrix'


def gateway_messages_messages_not_found() -> str:
    """A path the gateway does not serve, or a method a path it serves does not take.
    protocol/specs/src/gateway/messages.json, /messages/15/error.
    """
    return "Not found"


def gateway_messages_messages_resource_not_found() -> str:
    """A resource the knowledge base does not hold: an `{id}` that is no ResourceId, one the
    Archivist holds no view of, or one whose bytes the Archivist answers it does not hold the
    resource of. protocol/specs/src/gateway/messages.json, /messages/16/error.
    """
    return "Resource not found"


def gateway_messages_messages_representation_not_found() -> str:
    """A resource the knowledge base holds, whose bytes the Archivist answers it does not hold.
    protocol/specs/src/gateway/messages.json, /messages/17/error.
    """
    return "Resource representation not found"


def gateway_messages_messages_correlation_claimed(*, correlation_id: str) -> str:
    """An emit whose `correlationId` another client has claimed: `{correlationId}` is it.
    protocol/specs/src/gateway/messages.json, /messages/18/error.
    """
    return "correlationId " + correlation_id + " is already claimed"


def gateway_messages_messages_too_large(*, max_body_bytes: str) -> str:
    """A body larger than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is.
    protocol/specs/src/gateway/messages.json, /messages/19/error.
    """
    return "The body is larger than " + max_body_bytes + " bytes, this operation's maxBodyBytes"


def gateway_messages_messages_idempotency_key_reused() -> str:
    """An emit sent again under its `Idempotency-Key` with another body.
    protocol/specs/src/gateway/messages.json, /messages/20/error.
    """
    return "This Idempotency-Key was first sent with another body"


def gateway_messages_messages_emit_rate() -> str:
    """An emit past its principal's emit-rate bucket. protocol/specs/src/gateway/messages.json,
    /messages/21/error.
    """
    return "This principal's emits have used its bucket"


def gateway_messages_messages_unanswered_requests(*, max: str) -> str:
    """A request on the bus past its client's unanswered requests: `{max}` is the most it may hold.
    protocol/specs/src/gateway/messages.json, /messages/22/error.
    """
    return "client has " + max + " unanswered requests; retry when one settles"


def gateway_messages_messages_streams() -> str:
    """A subscription past the streams its principal may hold.
    protocol/specs/src/gateway/messages.json, /messages/23/error.
    """
    return "This principal holds as many streams as it may"


def gateway_messages_messages_internal() -> str:
    """A fault of the gateway's own; its log says what. protocol/specs/src/gateway/messages.json,
    /messages/24/error.
    """
    return "Internal server error"


def gateway_messages_messages_content_store_unavailable() -> str:
    """A read or an upload the Archivist did not answer as its API states: it could not be reached,
    it did not answer in time, it refused the gateway, or it answered what its API does not; or
    the gateway could not get its own service token to ask it with.
    protocol/specs/src/gateway/messages.json, /messages/25/error.
    """
    return "Content store unavailable"


def gateway_messages_messages_plane_unavailable() -> str:
    """An emit, or anything that reads or writes a table the replicas share, while the signal
    plane's broker is not connected. protocol/specs/src/gateway/messages.json,
    /messages/26/error.
    """
    return "The signal plane is unavailable: its broker is not connected"


def gateway_messages_messages_capacity() -> str:
    """A subscription past the queued bytes the gateway can hold.
    protocol/specs/src/gateway/messages.json, /messages/27/error.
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
    file `modelCatalogue` names cannot be read or states nothing of the model: `{catalogue}` is
    `modelCatalogue`, `{actor}` the actor, `matcher` or `gatherer`, and `{refused}`
    definitions/tables/worker/messages.ml's `factory` row `catalogue-unreadable` or
    `catalogue-lacks-model`. protocol/specs/src/librarian/messages.json, /boot/10/refusal.
    """
    return "modelCatalogue names " + catalogue + ", which does not serve the " + actor + ": " + refused


def librarian_messages_boot_provider_unmade(*, actor: str, provider: str, refused: str) -> str:
    """An actor of a provider the implementation makes no client of: `{actor}` is the actor,
    `matcher` or `gatherer`, `{provider}` its provider, and `{refused}`
    definitions/tables/worker/messages.ml's `factory` row `not-made`.
    protocol/specs/src/librarian/messages.json, /boot/11/refusal.
    """
    return actor + ".engine.provider is " + provider + ": " + refused


def librarian_messages_logged_request_malformed_fields_channel(*, channel: str) -> str:
    """A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or
    not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of
    definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json,
    /logged/0/fields/channel.
    """
    return channel


def librarian_messages_logged_request_malformed_fields_fault(*, fault: str) -> str:
    """A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or
    not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of
    definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json,
    /logged/0/fields/fault.
    """
    return fault


def librarian_messages_logged_signal_malformed_fields_channel(*, channel: str) -> str:
    """A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its
    channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words
    of definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json,
    /logged/1/fields/channel.
    """
    return channel


def librarian_messages_logged_signal_malformed_fields_fault(*, fault: str) -> str:
    """A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its
    channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words
    of definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json,
    /logged/1/fields/fault.
    """
    return fault


def librarian_messages_logged_view_unread_fields_resource_id(*, resource_id: str) -> str:
    """A view that only adds to an answer and cannot be read (LIBRARIAN.md § What a failed read
    does): `{resourceId}` is the resource it is the view of. `error` says why.
    protocol/specs/src/librarian/messages.json, /logged/2/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_neighbours_from_views_fields_count(*, count: str) -> str:
    """A reference search (LIBRARIAN.md § Reference search) that had neighbours the graph does not
    hold, or could not read, and the views do, so that each is described from its view:
    `{count}` is how many, in decimal digits. protocol/specs/src/librarian/messages.json,
    /logged/4/fields/count.
    """
    return count


def librarian_messages_logged_vector_hits_from_views_fields_count(*, count: str) -> str:
    """A reference search (LIBRARIAN.md § Reference search) that had resources the vector index
    answered the graph does not hold, or could not read, and the views do, so that each is
    described from its view: `{count}` is how many, in decimal digits.
    protocol/specs/src/librarian/messages.json, /logged/5/fields/count.
    """
    return count


def librarian_messages_logged_text_hits_from_views_fields_count(*, count: str) -> str:
    """A text search answered by meaning (LIBRARIAN.md § Text search) that had resources on its
    page the graph does not hold, or could not read, and the views do, so that each is described
    from its view: `{count}` is how many, in decimal digits.
    protocol/specs/src/librarian/messages.json, /logged/6/fields/count.
    """
    return count


def librarian_messages_logged_text_scores_fields_chunk_hits(*, chunk_hits: str) -> str:
    """A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how
    many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}`
    and `{belowFloor}` how many of those are kept and are not, each in decimal digits.
    `topScore` and `bottomScore` are the highest and the lowest score of those resources, each
    null where there are none, and `floor` the semantic floor: three numbers.
    protocol/specs/src/librarian/messages.json, /logged/7/fields/chunkHits.
    """
    return chunk_hits


def librarian_messages_logged_text_scores_fields_resources(*, resources: str) -> str:
    """A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how
    many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}`
    and `{belowFloor}` how many of those are kept and are not, each in decimal digits.
    `topScore` and `bottomScore` are the highest and the lowest score of those resources, each
    null where there are none, and `floor` the semantic floor: three numbers.
    protocol/specs/src/librarian/messages.json, /logged/7/fields/resources.
    """
    return resources


def librarian_messages_logged_text_scores_fields_above_floor(*, above_floor: str) -> str:
    """A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how
    many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}`
    and `{belowFloor}` how many of those are kept and are not, each in decimal digits.
    `topScore` and `bottomScore` are the highest and the lowest score of those resources, each
    null where there are none, and `floor` the semantic floor: three numbers.
    protocol/specs/src/librarian/messages.json, /logged/7/fields/aboveFloor.
    """
    return above_floor


def librarian_messages_logged_text_scores_fields_below_floor(*, below_floor: str) -> str:
    """A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how
    many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}`
    and `{belowFloor}` how many of those are kept and are not, each in decimal digits.
    `topScore` and `bottomScore` are the highest and the lowest score of those resources, each
    null where there are none, and `floor` the semantic floor: three numbers.
    protocol/specs/src/librarian/messages.json, /logged/7/fields/belowFloor.
    """
    return below_floor


def librarian_messages_logged_graph_behind_fields_resource_id(*, resource_id: str) -> str:
    """A gather of a resource the views hold, and the graph did not come to hold within the wait
    for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}`
    the sequence number its view states, in decimal digits.
    protocol/specs/src/librarian/messages.json, /logged/9/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_graph_behind_fields_last_sequence(*, last_sequence: str) -> str:
    """A gather of a resource the views hold, and the graph did not come to hold within the wait
    for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}`
    the sequence number its view states, in decimal digits.
    protocol/specs/src/librarian/messages.json, /logged/9/fields/lastSequence.
    """
    return last_sequence


def librarian_messages_logged_index_unsettled_fields_resource_id(*, resource_id: str) -> str:
    """A gather of a resource whose bytes the Smelter decided nothing of within the settle bound
    (LIBRARIAN.md § The two waits): `{resourceId}` is the resource.
    protocol/specs/src/librarian/messages.json, /logged/10/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_citations_sought_fields_resource_id(*, resource_id: str) -> str:
    """A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers
    to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the
    request names, or `all` where it names none. protocol/specs/src/librarian/messages.json,
    /logged/11/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_citations_sought_fields_motivation(*, motivation: str) -> str:
    """A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers
    to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the
    request names, or `all` where it names none. protocol/specs/src/librarian/messages.json,
    /logged/11/fields/motivation.
    """
    return motivation


def librarian_messages_logged_citing_from_view_fields_resource_id(*, resource_id: str) -> str:
    """A resource a page's annotations are on (LIBRARIAN.md § What refers to a resource) that the
    graph does not hold, or could not read, and the views do: `{resourceId}` is the resource.
    protocol/specs/src/librarian/messages.json, /logged/12/fields/resourceId.
    """
    return resource_id


def librarian_messages_logged_citing_undescribed_fields_resource_id(*, resource_id: str) -> str:
    """A resource a page's annotations are on that neither the graph nor a view that can be read
    describes, so that its entries state no name (LIBRARIAN.md § What refers to a resource):
    `{resourceId}` is the resource. Where its view could not be read, `view-unread` is logged
    too. protocol/specs/src/librarian/messages.json, /logged/13/fields/resourceId.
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


def smelter_messages_refusals_rebuild_incomplete(*, failed: str, total: str) -> str:
    """A rebuild of anchored text that could not do every resource it set out to (SMELTER.md §
    Rebuild): `{failed}` is how many it could not do, and `{total}` how many it set out to do,
    each in decimal digits. protocol/specs/src/smelter/messages.json, /refusals/0/message.
    """
    return failed + " of " + total + " resources failed to re-anchor: see the Smelter's log"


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


def weaver_messages_logged_rebuild_malformed_fields_error(*, fault: str) -> str:
    """A `weave:rebuild` whose payload is not its channel's (WEAVER.md § Rebuild): `{fault}` is the
    payload's first fault, in the words TRANSPORT-CONTRACT.md § Identity says a fault in.
    protocol/specs/src/weaver/messages.json, /logged/7/fields/error.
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
    file `modelCatalogue` names cannot be read or states nothing of the model: `{catalogue}` is
    `modelCatalogue`, `{knowledgeBase}` the index of the engine's knowledge base in
    `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits,
    and `{refused}` `factory`'s `catalogue-unreadable` or `catalogue-lacks-model`.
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
    """An engine of a provider the implementation makes no client of: `{knowledgeBase}` is the
    index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's
    `engines`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s
    `not-made`. protocol/specs/src/worker/messages.json, /boot/10/refusal.
    """
    return "knowledgeBases[" + knowledge_base + "].engines[" + engine + "].engine.provider is " + provider + ": " + refused


def worker_messages_boot_domain_twice(*, later: str, earlier: str) -> str:
    """Two of `knowledgeBases` name one `domain`: `{later}` is the index of the later, and
    `{earlier}` of the earlier, each in decimal digits. protocol/specs/src/worker/messages.json,
    /boot/11/refusal.
    """
    return "knowledgeBases[" + later + "].domain is the domain of knowledgeBases[" + earlier + "]: a worker serves a knowledge base once"


def worker_messages_boot_none_admits() -> str:
    """Every knowledge base refused the service before any was confirmed.
    protocol/specs/src/worker/messages.json, /boot/12/refusal.
    """
    return "No knowledge base admits this worker: each of its knowledgeBases refused it"


def worker_messages_boot_cannot_listen(*, port: str, why: str) -> str:
    """The service cannot listen on its `port`: `{port}` is the port, in decimal digits, and
    `{why}` the system's reason, which varies. protocol/specs/src/worker/messages.json,
    /boot/13/refusal.
    """
    return "Cannot listen on port " + port + ": " + why


def worker_messages_job_mark(*, motivation: str) -> str:
    """How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's
    motivation. protocol/specs/src/worker/messages.json, /job/mark.
    """
    return "mark (" + motivation + ")"


def worker_messages_errors_unextractable(*, job: str, resource_id: str, media_type: str) -> str:
    """A job on a resource whose media type has no text the worker can read: `{resourceId}` is the
    resource, and `{mediaType}` its media type. protocol/specs/src/worker/messages.json,
    /errors/0/error.
    """
    return "Cannot run " + job + " on resource " + resource_id + ": media type '" + media_type + "' has no extractable text to analyze"


def worker_messages_errors_not_settled(*, resource_id: str) -> str:
    """A job on a resource whose anchored text the Smelter has not yet settled: `{resourceId}` is
    the resource. protocol/specs/src/worker/messages.json, /errors/1/error.
    """
    return "Anchored text not yet derived for resource " + resource_id + " — Smelter has not settled; retrying"


def worker_messages_errors_anchored_declined(*, job: str, resource_id: str, declined: str) -> str:
    """A job on a resource the anchored-text consult declines: `{resourceId}` is the resource, and
    `{declined}` what the consult answered, `no-map` or `unknown`.
    protocol/specs/src/worker/messages.json, /errors/2/error.
    """
    return "Cannot run " + job + " on resource " + resource_id + ": anchored-text consult returned '" + declined + "'"


def worker_messages_errors_not_served(*, job: str) -> str:
    """A job of a motivation the engine that took it does not serve.
    protocol/specs/src/worker/messages.json, /errors/3/error.
    """
    return "Worker not configured for job: " + job


def worker_messages_errors_no_processor(*, job: str) -> str:
    """A tagging job handed over without the schema it names.
    protocol/specs/src/worker/messages.json, /errors/4/error.
    """
    return "No processor for job: " + job


def worker_messages_errors_window_too_small(*, context_tokens: str, scaffold_tokens: str, input_budget: str) -> str:
    """A model whose window leaves a piece 64 tokens or fewer: `{contextTokens}` is the window,
    `{scaffoldTokens}` the tokens of the prompt without its piece, and `{inputBudget}` what is
    left, each in decimal digits. protocol/specs/src/worker/messages.json, /errors/5/error.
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


def worker_messages_errors_ollama_refused(*, status: str, body: str) -> str:
    """An Ollama engine's generation refused: `{status}` is the status, and `{body}` the body, as
    it was sent. protocol/specs/src/worker/messages.json, /errors/6/error.
    """
    return "Ollama API error (" + status + "): " + body


def worker_messages_errors_anthropic_refused(*, said: str) -> str:
    """An Anthropic engine's request refused: `{said}` is `said`'s `anthropic`.
    protocol/specs/src/worker/messages.json, /errors/7/error.
    """
    return said


def worker_messages_errors_unreadable(*, detail: str, stop_reason: str) -> str:
    """An answer that cannot be read: `{detail}` is one of `details`, and `{stopReason}` why the
    model stopped, `end_turn` where an Ollama engine's says `stop`.
    protocol/specs/src/worker/messages.json, /errors/8/error.
    """
    return "Structured response could not be read: " + detail + " (stop_reason: " + stop_reason + ")"


def worker_messages_errors_wait_stated(*, failure: str, said: str) -> str:
    """A refusal whose stated wait is over 120 seconds: `{failure}` is the refusal's error,
    `anthropic-refused` or `anthropic-limits-refused`, and `{said}` one of `waits`.
    protocol/specs/src/worker/messages.json, /errors/9/error.
    """
    return failure + "; the provider said to wait (" + said + "), which is longer than the 120 seconds this driver waits"


def worker_messages_errors_withheld(*, why: str) -> str:
    """An answer the provider withheld, an Anthropic `stop_reason` of `refusal`: `{why}` is made of
    `stopDetails`' parts, each where its situation holds. A streamed answer states its
    `stop_details` on its `message_delta` event, beside its `stop_reason`.
    protocol/specs/src/worker/messages.json, /errors/10/error.
    """
    return "The provider withheld its answer: refusal" + why


def worker_messages_errors_no_structured_outputs(*, model: str) -> str:
    """A mark job on an Anthropic model the Models API does not report strict structured outputs
    for: `{model}` is the model. protocol/specs/src/worker/messages.json, /errors/11/error.
    """
    return (
        "Model '"
        + model
        + "' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true."
    )


def worker_messages_errors_ollama_limits_refused(*, model: str, status: str, said: str) -> str:
    """`/api/show` refused: `{model}` is the model, `{status}` the status, and `{said}` the body,
    as it was sent. protocol/specs/src/worker/messages.json, /errors/12/error.
    """
    return "Failed to discover model limits for '" + model + "' from Ollama's /api/show: refused with status " + status + ": " + said


def worker_messages_errors_anthropic_limits_refused(*, model: str, status: str, said: str) -> str:
    """The Models API refused: `{model}` is the model, `{status}` the status, and `{said}` what
    `anthropic-refused` says of the refusal. protocol/specs/src/worker/messages.json,
    /errors/13/error.
    """
    return "Failed to discover model limits for '" + model + "' from the Models API: refused with status " + status + ": " + said


def worker_messages_errors_no_context_length(*, model: str) -> str:
    """`/api/show` answered with no context length: `{model}` is the model.
    protocol/specs/src/worker/messages.json, /errors/14/error.
    """
    return "/api/show reports no context length for '" + model + "'"


def worker_messages_errors_no_ceilings(*, model: str) -> str:
    """The Models API answered without a `max_input_tokens` or without a `max_tokens`, or with
    either null: `{model}` is the model. protocol/specs/src/worker/messages.json,
    /errors/15/error.
    """
    return "Models API reports no context/output ceilings for '" + model + "'"


def worker_messages_errors_anthropic_limits_unanswered(*, model: str) -> str:
    """A request that learns an Anthropic model's limits that ended with no answer and no status on
    every asking, as a connection that ends unanswered does: `{model}` is the model.
    protocol/specs/src/worker/messages.json, /errors/16/error.
    """
    return "Failed to discover model limits for '" + model + "' from the Models API"


def worker_messages_errors_unsupported_output(*, media_type: str, generatable: str) -> str:
    """A yield job for a media type the worker does not generate: `{mediaType}` is the job's
    `outputMediaType`, and `{generatable}` each media type
    definitions/tables/media_types/registry.ml says is generatable, in its order, joined by ` or
    `. protocol/specs/src/worker/messages.json, /errors/17/error.
    """
    return "Unsupported outputMediaType for generation: " + media_type + ". Generation produces " + generatable + "."


def worker_messages_errors_over_window(*, prompt_tokens: str, max_tokens: str, model: str, context_tokens: str) -> str:
    """A generation on an Ollama engine whose prompt and length are together over its model's
    window, in tokens as WORKER-SERVICE.md D3 counts them, refused before it is asked: a yield
    job's (Y2), and any other the engine's driver is asked for, a Librarian's among them.
    `{promptTokens}` is the tokens of the prompt, `{maxTokens}` the tokens asked for, a yield
    job's `maxTokens`, `{model}` the model, and `{contextTokens}` its window, each number in
    decimal digits. protocol/specs/src/worker/messages.json, /errors/18/error.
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
    said, which varies, or `said`'s `compile-timed-out`.
    protocol/specs/src/worker/messages.json, /errors/19/error.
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
    `compile-timed-out`. protocol/specs/src/worker/messages.json, /errors/20/error.
    """
    return "Typst compilation failed after 2 repair attempts: " + said


def worker_messages_errors_output_too_large(*, bytes: str) -> str:
    """A yield job that made a document of more than 209715200 bytes (Y14): `{bytes}` is how many
    it is, in decimal digits. protocol/specs/src/worker/messages.json, /errors/21/error.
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


def worker_messages_factory_not_made(*, provider: str) -> str:
    """A provider the implementation makes no client of: `{provider}` is the provider.
    protocol/specs/src/worker/messages.json, /factory/3/refused.
    """
    return "this implementation makes no client of the provider " + provider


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
    """An Ollama engine's answer whose body is not a JSON object, so that it states no text and no
    reason the model stopped, which is then `unknown`. protocol/specs/src/worker/messages.json,
    /details/3/detail.
    """
    return "the provider's answer is not a JSON object"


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


def worker_messages_said_anthropic(*, status: str, message: str) -> str:
    """An Anthropic engine's request refused: `{status}` is the refusal's status, in decimal
    digits, and `{message}` the words of its body's `error.message`, or the body as it was sent
    where it is not JSON whose `error` has a `message` that is a text.
    protocol/specs/src/worker/messages.json, /said/0/said.
    """
    return "Anthropic API error (" + status + "): " + message


def worker_messages_said_compile_timed_out(*, seconds: str) -> str:
    """A PDF's source whose compile was ended (Y19), in the place of what the compiler says of one
    it refuses, wherever that is said: `{seconds}` is `pdfCompileTimeoutMs` in
    definitions/tables/client/timing.ml, in seconds, in decimal digits.
    protocol/specs/src/worker/messages.json, /said/1/said.
    """
    return "error: the source was still compiling after " + seconds + " seconds and was stopped. Look for a loop that runs too long"


def worker_messages_stop_details_category(*, category: str) -> str:
    """The withheld answer's `stop_details.category` is a text that is not empty: `{category}` is
    that text. It is null or absent where the refusal maps to no category the provider names.
    protocol/specs/src/worker/messages.json, /stopDetails/0/said.
    """
    return " (" + category + ")"


def worker_messages_stop_details_explanation(*, explanation: str) -> str:
    """The withheld answer's `stop_details.explanation` is a text that is not empty:
    `{explanation}` is that text. It is null or absent where the refusal maps to no category the
    provider names. protocol/specs/src/worker/messages.json, /stopDetails/1/said.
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


def worker_messages_logged_ollama_refused_fields_model(*, model: str) -> str:
    """An Ollama engine's generation refused (`ollama-refused`): `{model}` is the model, `{status}`
    the status, in decimal digits, and `{body}` the body, as it was sent.
    protocol/specs/src/worker/messages.json, /logged/4/fields/model.
    """
    return model


def worker_messages_logged_ollama_refused_fields_status(*, status: str) -> str:
    """An Ollama engine's generation refused (`ollama-refused`): `{model}` is the model, `{status}`
    the status, in decimal digits, and `{body}` the body, as it was sent.
    protocol/specs/src/worker/messages.json, /logged/4/fields/status.
    """
    return status


def worker_messages_logged_ollama_refused_fields_body(*, body: str) -> str:
    """An Ollama engine's generation refused (`ollama-refused`): `{model}` is the model, `{status}`
    the status, in decimal digits, and `{body}` the body, as it was sent.
    protocol/specs/src/worker/messages.json, /logged/4/fields/body.
    """
    return body


def worker_messages_logged_ollama_empty_fields_model(*, model: str) -> str:
    """An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and
    `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length
    of its `thinking` in code points, or null where it carries none.
    protocol/specs/src/worker/messages.json, /logged/5/fields/model.
    """
    return model


def worker_messages_logged_ollama_empty_fields_stop_reason(*, stop_reason: str) -> str:
    """An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and
    `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length
    of its `thinking` in code points, or null where it carries none.
    protocol/specs/src/worker/messages.json, /logged/5/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_ollama_answered_fields_model(*, model: str) -> str:
    """An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the
    text's length in code points, in decimal digits, and `{stopReason}` why the model stopped,
    as `unreadable` says it. protocol/specs/src/worker/messages.json, /logged/6/fields/model.
    """
    return model


def worker_messages_logged_ollama_answered_fields_text_length(*, text_length: str) -> str:
    """An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the
    text's length in code points, in decimal digits, and `{stopReason}` why the model stopped,
    as `unreadable` says it. protocol/specs/src/worker/messages.json,
    /logged/6/fields/textLength.
    """
    return text_length


def worker_messages_logged_ollama_answered_fields_stop_reason(*, stop_reason: str) -> str:
    """An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the
    text's length in code points, in decimal digits, and `{stopReason}` why the model stopped,
    as `unreadable` says it. protocol/specs/src/worker/messages.json,
    /logged/6/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_anthropic_asked_fields_model(*, model: str) -> str:
    """An Anthropic engine's generation of text, before it is asked (WORKER-SERVICE.md D20, Y9):
    `{model}` is the model, `{promptLength}` the prompt's length in code points, and
    `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the
    temperature the caller asked for, which is not sent.
    protocol/specs/src/worker/messages.json, /logged/7/fields/model.
    """
    return model


def worker_messages_logged_anthropic_asked_fields_prompt_length(*, prompt_length: str) -> str:
    """An Anthropic engine's generation of text, before it is asked (WORKER-SERVICE.md D20, Y9):
    `{model}` is the model, `{promptLength}` the prompt's length in code points, and
    `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the
    temperature the caller asked for, which is not sent.
    protocol/specs/src/worker/messages.json, /logged/7/fields/promptLength.
    """
    return prompt_length


def worker_messages_logged_anthropic_asked_fields_max_tokens(*, max_tokens: str) -> str:
    """An Anthropic engine's generation of text, before it is asked (WORKER-SERVICE.md D20, Y9):
    `{model}` is the model, `{promptLength}` the prompt's length in code points, and
    `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the
    temperature the caller asked for, which is not sent.
    protocol/specs/src/worker/messages.json, /logged/7/fields/maxTokens.
    """
    return max_tokens


def worker_messages_logged_anthropic_asked_structured_fields_model(*, model: str) -> str:
    """An Anthropic engine's generation of an array of objects, once its model is known to hold a
    reply to a schema (F13) and before it is asked (D20): `{model}` is the model,
    `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for,
    each number in decimal digits. `temperature` is the temperature the caller asked for, which
    is not sent. protocol/specs/src/worker/messages.json, /logged/8/fields/model.
    """
    return model


def worker_messages_logged_anthropic_asked_structured_fields_prompt_length(*, prompt_length: str) -> str:
    """An Anthropic engine's generation of an array of objects, once its model is known to hold a
    reply to a schema (F13) and before it is asked (D20): `{model}` is the model,
    `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for,
    each number in decimal digits. `temperature` is the temperature the caller asked for, which
    is not sent. protocol/specs/src/worker/messages.json, /logged/8/fields/promptLength.
    """
    return prompt_length


def worker_messages_logged_anthropic_asked_structured_fields_max_tokens(*, max_tokens: str) -> str:
    """An Anthropic engine's generation of an array of objects, once its model is known to hold a
    reply to a schema (F13) and before it is asked (D20): `{model}` is the model,
    `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for,
    each number in decimal digits. `temperature` is the temperature the caller asked for, which
    is not sent. protocol/specs/src/worker/messages.json, /logged/8/fields/maxTokens.
    """
    return max_tokens


def worker_messages_logged_anthropic_answered_fields_model(*, model: str) -> str:
    """An Anthropic engine's generation of text answered, whether asked with `stream` or not:
    `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits,
    and `{stopReason}` its `stop_reason`. `requestId` is the answer's `request-id` header, or
    null where it has none. protocol/specs/src/worker/messages.json, /logged/9/fields/model.
    """
    return model


def worker_messages_logged_anthropic_answered_fields_text_length(*, text_length: str) -> str:
    """An Anthropic engine's generation of text answered, whether asked with `stream` or not:
    `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits,
    and `{stopReason}` its `stop_reason`. `requestId` is the answer's `request-id` header, or
    null where it has none. protocol/specs/src/worker/messages.json,
    /logged/9/fields/textLength.
    """
    return text_length


def worker_messages_logged_anthropic_answered_fields_stop_reason(*, stop_reason: str) -> str:
    """An Anthropic engine's generation of text answered, whether asked with `stream` or not:
    `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits,
    and `{stopReason}` its `stop_reason`. `requestId` is the answer's `request-id` header, or
    null where it has none. protocol/specs/src/worker/messages.json,
    /logged/9/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_anthropic_answered_structured_fields_model(*, model: str) -> str:
    """An Anthropic engine's generation of an array of objects answered with one: `{model}` is the
    model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` its
    `stop_reason`. `requestId` is the answer's `request-id` header, or null where it has none.
    protocol/specs/src/worker/messages.json, /logged/10/fields/model.
    """
    return model


def worker_messages_logged_anthropic_answered_structured_fields_items(*, items: str) -> str:
    """An Anthropic engine's generation of an array of objects answered with one: `{model}` is the
    model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` its
    `stop_reason`. `requestId` is the answer's `request-id` header, or null where it has none.
    protocol/specs/src/worker/messages.json, /logged/10/fields/items.
    """
    return items


def worker_messages_logged_anthropic_answered_structured_fields_stop_reason(*, stop_reason: str) -> str:
    """An Anthropic engine's generation of an array of objects answered with one: `{model}` is the
    model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` its
    `stop_reason`. `requestId` is the answer's `request-id` header, or null where it has none.
    protocol/specs/src/worker/messages.json, /logged/10/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_anthropic_empty_fields_model(*, model: str) -> str:
    """An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`):
    `{model}` is the model, and `{stopReason}` its `stop_reason`. `contentTypes` is the `type`
    of each block of its `content`, in order. protocol/specs/src/worker/messages.json,
    /logged/11/fields/model.
    """
    return model


def worker_messages_logged_anthropic_empty_fields_stop_reason(*, stop_reason: str) -> str:
    """An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`):
    `{model}` is the model, and `{stopReason}` its `stop_reason`. `contentTypes` is the `type`
    of each block of its `content`, in order. protocol/specs/src/worker/messages.json,
    /logged/11/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_withheld_fields_model(*, model: str) -> str:
    """An answer the provider withheld (`withheld`): `{model}` is the model. `category` is its
    `stop_details.category`, or null where it states none.
    protocol/specs/src/worker/messages.json, /logged/12/fields/model.
    """
    return model


def worker_messages_logged_withheld_fields_stop_reason() -> str:
    """An answer the provider withheld (`withheld`): `{model}` is the model. `category` is its
    `stop_details.category`, or null where it states none.
    protocol/specs/src/worker/messages.json, /logged/12/fields/stopReason.
    """
    return "refusal"


def worker_messages_logged_unreadable_fields_model(*, model: str) -> str:
    """An answer an Ollama or an Anthropic engine was asked for as an array of objects that cannot
    be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text
    in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable`
    says it. `reason` is the failure's words. protocol/specs/src/worker/messages.json,
    /logged/13/fields/model.
    """
    return model


def worker_messages_logged_unreadable_fields_text_length(*, text_length: str) -> str:
    """An answer an Ollama or an Anthropic engine was asked for as an array of objects that cannot
    be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text
    in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable`
    says it. `reason` is the failure's words. protocol/specs/src/worker/messages.json,
    /logged/13/fields/textLength.
    """
    return text_length


def worker_messages_logged_unreadable_fields_stop_reason(*, stop_reason: str) -> str:
    """An answer an Ollama or an Anthropic engine was asked for as an array of objects that cannot
    be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text
    in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable`
    says it. `reason` is the failure's words. protocol/specs/src/worker/messages.json,
    /logged/13/fields/stopReason.
    """
    return stop_reason


def worker_messages_logged_limits_unlearned_fields_engine(*, provider: str, model: str) -> str:
    """An engine left out of a limits answer because its limits could not be learned
    (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}`
    its model. `reason` is the failure's words. protocol/specs/src/worker/messages.json,
    /logged/14/fields/engine.
    """
    return provider + " " + model


def worker_messages_logged_limits_late_fields_engine(*, provider: str, model: str) -> str:
    """An engine left out of a limits answer because its limits were not learned within 1.5 seconds
    (WORKER-SERVICE.md M4, LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}`
    its model. protocol/specs/src/worker/messages.json, /logged/15/fields/engine.
    """
    return provider + " " + model


def worker_messages_logged_limits_unsent_fields_operation(*, operation: str) -> str:
    """A limits answer the bus did not take, after which the service goes on answering:
    `{operation}` is the request's channel, `job:limits-requested`, `match:limits-requested` or
    `gather:limits-requested`. `error` is the failure's words.
    protocol/specs/src/worker/messages.json, /logged/16/fields/operation.
    """
    return operation


def worker_messages_logged_pdf_repaired_fields_attempt(*, attempt: str) -> str:
    """A PDF's source the compiler refused, handed back to the model (Y12): `{attempt}` is which
    repair it is, `1` or `2`. `error` is what the compiler said, or its first 500 code points.
    protocol/specs/src/worker/messages.json, /logged/17/fields/attempt.
    """
    return attempt


def worker_messages_logged_citations_unmarked_fields_citations(*, citations: str) -> str:
    """A PDF whose source compiles, and does not with each claim's end marked, so that it is
    uploaded without its citations (Y13): `{citations}` is how many there were, in decimal
    digits. `error` is what the compiler said, or its first 500 code points.
    protocol/specs/src/worker/messages.json, /logged/18/fields/citations.
    """
    return citations


def worker_messages_logged_citation_unlanded_fields_cited_resource_id(*, cited_resource_id: str) -> str:
    """A citation of a PDF the compiler gives no point for (Y13): `{citedResourceId}` is the
    resource it cites. `exactPreview` is its claim, or the claim's first 80 code points.
    protocol/specs/src/worker/messages.json, /logged/19/fields/citedResourceId.
    """
    return cited_resource_id


def worker_messages_logged_pdf_text_absent_fields_job_id(*, job_id: str) -> str:
    """A PDF the job made whose text is not to be had, so that none of its citations is made (Y15):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there
    were, in decimal digits. `reason` says why: the answer's `declined`, or its `kind` where it
    states none, or the failure's words where the asking failed.
    protocol/specs/src/worker/messages.json, /logged/20/fields/jobId.
    """
    return job_id


def worker_messages_logged_pdf_text_absent_fields_resource_id(*, resource_id: str) -> str:
    """A PDF the job made whose text is not to be had, so that none of its citations is made (Y15):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there
    were, in decimal digits. `reason` says why: the answer's `declined`, or its `kind` where it
    states none, or the failure's words where the asking failed.
    protocol/specs/src/worker/messages.json, /logged/20/fields/resourceId.
    """
    return resource_id


def worker_messages_logged_pdf_text_absent_fields_citations(*, citations: str) -> str:
    """A PDF the job made whose text is not to be had, so that none of its citations is made (Y15):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there
    were, in decimal digits. `reason` says why: the answer's `declined`, or its `kind` where it
    states none, or the failure's words where the asking failed.
    protocol/specs/src/worker/messages.json, /logged/20/fields/citations.
    """
    return citations


def worker_messages_logged_citation_unfound_fields_job_id(*, job_id: str) -> str:
    """A citation whose claim is not in the PDF's text where the compiler says it ended (Y16):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it
    cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is
    the claim, or its first 80 code points. protocol/specs/src/worker/messages.json,
    /logged/21/fields/jobId.
    """
    return job_id


def worker_messages_logged_citation_unfound_fields_resource_id(*, resource_id: str) -> str:
    """A citation whose claim is not in the PDF's text where the compiler says it ended (Y16):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it
    cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is
    the claim, or its first 80 code points. protocol/specs/src/worker/messages.json,
    /logged/21/fields/resourceId.
    """
    return resource_id


def worker_messages_logged_citation_unfound_fields_cited_resource_id(*, cited_resource_id: str) -> str:
    """A citation whose claim is not in the PDF's text where the compiler says it ended (Y16):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it
    cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is
    the claim, or its first 80 code points. protocol/specs/src/worker/messages.json,
    /logged/21/fields/citedResourceId.
    """
    return cited_resource_id


def worker_messages_logged_citation_unfound_fields_landed_page(*, landed_page: str) -> str:
    """A citation whose claim is not in the PDF's text where the compiler says it ended (Y16):
    `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it
    cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is
    the claim, or its first 80 code points. protocol/specs/src/worker/messages.json,
    /logged/21/fields/landedPage.
    """
    return landed_page
