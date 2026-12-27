(* What each part of a client sends by and hears by. *)
type t = {
  sw : Eio.Switch.t;
  clock : Clock.t;
  timing : Client_timing.client;
  http : Http_wire.t;
  bus : Subscription.t;
  client_id : string;
  key : unit -> string;
}

(* A payload held to its channel. One the channel refuses was built out of its
   range by its caller. *)
let held channel raw =
  match Bus_registry.decode channel (Yojson.Raw.to_string raw) with
  | Ok payload -> payload
  | Error _ ->
      invalid_arg
        ("a payload of " ^ Bus_registry.name channel ^ " out of its range")

(* What the operation is answered with, and the trace that arrived in. *)
let request t ?(timeout_ms = t.timing.bus_request_timeout_ms) ?trace operation
    payload =
  let correlation_id = t.key () in
  let send () =
    ignore
      (Http_wire.emit t.http ~client_id:t.client_id ~correlation_id ?trace
         (Bus_registry.request operation)
         (Bus_registry.encode payload))
  in
  match
    Subscription.request t.bus ~timeout_ms ~correlation_id operation ~send
  with
  | Ok (Subscription.Result { value; trace }) -> Ok (value, trace)
  | Ok (Subscription.Failure payload) ->
      Error (Request_outcome.of_failure payload)
  | Error error -> Error (Request_outcome.of_error error)
  | exception Http_wire.Failed failure ->
      Error (Request_outcome.of_http failure)

(* A payload read as the record of its schema. *)
let read descriptor of_model payload =
  match Models.read descriptor (Bus_registry.json payload) with
  | Ok model -> Ok (of_model model)
  | Error fault -> Request_outcome.unreadable ~fault (Models.name descriptor)
