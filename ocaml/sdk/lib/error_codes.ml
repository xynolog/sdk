(* Generated from protocol/specs/src/errors/codes.json; do not edit.
   Regenerate: make generate (codegen/lib/error_codes/ocaml.ml) *)

module Bus_request = struct
  type t =
    | Timeout
    | Rejected
    | Closed
    | Not_found
    | Unsubscribed
    | Peer_unavailable
    | Not_registered
    | None_pending

  let code = function
    | Timeout -> "bus.timeout"
    | Rejected -> "bus.rejected"
    | Closed -> "bus.closed"
    | Not_found -> "bus.not-found"
    | Unsubscribed -> "bus.unsubscribed"
    | Peer_unavailable -> "bus.peer-unavailable"
    | Not_registered -> "bus.not-registered"
    | None_pending -> "bus.none-pending"

  let of_code = function
    | "bus.timeout" -> Some Timeout
    | "bus.rejected" -> Some Rejected
    | "bus.closed" -> Some Closed
    | "bus.not-found" -> Some Not_found
    | "bus.unsubscribed" -> Some Unsubscribed
    | "bus.peer-unavailable" -> Some Peer_unavailable
    | "bus.not-registered" -> Some Not_registered
    | "bus.none-pending" -> Some None_pending
    | _ -> None
end

module Transport = struct
  type t =
    | Unauthorized
    | Forbidden
    | Not_found
    | Conflict
    | Bad_request
    | Unprocessable
    | Rate_limited
    | Unavailable
    | Error

  let code = function
    | Unauthorized -> "unauthorized"
    | Forbidden -> "forbidden"
    | Not_found -> "not-found"
    | Conflict -> "conflict"
    | Bad_request -> "bad-request"
    | Unprocessable -> "unprocessable"
    | Rate_limited -> "rate-limited"
    | Unavailable -> "unavailable"
    | Error -> "error"

  let of_code = function
    | "unauthorized" -> Some Unauthorized
    | "forbidden" -> Some Forbidden
    | "not-found" -> Some Not_found
    | "conflict" -> Some Conflict
    | "bad-request" -> Some Bad_request
    | "unprocessable" -> Some Unprocessable
    | "rate-limited" -> Some Rate_limited
    | "unavailable" -> Some Unavailable
    | "error" -> Some Error
    | _ -> None
end

module Job = struct
  type t = Failed | Cancelled

  let code = function Failed -> "job.failed" | Cancelled -> "job.cancelled"

  let of_code = function
    | "job.failed" -> Some Failed
    | "job.cancelled" -> Some Cancelled
    | _ -> None
end

module Session = struct
  type t =
    | Construct_failed
    | Auth_failed
    | Refresh_exhausted
    | Credential_refused
    | Keep_failed
    | Save_refused

  let code = function
    | Construct_failed -> "session.construct-failed"
    | Auth_failed -> "session.auth-failed"
    | Refresh_exhausted -> "session.refresh-exhausted"
    | Credential_refused -> "session.credential-refused"
    | Keep_failed -> "session.keep-failed"
    | Save_refused -> "session.save-refused"

  let of_code = function
    | "session.construct-failed" -> Some Construct_failed
    | "session.auth-failed" -> Some Auth_failed
    | "session.refresh-exhausted" -> Some Refresh_exhausted
    | "session.credential-refused" -> Some Credential_refused
    | "session.keep-failed" -> Some Keep_failed
    | "session.save-refused" -> Some Save_refused
    | _ -> None
end

module Sign_in = struct
  type t =
    | No_issuer
    | Discovery
    | No_pending
    | State
    | Denied
    | Expired
    | Aborted
    | Exchange

  let code = function
    | No_issuer -> "no-issuer"
    | Discovery -> "discovery"
    | No_pending -> "no-pending"
    | State -> "state"
    | Denied -> "denied"
    | Expired -> "expired"
    | Aborted -> "aborted"
    | Exchange -> "exchange"

  let of_code = function
    | "no-issuer" -> Some No_issuer
    | "discovery" -> Some Discovery
    | "no-pending" -> Some No_pending
    | "state" -> Some State
    | "denied" -> Some Denied
    | "expired" -> Some Expired
    | "aborted" -> Some Aborted
    | "exchange" -> Some Exchange
    | _ -> None
