(** The bus log (EVENT-BUS.md § Wire format: the bus log): one line for each
    frame the process sends or receives, written to stderr while XYNOLOG_BUS_LOG
    is set, in the form Protocol's [service-telemetry/log-lines.json] [bus]
    states. *)

include module type of struct
  include Bus_log_line
end

val shown : Yojson.Safe.t -> Yojson.Safe.t
(** The payload as a line shows it, each credential withheld. *)

val enabled : bool lazy_t
val active : unit -> bool

val trace_id : string -> string option
(** The trace's id a traceparent carries. *)

val head : Service_telemetry_log_lines.ops_item -> channel:string -> string
(** The table's [line], with the op's text and the channel. *)

val line :
  Service_telemetry_log_lines.ops_item ->
  channel:string ->
  ?scope:string ->
  ?correlation_id:string ->
  ?trace:string ->
  Yojson.Safe.t ->
  string
(** The head, each of the table's [parts] that has a value, and the payload
    shown. *)

val linger_line : channel:string -> string
(** The LINGER line of a frame received on a stream a handoff retired. *)

val write :
  Service_telemetry_log_lines.ops_item ->
  channel:string ->
  ?scope:string ->
  ?correlation_id:string ->
  ?trace:string ->
  Yojson.Safe.t ->
  unit

val write_linger : channel:string -> unit
