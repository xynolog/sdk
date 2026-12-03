type t = Client_core.t

let emit = Client_core.emit

let request client ?timeout_ms operation payload =
  Client_core.request client ?timeout_ms operation payload

let frames client ?(on_unroutable = ignore) receive =
  Client_core.on_frame client (fun event ->
      match Wire_stream.normalized event with
      | Error (Wire_stream.Not_a_frame fault) -> on_unroutable fault
      | event -> receive event)

let reply_channels_for operation =
  [
    Bus_registry.Channel (Bus_registry.result operation);
    Bus_registry.Channel (Bus_registry.failure operation);
  ]

let persisted_event_types =
  List.filter_map
    (fun (Bus_registry.Channel channel) ->
      match Bus_registry.payload channel with
      | Bus_registry.Recorded _ -> Some (Bus_registry.name channel)
      | _ -> None)
    Bus_registry.channels

(* What a typed read of [channel] gives for [carried], one thing its
   transport carried: a frame, its payload as [channel] types it, or the
   refusal of one whose payload is not the channel's; and a frame the
   transport refused, its refusal as it came. A program that reads several
   channels as one stream, in the order they were delivered, reads each frame
   as its channel's with it. Raises [Http_wire.Failed], coded [Error], for
   what names another channel, or none: a typed read of [channel] is never
   given it. *)
let heard (type a) (channel : a Bus_registry.channel) carried :
    (a Bus_registry.decoded Records.Delivered.t, Records.Frame_refusal.t) result
    =
  let named = Bus_registry.name channel in
  (* Who emitted a frame whose payload, as it came, is [source]: the user the
     gateway stamped on it, if it stamped one. *)
  let emitter = function
    | `Assoc members -> (
        match List.assoc_opt "_userId" members with
        | Some (`String user) ->
            Result.to_option (Identifiers.User_id.of_string user)
        | _ -> None)
    | _ -> None
  in
  let elsewhere message =
    raise
      (Http_wire.Failed
         {
           code = Error_codes.Transport.Error;
           status = None;
           message = message ^ " read as one on " ^ named;
           cause = None;
         })
  in
  match carried with
  | Error (Wire_stream.Refused refusal) ->
      if refusal.channel = named then Error refusal
      else elsewhere ("a frame on " ^ refusal.channel)
  | Error (Wire_stream.Not_a_frame _ as refused) ->
      elsewhere (Wire_stream.refusal_message refused ^ ",")
  | Ok (Wire_stream.Frame { route; trace; source; payload; _ }) -> (
      if route.channel <> named then elsewhere ("a frame on " ^ route.channel)
      else
        (* The frame's payload is typed by the frame's own channel, which no
           type equates with [channel]: read again as [channel]'s, the payload
           its channel read is read the same. *)
        match
          Result.bind payload (fun read ->
              Bus_registry.decode_received channel (Bus_registry.encode read))
        with
        | Error fault -> Error (Wire_stream.payload_refused route source fault)
        | Ok payload ->
            Ok
              {
                Records.Delivered.payload;
                correlation_id = route.correlation_id;
                scope = route.scope;
                user_id = emitter source;
                trace;
              })