end

module Kb_identity = struct
  type t = Unreachable | Not_reported

  let code = function
    | Unreachable -> "unreachable"
    | Not_reported -> "not-reported"

  let of_code = function
    | "unreachable" -> Some Unreachable
    | "not-reported" -> Some Not_reported
    | _ -> None
end

module Span_refusal = struct
  type t =
    | Span_out_of_range
    | Exact_mismatch
    | Prefix_mismatch
    | Suffix_mismatch
    | Nothing_located
    | Exact_not_covered
    | Item_out_of_range

  let code = function
    | Span_out_of_range -> "span-out-of-range"
    | Exact_mismatch -> "exact-mismatch"
    | Prefix_mismatch -> "prefix-mismatch"
    | Suffix_mismatch -> "suffix-mismatch"
    | Nothing_located -> "nothing-located"
    | Exact_not_covered -> "exact-not-covered"
    | Item_out_of_range -> "item-out-of-range"

  let of_code = function
    | "span-out-of-range" -> Some Span_out_of_range
    | "exact-mismatch" -> Some Exact_mismatch
    | "prefix-mismatch" -> Some Prefix_mismatch
    | "suffix-mismatch" -> Some Suffix_mismatch
    | "nothing-located" -> Some Nothing_located
    | "exact-not-covered" -> Some Exact_not_covered
    | "item-out-of-range" -> Some Item_out_of_range
    | _ -> None
end

module Control = struct
  type t =
    | Invalid_params
    | Unsupported_api_version
    | Invalid_request
    | Invalid_service
    | Invalid_value
    | Unknown_setting
    | Unknown_worker
    | Worker_name_taken
    | Target_required
    | Target_ambiguous
    | Root_not_found
    | Root_not_registered
    | Stack_not_recorded
    | Stack_recorded
    | Start_in_progress
    | Runtime_unavailable
    | Runtime_not_running
    | Runtime_not_answering
    | Runtime_not_startable
    | Image_missing
    | Dependency_unavailable
    | Unreachable
    | Instance_in_use
    | Instance_not_found
    | Confirmation_required
    | Unreadable_state
    | Already_signed_in
    | Sign_in_failed
    | Cancelled
    | Failed

  let code = function
    | Invalid_params -> "control.invalid-params"
    | Unsupported_api_version -> "control.unsupported-api-version"
    | Invalid_request -> "control.invalid-request"
    | Invalid_service -> "control.invalid-service"
    | Invalid_value -> "control.invalid-value"
    | Unknown_setting -> "control.unknown-setting"
    | Unknown_worker -> "control.unknown-worker"
    | Worker_name_taken -> "control.worker-name-taken"
    | Target_required -> "control.target-required"
    | Target_ambiguous -> "control.target-ambiguous"
    | Root_not_found -> "control.root-not-found"
    | Root_not_registered -> "control.root-not-registered"
    | Stack_not_recorded -> "control.stack-not-recorded"
    | Stack_recorded -> "control.stack-recorded"
    | Start_in_progress -> "control.start-in-progress"
    | Runtime_unavailable -> "control.runtime-unavailable"
    | Runtime_not_running -> "control.runtime-not-running"
    | Runtime_not_answering -> "control.runtime-not-answering"
    | Runtime_not_startable -> "control.runtime-not-startable"
    | Image_missing -> "control.image-missing"
    | Dependency_unavailable -> "control.dependency-unavailable"
    | Unreachable -> "control.unreachable"
    | Instance_in_use -> "control.instance-in-use"
    | Instance_not_found -> "control.instance-not-found"
    | Confirmation_required -> "control.confirmation-required"
    | Unreadable_state -> "control.unreadable-state"
    | Already_signed_in -> "control.already-signed-in"
    | Sign_in_failed -> "control.sign-in-failed"
    | Cancelled -> "control.cancelled"
    | Failed -> "control.failed"

  let of_code = function
    | "control.invalid-params" -> Some Invalid_params
    | "control.unsupported-api-version" -> Some Unsupported_api_version
    | "control.invalid-request" -> Some Invalid_request
    | "control.invalid-service" -> Some Invalid_service
    | "control.invalid-value" -> Some Invalid_value
    | "control.unknown-setting" -> Some Unknown_setting
    | "control.unknown-worker" -> Some Unknown_worker
    | "control.worker-name-taken" -> Some Worker_name_taken
    | "control.target-required" -> Some Target_required
    | "control.target-ambiguous" -> Some Target_ambiguous
    | "control.root-not-found" -> Some Root_not_found
    | "control.root-not-registered" -> Some Root_not_registered
    | "control.stack-not-recorded" -> Some Stack_not_recorded
    | "control.stack-recorded" -> Some Stack_recorded
    | "control.start-in-progress" -> Some Start_in_progress
    | "control.runtime-unavailable" -> Some Runtime_unavailable
    | "control.runtime-not-running" -> Some Runtime_not_running
    | "control.runtime-not-answering" -> Some Runtime_not_answering
    | "control.runtime-not-startable" -> Some Runtime_not_startable
    | "control.image-missing" -> Some Image_missing
    | "control.dependency-unavailable" -> Some Dependency_unavailable
    | "control.unreachable" -> Some Unreachable
    | "control.instance-in-use" -> Some Instance_in_use
    | "control.instance-not-found" -> Some Instance_not_found
    | "control.confirmation-required" -> Some Confirmation_required
    | "control.unreadable-state" -> Some Unreadable_state
    | "control.already-signed-in" -> Some Already_signed_in
    | "control.sign-in-failed" -> Some Sign_in_failed
    | "control.cancelled" -> Some Cancelled
    | "control.failed" -> Some Failed
    | _ -> None
