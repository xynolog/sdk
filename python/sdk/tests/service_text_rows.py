# Generated from the services' tables of protocol/specs/src; do not edit.
# Regenerate: make generate (codegen/lib/service_texts/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""Every text's function, called with each placeholder its own name and a number in the digits its
table states, beside the table and the place of the text it fills. A test holds each to the text
there.
"""

from dataclasses import dataclass
from typing import Final, final

from xynolog import service_texts

__all__ = ["NUMBERED", "ROWS", "Numbered", "Row"]


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class Row:
    """A text's function, called as `ROWS` says."""

    function: str
    """The function's name."""
    table: str
    """The table's file under protocol/specs/src."""
    place: tuple[str, ...]
    """The text's place there: each member's name or row's index."""
    filled: str
    """What the function answers."""


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class Numbered:
    """A text's function that takes a number, called as `NUMBERED` says."""

    function: str
    """The function's name."""
    table: str
    """The table's file under protocol/specs/src."""
    place: tuple[str, ...]
    """The text's place there: each member's name or row's index."""
    number: str
    """The digits its number is given."""
    filled: str
    """What the function answers."""


ROWS: Final = (
    Row(
        function="archivist_layout_event_stream_path",
        table="archivist/layout.json",
        place=("eventStream", "path"),
        filled=service_texts.archivist_layout_event_stream_path(shard="{shard}", resource_id="{resourceId}"),
    ),
    Row(
        function="archivist_layout_view_path",
        table="archivist/layout.json",
        place=("view", "path"),
        filled=service_texts.archivist_layout_view_path(shard="{shard}", resource_id="{resourceId}"),
    ),
    Row(
        function="archivist_layout_storage_uri_index_path",
        table="archivist/layout.json",
        place=("storageUriIndex", "path"),
        filled=service_texts.archivist_layout_storage_uri_index_path(shard="{shard}", uri_hash="{uriHash}"),
    ),
    Row(
        function="archivist_layout_anchored_text_entry_path",
        table="archivist/layout.json",
        place=("anchoredTextEntry", "path"),
        filled=service_texts.archivist_layout_anchored_text_entry_path(shard="{shard}", content_checksum="{contentChecksum}"),
    ),
    Row(
        function="archivist_messages_boot_no_project_file",
        table="archivist/messages.json",
        place=("boot", "0", "refusal"),
        filled=service_texts.archivist_messages_boot_no_project_file(),
    ),
    Row(
        function="archivist_messages_boot_not_a_checkout",
        table="archivist/messages.json",
        place=("boot", "1", "refusal"),
        filled=service_texts.archivist_messages_boot_not_a_checkout(root="{root}", why="{why}"),
    ),
    Row(
        function="archivist_messages_boot_gateway_silent",
        table="archivist/messages.json",
        place=("boot", "2", "refusal"),
        filled=service_texts.archivist_messages_boot_gateway_silent(gateway="{gateway}", reason="{reason}"),
    ),
    Row(
        function="archivist_messages_boot_gateway_elsewhere",
        table="archivist/messages.json",
        place=("boot", "3", "refusal"),
        filled=service_texts.archivist_messages_boot_gateway_elsewhere(
            gateway="{gateway}", served="{served}", root="{root}", tree="{tree}", did="{did}"
        ),
    ),
    Row(
        function="archivist_messages_unsent_too_large",
        table="archivist/messages.json",
        place=("unsent", "0", "message"),
        filled=service_texts.archivist_messages_unsent_too_large(bytes="{bytes}", max_body_bytes="{maxBodyBytes}"),
    ),
    Row(
        function="archivist_messages_unsent_not_sent",
        table="archivist/messages.json",
        place=("unsent", "1", "message"),
        filled=service_texts.archivist_messages_unsent_not_sent(why="{why}"),
    ),
    Row(
        function="archivist_messages_refusals_uncited_worker",
        table="archivist/messages.json",
        place=("refusals", "0", "message"),
        filled=service_texts.archivist_messages_refusals_uncited_worker(channel="{channel}"),
    ),
    Row(
        function="archivist_messages_refusals_unassigned_job",
        table="archivist/messages.json",
        place=("refusals", "1", "message"),
        filled=service_texts.archivist_messages_refusals_unassigned_job(channel="{channel}", job_id="{jobId}", resource_id="{resourceId}"),
    ),
    Row(
        function="archivist_messages_refusals_not_the_holder",
        table="archivist/messages.json",
        place=("refusals", "2", "message"),
        filled=service_texts.archivist_messages_refusals_not_the_holder(
            channel="{channel}", job_id="{jobId}", holder="{holder}", writer="{writer}"
        ),
    ),
    Row(
        function="archivist_messages_refusals_sourceless_create",
        table="archivist/messages.json",
        place=("refusals", "3", "message"),
        filled=service_texts.archivist_messages_refusals_sourceless_create(),
    ),
    Row(
        function="archivist_messages_refusals_multi_agent_create",
        table="archivist/messages.json",
        place=("refusals", "4", "message"),
        filled=service_texts.archivist_messages_refusals_multi_agent_create(),
    ),
    Row(
        function="archivist_messages_refusals_generator_not_executor",
        table="archivist/messages.json",
        place=("refusals", "5", "message"),
        filled=service_texts.archivist_messages_refusals_generator_not_executor(
            channel="{channel}", generator="{generator}", executor="{executor}"
        ),
    ),
    Row(
        function="archivist_messages_refusals_executor_not_software",
        table="archivist/messages.json",
        place=("refusals", "6", "message"),
        filled=service_texts.archivist_messages_refusals_executor_not_software(channel="{channel}", executor="{executor}"),
    ),
    Row(
        function="archivist_messages_refusals_annotation_with_creator",
        table="archivist/messages.json",
        place=("refusals", "7", "message"),
        filled=service_texts.archivist_messages_refusals_annotation_with_creator(channel="{channel}", annotation_id="{annotationId}"),
    ),
    Row(
        function="archivist_messages_refusals_multi_agent_annotation",
        table="archivist/messages.json",
        place=("refusals", "8", "message"),
        filled=service_texts.archivist_messages_refusals_multi_agent_annotation(channel="{channel}", annotation_id="{annotationId}"),
    ),
    Row(
        function="archivist_messages_refusals_not_annotatable",
        table="archivist/messages.json",
        place=("refusals", "9", "message"),
        filled=service_texts.archivist_messages_refusals_not_annotatable(media_type="{mediaType}"),
    ),
    Row(
        function="archivist_messages_refusals_storage_uri_scheme",
        table="archivist/messages.json",
        place=("refusals", "10", "message"),
        filled=service_texts.archivist_messages_refusals_storage_uri_scheme(uri="{uri}"),
    ),
    Row(
        function="archivist_messages_refusals_storage_uri_outside",
        table="archivist/messages.json",
        place=("refusals", "11", "message"),
        filled=service_texts.archivist_messages_refusals_storage_uri_outside(uri="{uri}"),
    ),
    Row(
        function="archivist_messages_refusals_checksum_mismatch",
        table="archivist/messages.json",
        place=("refusals", "12", "message"),
        filled=service_texts.archivist_messages_refusals_checksum_mismatch(uri="{uri}", expected="{expected}", actual="{actual}"),
    ),
    Row(
        function="archivist_messages_refusals_unarchive_without_file",
        table="archivist/messages.json",
        place=("refusals", "13", "message"),
        filled=service_texts.archivist_messages_refusals_unarchive_without_file(uri="{uri}"),
    ),
    Row(
        function="archivist_messages_refusals_entity_type_not_registered",
        table="archivist/messages.json",
        place=("refusals", "14", "message"),
        filled=service_texts.archivist_messages_refusals_entity_type_not_registered(types="{types}"),
    ),
    Row(
        function="archivist_messages_refusals_resource_not_found",
        table="archivist/messages.json",
        place=("refusals", "15", "message"),
        filled=service_texts.archivist_messages_refusals_resource_not_found(),
    ),
    Row(
        function="archivist_messages_refusals_annotation_not_found",
        table="archivist/messages.json",
        place=("refusals", "16", "message"),
        filled=service_texts.archivist_messages_refusals_annotation_not_found(),
    ),
    Row(
        function="archivist_messages_refusals_path_escapes",
        table="archivist/messages.json",
        place=("refusals", "17", "message"),
        filled=service_texts.archivist_messages_refusals_path_escapes(),
    ),
    Row(
        function="archivist_messages_refusals_path_not_found",
        table="archivist/messages.json",
        place=("refusals", "18", "message"),
        filled=service_texts.archivist_messages_refusals_path_not_found(),
    ),
    Row(
        function="archivist_messages_refusals_clone_source_not_found",
        table="archivist/messages.json",
        place=("refusals", "19", "message"),
        filled=service_texts.archivist_messages_refusals_clone_source_not_found(),
    ),
    Row(
        function="archivist_messages_refusals_clone_content_not_found",
        table="archivist/messages.json",
        place=("refusals", "20", "message"),
        filled=service_texts.archivist_messages_refusals_clone_content_not_found(),
    ),
    Row(
        function="archivist_messages_refusals_invalid_token",
        table="archivist/messages.json",
        place=("refusals", "21", "message"),
        filled=service_texts.archivist_messages_refusals_invalid_token(),
    ),
    Row(
        function="archivist_messages_refusals_token_expired",
        table="archivist/messages.json",
        place=("refusals", "22", "message"),
        filled=service_texts.archivist_messages_refusals_token_expired(),
    ),
    Row(
        function="archivist_messages_refusals_token_source_not_found",
        table="archivist/messages.json",
        place=("refusals", "23", "message"),
        filled=service_texts.archivist_messages_refusals_token_source_not_found(),
    ),
    Row(
        function="archivist_messages_http_stream_listing_failed",
        table="archivist/messages.json",
        place=("http", "0", "error"),
        filled=service_texts.archivist_messages_http_stream_listing_failed(),
    ),
    Row(
        function="archivist_messages_http_events_bad_request",
        table="archivist/messages.json",
        place=("http", "1", "error"),
        filled=service_texts.archivist_messages_http_events_bad_request(),
    ),
    Row(
        function="archivist_messages_http_event_read_failed",
        table="archivist/messages.json",
        place=("http", "2", "error"),
        filled=service_texts.archivist_messages_http_event_read_failed(),
    ),
    Row(
        function="archivist_messages_http_content_read_failed",
        table="archivist/messages.json",
        place=("http", "3", "error"),
        filled=service_texts.archivist_messages_http_content_read_failed(),
    ),
    Row(
        function="archivist_messages_http_content_no_resource",
        table="archivist/messages.json",
        place=("http", "4", "error"),
        filled=service_texts.archivist_messages_http_content_no_resource(id="{id}"),
    ),
    Row(
        function="archivist_messages_http_content_no_representation",
        table="archivist/messages.json",
        place=("http", "5", "error"),
        filled=service_texts.archivist_messages_http_content_no_representation(id="{id}"),
    ),
    Row(
        function="archivist_messages_http_jsonld_not_found",
        table="archivist/messages.json",
        place=("http", "6", "error"),
        filled=service_texts.archivist_messages_http_jsonld_not_found(),
    ),
    Row(
        function="archivist_messages_http_annotations_not_found",
        table="archivist/messages.json",
        place=("http", "7", "error"),
        filled=service_texts.archivist_messages_http_annotations_not_found(),
    ),
    Row(
        function="archivist_messages_http_anchored_text_read_failed",
        table="archivist/messages.json",
        place=("http", "8", "error"),
        filled=service_texts.archivist_messages_http_anchored_text_read_failed(),
    ),
    Row(
        function="archivist_messages_http_anchored_text_not_a_write",
        table="archivist/messages.json",
        place=("http", "9", "error"),
        filled=service_texts.archivist_messages_http_anchored_text_not_a_write(why="{why}"),
    ),
    Row(
        function="archivist_messages_http_anchored_text_write_not_found",
        table="archivist/messages.json",
        place=("http", "10", "error"),
        filled=service_texts.archivist_messages_http_anchored_text_write_not_found(),
    ),
    Row(
        function="archivist_messages_http_anchored_text_stored_not_found",
        table="archivist/messages.json",
        place=("http", "11", "error"),
        filled=service_texts.archivist_messages_http_anchored_text_stored_not_found(),
    ),
    Row(
        function="archivist_messages_http_anchored_text_no_entry",
        table="archivist/messages.json",
        place=("http", "12", "error"),
        filled=service_texts.archivist_messages_http_anchored_text_no_entry(),
    ),
    Row(
        function="archivist_messages_http_upload_unattributed",
        table="archivist/messages.json",
        place=("http", "13", "error"),
        filled=service_texts.archivist_messages_http_upload_unattributed(),
    ),
    Row(
        function="archivist_messages_http_upload_not_multipart",
        table="archivist/messages.json",
        place=("http", "14", "error"),
        filled=service_texts.archivist_messages_http_upload_not_multipart(),
    ),
    Row(
        function="archivist_messages_http_upload_unsupported_media",
        table="archivist/messages.json",
        place=("http", "15", "error"),
        filled=service_texts.archivist_messages_http_upload_unsupported_media(type="{type}"),
    ),
    Row(
        function="archivist_messages_http_upload_key_reused",
        table="archivist/messages.json",
        place=("http", "16", "error"),
        filled=service_texts.archivist_messages_http_upload_key_reused(),
    ),
    Row(
        function="archivist_messages_http_upload_refused",
        table="archivist/messages.json",
        place=("http", "17", "error"),
        filled=service_texts.archivist_messages_http_upload_refused(refusal="{refusal}"),
    ),
    Row(
        function="archivist_messages_logged_not_an_event_fields_what",
        table="archivist/messages.json",
        place=("logged", "0", "fields", "what"),
        filled=service_texts.archivist_messages_logged_not_an_event_fields_what(path="{path}", line="{line}"),
    ),
    Row(
        function="dispatcher_messages_refusals_create_without_user",
        table="dispatcher/messages.json",
        place=("refusals", "0", "message"),
        filled=service_texts.dispatcher_messages_refusals_create_without_user(),
    ),
    Row(
        function="dispatcher_messages_refusals_entity_type_not_registered",
        table="dispatcher/messages.json",
        place=("refusals", "1", "message"),
        filled=service_texts.dispatcher_messages_refusals_entity_type_not_registered(types="{types}"),
    ),
    Row(
        function="dispatcher_messages_refusals_tag_schema_not_registered",
        table="dispatcher/messages.json",
        place=("refusals", "2", "message"),
        filled=service_texts.dispatcher_messages_refusals_tag_schema_not_registered(schema_id="{schemaId}"),
    ),
    Row(
        function="dispatcher_messages_refusals_yield_parameter",
        table="dispatcher/messages.json",
        place=("refusals", "3", "message"),
        filled=service_texts.dispatcher_messages_refusals_yield_parameter(params="{params}"),
    ),
    Row(
        function="dispatcher_messages_refusals_not_a_worker",
        table="dispatcher/messages.json",
        place=("refusals", "4", "message"),
        filled=service_texts.dispatcher_messages_refusals_not_a_worker(),
    ),
    Row(
        function="dispatcher_messages_refusals_none_pending",
        table="dispatcher/messages.json",
        place=("refusals", "5", "message"),
        filled=service_texts.dispatcher_messages_refusals_none_pending(),
    ),
    Row(
        function="dispatcher_messages_refusals_claim_without_user",
        table="dispatcher/messages.json",
        place=("refusals", "6", "message"),
        filled=service_texts.dispatcher_messages_refusals_claim_without_user(),
    ),
    Row(
        function="dispatcher_messages_refusals_job_not_found",
        table="dispatcher/messages.json",
        place=("refusals", "7", "message"),
        filled=service_texts.dispatcher_messages_refusals_job_not_found(),
    ),
    Row(
        function="dispatcher_messages_errors_presumed_dead",
        table="dispatcher/messages.json",
        place=("errors", "0", "error"),
        filled=service_texts.dispatcher_messages_errors_presumed_dead(minutes="{minutes}"),
    ),
    Row(
        function="gateway_media_token_claims_iss",
        table="gateway/media-token.json",
        place=("claims", "iss"),
        filled=service_texts.gateway_media_token_claims_iss(domain="{domain}"),
    ),
    Row(
        function="gateway_media_token_claims_sub",
        table="gateway/media-token.json",
        place=("claims", "sub"),
        filled=service_texts.gateway_media_token_claims_sub(resource_id="{resourceId}"),
    ),
    Row(
        function="gateway_messages_messages_no_credential",
        table="gateway/messages.json",
        place=("messages", "0", "error"),
        filled=service_texts.gateway_messages_messages_no_credential(),
    ),
    Row(
        function="gateway_messages_messages_refused_token",
        table="gateway/messages.json",
        place=("messages", "1", "error"),
        filled=service_texts.gateway_messages_messages_refused_token(),
    ),
    Row(
        function="gateway_messages_messages_refused_media_token",
        table="gateway/messages.json",
        place=("messages", "2", "error"),
        filled=service_texts.gateway_messages_messages_refused_media_token(),
    ),
    Row(
        function="gateway_messages_messages_refusal_rate",
        table="gateway/messages.json",
        place=("messages", "3", "error"),
        filled=service_texts.gateway_messages_messages_refusal_rate(),
    ),
    Row(
        function="gateway_messages_messages_not_json",
        table="gateway/messages.json",
        place=("messages", "4", "error"),
        filled=service_texts.gateway_messages_messages_not_json(),
    ),
    Row(
        function="gateway_messages_messages_no_idempotency_key",
        table="gateway/messages.json",
        place=("messages", "5", "error"),
        filled=service_texts.gateway_messages_messages_no_idempotency_key(),
    ),
    Row(
        function="gateway_messages_messages_idempotency_key_not_text",
        table="gateway/messages.json",
        place=("messages", "6", "error"),
        filled=service_texts.gateway_messages_messages_idempotency_key_not_text(),
    ),
    Row(
        function="gateway_messages_messages_idempotency_key_length",
        table="gateway/messages.json",
        place=("messages", "7", "error"),
        filled=service_texts.gateway_messages_messages_idempotency_key_length(min_length="{minLength}", max_length="{maxLength}"),
    ),
    Row(
        function="gateway_messages_messages_unknown_channel",
        table="gateway/messages.json",
        place=("messages", "8", "error"),
        filled=service_texts.gateway_messages_messages_unknown_channel(channel="{channel}"),
    ),
    Row(
        function="gateway_messages_messages_not_emitted",
        table="gateway/messages.json",
        place=("messages", "9", "error"),
        filled=service_texts.gateway_messages_messages_not_emitted(channel="{channel}"),
    ),
    Row(
        function="gateway_messages_messages_emit_forbidden",
        table="gateway/messages.json",
        place=("messages", "10", "error"),
        filled=service_texts.gateway_messages_messages_emit_forbidden(role="{role}", channel="{channel}"),
    ),
    Row(
        function="gateway_messages_messages_invalid_payload",
        table="gateway/messages.json",
        place=("messages", "11", "error"),
        filled=service_texts.gateway_messages_messages_invalid_payload(channel="{channel}", problems="{problems}"),
    ),
    Row(
        function="gateway_messages_messages_correlation_without_client",
        table="gateway/messages.json",
        place=("messages", "12", "error"),
        filled=service_texts.gateway_messages_messages_correlation_without_client(channel="{channel}"),
    ),
    Row(
        function="gateway_messages_messages_no_subscription",
        table="gateway/messages.json",
        place=("messages", "13", "error"),
        filled=service_texts.gateway_messages_messages_no_subscription(),
    ),
    Row(
        function="gateway_messages_messages_duplicate_scope",
        table="gateway/messages.json",
        place=("messages", "14", "error"),
        filled=service_texts.gateway_messages_messages_duplicate_scope(scope="{scope}"),
    ),
    Row(
        function="gateway_messages_messages_not_found",
        table="gateway/messages.json",
        place=("messages", "15", "error"),
        filled=service_texts.gateway_messages_messages_not_found(),
    ),
    Row(
        function="gateway_messages_messages_resource_not_found",
        table="gateway/messages.json",
        place=("messages", "16", "error"),
        filled=service_texts.gateway_messages_messages_resource_not_found(),
    ),
    Row(
        function="gateway_messages_messages_representation_not_found",
        table="gateway/messages.json",
        place=("messages", "17", "error"),
        filled=service_texts.gateway_messages_messages_representation_not_found(),
    ),
    Row(
        function="gateway_messages_messages_correlation_claimed",
        table="gateway/messages.json",
        place=("messages", "18", "error"),
        filled=service_texts.gateway_messages_messages_correlation_claimed(correlation_id="{correlationId}"),
    ),
    Row(
        function="gateway_messages_messages_too_large",
        table="gateway/messages.json",
        place=("messages", "19", "error"),
        filled=service_texts.gateway_messages_messages_too_large(max_body_bytes="{maxBodyBytes}"),
    ),
    Row(
        function="gateway_messages_messages_idempotency_key_reused",
        table="gateway/messages.json",
        place=("messages", "20", "error"),
        filled=service_texts.gateway_messages_messages_idempotency_key_reused(),
    ),
    Row(
        function="gateway_messages_messages_emit_rate",
        table="gateway/messages.json",
        place=("messages", "21", "error"),
        filled=service_texts.gateway_messages_messages_emit_rate(),
    ),
    Row(
        function="gateway_messages_messages_unanswered_requests",
        table="gateway/messages.json",
        place=("messages", "22", "error"),
        filled=service_texts.gateway_messages_messages_unanswered_requests(max="{max}"),
    ),
    Row(
        function="gateway_messages_messages_streams",
        table="gateway/messages.json",
        place=("messages", "23", "error"),
        filled=service_texts.gateway_messages_messages_streams(),
    ),
    Row(
        function="gateway_messages_messages_internal",
        table="gateway/messages.json",
        place=("messages", "24", "error"),
        filled=service_texts.gateway_messages_messages_internal(),
    ),
    Row(
        function="gateway_messages_messages_content_store_unavailable",
        table="gateway/messages.json",
        place=("messages", "25", "error"),
        filled=service_texts.gateway_messages_messages_content_store_unavailable(),
    ),
    Row(
        function="gateway_messages_messages_plane_unavailable",
        table="gateway/messages.json",
        place=("messages", "26", "error"),
        filled=service_texts.gateway_messages_messages_plane_unavailable(),
    ),
    Row(
        function="gateway_messages_messages_capacity",
        table="gateway/messages.json",
        place=("messages", "27", "error"),
        filled=service_texts.gateway_messages_messages_capacity(),
    ),
    Row(
        function="gateway_messages_failures_peer_unavailable",
        table="gateway/messages.json",
        place=("failures", "0", "message"),
        filled=service_texts.gateway_messages_failures_peer_unavailable(channel="{channel}"),
    ),
    Row(
        function="gateway_messages_challenges_no_credential",
        table="gateway/messages.json",
        place=("challenges", "noCredential"),
        filled=service_texts.gateway_messages_challenges_no_credential(origin="{origin}"),
    ),
    Row(
        function="gateway_messages_challenges_refused",
        table="gateway/messages.json",
        place=("challenges", "refused"),
        filled=service_texts.gateway_messages_challenges_refused(origin="{origin}"),
    ),
    Row(
        function="librarian_messages_boot_graph_in_memory",
        table="librarian/messages.json",
        place=("boot", "4", "refusal"),
        filled=service_texts.librarian_messages_boot_graph_in_memory(),
    ),
    Row(
        function="librarian_messages_boot_vectors_in_memory",
        table="librarian/messages.json",
        place=("boot", "5", "refusal"),
        filled=service_texts.librarian_messages_boot_vectors_in_memory(),
    ),
    Row(
        function="librarian_messages_boot_settle_too_long",
        table="librarian/messages.json",
        place=("boot", "6", "refusal"),
        filled=service_texts.librarian_messages_boot_settle_too_long(
            bound="{bound}", graph_wait_ms="{graphWaitMs}", held_job_stall_ms="{heldJobStallMs}"
        ),
    ),
    Row(
        function="librarian_messages_boot_service_account_unset",
        table="librarian/messages.json",
        place=("boot", "7", "refusal"),
        filled=service_texts.librarian_messages_boot_service_account_unset(variable="{variable}"),
    ),
    Row(
        function="librarian_messages_boot_secret_unset",
        table="librarian/messages.json",
        place=("boot", "8", "refusal"),
        filled=service_texts.librarian_messages_boot_secret_unset(member="{member}"),
    ),
    Row(
        function="librarian_messages_boot_api_key_unnamed",
        table="librarian/messages.json",
        place=("boot", "9", "refusal"),
        filled=service_texts.librarian_messages_boot_api_key_unnamed(actor="{actor}", provider="{provider}", refused="{refused}"),
    ),
    Row(
        function="librarian_messages_boot_catalogue_refused",
        table="librarian/messages.json",
        place=("boot", "10", "refusal"),
        filled=service_texts.librarian_messages_boot_catalogue_refused(catalogue="{catalogue}", actor="{actor}", refused="{refused}"),
    ),
    Row(
        function="librarian_messages_boot_provider_unmade",
        table="librarian/messages.json",
        place=("boot", "11", "refusal"),
        filled=service_texts.librarian_messages_boot_provider_unmade(actor="{actor}", provider="{provider}", refused="{refused}"),
    ),
    Row(
        function="librarian_messages_logged_request_malformed_fields_channel",
        table="librarian/messages.json",
        place=("logged", "0", "fields", "channel"),
        filled=service_texts.librarian_messages_logged_request_malformed_fields_channel(channel="{channel}"),
    ),
    Row(
        function="librarian_messages_logged_request_malformed_fields_fault",
        table="librarian/messages.json",
        place=("logged", "0", "fields", "fault"),
        filled=service_texts.librarian_messages_logged_request_malformed_fields_fault(fault="{fault}"),
    ),
    Row(
        function="librarian_messages_logged_signal_malformed_fields_channel",
        table="librarian/messages.json",
        place=("logged", "1", "fields", "channel"),
        filled=service_texts.librarian_messages_logged_signal_malformed_fields_channel(channel="{channel}"),
    ),
    Row(
        function="librarian_messages_logged_signal_malformed_fields_fault",
        table="librarian/messages.json",
        place=("logged", "1", "fields", "fault"),
        filled=service_texts.librarian_messages_logged_signal_malformed_fields_fault(fault="{fault}"),
    ),
    Row(
        function="librarian_messages_logged_view_unread_fields_resource_id",
        table="librarian/messages.json",
        place=("logged", "2", "fields", "resourceId"),
        filled=service_texts.librarian_messages_logged_view_unread_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="librarian_messages_logged_neighbours_from_views_fields_count",
        table="librarian/messages.json",
        place=("logged", "4", "fields", "count"),
        filled=service_texts.librarian_messages_logged_neighbours_from_views_fields_count(count="{count}"),
    ),
    Row(
        function="librarian_messages_logged_vector_hits_from_views_fields_count",
        table="librarian/messages.json",
        place=("logged", "5", "fields", "count"),
        filled=service_texts.librarian_messages_logged_vector_hits_from_views_fields_count(count="{count}"),
    ),
    Row(
        function="librarian_messages_logged_text_hits_from_views_fields_count",
        table="librarian/messages.json",
        place=("logged", "6", "fields", "count"),
        filled=service_texts.librarian_messages_logged_text_hits_from_views_fields_count(count="{count}"),
    ),
    Row(
        function="librarian_messages_logged_text_scores_fields_chunk_hits",
        table="librarian/messages.json",
        place=("logged", "7", "fields", "chunkHits"),
        filled=service_texts.librarian_messages_logged_text_scores_fields_chunk_hits(chunk_hits="{chunkHits}"),
    ),
    Row(
        function="librarian_messages_logged_text_scores_fields_resources",
        table="librarian/messages.json",
        place=("logged", "7", "fields", "resources"),
        filled=service_texts.librarian_messages_logged_text_scores_fields_resources(resources="{resources}"),
    ),
    Row(
        function="librarian_messages_logged_text_scores_fields_above_floor",
        table="librarian/messages.json",
        place=("logged", "7", "fields", "aboveFloor"),
        filled=service_texts.librarian_messages_logged_text_scores_fields_above_floor(above_floor="{aboveFloor}"),
    ),
    Row(
        function="librarian_messages_logged_text_scores_fields_below_floor",
        table="librarian/messages.json",
        place=("logged", "7", "fields", "belowFloor"),
        filled=service_texts.librarian_messages_logged_text_scores_fields_below_floor(below_floor="{belowFloor}"),
    ),
    Row(
        function="librarian_messages_logged_graph_behind_fields_resource_id",
        table="librarian/messages.json",
        place=("logged", "9", "fields", "resourceId"),
        filled=service_texts.librarian_messages_logged_graph_behind_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="librarian_messages_logged_graph_behind_fields_last_sequence",
        table="librarian/messages.json",
        place=("logged", "9", "fields", "lastSequence"),
        filled=service_texts.librarian_messages_logged_graph_behind_fields_last_sequence(last_sequence="{lastSequence}"),
    ),
    Row(
        function="librarian_messages_logged_index_unsettled_fields_resource_id",
        table="librarian/messages.json",
        place=("logged", "10", "fields", "resourceId"),
        filled=service_texts.librarian_messages_logged_index_unsettled_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="librarian_messages_logged_citations_sought_fields_resource_id",
        table="librarian/messages.json",
        place=("logged", "11", "fields", "resourceId"),
        filled=service_texts.librarian_messages_logged_citations_sought_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="librarian_messages_logged_citations_sought_fields_motivation",
        table="librarian/messages.json",
        place=("logged", "11", "fields", "motivation"),
        filled=service_texts.librarian_messages_logged_citations_sought_fields_motivation(motivation="{motivation}"),
    ),
    Row(
        function="librarian_messages_logged_citing_from_view_fields_resource_id",
        table="librarian/messages.json",
        place=("logged", "12", "fields", "resourceId"),
        filled=service_texts.librarian_messages_logged_citing_from_view_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="librarian_messages_logged_citing_undescribed_fields_resource_id",
        table="librarian/messages.json",
        place=("logged", "13", "fields", "resourceId"),
        filled=service_texts.librarian_messages_logged_citing_undescribed_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="service_environment_boot_refusals_line",
        table="service-environment/boot-refusals.json",
        place=("line",),
        filled=service_texts.service_environment_boot_refusals_line(refusal="{refusal}"),
    ),
    Row(
        function="service_environment_boot_refusals_refusals_unnamed",
        table="service-environment/boot-refusals.json",
        place=("refusals", "0", "refusal"),
        filled=service_texts.service_environment_boot_refusals_refusals_unnamed(service="{service}"),
    ),
    Row(
        function="service_environment_boot_refusals_refusals_unreadable",
        table="service-environment/boot-refusals.json",
        place=("refusals", "1", "refusal"),
        filled=service_texts.service_environment_boot_refusals_refusals_unreadable(
            service="{service}", path="{path}", reason="{reason}", schema="{schema}"
        ),
    ),
    Row(
        function="service_environment_boot_refusals_refusals_not_json",
        table="service-environment/boot-refusals.json",
        place=("refusals", "2", "refusal"),
        filled=service_texts.service_environment_boot_refusals_refusals_not_json(path="{path}", reason="{reason}"),
    ),
    Row(
        function="service_environment_boot_refusals_refusals_invalid",
        table="service-environment/boot-refusals.json",
        place=("refusals", "3", "refusal"),
        filled=service_texts.service_environment_boot_refusals_refusals_invalid(
            path="{path}", service="{service}", schema="{schema}", fault="{fault}"
        ),
    ),
    Row(
        function="service_environment_boot_refusals_refusals_no_service_account",
        table="service-environment/boot-refusals.json",
        place=("refusals", "4", "refusal"),
        filled=service_texts.service_environment_boot_refusals_refusals_no_service_account(missing="{missing}", service="{service}"),
    ),
    Row(
        function="service_environment_boot_refusals_refusals_unset",
        table="service-environment/boot-refusals.json",
        place=("refusals", "5", "refusal"),
        filled=service_texts.service_environment_boot_refusals_refusals_unset(field="{field}", name="{name}"),
    ),
    Row(
        function="service_telemetry_log_lines_logger_simple",
        table="service-telemetry/log-lines.json",
        place=("logger", "simple"),
        filled=service_texts.service_telemetry_log_lines_logger_simple(timestamp="{timestamp}", level="{LEVEL}", message="{message}"),
    ),
    Row(
        function="service_telemetry_log_lines_supervisor_line",
        table="service-telemetry/log-lines.json",
        place=("supervisor", "line"),
        filled=service_texts.service_telemetry_log_lines_supervisor_line(time="{time}", name="{name}", count="{count}"),
    ),
    Row(
        function="service_telemetry_log_lines_supervisor_counted",
        table="service-telemetry/log-lines.json",
        place=("supervisor", "counted"),
        filled=service_texts.service_telemetry_log_lines_supervisor_counted(name="{name}"),
    ),
    Row(
        function="service_telemetry_messages_logged_confirmed_fields_domain",
        table="service-telemetry/messages.json",
        place=("logged", "0", "fields", "domain"),
        filled=service_texts.service_telemetry_messages_logged_confirmed_fields_domain(domain="{domain}"),
    ),
    Row(
        function="service_telemetry_messages_logged_confirmed_fields_did",
        table="service-telemetry/messages.json",
        place=("logged", "0", "fields", "did"),
        filled=service_texts.service_telemetry_messages_logged_confirmed_fields_did(did="{did}"),
    ),
    Row(
        function="service_telemetry_telemetry_resource_service_name",
        table="service-telemetry/telemetry.json",
        place=("resource", "0", "default"),
        filled=service_texts.service_telemetry_telemetry_resource_service_name(service="{service}"),
    ),
    Row(
        function="smelter_messages_refusals_rebuild_incomplete",
        table="smelter/messages.json",
        place=("refusals", "0", "message"),
        filled=service_texts.smelter_messages_refusals_rebuild_incomplete(failed="{failed}", total="{total}"),
    ),
    Row(
        function="smelter_messages_logged_not_indexed_fields_resource_id",
        table="smelter/messages.json",
        place=("logged", "0", "fields", "resourceId"),
        filled=service_texts.smelter_messages_logged_not_indexed_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="smelter_messages_logged_not_indexed_fields_reason",
        table="smelter/messages.json",
        place=("logged", "0", "fields", "reason"),
        filled=service_texts.smelter_messages_logged_not_indexed_fields_reason(reason="{reason}"),
    ),
    Row(
        function="smelter_messages_logged_not_indexed_fields_content_type",
        table="smelter/messages.json",
        place=("logged", "0", "fields", "contentType"),
        filled=service_texts.smelter_messages_logged_not_indexed_fields_content_type(media_type="{mediaType}"),
    ),
    Row(
        function="smelter_messages_logged_not_indexed_fields_content_checksum",
        table="smelter/messages.json",
        place=("logged", "0", "fields", "contentChecksum"),
        filled=service_texts.smelter_messages_logged_not_indexed_fields_content_checksum(checksum="{checksum}"),
    ),
    Row(
        function="smelter_messages_logged_content_unread_fields_resource_id",
        table="smelter/messages.json",
        place=("logged", "1", "fields", "resourceId"),
        filled=service_texts.smelter_messages_logged_content_unread_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="smelter_messages_logged_event_failed_fields_resource_id",
        table="smelter/messages.json",
        place=("logged", "2", "fields", "resourceId"),
        filled=service_texts.smelter_messages_logged_event_failed_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="smelter_messages_logged_event_failed_fields_provider",
        table="smelter/messages.json",
        place=("logged", "2", "fields", "provider"),
        filled=service_texts.smelter_messages_logged_event_failed_fields_provider(provider="{provider}"),
    ),
    Row(
        function="smelter_messages_logged_event_failed_fields_model",
        table="smelter/messages.json",
        place=("logged", "2", "fields", "model"),
        filled=service_texts.smelter_messages_logged_event_failed_fields_model(model="{model}"),
    ),
    Row(
        function="smelter_messages_logged_event_failed_fields_status",
        table="smelter/messages.json",
        place=("logged", "2", "fields", "status"),
        filled=service_texts.smelter_messages_logged_event_failed_fields_status(status="{status}"),
    ),
    Row(
        function="weaver_messages_logged_frame_unrecorded_fields_channel",
        table="weaver/messages.json",
        place=("logged", "0", "fields", "channel"),
        filled=service_texts.weaver_messages_logged_frame_unrecorded_fields_channel(channel="{channel}"),
    ),
    Row(
        function="weaver_messages_logged_divergent_missing_node_fields_resource_id",
        table="weaver/messages.json",
        place=("logged", "1", "fields", "resourceId"),
        filled=service_texts.weaver_messages_logged_divergent_missing_node_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="weaver_messages_logged_divergent_archived_mismatch_fields_resource_id",
        table="weaver/messages.json",
        place=("logged", "2", "fields", "resourceId"),
        filled=service_texts.weaver_messages_logged_divergent_archived_mismatch_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="weaver_messages_logged_divergent_entity_types_mismatch_fields_resource_id",
        table="weaver/messages.json",
        place=("logged", "3", "fields", "resourceId"),
        filled=service_texts.weaver_messages_logged_divergent_entity_types_mismatch_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="weaver_messages_logged_divergent_annotation_set_mismatch_fields_resource_id",
        table="weaver/messages.json",
        place=("logged", "4", "fields", "resourceId"),
        filled=service_texts.weaver_messages_logged_divergent_annotation_set_mismatch_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="weaver_messages_logged_divergent_annotation_creator_unrecorded_fields_resource_id",
        table="weaver/messages.json",
        place=("logged", "5", "fields", "resourceId"),
        filled=service_texts.weaver_messages_logged_divergent_annotation_creator_unrecorded_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="weaver_messages_logged_divergent_annotation_content_mismatch_fields_resource_id",
        table="weaver/messages.json",
        place=("logged", "6", "fields", "resourceId"),
        filled=service_texts.weaver_messages_logged_divergent_annotation_content_mismatch_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="weaver_messages_logged_rebuild_malformed_fields_error",
        table="weaver/messages.json",
        place=("logged", "7", "fields", "error"),
        filled=service_texts.weaver_messages_logged_rebuild_malformed_fields_error(fault="{fault}"),
    ),
    Row(
        function="worker_messages_boot_key_unset",
        table="worker/messages.json",
        place=("boot", "4", "refusal"),
        filled=service_texts.worker_messages_boot_key_unset(),
    ),
    Row(
        function="worker_messages_boot_key_unreadable",
        table="worker/messages.json",
        place=("boot", "5", "refusal"),
        filled=service_texts.worker_messages_boot_key_unreadable(),
    ),
    Row(
        function="worker_messages_boot_key_not_rsa",
        table="worker/messages.json",
        place=("boot", "6", "refusal"),
        filled=service_texts.worker_messages_boot_key_not_rsa(),
    ),
    Row(
        function="worker_messages_boot_api_key_unset",
        table="worker/messages.json",
        place=("boot", "7", "refusal"),
        filled=service_texts.worker_messages_boot_api_key_unset(knowledge_base="{knowledgeBase}", engine="{engine}"),
    ),
    Row(
        function="worker_messages_boot_api_key_unnamed",
        table="worker/messages.json",
        place=("boot", "8", "refusal"),
        filled=service_texts.worker_messages_boot_api_key_unnamed(
            knowledge_base="{knowledgeBase}", engine="{engine}", provider="{provider}", refused="{refused}"
        ),
    ),
    Row(
        function="worker_messages_boot_catalogue_refused",
        table="worker/messages.json",
        place=("boot", "9", "refusal"),
        filled=service_texts.worker_messages_boot_catalogue_refused(
            catalogue="{catalogue}", knowledge_base="{knowledgeBase}", engine="{engine}", refused="{refused}"
        ),
    ),
    Row(
        function="worker_messages_boot_provider_unmade",
        table="worker/messages.json",
        place=("boot", "10", "refusal"),
        filled=service_texts.worker_messages_boot_provider_unmade(
            knowledge_base="{knowledgeBase}", engine="{engine}", provider="{provider}", refused="{refused}"
        ),
    ),
    Row(
        function="worker_messages_boot_domain_twice",
        table="worker/messages.json",
        place=("boot", "11", "refusal"),
        filled=service_texts.worker_messages_boot_domain_twice(later="{later}", earlier="{earlier}"),
    ),
    Row(
        function="worker_messages_boot_none_admits",
        table="worker/messages.json",
        place=("boot", "12", "refusal"),
        filled=service_texts.worker_messages_boot_none_admits(),
    ),
    Row(
        function="worker_messages_boot_cannot_listen",
        table="worker/messages.json",
        place=("boot", "13", "refusal"),
        filled=service_texts.worker_messages_boot_cannot_listen(port="{port}", why="{why}"),
    ),
    Row(
        function="worker_messages_job_mark",
        table="worker/messages.json",
        place=("job", "mark"),
        filled=service_texts.worker_messages_job_mark(motivation="{motivation}"),
    ),
    Row(
        function="worker_messages_errors_unextractable",
        table="worker/messages.json",
        place=("errors", "0", "error"),
        filled=service_texts.worker_messages_errors_unextractable(job="{job}", resource_id="{resourceId}", media_type="{mediaType}"),
    ),
    Row(
        function="worker_messages_errors_not_settled",
        table="worker/messages.json",
        place=("errors", "1", "error"),
        filled=service_texts.worker_messages_errors_not_settled(resource_id="{resourceId}"),
    ),
    Row(
        function="worker_messages_errors_anchored_declined",
        table="worker/messages.json",
        place=("errors", "2", "error"),
        filled=service_texts.worker_messages_errors_anchored_declined(job="{job}", resource_id="{resourceId}", declined="{declined}"),
    ),
    Row(
        function="worker_messages_errors_not_served",
        table="worker/messages.json",
        place=("errors", "3", "error"),
        filled=service_texts.worker_messages_errors_not_served(job="{job}"),
    ),
    Row(
        function="worker_messages_errors_no_processor",
        table="worker/messages.json",
        place=("errors", "4", "error"),
        filled=service_texts.worker_messages_errors_no_processor(job="{job}"),
    ),
    Row(
        function="worker_messages_errors_window_too_small",
        table="worker/messages.json",
        place=("errors", "5", "error"),
        filled=service_texts.worker_messages_errors_window_too_small(
            context_tokens="{contextTokens}", scaffold_tokens="{scaffoldTokens}", input_budget="{inputBudget}"
        ),
    ),
    Row(
        function="worker_messages_errors_ollama_refused",
        table="worker/messages.json",
        place=("errors", "6", "error"),
        filled=service_texts.worker_messages_errors_ollama_refused(status="{status}", body="{body}"),
    ),
    Row(
        function="worker_messages_errors_anthropic_refused",
        table="worker/messages.json",
        place=("errors", "7", "error"),
        filled=service_texts.worker_messages_errors_anthropic_refused(said="{said}"),
    ),
    Row(
        function="worker_messages_errors_unreadable",
        table="worker/messages.json",
        place=("errors", "8", "error"),
        filled=service_texts.worker_messages_errors_unreadable(detail="{detail}", stop_reason="{stopReason}"),
    ),
    Row(
        function="worker_messages_errors_wait_stated",
        table="worker/messages.json",
        place=("errors", "9", "error"),
        filled=service_texts.worker_messages_errors_wait_stated(failure="{failure}", said="{said}"),
    ),
    Row(
        function="worker_messages_errors_withheld",
        table="worker/messages.json",
        place=("errors", "10", "error"),
        filled=service_texts.worker_messages_errors_withheld(why="{why}"),
    ),
    Row(
        function="worker_messages_errors_no_structured_outputs",
        table="worker/messages.json",
        place=("errors", "11", "error"),
        filled=service_texts.worker_messages_errors_no_structured_outputs(model="{model}"),
    ),
    Row(
        function="worker_messages_errors_ollama_limits_refused",
        table="worker/messages.json",
        place=("errors", "12", "error"),
        filled=service_texts.worker_messages_errors_ollama_limits_refused(model="{model}", status="{status}", said="{said}"),
    ),
    Row(
        function="worker_messages_errors_anthropic_limits_refused",
        table="worker/messages.json",
        place=("errors", "13", "error"),
        filled=service_texts.worker_messages_errors_anthropic_limits_refused(model="{model}", status="{status}", said="{said}"),
    ),
    Row(
        function="worker_messages_errors_no_context_length",
        table="worker/messages.json",
        place=("errors", "14", "error"),
        filled=service_texts.worker_messages_errors_no_context_length(model="{model}"),
    ),
    Row(
        function="worker_messages_errors_no_ceilings",
        table="worker/messages.json",
        place=("errors", "15", "error"),
        filled=service_texts.worker_messages_errors_no_ceilings(model="{model}"),
    ),
    Row(
        function="worker_messages_errors_anthropic_limits_unanswered",
        table="worker/messages.json",
        place=("errors", "16", "error"),
        filled=service_texts.worker_messages_errors_anthropic_limits_unanswered(model="{model}"),
    ),
    Row(
        function="worker_messages_errors_unsupported_output",
        table="worker/messages.json",
        place=("errors", "17", "error"),
        filled=service_texts.worker_messages_errors_unsupported_output(media_type="{mediaType}", generatable="{generatable}"),
    ),
    Row(
        function="worker_messages_errors_over_window",
        table="worker/messages.json",
        place=("errors", "18", "error"),
        filled=service_texts.worker_messages_errors_over_window(
            prompt_tokens="{promptTokens}", max_tokens="{maxTokens}", model="{model}", context_tokens="{contextTokens}"
        ),
    ),
    Row(
        function="worker_messages_errors_pdf_cut_off",
        table="worker/messages.json",
        place=("errors", "19", "error"),
        filled=service_texts.worker_messages_errors_pdf_cut_off(max_tokens="{maxTokens}", said="{said}"),
    ),
    Row(
        function="worker_messages_errors_pdf_uncompiled",
        table="worker/messages.json",
        place=("errors", "20", "error"),
        filled=service_texts.worker_messages_errors_pdf_uncompiled(said="{said}"),
    ),
    Row(
        function="worker_messages_errors_output_too_large",
        table="worker/messages.json",
        place=("errors", "21", "error"),
        filled=service_texts.worker_messages_errors_output_too_large(bytes="{bytes}"),
    ),
    Row(
        function="worker_messages_factory_key_required",
        table="worker/messages.json",
        place=("factory", "0", "refused"),
        filled=service_texts.worker_messages_factory_key_required(called="{called}"),
    ),
    Row(
        function="worker_messages_factory_catalogue_unreadable",
        table="worker/messages.json",
        place=("factory", "1", "refused"),
        filled=service_texts.worker_messages_factory_catalogue_unreadable(why="{why}"),
    ),
    Row(
        function="worker_messages_factory_catalogue_lacks_model",
        table="worker/messages.json",
        place=("factory", "2", "refused"),
        filled=service_texts.worker_messages_factory_catalogue_lacks_model(
            generated_at="{generatedAt}", model="{model}", provider="{provider}"
        ),
    ),
    Row(
        function="worker_messages_factory_not_made",
        table="worker/messages.json",
        place=("factory", "3", "refused"),
        filled=service_texts.worker_messages_factory_not_made(provider="{provider}"),
    ),
    Row(
        function="worker_messages_details_not_json",
        table="worker/messages.json",
        place=("details", "0", "detail"),
        filled=service_texts.worker_messages_details_not_json(),
    ),
    Row(
        function="worker_messages_details_not_array",
        table="worker/messages.json",
        place=("details", "1", "detail"),
        filled=service_texts.worker_messages_details_not_array(kind="{kind}"),
    ),
    Row(
        function="worker_messages_details_empty",
        table="worker/messages.json",
        place=("details", "2", "detail"),
        filled=service_texts.worker_messages_details_empty(),
    ),
    Row(
        function="worker_messages_details_not_an_object",
        table="worker/messages.json",
        place=("details", "3", "detail"),
        filled=service_texts.worker_messages_details_not_an_object(),
    ),
    Row(
        function="worker_messages_waits_seconds",
        table="worker/messages.json",
        place=("waits", "0", "said"),
        filled=service_texts.worker_messages_waits_seconds(seconds="{seconds}"),
    ),
    Row(
        function="worker_messages_waits_milliseconds",
        table="worker/messages.json",
        place=("waits", "1", "said"),
        filled=service_texts.worker_messages_waits_milliseconds(milliseconds="{milliseconds}"),
    ),
    Row(
        function="worker_messages_said_anthropic",
        table="worker/messages.json",
        place=("said", "0", "said"),
        filled=service_texts.worker_messages_said_anthropic(status="{status}", message="{message}"),
    ),
    Row(
        function="worker_messages_said_compile_timed_out",
        table="worker/messages.json",
        place=("said", "1", "said"),
        filled=service_texts.worker_messages_said_compile_timed_out(seconds="{seconds}"),
    ),
    Row(
        function="worker_messages_stop_details_category",
        table="worker/messages.json",
        place=("stopDetails", "0", "said"),
        filled=service_texts.worker_messages_stop_details_category(category="{category}"),
    ),
    Row(
        function="worker_messages_stop_details_explanation",
        table="worker/messages.json",
        place=("stopDetails", "1", "said"),
        filled=service_texts.worker_messages_stop_details_explanation(explanation="{explanation}"),
    ),
    Row(
        function="worker_messages_logged_refused_fields_domain",
        table="worker/messages.json",
        place=("logged", "0", "fields", "domain"),
        filled=service_texts.worker_messages_logged_refused_fields_domain(domain="{domain}"),
    ),
    Row(
        function="worker_messages_logged_trouble_fields_domain",
        table="worker/messages.json",
        place=("logged", "1", "fields", "domain"),
        filled=service_texts.worker_messages_logged_trouble_fields_domain(domain="{domain}"),
    ),
    Row(
        function="worker_messages_logged_ollama_asked_fields_model",
        table="worker/messages.json",
        place=("logged", "2", "fields", "model"),
        filled=service_texts.worker_messages_logged_ollama_asked_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_ollama_asked_fields_prompt_length",
        table="worker/messages.json",
        place=("logged", "2", "fields", "promptLength"),
        filled=service_texts.worker_messages_logged_ollama_asked_fields_prompt_length(prompt_length="{promptLength}"),
    ),
    Row(
        function="worker_messages_logged_ollama_asked_fields_max_tokens",
        table="worker/messages.json",
        place=("logged", "2", "fields", "maxTokens"),
        filled=service_texts.worker_messages_logged_ollama_asked_fields_max_tokens(max_tokens="{maxTokens}"),
    ),
    Row(
        function="worker_messages_logged_ollama_thinking_fields_model",
        table="worker/messages.json",
        place=("logged", "3", "fields", "model"),
        filled=service_texts.worker_messages_logged_ollama_thinking_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_ollama_thinking_fields_thinking_chars",
        table="worker/messages.json",
        place=("logged", "3", "fields", "thinkingChars"),
        filled=service_texts.worker_messages_logged_ollama_thinking_fields_thinking_chars(thinking_chars="{thinkingChars}"),
    ),
    Row(
        function="worker_messages_logged_ollama_refused_fields_model",
        table="worker/messages.json",
        place=("logged", "4", "fields", "model"),
        filled=service_texts.worker_messages_logged_ollama_refused_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_ollama_refused_fields_status",
        table="worker/messages.json",
        place=("logged", "4", "fields", "status"),
        filled=service_texts.worker_messages_logged_ollama_refused_fields_status(status="{status}"),
    ),
    Row(
        function="worker_messages_logged_ollama_refused_fields_body",
        table="worker/messages.json",
        place=("logged", "4", "fields", "body"),
        filled=service_texts.worker_messages_logged_ollama_refused_fields_body(body="{body}"),
    ),
    Row(
        function="worker_messages_logged_ollama_empty_fields_model",
        table="worker/messages.json",
        place=("logged", "5", "fields", "model"),
        filled=service_texts.worker_messages_logged_ollama_empty_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_ollama_empty_fields_stop_reason",
        table="worker/messages.json",
        place=("logged", "5", "fields", "stopReason"),
        filled=service_texts.worker_messages_logged_ollama_empty_fields_stop_reason(stop_reason="{stopReason}"),
    ),
    Row(
        function="worker_messages_logged_ollama_answered_fields_model",
        table="worker/messages.json",
        place=("logged", "6", "fields", "model"),
        filled=service_texts.worker_messages_logged_ollama_answered_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_ollama_answered_fields_text_length",
        table="worker/messages.json",
        place=("logged", "6", "fields", "textLength"),
        filled=service_texts.worker_messages_logged_ollama_answered_fields_text_length(text_length="{textLength}"),
    ),
    Row(
        function="worker_messages_logged_ollama_answered_fields_stop_reason",
        table="worker/messages.json",
        place=("logged", "6", "fields", "stopReason"),
        filled=service_texts.worker_messages_logged_ollama_answered_fields_stop_reason(stop_reason="{stopReason}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_asked_fields_model",
        table="worker/messages.json",
        place=("logged", "7", "fields", "model"),
        filled=service_texts.worker_messages_logged_anthropic_asked_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_asked_fields_prompt_length",
        table="worker/messages.json",
        place=("logged", "7", "fields", "promptLength"),
        filled=service_texts.worker_messages_logged_anthropic_asked_fields_prompt_length(prompt_length="{promptLength}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_asked_fields_max_tokens",
        table="worker/messages.json",
        place=("logged", "7", "fields", "maxTokens"),
        filled=service_texts.worker_messages_logged_anthropic_asked_fields_max_tokens(max_tokens="{maxTokens}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_asked_structured_fields_model",
        table="worker/messages.json",
        place=("logged", "8", "fields", "model"),
        filled=service_texts.worker_messages_logged_anthropic_asked_structured_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_asked_structured_fields_prompt_length",
        table="worker/messages.json",
        place=("logged", "8", "fields", "promptLength"),
        filled=service_texts.worker_messages_logged_anthropic_asked_structured_fields_prompt_length(prompt_length="{promptLength}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_asked_structured_fields_max_tokens",
        table="worker/messages.json",
        place=("logged", "8", "fields", "maxTokens"),
        filled=service_texts.worker_messages_logged_anthropic_asked_structured_fields_max_tokens(max_tokens="{maxTokens}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_answered_fields_model",
        table="worker/messages.json",
        place=("logged", "9", "fields", "model"),
        filled=service_texts.worker_messages_logged_anthropic_answered_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_answered_fields_text_length",
        table="worker/messages.json",
        place=("logged", "9", "fields", "textLength"),
        filled=service_texts.worker_messages_logged_anthropic_answered_fields_text_length(text_length="{textLength}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_answered_fields_stop_reason",
        table="worker/messages.json",
        place=("logged", "9", "fields", "stopReason"),
        filled=service_texts.worker_messages_logged_anthropic_answered_fields_stop_reason(stop_reason="{stopReason}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_answered_structured_fields_model",
        table="worker/messages.json",
        place=("logged", "10", "fields", "model"),
        filled=service_texts.worker_messages_logged_anthropic_answered_structured_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_answered_structured_fields_items",
        table="worker/messages.json",
        place=("logged", "10", "fields", "items"),
        filled=service_texts.worker_messages_logged_anthropic_answered_structured_fields_items(items="{items}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_answered_structured_fields_stop_reason",
        table="worker/messages.json",
        place=("logged", "10", "fields", "stopReason"),
        filled=service_texts.worker_messages_logged_anthropic_answered_structured_fields_stop_reason(stop_reason="{stopReason}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_empty_fields_model",
        table="worker/messages.json",
        place=("logged", "11", "fields", "model"),
        filled=service_texts.worker_messages_logged_anthropic_empty_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_anthropic_empty_fields_stop_reason",
        table="worker/messages.json",
        place=("logged", "11", "fields", "stopReason"),
        filled=service_texts.worker_messages_logged_anthropic_empty_fields_stop_reason(stop_reason="{stopReason}"),
    ),
    Row(
        function="worker_messages_logged_withheld_fields_model",
        table="worker/messages.json",
        place=("logged", "12", "fields", "model"),
        filled=service_texts.worker_messages_logged_withheld_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_withheld_fields_stop_reason",
        table="worker/messages.json",
        place=("logged", "12", "fields", "stopReason"),
        filled=service_texts.worker_messages_logged_withheld_fields_stop_reason(),
    ),
    Row(
        function="worker_messages_logged_unreadable_fields_model",
        table="worker/messages.json",
        place=("logged", "13", "fields", "model"),
        filled=service_texts.worker_messages_logged_unreadable_fields_model(model="{model}"),
    ),
    Row(
        function="worker_messages_logged_unreadable_fields_text_length",
        table="worker/messages.json",
        place=("logged", "13", "fields", "textLength"),
        filled=service_texts.worker_messages_logged_unreadable_fields_text_length(text_length="{textLength}"),
    ),
    Row(
        function="worker_messages_logged_unreadable_fields_stop_reason",
        table="worker/messages.json",
        place=("logged", "13", "fields", "stopReason"),
        filled=service_texts.worker_messages_logged_unreadable_fields_stop_reason(stop_reason="{stopReason}"),
    ),
    Row(
        function="worker_messages_logged_limits_unlearned_fields_engine",
        table="worker/messages.json",
        place=("logged", "14", "fields", "engine"),
        filled=service_texts.worker_messages_logged_limits_unlearned_fields_engine(provider="{provider}", model="{model}"),
    ),
    Row(
        function="worker_messages_logged_limits_late_fields_engine",
        table="worker/messages.json",
        place=("logged", "15", "fields", "engine"),
        filled=service_texts.worker_messages_logged_limits_late_fields_engine(provider="{provider}", model="{model}"),
    ),
    Row(
        function="worker_messages_logged_limits_unsent_fields_operation",
        table="worker/messages.json",
        place=("logged", "16", "fields", "operation"),
        filled=service_texts.worker_messages_logged_limits_unsent_fields_operation(operation="{operation}"),
    ),
    Row(
        function="worker_messages_logged_pdf_repaired_fields_attempt",
        table="worker/messages.json",
        place=("logged", "17", "fields", "attempt"),
        filled=service_texts.worker_messages_logged_pdf_repaired_fields_attempt(attempt="{attempt}"),
    ),
    Row(
        function="worker_messages_logged_citations_unmarked_fields_citations",
        table="worker/messages.json",
        place=("logged", "18", "fields", "citations"),
        filled=service_texts.worker_messages_logged_citations_unmarked_fields_citations(citations="{citations}"),
    ),
    Row(
        function="worker_messages_logged_citation_unlanded_fields_cited_resource_id",
        table="worker/messages.json",
        place=("logged", "19", "fields", "citedResourceId"),
        filled=service_texts.worker_messages_logged_citation_unlanded_fields_cited_resource_id(cited_resource_id="{citedResourceId}"),
    ),
    Row(
        function="worker_messages_logged_pdf_text_absent_fields_job_id",
        table="worker/messages.json",
        place=("logged", "20", "fields", "jobId"),
        filled=service_texts.worker_messages_logged_pdf_text_absent_fields_job_id(job_id="{jobId}"),
    ),
    Row(
        function="worker_messages_logged_pdf_text_absent_fields_resource_id",
        table="worker/messages.json",
        place=("logged", "20", "fields", "resourceId"),
        filled=service_texts.worker_messages_logged_pdf_text_absent_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="worker_messages_logged_pdf_text_absent_fields_citations",
        table="worker/messages.json",
        place=("logged", "20", "fields", "citations"),
        filled=service_texts.worker_messages_logged_pdf_text_absent_fields_citations(citations="{citations}"),
    ),
    Row(
        function="worker_messages_logged_citation_unfound_fields_job_id",
        table="worker/messages.json",
        place=("logged", "21", "fields", "jobId"),
        filled=service_texts.worker_messages_logged_citation_unfound_fields_job_id(job_id="{jobId}"),
    ),
    Row(
        function="worker_messages_logged_citation_unfound_fields_resource_id",
        table="worker/messages.json",
        place=("logged", "21", "fields", "resourceId"),
        filled=service_texts.worker_messages_logged_citation_unfound_fields_resource_id(resource_id="{resourceId}"),
    ),
    Row(
        function="worker_messages_logged_citation_unfound_fields_cited_resource_id",
        table="worker/messages.json",
        place=("logged", "21", "fields", "citedResourceId"),
        filled=service_texts.worker_messages_logged_citation_unfound_fields_cited_resource_id(cited_resource_id="{citedResourceId}"),
    ),
    Row(
        function="worker_messages_logged_citation_unfound_fields_landed_page",
        table="worker/messages.json",
        place=("logged", "21", "fields", "landedPage"),
        filled=service_texts.worker_messages_logged_citation_unfound_fields_landed_page(landed_page="{landedPage}"),
    ),
)
"""Each text's function that takes no number."""

NUMBERED: Final = (
    Numbered(
        function="archivist_layout_event_file_name",
        table="archivist/layout.json",
        place=("eventFile", "name"),
        number="123456",
        filled=service_texts.archivist_layout_event_file_name(number=123456),
    ),
)
"""Each text's function that takes a number."""
