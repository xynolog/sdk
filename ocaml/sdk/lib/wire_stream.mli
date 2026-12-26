(** The wire codec boundary for a caller-owned HTTP subscription body. *)

type route = {
  channel : string;
  correlation_id : string option;
  scope : Identifiers.Resource_id.t option;
}

type frame =
  | Frame : {
      id : string option;
      route : route;
      channel : 'a Bus_registry.channel;
      trace : Records.Trace_carrier.t option;
      source : Yojson.Safe.t;
          (** The payload as it came, the gateway's stamps and all, each number
              in it as the float nearest it, as the frame carries it. *)
      payload : ('a Bus_registry.decoded, Bus_registry.decode_error) result;
    }
      -> frame

(** An event BusFrame does not allow, or whose channel is none of the
    registry's: what of its route and payload can be read, as it came. A payload
    holding a number that rounds past the greatest finite double, to an
    infinity, cannot be given as it came: a frame holding one BusFrame does not
    allow, [malformed] at the member that holds it, after any fault of the
    frame's own, and its refusal carries no payload. *)
type refusal =
  | Invalid_frame of {
      id : string option;
      route : route option;
      payload : Yojson.Safe.t option;
      fault : Models.decode_error;
    }
  | Unknown_channel of {
      id : string option;
      route : route;
      payload : Yojson.Safe.t;
    }

val read : Eio.Buf_read.t -> (frame, refusal) result option
(** Read the next bus event. A refused event is consumed, so the same reader can
    be used for the next event. Returns [None] at end of body. *)

type emit_error =
  | Not_emittable
  | Invalid_payload of Bus_registry.decode_error
  | Invalid_envelope of Models.decode_error

val encode_envelope :
  ?scope:Identifiers.Resource_id.t ->
  ?client_id:string ->
  ?correlation_id:string ->
  'a Bus_registry.channel ->
  string ->
  (string, emit_error) result
(** Validate a payload and construct the body for the gateway emit request, on
    any channel of the registry, those whose payload the gateway does not
    validate among them: an operation's reply, which an answer sends.
    [Invalid_payload (Invalid_json _)] for a payload holding a number past every
    finite float, as [1e400], which is no JSON: nothing is sent. *)

val encode_emit :
  ?scope:Identifiers.Resource_id.t ->
  ?client_id:string ->
  ?correlation_id:string ->
  'a Bus_registry.channel ->
  string ->
  (string, emit_error) result
(** {!encode_envelope} for a channel a program emits, one whose payload the
    gateway validates: [Not_emittable] for any other. *)

(** A refused frame: one that names its readers, told to them as its frame
    refusal, or one that names no reader, which is not a frame, by its first
    fault (contract/TRANSPORT-CONTRACT.md § The transport). *)
type refused = Refused of Records.Frame_refusal.t | Not_a_frame of Fault.t

val payload_refused :
  route -> Yojson.Safe.t -> Bus_registry.decode_error -> Records.Frame_refusal.t
(** The refusal of a frame whose payload, [source] as it came, is not its
    channel's: for the payload's first fault. *)

val normalized : (frame, refusal) result -> (frame, refused) result

val refusal_message : refused -> string
(** A refusal in the words Protocol says it in. *)
