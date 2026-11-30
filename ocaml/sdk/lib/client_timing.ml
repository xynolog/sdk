(* Generated from protocol/specs/src/client/timing.json. Do not edit.
   Regenerate: make generate (codegen/lib/timing/ocaml.ml) *)

let emit_timeout_ms = 30000
let request_retry_pause_ms = 300
let max_reconnect_ms = 60000
let degraded_threshold_ms = 3000
let reconnect_debounce_ms = 100

let refresh_retry =
  {
    Records.Retry_budget.attempts = 4;
    initial_delay_ms = 500;
    max_delay_ms = 4000;
  }

let refresh_before_exp_ms = 300000
let min_refresh_delay_ms = 10000
let device_poll_ms = 5000
let device_slow_down_ms = 5000
let device_poll_floor_ms = 1000
let save_debounce_ms = 50
let max_stored_bytes_count = 2097152
let errors_kept_for_first_reader_count = 100
let job_poll_ms = 1000
let job_poll_timeout_ms = 60000
let generation_stall_floor_ms = 120000
let generation_stall_per_token_ms = 75
let generation_stall_assumed_tokens_count = 500
let delegate_silence_ms = 180000
let job_claim_timeout_ms = 10000
let held_job_stall_ms = 900000
let held_job_stall_check_ms = 60000
let mark_commit_timeout_ms = 60000
let generated_text_asks_count = 8
let anchored_text_reask_ms = 5000
let hover_delay_ms = 150
let search_debounce_ms = 250
let discovery_interval_ms = 5000
let checks_at_once_count = 4

type client = {
  bus_request_timeout_ms : int;
  invalidation_window_ms : int;
  job_silence_ms : int;
  job_status_poll_ms : int;
}

let client_defaults : client =
  {
    bus_request_timeout_ms = 30000;
    invalidation_window_ms = 1000;
    job_silence_ms = 10000;
    job_status_poll_ms = 5000;
  }

type transport = {
  emit_retry : Records.Retry_budget.t;
  http_request_timeout_ms : int;
  stream_open_timeout_ms : int;
  reconnect_ms : int;
  linger_ms : int;
  seen_event_ids_count : int;
  lazy_remove_ms : int;
}

let transport_defaults : transport =
  {
    emit_retry =
      {
        Records.Retry_budget.attempts = 4;
        initial_delay_ms = 1000;
        max_delay_ms = 4000;
      };
    http_request_timeout_ms = 30000;
    stream_open_timeout_ms = 30000;
    reconnect_ms = 5000;
    linger_ms = 1000;
    seen_event_ids_count = 512;
    lazy_remove_ms = 5000;
  }
