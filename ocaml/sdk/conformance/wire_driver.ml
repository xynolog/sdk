open Eio.Std
module B = Xynolog.Bus_registry
module S = Xynolog.Subscription
module Session = Xynolog.Session
module J = Yojson.Safe.Util
module H = Xynolog.Http_wire
module Cache_state = Xynolog.Records.Cache_state
module D = Xynolog.Delegation
module W = Xynolog.Worker
module C = Xynolog.Error_codes
module Line = Xynolog.Records.Conformance_driver_line
module Otel = Opentelemetry

exception Misuse of string

let text value = `String value

let field name input =
  match input with `Null -> `Null | _ -> J.member name input

let string name input = J.to_string (field name input)
let optional read name input = J.to_option read (field name input)

(* The bytes an operation's arguments, or one of its files, give as base64. *)
let given_bytes input =
  match Base64.decode (string "bytes" input) with
  | Ok bytes -> bytes
  | Error (`Msg message) -> raise (Misuse ("invalid bytes: " ^ message))

(* The record [of_json] reads of an operation's arguments. *)
let record of_json input =
  match of_json input with
  | Ok value -> value
  | Error (fault : Xynolog.Fault.t) ->
      raise (Misuse ("invalid argument " ^ fault.member))

let model descriptor value =
  match Xynolog.Models.decode descriptor (Yojson.Safe.to_string value) with
  | Ok value -> value
  | Error _ -> raise (Misuse "invalid argument")

(* What an operation says it does something with, where it says so. *)
let instrument =
  optional
    (fun used ->
      List.map
        (fun thing ->
          Xynolog.Records.Instrument.of_model
            (model Xynolog.Models.instrument thing))
        (J.to_list used))
    "instrument"

let write stdout line =
  Eio.Flow.copy_string (Yojson.Raw.to_string (Line.to_json line) ^ "\n") stdout

let raw value = Yojson.Raw.from_string (Xynolog.Json.write value)

(* A JSON text the gateway or the suite sent, read as the SDK reads one
   ([Xynolog.Json.read]): one that is no JSON raises as Yojson's reader
   raises. *)
let received text =
  match Xynolog.Json.read text with
  | Ok json -> json
  | Error message -> raise (Yojson.Json_error message)

let id_of job = Xynolog.Identifiers.Job_id.to_string (W.job_id job)

(* A held job, run as a worker's code runs it: in a span of its own,
   job:{jobType}, carrying the job's id as job.id, begun in the trace the job
   states, its state among it, where the job is handed over ([begun]), and
   ended, once, by forcing [ended], which lets the job's switch end too. *)
type running = { job : W.held; span : Otel.Span.t; ended : unit Lazy.t }

let begun job ~let_go =
  let stated = W.trace job in
  let opened, finished =
    Otel.Trace_provider.with_thunk_and_finally
      Otel.Trace_provider.default_tracer ~kind:Otel.Span_kind.Span_kind_consumer
      ~attrs:[ ("job.id", `String (id_of job)) ]
      ~parent_ctx:
        (Otel.Span_ctx.of_w3c_trace_context_exn
           (Bytes.of_string stated.traceparent))
      ?trace_state:stated.tracestate
      ("job:" ^ Xynolog.Enums.Job_type.to_string (W.job_type job))
      Fun.id
  in
  {
    job;
    span = opened ();
    ended =
      lazy
        (finished (Ok ());
         let_go ());
  }

(* [made] made as code serving something else makes it: given [continuing],
   a traceparent, in a span of the driver's own, caller, whose parent is that
   trace context, and with [child] in caller's child, callee. *)
let made_in ~continuing ~child made =
  match (continuing, child) with
  | None, false -> made ()
  | None, true -> raise (Misuse "child is a child of the span continuing opens")
  | Some traceparent, _ ->
      Otel.Trace_provider.with_
        ~parent_ctx:
          (Otel.Span_ctx.of_w3c_trace_context_exn (Bytes.of_string traceparent))
        "caller"
        (fun _ ->
          if child then Otel.Trace_provider.with_ "callee" (fun _ -> made ())
          else made ())

(* A live query, and how its value is written as JSON. *)
type observed =
  | Observed : 'v Xynolog.Client.query * ('v -> Yojson.Safe.t) -> observed

let channel name =
  match List.find_opt (fun (B.Channel ch) -> B.name ch = name) B.channels with
  | Some channel -> channel
  | None -> raise (Misuse ("unknown channel " ^ name))

let operation name =
  match
    List.find_opt
      (fun (B.Operation op) -> B.name (B.request op) = name)
      B.operations
  with
  | Some operation -> operation
  | None -> raise (Misuse ("unknown operation " ^ name))

(* [job] as a claimed line reports it: its record, and its description as
   its verb's. *)
let held_job_of job : Xynolog.Records.Conformance_held_job.t =
  let record : Xynolog.Records.Held_job_record.t = W.record job in
  {
    job_id = Xynolog.Identifiers.Job_id.to_string record.job_id;
    job_type = record.job_type;
    resource_id = Xynolog.Identifiers.Resource_id.to_string record.resource_id;
    params = Xynolog.Records.Job_params.of_model record.params;
    attempt = record.attempt;
    completed_units = record.completed_units;
    unit_cursors =
      List.map
        (fun (unit, cursor) ->
          (unit, Xynolog.Records.Unit_cursor.of_model cursor))
        record.unit_cursors;
    retry_count = record.retry_count;
    max_retries = record.max_retries;
    description =
      (match W.description job with
      | W.Mark params ->
          Xynolog.Records.Conformance_held_job_description.MarkJobParams params
      | W.Yield params ->
          Xynolog.Records.Conformance_held_job_description.YieldJobParams params);
  }

let resource_of_name value =
  match Xynolog.Identifiers.Resource_id.of_string value with
  | Ok value -> value
  | Error _ -> raise (Misuse "invalid resource ID")

(* The id of a [name] an operation's arguments, or a live query, state. *)
let named of_string name input =
  match of_string (string name input) with
  | Ok value -> value
  | Error _ -> raise (Misuse ("invalid " ^ name ^ " ID"))

let conversation_in =
  named Xynolog.Identifiers.Conversation_id.of_string "conversation"

let run_in = named Xynolog.Identifiers.Run_id.of_string "run"
let state = Xynolog.Enums.Connection_state.to_string

let http_status =
  Option.map (fun status -> Xynolog.Records.Http_status.Http_status status)

let error ?status code : Xynolog.Records.Conformance_failure.t =
  {
    code = Some code;
    status = http_status status;
    failure_class = None;
    detail = code;
  }

let request_failed (failure : Xynolog.Request_failure.t) :
    Xynolog.Records.Conformance_failure.t =
  {
    code = Some (C.Request_failure_code.code failure.code);
    status = http_status failure.status;
    failure_class = None;
    detail = failure.message;
  }

let uuid env =
  let bytes = Cstruct.create 16 in
  Eio.Flow.read_exact (Eio.Stdenv.secure_random env) bytes;
  Cstruct.set_uint8 bytes 6 (Cstruct.get_uint8 bytes 6 land 15 lor 64);
  Cstruct.set_uint8 bytes 8 (Cstruct.get_uint8 bytes 8 land 63 lor 128);
  let hex first last =
    List.init (last - first) (fun offset ->
        Printf.sprintf "%02x" (Cstruct.get_uint8 bytes (first + offset)))
    |> String.concat ""
  in
  String.concat "-" [ hex 0 4; hex 4 6; hex 6 8; hex 8 10; hex 10 16 ]

let body_text body = Eio.Buf_read.(take_all (of_flow ~max_size:1_048_576 body))

type client = {
  subscription : S.t;
  session : Session.t;
  client_id : string;
  http : H.t;
  clock : Xynolog.Clock.t;
  request_timeout_ms : int;
}

type mode = Wire | Worker | Live

(* A case's timing, each row read into what holds it. *)
type timing = {
  client : Xynolog.Client_timing.client;
  transport : Xynolog.Client_timing.transport;
  claims : Xynolog.Records.Claim_options.t;
}

let retry_budget value =
  match
    Xynolog.Models.decode Xynolog.Models.retry_budget
      (Yojson.Safe.to_string value)
  with
  | Ok budget -> Xynolog.Records.Retry_budget.of_model budget
  | Error _ -> raise (Misuse "invalid retry budget")

(* Every mode holds the transport's rows, a worker and a live driver the
   client's, and a worker the members of ClaimOptions
   (conformance/worker/README.md, conformance/sdk/README.md): a name the mode
   does not hold is misuse. *)
let read_timing mode settings =
  let rows =
    match settings with
    | `Null -> []
    | `Assoc rows -> rows
    | _ -> raise (Misuse "timing is not an object")
  in
  let module T = Xynolog.Client_timing in
  let held = ref [] in
  let setting holds table holder =
    if not holds then holder
    else (
      held := List.map fst table @ !held;
      List.fold_left
        (fun holder (name, value) ->
          match List.assoc_opt name table with
          | None -> holder
          | Some (T.Amount set) -> set holder (J.to_int value)
          | Some (T.Budget set) -> set holder (retry_budget value))
        holder rows)
  in
  let timing =
    {
      client = setting (mode <> Wire) T.client_rows T.client_defaults;
      transport = setting true T.transport_rows T.transport_defaults;
      claims =
        setting (mode = Worker) T.claim_options_rows
          {
            Xynolog.Records.Claim_options.job_claim_timeout_ms = None;
            held_job_stall_ms = None;
            held_job_stall_check_ms = None;
            mark_commit_timeout_ms = None;
            mark_commit_again_ms = None;
          };
    }
  in
  match List.find_opt (fun (name, _) -> not (List.mem name !held)) rows with
  | Some (name, _) -> raise (Misuse ("unknown timing " ^ name))
  | None -> timing

let query_key value =
  let name = string "query" value in
  let resource = optional J.to_string "resource" value in
  let argument =
    match name with
    | "resources" -> Some (Yojson.Safe.to_string (`Assoc []))
    | "matchedResources" ->
        Some
          (Yojson.Safe.to_string (`Assoc [ ("search", field "search" value) ]))
    | "referencedBy" -> optional Yojson.Safe.to_string "filters" value
    | _ -> optional J.to_string "annotation" value
  in
  (name, resource, argument)

(* The files upload-held writes, by the name each is given, are in a directory
   of the driver's own, removed once all it ran has ended. *)
let run mode env =
  let held_directory =
    Eio.Path.(Eio.Stdenv.fs env / Filename.temp_dir "xynolog-wire-driver" "")
  in
  Fun.protect ~finally:(fun () ->
      Eio.Path.rmtree ~missing_ok:true held_directory)
  @@ fun () ->
  Switch.run @@ fun sw ->
  let output = Eio.Stdenv.stdout env in
  let input = Eio.Buf_read.of_flow ~max_size:1_048_576 (Eio.Stdenv.stdin env) in
  let lock = Eio.Mutex.create () in
  let output_json value =
    Eio.Mutex.use_rw ~protect:true lock (fun () -> write output value)
  in
  let telemetry, flush_telemetry =
    match Sys.getenv_opt "OTEL_EXPORTER_OTLP_ENDPOINT" with
    | None -> (None, fun () -> ())
    | Some endpoint ->
        let http = Cohttp_eio.Client.make ~https:None (Eio.Stdenv.net env) in
        let post path payload =
          Switch.run @@ fun sw ->
          let uri = Uri.with_path (Uri.of_string endpoint) path in
          let headers =
            Cohttp.Header.init_with "content-type" "application/json"
          in
          let _, body =
            Cohttp_eio.Client.post http ~sw ~headers
              ~body:(Cohttp_eio.Body.of_string payload)
              uri
          in
          ignore (body_text body)
        in
        let sink, flush =
          Otlp.make
            ~id:(fun () ->
              String.concat "" (String.split_on_char '-' (uuid env)))
            ~post
        in
        (Some sink, flush)
  in
  let client = ref None in
  (* What a client given [persist] keeps, across the close and the open that
     follows, as a storage keeps it across a reload: for the one person every
     SDK's driver keeps for, on a knowledge base the drivers call
     conformance. *)
  let persisted = Hashtbl.create 8 in
  let kept_for =
    {
      Xynolog.Storage_persister.storage =
        Xynolog.Storage.make
          ~get:(Hashtbl.find_opt persisted)
          ~update:(fun key change ->
            match change (Hashtbl.find_opt persisted key) with
            | Some value -> Hashtbl.replace persisted key value
            | None -> Hashtbl.remove persisted key)
          ();
      kb_id = "conformance";
      person_key =
        Xynolog.Storage_persister.person_key
          "did:web:conformance.example:users:driver";
    }
  in
  let persist = ref false in
  let live = ref None in
  let observers = Hashtbl.create 8 in
  (* The worker, from the first claim on: a later client is given it too. And
     the job it holds, until an operation ends its attempt. *)
  let worker = ref None in
  let held = ref None in
  let worker_facade = ref None in
  let claims = ref None in
  let claiming = ref None in
  let stopping = ref false in
  let listens = Hashtbl.create 8 in
  let holds = Hashtbl.create 8 in
  let delegates = Hashtbl.create 4 in
  let active = Hashtbl.create 8 in
  let get_client () =
    match !client with
    | Some value -> value
    | None -> raise (Misuse "open first")
  in
  let report_frame = function
    | Ok (Xynolog.Wire_stream.Frame { route; source; payload = Ok _; trace; _ })
      when Hashtbl.mem listens route.channel ->
        output_json
          (Line.Frame
             {
               frame =
                 {
                   channel = route.channel;
                   payload =
                     Xynolog.Types.Present
                       (Yojson.Raw.from_string
                          (Yojson.Safe.to_string
                             (Xynolog.Wire_stream.untraced source)));
                   correlation_id = route.correlation_id;
                   scope =
                     Option.map Xynolog.Identifiers.Resource_id.to_string
                       route.scope;
                   trace;
                 };
             })
    | Error (Xynolog.Wire_stream.Invalid_frame { route = None; _ }) ->
        output_json
          (Line.ErrorStream { error = error C.Transport.(code Error) })
    | Ok _ | Error (Invalid_frame _ | Unknown_channel _) -> ()
  in
  let on_event = report_frame in
  let close_client () =
    stopping := true;
    Option.iter Xynolog.Client.close !live;
    live := None;
    Hashtbl.to_seq_keys delegates
    |> List.of_seq
    |> List.iter (fun key ->
        Option.iter (fun finish -> finish ()) (Hashtbl.find_opt observers key));
    Hashtbl.clear observers;
    Option.iter Xynolog.Client.close !worker_facade;
    worker_facade := None;
    claims := None;
    Option.iter
      (fun client ->
        S.close client.subscription;
        Session.close client.session;
        S.await_closed client.subscription;
        Session.await_closed client.session)
      !client;
    client := None
  in
  (* A worker's client that was open is closed first, as that of a worker whose
     token is gone: its claims go with it, and the worker, with the job it
     holds, does not. *)
  let open_client input =
    if Option.is_some !client then
      if mode = Worker then close_client ()
      else raise (Misuse "close the client before reopening");
    stopping := false;
    persist := field "persist" input = `Bool true;
    let gateway = string "baseUrl" input in
    let base = Uri.of_string gateway in
    if Uri.scheme base <> Some "http" then
      raise (Misuse "the wire driver expects the harness HTTP proxy");
    let net = Eio.Stdenv.net env in
    let http = Cohttp_eio.Client.make ~https:None net in
    (* cohttp-eio sends a body with the Content-Length its headers carry,
       and chunked when they carry none. It copies the body into its write
       buffer without waiting for the socket. *)
    let call ~sw ~meth ~path ~query ~headers ~body =
      let headers = Cohttp.Header.of_list headers in
      let response, body =
        try
          Cohttp_eio.Client.call http ~sw ~headers ~body
            (Cohttp.Code.method_of_string meth)
            (Uri.with_query' (Uri.with_path base path) query)
        with Failure message when message = "connection closed by peer" ->
          raise End_of_file
      in
      ( Cohttp.Code.code_of_status (Cohttp.Response.status response),
        Cohttp.Header.to_list (Cohttp.Response.headers response),
        (body :> Eio.Flow.source_ty Eio.Resource.t) )
    in
    let timing = read_timing mode (field "timing" input) in
    let renewals =
      ref
        (Option.value
           (optional
              (fun value -> J.to_list value |> List.map J.to_string)
              "renewals" input)
           ~default:[])
    in
    let clock =
      Xynolog.Clock.make
        ~monotonic:(Eio.Stdenv.mono_clock env)
        ~wall:(Eio.Stdenv.clock env)
        ~jitter:(Random.State.make_self_init ())
    in
    let session =
      Session.start ~timing:Xynolog.Client_timing.transport_defaults ~sw ~clock
        ~initial_token:(optional J.to_string "token" input)
        ~renew:(fun ~holding:_ ->
          match !renewals with
          | [] -> Session.Refused
          | bearer :: rest ->
              renewals := rest;
              Session.Renewed bearer)
        ()
    in
    let on_error (failure : H.failure) =
      output_json
        (Line.ErrorStream
           {
             error =
               error ?status:failure.status (C.Transport.code failure.code);
           })
    in
    let client_id = uuid env in
    let global =
      match mode with
      | Worker ->
          if field "commits" input = `Bool true then
            Xynolog.Claims.job_claim_channels
            @ Xynolog.Claims.job_commit_channels
          else Xynolog.Claims.job_claim_channels
      | Live -> B.bridged_channels
      | Wire ->
          field "channels" input |> J.to_list
          |> List.map (fun value -> channel (J.to_string value))
    in
    let key () = uuid env in
    let http, subscription =
      match mode with
      | Worker | Live ->
          let facade =
            Xynolog.Client.connect ~client_timing:timing.client
              ~transport_timing:timing.transport ?telemetry
              ?persistence:(if !persist then Some kept_for else None)
              ~sw ~clock ~session ~client_id ~key ~gateway ~call ~global
              ~on_event ()
          in
          let _release =
            Xynolog.Client.errors facade
              ~on_value:(function
                | Xynolog.Client.Transport_failure failure -> on_error failure
                | Xynolog.Client.Own { code; _ } ->
                    output_json
                      (Line.ErrorStream { error = error (C.Session.code code) }))
              ~on_close:ignore
          in
          if mode = Worker then worker_facade := Some facade
          else live := Some facade;
          (Xynolog.Client.http facade, Xynolog.Client.subscription facade)
      | Wire ->
          let http =
            H.make ?telemetry ~clock ~session ~timing:timing.transport ~key
              ~on_error ~gateway ~call ()
          in
          let connect =
            S.authenticated
              ~credential:(fun () -> Session.credential session)
              ~renew:(Session.refresh_refused session)
              ~on_refused:(fun status ->
                on_error
                  {
                    code = Xynolog.Error_codes.Transport.Unauthorized;
                    status = Some status;
                    message = "The gateway refused the stream's credential";
                    cause = None;
                  })
              (H.subscribe http)
          in
          let subscription =
            S.start ?telemetry ~timing:timing.transport ~sw ~clock ~client_id
              ~global ~scopes:[] ~connect ~on_event ()
          in
          (http, subscription)
    in
    client :=
      Some
        {
          subscription;
          session;
          client_id;
          http;
          clock;
          request_timeout_ms = timing.client.bus_request_timeout_ms;
        };
    claiming := Some timing.claims;
    Fiber.fork_daemon ~sw (fun () ->
        let rec report previous =
          let current = S.await_state_change subscription ~from:previous in
          output_json (Line.State { state = state current });
          if current <> Xynolog.Enums.Connection_state.Closed then
            report current
        in
        report Xynolog.Enums.Connection_state.Initial;
        `Stop_daemon)
  in
  let emit client ?scope ?correlation_id channel payload =
    H.emit client.http ~client_id:client.client_id ?scope ?correlation_id
      channel
      (Xynolog.Json.write payload)
    |> received
  in
  let facade () =
    match !live with
    | Some facade -> facade
    | None -> raise (Misuse "open first")
  in
  let live_query value =
    let client = facade () in
    let module Browse = Xynolog.Client.Browse in
    let module R = Xynolog.Records in
    let name, resource, argument = query_key value in
    let resource () = resource_of_name (Option.get resource) in
    let argued descriptor = model descriptor (received (Option.get argument)) in
    let written to_json value =
      Yojson.Safe.from_string (Yojson.Raw.to_string (to_json value))
    in
    let each to_json values = `List (List.map (written to_json) values) in
    match name with
    | "resource" ->
        Observed
          ( Browse.resource client (resource ()),
            written R.Resource_descriptor.to_json )
    | "annotations" ->
        Observed
          (Browse.annotations client (resource ()), each R.Annotation.to_json)
    | "annotation" ->
        let annotation =
          Result.get_ok
            (Xynolog.Identifiers.Annotation_id.of_string (Option.get argument))
        in
        Observed
          ( Browse.annotation client (resource ()) annotation,
            written R.Annotation.to_json )
    | "events" ->
        Observed
          (Browse.events client (resource ()), each R.Attributed_event.to_json)
    | "referencedBy" ->
        Observed
          ( Xynolog.Client.Gather.referenced_by client
              ?filters:
                (Option.map
                   (fun filters ->
                     record R.Referenced_by_filters.of_json (received filters))
                   argument)
              (resource ()),
            written R.Get_referenced_by_response.to_json )
    | "conversations" ->
        Observed
          ( Browse.conversations client
              ?filters:
                (optional
                   (fun filters ->
                     R.Browse_conversations_request.of_model
                       (model Xynolog.Models.browse_conversations_request
                          filters))
                   "filters" value)
              (),
            written R.List_conversations_response.to_json )
    | "conversation" ->
        Observed
          ( Browse.conversation client (conversation_in value),
            written R.Conversation.to_json )
    | "conversationRun" ->
        Observed
          ( Browse.conversation_run client (conversation_in value) (run_in value),
            written R.Conversation_run_detail.to_json )
    | "entityTypes" ->
        Observed
          ( Browse.entity_types client,
            fun types -> `List (List.map (fun tag -> `String tag) types) )
    | "tagSchemas" ->
        Observed (Browse.tag_schemas client, each R.Tag_schema.to_json)
    | "engines" ->
        Observed (Browse.engines client, R.Engines_with_limits.to_json)
    | "resources" ->
        Observed
          ( Browse.resources client
              ~filters:
                (R.Browse_resources_request.of_model
                   (argued Xynolog.Models.browse_resources_request))
              (),
            written R.List_resources_response.to_json )
    | "matchedResources" ->
        let request =
          R.Match_resources_request.of_model
            (argued Xynolog.Models.match_resources_request)
        in
        Observed
          ( Xynolog.Client.Match.resources client
              ~filters:
                {
                  archived = request.archived;
                  entity_type = request.entity_type;
                  offset = request.offset;
                  limit = request.limit;
                }
              request.search,
            written R.Match_resources_response.to_json )
    | _ -> raise (Misuse "unknown live query")
  in
  let written_state write : _ -> Yojson.Safe.t Cache_state.t = function
    | Cache_state.Pending -> Pending
    | Cache_state.Ready { value } -> Ready { value = write value }
    | Cache_state.Failed _ as failed -> failed
  in
  let emission_state :
      _ -> Xynolog.Records.Conformance_driver_line_emission_emission_state.t =
    function
    | Cache_state.Pending -> Pending { status = Pending }
    | Cache_state.Ready { value } -> Ready { status = Ready; value = raw value }
    | Cache_state.Failed { error = failure } ->
        Failed { status = Failed; error = request_failed failure }
  in
  let delegate ~verb input =
    let client = facade () in
    let observer = string "observer" input in
    if Hashtbl.mem observers observer then raise (Misuse "duplicate observer");
    let output state =
      output_json (Line.Emission { emission = { observer; state } })
    in
    let on_report job =
      output
        (emission_state
           (Cache_state.Ready
              {
                value =
                  Yojson.Safe.from_string
                    (Yojson.Raw.to_string (Xynolog.Records.Job.to_json job));
              }))
    in
    let on_failure (failure : D.failure) =
      output
        (Failed
           {
             status = Failed;
             error =
               {
                 code = Some (C.Delegation_failure_code.code failure.code);
                 status = None;
                 failure_class = failure.failure_class;
                 detail = C.Delegation_failure_code.code failure.code;
               };
           })
    in
    let on_close () =
      Hashtbl.remove delegates observer;
      Hashtbl.remove observers observer;
      output_json (Line.Completed { completed = observer })
    in
    let params descriptor of_model =
      match
        Xynolog.Models.decode descriptor
          (Yojson.Safe.to_string (field "params" input))
      with
      | Ok value -> of_model value
      | Error _ -> raise (Misuse "invalid delegation parameters")
    in
    let module R = Xynolog.Records in
    let release =
      if verb = "mark" then
        Xynolog.Client.Mark.delegate client
          (resource_of_name (string "resource" input))
          (params Xynolog.Models.mark_job_params R.Mark_job_params.of_model)
          ~on_report ~on_failure ~on_close ()
      else
        Xynolog.Client.Yield.delegate client
          (params Xynolog.Models.generation_job_params
             R.Generation_job_params.of_model)
          ~on_report ~on_failure ~on_close ()
    in
    Hashtbl.replace delegates observer release;
    Hashtbl.replace observers observer release
  in
  let get_worker () =
    match !worker with
    | Some worker -> worker
    | None -> raise (Misuse "no worker was made")
  in
  let limits =
    optional
      (fun limits ->
        Xynolog.Records.Inference_limits.of_model
          (model Xynolog.Models.inference_limits limits))
      "limits"
  in
  let start_claims input =
    if Option.is_some !claims then raise (Misuse "claims already started");
    let facade =
      match !worker_facade with
      | Some facade -> facade
      | None -> raise (Misuse "open first")
    in
    Option.iter
      (fun accepts ->
        worker :=
          Some
            (W.make
               ?engine:
                 (optional
                    (fun engine ->
                      Xynolog.Records.Engine.of_model
                        (model Xynolog.Models.engine engine))
                    "engine" input)
               ?limits:(limits input)
               (List.map
                  (fun filter ->
                    Xynolog.Records.Job_filter.of_model
                      (model Xynolog.Models.job_filter filter))
                  accepts)))
      (optional J.to_list "accepts" input);
    let stream =
      Xynolog.Client.Job.claim facade ?options:!claiming (get_worker ())
    in
    let on_refused (refusal : Xynolog.Records.Claim_refusal.t) =
      output_json
        (Line.Refused
           {
             refused =
               {
                 code = Option.map C.Bus_request.code refusal.code;
                 status = None;
                 failure_class = None;
                 detail = refusal.message;
               };
           })
    in
    let on_stalled (stall : Xynolog.Records.Held_job_stall.t) =
      output_json
        (Line.Stalled
           { stalled = Xynolog.Identifiers.Job_id.to_string stall.job_id })
    in
    let _release =
      Xynolog.Claims.refused stream ~on_value:on_refused ~on_close:ignore
    in
    let _release =
      Xynolog.Claims.stalled stream ~on_value:on_stalled ~on_close:ignore
    in
    claims := Some stream;
    (* Each job is on a switch of its own, which lasts until an operation has
       ended its attempt. *)
    let run_next () =
      Switch.run @@ fun job_switch ->
      match Xynolog.Claims.next ~sw:job_switch stream with
      | None -> false
      | Some job ->
          let ended, let_go = Promise.create () in
          held := Some (begun job ~let_go:(Promise.resolve let_go));
          output_json (Line.Claimed { claimed = held_job_of job });
          let _release =
            Xynolog.State_value.observe (W.cancelled job)
              ~on_value:(fun cancelled ->
                if cancelled then
                  output_json (Line.Signalled { signalled = id_of job }))
              ~on_close:ignore
          in
          Promise.await ended;
          true
    in
    let rec consume () = if run_next () then consume () in
    Fiber.fork ~sw consume
  in
  let held_job () =
    match !held with
    | Some running -> running
    | None -> raise (Misuse "no held job")
  in
  (* An operation given [continuing] is run as the worker's code serving
     something else runs it: in a span of its own, [elsewhere], in that trace,
     and not in the job's. Any other is run in the job's span. *)
  let elsewhere input =
    Option.map
      (fun traceparent action ->
        Xynolog.Telemetry.around
          ~trace:
            { Xynolog.Records.Trace_carrier.traceparent; tracestate = None }
          telemetry ~clock:(get_client ()).clock
          ("elsewhere", Xynolog.Telemetry.Consumer)
          [] action)
      (optional J.to_string "continuing" input)
  in
  let working_on running input action =
    match elsewhere input with
    | Some within -> within (fun () -> action running.job)
    | None ->
        Otel.Ambient_span.with_ambient running.span (fun () ->
            action running.job)
  in
  (* What the queue answers to the end of the attempt. Ending it ends the job's
     span, however it went. *)
  let settle id input action =
    let running = held_job () in
    held := None;
    match
      Fun.protect
        ~finally:(fun () -> Lazy.force running.ended)
        (fun () -> working_on running input action)
    with
    | Ok reply -> Line.Ok { id; ok = Xynolog.Records.Job_reply.to_json reply }
    | Error failure -> Line.Failed { id; error = request_failed failure }
  in
  let working id input action =
    match working_on (held_job ()) input action with
    | Ok () -> Line.Ok { id; ok = raw `Null }
    | Error failure -> Line.Failed { id; error = request_failed failure }
  in
  let held_files = Hashtbl.create 1 in
  let write_held path bytes =
    Eio.Path.save ~create:(`Or_truncate 0o600) path bytes
  in
  let hold name bytes =
    let path = Eio.Path.(held_directory / name) in
    write_held path bytes;
    Hashtbl.replace held_files name path;
    path
  in
  let perform id input =
    let ok value = Line.Ok { id; ok = raw value } in
    let failed error = Line.Failed { id; error } in
    let done_ = ok `Null in
    let added write = function
      | Ok value -> ok (`Assoc [ ("value", write value) ])
      | Error failure -> failed (request_failed failure)
    in
    match string "op" input with
    | "open" ->
        open_client input;
        done_
    | "close" ->
        Option.iter Xynolog.Claims.stop !claims;
        close_client ();
        flush_telemetry ();
        done_
    | "sync" -> done_
    | "claim" when mode = Worker ->
        start_claims input;
        done_
    | "limits" when mode = Worker -> (
        match limits input with
        | None -> raise (Misuse "limits must be an object")
        | Some limits ->
            W.set_limits (get_worker ()) limits;
            done_)
    | "vitals" when mode = Worker -> (
        match !claims with
        | Some claims ->
            ok
              (Xynolog.Records.Worker_vitals.to_json
                 (Xynolog.Claims.vitals claims))
        | None -> raise (Misuse "no claims"))
    | "progress" when mode = Worker ->
        let progress =
          Xynolog.Records.Job_progress.of_model
            (model Xynolog.Models.job_progress
               (`Assoc
                  (List.filter
                     (fun (name, _) -> name = "percentage" || name = "message")
                     (J.to_assoc input))))
        in
        working id input (fun job -> W.progress job progress)
    | "checkpoint" when mode = Worker ->
        let checkpoint = record Xynolog.Records.Job_checkpoint.of_json input in
        working id input (fun job -> W.checkpoint job checkpoint)
    | "commit" when mode = Worker ->
        let resource = resource_of_name (string "resourceId" input) in
        let annotations =
          List.map
            (fun annotation ->
              Xynolog.Records.Annotation.of_model
                (model Xynolog.Models.annotation annotation))
            (J.to_list (field "annotations" input))
        in
        let instrument = instrument input in
        working id input (fun job ->
            W.commit job ?instrument resource annotations)
    | "complete" when mode = Worker ->
        let result = field "result" input in
        let instrument = instrument input in
        settle id input (fun job ->
            match W.job_type job with
            | Mark ->
                W.Mark.complete job ?instrument
                  (Xynolog.Records.Mark_job_result.of_model
                     (model Xynolog.Models.mark_job_result result))
            | Yield ->
                W.Yield.complete job ?instrument
                  (Xynolog.Records.Yield_job_result.of_model
                     (model Xynolog.Models.yield_job_result result)))
    | "release" when mode = Worker ->
        let reached = record Xynolog.Records.Job_reached.of_json input in
        let instrument = instrument input in
        settle id input (fun job -> W.release job ~reached ?instrument)
    | "fail" when mode = Worker ->
        let failure = record Xynolog.Records.Job_failure.of_json input in
        let instrument = instrument input in
        settle id input (fun job ->
            W.fail job ~failure ?instrument ~error:(string "error" input))
    | "delete" when mode = Live -> (
        let annotation =
          match
            Xynolog.Identifiers.Annotation_id.of_string
              (string "annotation" input)
          with
          | Ok value -> value
          | Error _ -> raise (Misuse "invalid annotation ID")
        in
        match
          Xynolog.Client.Mark.delete (facade ())
            (resource_of_name (string "resource" input))
            annotation
        with
        | Ok _ -> done_
        | Error failure -> failed (request_failed failure))
    | "anchoredText" when mode = Live ->
        added
          (fun answer ->
            Yojson.Safe.from_string
              (Yojson.Raw.to_string
                 (Xynolog.Records.Anchored_text_answer.to_json answer)))
          (Xynolog.Client.Browse.resource_anchored_text (facade ())
             (resource_of_name (string "resource" input)))
    | "addEntityType" when mode = Live ->
        added
          (fun changed -> `Bool changed)
          (Xynolog.Client.Frame.add_entity_type (facade ())
             (string "type" input))
    | "addEntityTypes" when mode = Live ->
        added
          (fun types -> `List (List.map (fun tag -> `String tag) types))
          (Xynolog.Client.Frame.add_entity_types (facade ())
             (List.map J.to_string (J.to_list (field "types" input))))
    | "addTagSchema" when mode = Live ->
        let schema =
          match
            Xynolog.Models.decode Xynolog.Models.tag_schema
              (Yojson.Safe.to_string (field "schema" input))
          with
          | Ok schema -> Xynolog.Records.Tag_schema.of_model schema
          | Error _ -> raise (Misuse "invalid tag schema")
        in
        added
          (fun changed -> `Bool changed)
          (Xynolog.Client.Frame.add_tag_schema (facade ()) schema)
    | "markDelegate" when mode = Live ->
        delegate ~verb:"mark" input;
        done_
    | "yieldDelegate" when mode = Live ->
        delegate ~verb:"yield" input;
        done_
    | "observe" when mode = Live && !stopping ->
        output_json (Line.Completed { completed = string "observer" input });
        done_
    | "observe" when mode = Live ->
        let observer = string "observer" input in
        if Hashtbl.mem observers observer then
          raise (Misuse "duplicate observer");
        let (Observed (query, write)) = live_query (field "query" input) in
        let release =
          Xynolog.Client.observe query
            ~on_state:(fun state ->
              output_json
                (Line.Emission
                   {
                     emission =
                       {
                         observer;
                         state = emission_state (written_state write state);
                       };
                   }))
            ~on_close:(fun () ->
              output_json (Line.Completed { completed = observer }))
        in
        Hashtbl.add observers observer release;
        done_
    | "unobserve" when mode = Live ->
        let observer = string "observer" input in
        Option.iter
          (fun release -> release ())
          (Hashtbl.find_opt observers observer);
        Hashtbl.remove observers observer;
        done_
    | "fresh" when mode = Live && !stopping ->
        failed (error C.Bus_request.(code Closed))
    | "fresh" when mode = Live -> (
        let (Observed (query, write)) = live_query (field "query" input) in
        match Xynolog.Client.fresh query with
        | Ok value -> ok (`Assoc [ ("value", write value) ])
        | Error failure -> failed (request_failed failure))
    | "invalidate" when mode = Live ->
        let (Observed (query, _)) = live_query (field "query" input) in
        Xynolog.Client.invalidate query;
        done_
    | "listen" ->
        Hashtbl.replace listens (string "channel" input) ();
        done_
    | "set-token" ->
        Session.replace (get_client ()).session
          (optional J.to_string "token" input);
        done_
    | "subscribe-resource" ->
        let name = string "resource" input in
        let release =
          S.hold_scope (get_client ()).subscription
            { resource = resource_of_name name; channels = B.scoped_channels }
        in
        Hashtbl.replace holds name
          (release :: Option.value (Hashtbl.find_opt holds name) ~default:[]);
        done_
    | "release-resource" ->
        let name = string "resource" input in
        (match Hashtbl.find_opt holds name with
        | Some (release :: rest) ->
            release ();
            Hashtbl.replace holds name rest
        | _ -> ());
        done_
    | "emit" ->
        let (B.Channel channel) = channel (string "channel" input) in
        made_in
          ~continuing:(optional J.to_string "continuing" input)
          ~child:
            (Option.value (optional J.to_bool "child" input) ~default:false)
        @@ fun () ->
        ok
          (emit (get_client ())
             ?scope:
               (optional
                  (fun value -> resource_of_name (J.to_string value))
                  "scope" input)
             ?correlation_id:(optional J.to_string "correlationId" input)
             channel (field "payload" input))
    | "request" when !stopping -> failed (error C.Bus_request.(code Closed))
    | "request" -> (
        let (B.Operation operation) = operation (string "operation" input) in
        let client = get_client () in
        let correlation_id = uuid env in
        let send () =
          ignore
            (emit client ~correlation_id (B.request operation)
               (field "payload" input))
        in
        match
          S.request client.subscription
            ~timeout_ms:
              (Option.value
                 (optional J.to_int "timeoutMs" input)
                 ~default:client.request_timeout_ms)
            ~correlation_id operation ~send
          |> Xynolog.Request_outcome.of_reply
        with
        | Ok payload ->
            let fields =
              Yojson.Safe.from_string (B.encode payload) |> J.to_assoc
            in
            ok
              (`Assoc (List.filter (fun (name, _) -> name = "response") fields))
        | Error failure -> failed (request_failed failure))
    | "health" -> ok (received (H.health (get_client ()).http))
    | "status" -> ok (received (H.status (get_client ()).http))
    | "current-user" -> ok (received (H.current_user (get_client ()).http))
    | "protected-resource-metadata" ->
        ok (received (H.protected_resource_metadata (get_client ()).http))
    | "media-url" ->
        ok
          (Xynolog.Records.Media_url.to_json
             (H.media_url (get_client ()).http
                (resource_of_name (string "resource" input))
                ~checksum:(string "checksum" input)))
    | "graph" ->
        ok
          (received
             (H.graph (get_client ()).http
                (resource_of_name (string "resource" input))))
    | "annotations" ->
        ok
          (received
             (H.annotations (get_client ()).http
                (resource_of_name (string "resource" input))))
    | "conversation" ->
        ok
          (received
             (H.conversation (get_client ()).http (conversation_in input)))
    | "conversation-run" ->
        ok
          (received
             (H.conversation_run (get_client ()).http (conversation_in input)
                (run_in input)))
    | ("get" | "get-stream") as op ->
        H.with_content (get_client ()).http ~streaming:(op = "get-stream")
          ?checksum:(optional J.to_string "checksum" input)
          (resource_of_name (string "resource" input))
          (fun ~content_type stream ->
            ok
              (`Assoc
                 [
                   ("contentType", text content_type);
                   ("bytes", text (Base64.encode_exn (body_text stream)));
                 ]))
    | ("put" | "upload" | "upload-unsized" | "upload-held") as op ->
        let bytes = given_bytes input in
        let file : Xynolog.Records.Byte_source.t =
          match op with
          | "upload-unsized" ->
              Produced
                {
                  open_ = (fun () -> Eio.Flow.string_source bytes);
                  length = None;
                }
          | "upload-held" -> Held (hold (string "file" input) bytes)
          | _ -> Xynolog.Byte_source.byte_source_of bytes
        in
        let request =
          Upload_request.of_json input ~file ~further:(fun added ->
              Xynolog.Byte_source.byte_source_of (given_bytes added))
        in
        (* The driver protocol reports the bytes sent: the upload's start and
           its end are its answer's. *)
        let on_progress : Xynolog.Records.Upload_progress.t -> unit = function
          | Progress { bytes_uploaded; total_bytes } when op <> "put" ->
              output_json
                (Line.Progress
                   { progress = { upload = id; bytes_uploaded; total_bytes } })
          | Progress _ | Started _ | Finished _ -> ()
        in
        ok (received (H.put (get_client ()).http request ~on_progress))
    | "put-representation" ->
        ok
          (received
             (H.put_representation (get_client ()).http
                (resource_of_name (string "resource" input))
                (Upload_request.representation_of_json input
                   ~file:
                     (Xynolog.Byte_source.byte_source_of (given_bytes input)))
                ~on_progress:ignore))
    | "put-anchored-text" ->
        ok
          (received
             (H.put_anchored_text (get_client ()).http
                (resource_of_name (string "resource" input))
                (Upload_request.anchored_text_of_json input
                   ~file:
                     (Xynolog.Byte_source.byte_source_of (given_bytes input)))
                ~on_progress:ignore))
    | "put-message" ->
        ok
          (received
             (H.put_message (get_client ()).http (conversation_in input)
                (named Xynolog.Identifiers.Turn_id.of_string "turn" input)
                (Upload_request.message_of_json input
                   ~file:
                     (Xynolog.Byte_source.byte_source_of (given_bytes input)))
                ~on_progress:ignore))
    | "put-given-text" ->
        ok
          (received
             (H.put_given_text (get_client ()).http
                (Upload_request.given_text_of_json input
                   ~file:
                     (Xynolog.Byte_source.byte_source_of (given_bytes input)))
                ~on_progress:ignore))
    | "resize-held" ->
        let name = string "file" input in
        (match Hashtbl.find_opt held_files name with
        | Some path -> write_held path (given_bytes input)
        | None -> raise (Misuse ("no held file is named " ^ name)));
        done_
    | "abandon" ->
        Option.iter
          (fun cancel -> Eio.Cancel.cancel cancel Exit)
          (Hashtbl.find_opt active (J.to_int (field "request" input)));
        done_
    | _ -> Line.Unsupported { id; unsupported = true }
  in
  output_json (Line.Ready { ready = true });
  let rec loop () =
    match Eio.Buf_read.line input with
    | exception End_of_file ->
        (* A worker ends as one that is killed: it says nothing more, of a job
           it holds or of anything else, so nothing of it is ended here. *)
        if mode = Worker then (
          flush_telemetry ();
          Eio.Path.rmtree ~missing_ok:true held_directory;
          exit 0);
        close_client ();
        flush_telemetry ()
    | line ->
        let input = received line in
        let id = J.to_int (field "id" input) in
        Fiber.fork ~sw (fun () ->
            let answer =
              try
                Eio.Cancel.sub (fun cancel ->
                    Hashtbl.add active id cancel;
                    Fun.protect
                      ~finally:(fun () -> Hashtbl.remove active id)
                      (fun () -> perform id input))
              with
              | Eio.Cancel.Cancelled Exit ->
                  Line.Abandoned { id; abandoned = true }
              | Misuse message | J.Type_error (message, _) ->
                  Line.Misuse { id; misuse = message }
              | H.Failed failure ->
                  Line.Failed
                    {
                      id;
                      error =
                        error ?status:failure.status
                          (C.Transport.code failure.code);
                    }
              | Eio.Io _ ->
                  Line.Failed { id; error = error C.Transport.(code Error) }
            in
            output_json answer);
        loop ()
  in
  loop ()

let () =
  let mode =
    match Array.to_list Sys.argv with
    | [ _; "--worker" ] -> Worker
    | [ _; "--live" ] -> Live
    | _ -> Wire
  in
  (* Each fiber has an ambient span of its own, the one it was forked in
     unless it begins another, so the job's span is the ambient span of what
     the driver does for the job, and of nothing else that runs meanwhile. *)
  Ambient_context.set_current_storage Ambient_context_eio.storage;
  Eio_main.run (run mode)
