(* Generated from protocol/specs/src/client/timing.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/client_timing.ml) *)

val emit_timeout_ms : int
val request_retry_pause_ms : int
val max_reconnect_ms : int
val degraded_threshold_ms : int
val reconnect_debounce_ms : int
val refresh_retry : Records.Retry_budget.t
val refresh_before_exp_ms : int
val min_refresh_delay_ms : int
val device_poll_ms : int
val device_slow_down_ms : int
val device_poll_floor_ms : int
val save_debounce_ms : int
val max_stored_bytes_count : int
val errors_kept_for_first_reader_count : int
val job_poll_ms : int
val job_poll_timeout_ms : int
val generation_stall_floor_ms : int
val generation_stall_per_token_ms : int
val generation_stall_assumed_tokens_count : int
val delegate_silence_ms : int
val job_claim_timeout_ms : int
val held_job_stall_ms : int
val held_job_stall_check_ms : int
val mark_commit_timeout_ms : int
val mark_commit_again_ms : int
val generated_text_asks_count : int
val pdf_compile_timeout_ms : int
val inference_timeout_ms : int
val inference_heartbeat_ms : int
val anchored_text_reask_ms : int
val hover_delay_ms : int
val search_debounce_ms : int
val discovery_interval_ms : int
val checks_at_once_count : int
val inference_limits_timeout_ms : int
val inference_schema_timeout_ms : int

type client = {
  bus_request_timeout_ms : int;
  invalidation_window_ms : int;
  job_silence_ms : int;
  job_status_poll_ms : int;
}

val client_defaults : client

type transport = {
  emit_retry : Records.Retry_budget.t;
  http_request_timeout_ms : int;
  stream_open_timeout_ms : int;
  reconnect_ms : int;
  linger_ms : int;
  seen_event_ids_count : int;
  lazy_remove_ms : int;
}

val transport_defaults : transport

type 'holder row =
  | Amount of ('holder -> int -> 'holder)
  | Budget of ('holder -> Records.Retry_budget.t -> 'holder)

val client_rows : (string * client row) list
val transport_rows : (string * transport row) list
val claim_options_rows : (string * Records.Claim_options.t row) list