end

module Delegation_failure_code = struct
  type t =
    [ `Job of Job.t | `Bus_request of Bus_request.t | `Transport of Transport.t ]

  let code : t -> string = function
    | `Job code -> Job.code code
    | `Bus_request code -> Bus_request.code code
    | `Transport code -> Transport.code code

  let of_code : string -> t option =
   fun text ->
    match Job.of_code text with
    | Some code -> Some (`Job code)
    | None -> (
        match Bus_request.of_code text with
        | Some code -> Some (`Bus_request code)
        | None -> (
            match Transport.of_code text with
            | Some code -> Some (`Transport code)
            | None -> None))
end

module Request_failure_code = struct
  type t = [ `Bus_request of Bus_request.t | `Transport of Transport.t ]

  let code : t -> string = function
    | `Bus_request code -> Bus_request.code code
    | `Transport code -> Transport.code code

  let of_code : string -> t option =
   fun text ->
    match Bus_request.of_code text with
    | Some code -> Some (`Bus_request code)
    | None -> (
        match Transport.of_code text with
        | Some code -> Some (`Transport code)
        | None -> None)
end

let limit_refusal_transport_codes =
  [ (429, "refusal-rate", Transport.Unauthorized) ]

module Control_rpc = struct
  let parse_error = -32700
  let invalid_request = -32600
  let method_not_found = -32601
  let invalid_params = -32602
  let internal_error = -32603
  let operation_failed = -32000
end

let control_rpc = function
  | Control.Invalid_params -> Control_rpc.invalid_params
  | Control.Unsupported_api_version -> Control_rpc.invalid_params
  | Control.Invalid_request -> Control_rpc.operation_failed
  | Control.Invalid_service -> Control_rpc.operation_failed
  | Control.Invalid_value -> Control_rpc.operation_failed
  | Control.Unknown_setting -> Control_rpc.operation_failed
  | Control.Unknown_worker -> Control_rpc.operation_failed
  | Control.Worker_name_taken -> Control_rpc.operation_failed
  | Control.Target_required -> Control_rpc.operation_failed
  | Control.Target_ambiguous -> Control_rpc.operation_failed
  | Control.Root_not_found -> Control_rpc.operation_failed
  | Control.Root_not_registered -> Control_rpc.operation_failed
  | Control.Stack_not_recorded -> Control_rpc.operation_failed
  | Control.Stack_recorded -> Control_rpc.operation_failed
  | Control.Start_in_progress -> Control_rpc.operation_failed
  | Control.Runtime_unavailable -> Control_rpc.operation_failed
  | Control.Runtime_not_running -> Control_rpc.operation_failed
  | Control.Runtime_not_answering -> Control_rpc.operation_failed
  | Control.Runtime_not_startable -> Control_rpc.operation_failed
  | Control.Image_missing -> Control_rpc.operation_failed
  | Control.Dependency_unavailable -> Control_rpc.operation_failed
  | Control.Unreachable -> Control_rpc.operation_failed
  | Control.Instance_in_use -> Control_rpc.operation_failed
  | Control.Instance_not_found -> Control_rpc.operation_failed
  | Control.Confirmation_required -> Control_rpc.operation_failed
  | Control.Unreadable_state -> Control_rpc.operation_failed
  | Control.Already_signed_in -> Control_rpc.operation_failed
  | Control.Sign_in_failed -> Control_rpc.operation_failed
  | Control.Cancelled -> Control_rpc.operation_failed
  | Control.Failed -> Control_rpc.operation_failed

let control_retryable = function
  | Control.Invalid_params -> false
  | Control.Unsupported_api_version -> false
  | Control.Invalid_request -> false
  | Control.Invalid_service -> false
  | Control.Invalid_value -> false
  | Control.Unknown_setting -> false
  | Control.Unknown_worker -> false
  | Control.Worker_name_taken -> false
  | Control.Target_required -> false
  | Control.Target_ambiguous -> false
  | Control.Root_not_found -> false
  | Control.Root_not_registered -> false
  | Control.Stack_not_recorded -> true
  | Control.Stack_recorded -> true
  | Control.Start_in_progress -> true
  | Control.Runtime_unavailable -> true
  | Control.Runtime_not_running -> true
  | Control.Runtime_not_answering -> true
  | Control.Runtime_not_startable -> false
  | Control.Image_missing -> true
  | Control.Dependency_unavailable -> true
  | Control.Unreachable -> true
  | Control.Instance_in_use -> false
  | Control.Instance_not_found -> false
  | Control.Confirmation_required -> false
  | Control.Unreadable_state -> true
  | Control.Already_signed_in -> false
  | Control.Sign_in_failed -> true
  | Control.Cancelled -> false
  | Control.Failed -> true

let code_vocabularies : (string * string list) list =
  [
    ( "busRequest",
      [
        "bus.timeout";
        "bus.rejected";
        "bus.closed";
        "bus.not-found";
        "bus.unsubscribed";
        "bus.peer-unavailable";
        "bus.not-registered";
        "bus.none-pending";
      ] );
    ( "transport",
      [
        "unauthorized";
        "forbidden";
        "not-found";
        "conflict";
        "bad-request";
        "unprocessable";
        "rate-limited";
        "unavailable";
        "error";
      ] );
    ("job", [ "job.failed"; "job.cancelled" ]);
    ( "session",
      [
        "session.construct-failed";
        "session.auth-failed";
        "session.refresh-exhausted";
        "session.credential-refused";
        "session.keep-failed";
        "session.save-refused";
      ] );
    ( "signIn",
      [
        "no-issuer";
        "discovery";
        "no-pending";
        "state";
        "denied";
        "expired";
        "aborted";
        "exchange";
      ] );
    ("kbIdentity", [ "unreachable"; "not-reported" ]);
    ( "spanRefusal",
      [
        "span-out-of-range";
        "exact-mismatch";
        "prefix-mismatch";
        "suffix-mismatch";
        "nothing-located";
        "exact-not-covered";
        "item-out-of-range";
      ] );
    ( "control",
      [
        "control.invalid-params";
        "control.unsupported-api-version";
        "control.invalid-request";
        "control.invalid-service";
        "control.invalid-value";
        "control.unknown-setting";
        "control.unknown-worker";
        "control.worker-name-taken";
        "control.target-required";
        "control.target-ambiguous";
        "control.root-not-found";
        "control.root-not-registered";
        "control.stack-not-recorded";
        "control.stack-recorded";
        "control.start-in-progress";
        "control.runtime-unavailable";
        "control.runtime-not-running";
        "control.runtime-not-answering";
        "control.runtime-not-startable";
        "control.image-missing";
        "control.dependency-unavailable";
        "control.unreachable";
        "control.instance-in-use";
        "control.instance-not-found";
        "control.confirmation-required";
        "control.unreadable-state";
        "control.already-signed-in";
        "control.sign-in-failed";
        "control.cancelled";
        "control.failed";
      ] );
  ]
