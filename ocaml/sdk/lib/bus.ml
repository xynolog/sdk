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

(* Answers [asked], one request of [operation] as [frames] or [heard] read it
   on the operation's request channel, under its correlation id, and under
   none when it carried none. A request delivered as its channel's is handed
   to [handle], and its answer is sent in the trace the request was delivered
   in: what [handle] answers with on the operation's result channel, and the
   [Records.Command_error.t] it fails with on its failure channel as it is.
   An exception [handle] raises is sent there as a CommandError whose message
   is the exception as [Printexc.to_string] says it, and nothing else of it.
   A failure states again, beside the error, each member the operation's
   failure names, as the request states it.

   A refusal is never handed to [handle]. It is answered on the failure
   channel, saying the refused frame's first fault, beside each member the
   failure names as the refused payload states it: when the refusal carries a
   correlation id, and the refused payload states each as the failure allows
   it. Otherwise nobody can be told, and it is not answered. Raises what the
   send raises, [Http_wire.Failed], a refusal's answer included. *)
let answer (type request reply failure) client
    (operation : (request, reply, failure) Bus_registry.operation)
    (asked :
      ( request Bus_registry.decoded Records.Delivered.t,
        Records.Frame_refusal.t )
      result)
    (handle :
      request Bus_registry.decoded Records.Delivered.t ->
      (reply Bus_registry.decoded, Records.Command_error.t) result) =
  let send : type payload.
      ?trace:Records.Trace_carrier.t ->
      ?correlation_id:string ->
      payload Bus_registry.channel ->
      payload Bus_registry.decoded ->
      unit =
   fun ?trace ?correlation_id channel payload ->
    ignore
      (Http_wire.reply (Client_core.http client)
         ~client_id:(Client_core.client_id client)
         ?correlation_id ?trace channel
         (Bus_registry.encode payload))
  in
  let failure = Bus_registry.failure operation in
  (* The failure that says [error], beside each member the failure names as
     [stated], a request's payload, states it: or the failure channel's
     refusal of it, when [stated] does not state each as the failure allows
     it. *)
  let failed stated (error : Records.Command_error.t) =
    let named = Bus_registry.failure_names operation in
    let restated =
      match stated with
      | Some (`Assoc members) ->
          List.filter (fun (member, _) -> List.mem member named) members
      | _ -> []
    in
    Bus_registry.decode failure
      (Yojson.Safe.to_string
         (Yojson.Safe.Util.combine
            (Yojson.Safe.from_string
               (Yojson.Raw.to_string (Records.Command_error.to_json error)))
            (`Assoc restated)))
  in
  match asked with
  | Error refusal -> (
      match refusal.correlation_id with
      | None -> ()
      | Some correlation_id -> (
          match
            failed refusal.payload
              {
                Records.Command_error.code = None;
                message =
                  Wire_stream.refusal_message (Wire_stream.Refused refusal);
                details = None;
              }
          with
          | Ok failure_payload -> send ~correlation_id failure failure_payload
          | Error _ -> ()))
  | Ok delivered -> (
      let answered =
        match handle delivered with
        | answered -> answered
        | exception (Eio.Cancel.Cancelled _ as cancelled) -> raise cancelled
        | exception raised ->
            Error
              {
                Records.Command_error.code = None;
                message = Printexc.to_string raised;
                details = None;
              }
      in
      let sent channel payload =
        send ?trace:delivered.trace ?correlation_id:delivered.correlation_id
          channel payload
      in
      match answered with
      | Ok result -> sent (Bus_registry.result operation) result
      | Error error -> (
          match
            failed
              (Some
                 (Yojson.Safe.from_string
                    (Bus_registry.encode delivered.payload)))
              error
          with
          | Ok failure_payload -> sent failure failure_payload
          | Error _ ->
              invalid_arg
                (Bus_registry.name failure ^ " names what "
                ^ Bus_registry.name (Bus_registry.request operation)
                ^ " does not state")))
