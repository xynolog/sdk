open Eio.Std

type failure = {
  code : Error_codes.Transport.t;
  status : int option;
  message : string;
  cause : exn option;
}

exception Failed of failure
exception Deadline

(* An upload's source failed: how, and what it failed with, if anything. *)
exception Source_failed of string * exn option

type t = {
  timing : Client_timing.transport;
  telemetry : Telemetry.t option;
  clock : Clock.t;
  session : Session.t;
  key : unit -> string;
  on_error : failure -> unit;
  call :
    sw:Switch.t ->
    meth:string ->
    path:string ->
    headers:(string * string) list ->
    body:Eio.Flow.source_ty Eio.Resource.t ->
    int * (string * string) list * Eio.Flow.source_ty Eio.Resource.t;
}

let make ~timing ?telemetry ~clock ~session ~key ~on_error ~call () =
  { timing; telemetry; clock; session; key; on_error; call }

let fail_with t failure =
  t.on_error failure;
  raise (Failed failure)

let fail t ?status ?cause ~message code =
  fail_with t { code; status; message; cause }

(* A failure of an upload's source: how it failed, and with what. *)
let source_failure how cause =
  {
    code = Error_codes.Transport.Error;
    status = None;
    message = "The upload's source " ^ how;
    cause;
  }

(* A body the gateway answered, read as the schema [descriptor] names, as
   Client_core.gateway reads a reply. *)
let read_body descriptor body =
  Option.bind
    (Result.to_option (Strict_json.parse body))
    (fun json -> Result.to_option (Models.read descriptor json))

(* A refusal in the gateway's own words when its body states them, as an
   ErrorResponse's error, and by its status when it does not. *)
let refusal status body =
  match read_body Models.error_response body with
  | Some response -> (Records.Error_response.of_model response).error
  | None -> "HTTP " ^ string_of_int status

let unanswered = "The request got no answer before its deadline"
let unreachable = "The gateway could not be reached"
let body_text body = Eio.Buf_read.(take_all (of_flow ~max_size:16_777_216 body))

let header name =
  List.find_map (fun (key, value) ->
      if String.lowercase_ascii key = String.lowercase_ascii name then
        Some value
      else None)

(* Whether a refusal refuses the request's credential: a status read as the
   transport's unauthorized code, or a gateway's refusal of a limit whose
   status and LimitRefusal code are one that is unauthorized too. *)
let credential_refused status body =
  Http_facts.status_code status = Error_codes.Transport.Unauthorized
  || List.exists
       (fun (limited, code, transport) ->
         transport = Error_codes.Transport.Unauthorized
         && limited = status
         &&
         match read_body Models.limit_refusal body with
         | Some refusal ->
             Records.Limit_refusal.Code.to_string
               (Records.Limit_refusal.of_model refusal).code
             = code
         | None -> false)
       Error_codes.limit_refusal_transport_codes

let bearer token headers =
  match token with
  | None -> headers
  | Some token -> ("authorization", "Bearer " ^ token) :: headers

(* [headers], with the Content-Length of a body of [length] when it is
   stated: a body of none is sent with no length. *)
let sized headers length =
  Option.fold ~none:headers
    ~some:(fun length -> ("content-length", string_of_int length) :: headers)
    length

let sleep t = Retry.sleep_ms t.clock

let retry_after headers =
  Option.bind
    (header Gateway_http.Response_header.retry_after headers)
    Retry.retry_after_ms
  |> Option.fold ~none:0. ~some:float

let subscribe t ~sw snapshot ~bearer:token =
  let meth, path = Gateway_http.subscribe_to_bus in
  let body = Result.get_ok (Subscription.encode_subscription snapshot) in
  let status, headers, stream =
    t.call ~sw ~meth ~path
      ~headers:
        (sized
           (bearer (Some token)
              [ ("content-type", Gateway_http.Media.subscribe_to_bus_sends) ])
           (Some (String.length body)))
      ~body:(Eio.Flow.string_source body)
  in
  if status = 200 then Ok (Eio.Buf_read.of_flow ~max_size:16_777_216 stream)
  else
    let detail = body_text stream in
    if credential_refused status detail then
      Error (Subscription.Credential_refused status)
    else (
      t.on_error
        {
          code = Http_facts.status_code status;
          status = Some status;
          message = refusal status detail;
          cause = None;
        };
      Error
        (Subscription.Connect_retry_after (int_of_float (retry_after headers))))

(* [bytes] as a request's body, for each sending: a stream of them, and their
   length. *)
let whole bytes ~sw:_ =
  (Eio.Flow.string_source bytes, Some (String.length bytes))

(* Each sending opens its [body] on a switch of its own, which releases what it
   opened when the sending ends: answered, failed or cancelled. What cannot be
   released is reported, and the sending ends as it would have. *)
let exchange t ~auth ?timeout_ms ?(headers = []) ?(body = whole "")
    ?(attempts = 1) ?(initial_delay = 0) ?(max_delay = 0) ?(jitter = false)
    (meth, path) read =
  let keyed =
    Option.is_some (header Gateway_http.Request_header.idempotency_key headers)
  in
  let initial = if auth then Session.credential t.session else None in
  let rec attempt token renewed left delay =
    let send () =
      let sent = ref None in
      (try
         Switch.run @@ fun holding ->
         let opening, length = body ~sw:holding in
         sent :=
           Some
             (match
                Switch.run @@ fun sw ->
                let status, headers, stream =
                  t.call ~sw ~meth ~path
                    ~headers:(sized (bearer token headers) length)
                    ~body:opening
                in
                if status >= 200 && status < 300 then Ok (read headers stream)
                else Error (status, headers, body_text stream)
              with
             | answered -> Ok answered
             | exception failed -> Error (failed, Printexc.get_raw_backtrace ()))
       with cause when Option.is_some !sent ->
         t.on_error (source_failure "could not be released" (Some cause)));
      (* Set whenever the opening was made: one that failed raised above. *)
      match Option.get !sent with
      | Ok answered -> answered
      | Error (failed, trace) -> Printexc.raise_with_backtrace failed trace
    in
    let outcome =
      try
        `Answered
          (match timeout_ms with
          | None -> send ()
          | Some ms ->
              Fiber.first send (fun () ->
                  sleep t (float ms);
                  raise Deadline))
      with
      | Source_failed (how, cause) -> `Source_failed (how, cause)
      | Eio.Io _ -> `Lost
      | End_of_file -> `Lost
      | Deadline -> `Expired
    in
    let retry minimum =
      let pause =
        if jitter then float delay *. (0.5 +. (Clock.jitter t.clock *. 0.5))
        else float delay
      in
      sleep t (max minimum pause);
      attempt token renewed (left - 1) (min (delay * 2) max_delay)
    in
    match outcome with
    | `Answered (Ok value) -> value
    | `Expired when jitter && left > 1 -> retry 0.
    | `Expired -> fail t ~message:unanswered Error_codes.Transport.Unavailable
    | `Lost when left > 1 -> retry 0.
    | `Lost -> fail t ~message:unreachable Error_codes.Transport.Unavailable
    | `Source_failed (how, cause) -> fail_with t (source_failure how cause)
    | `Answered (Error (status, headers, detail)) ->
        let message = refusal status detail in
        if credential_refused status detail then
          match token with
          | Some refused when not renewed -> (
              match Session.refresh_refused t.session ~refused with
              | Some replacement ->
                  attempt (Some replacement) true attempts initial_delay
              | None ->
                  fail t ~status ~message Error_codes.Transport.Unauthorized)
          | _ -> fail t ~status ~message Error_codes.Transport.Unauthorized
        else if
          left > 1
          && Retry.retryable
               (if jitter then Retry.Boot else Retry.Transport)
               ~status ~meth ~keyed ()
        then retry (retry_after headers)
        else fail t ~status ~message (Http_facts.status_code status)
  in
  attempt initial false attempts initial_delay

let read_text _ stream = body_text stream

(* A request's client span, begun through the installed tracer under the
   ambient span, and handed to the telemetry sink in the trace it is in, or in
   [unrecorded] when no tracer is installed. [f] is handed that trace: the
   request carries it, and its bus log line shows it. *)
let traced ?unrecorded t row attributes f =
  Traced.within ~root:false row attributes (fun ~recorded:_ begun ->
      let trace = match begun with None -> unrecorded | Some _ -> begun in
      Telemetry.around ?trace t.telemetry ~clock:t.clock row attributes
        (fun () -> f trace))

type trace =
  | Continuing of Records.Trace_carrier.t
  | Held of Records.Trace_carrier.t

let sent_in trace = Option.fold ~none:[] ~some:Traced.headers trace

(* Posts [encoded], [source] on [channel] as the gateway's emit request, or
   the refusal of it. *)
let posted t ?scope ?correlation_id ?trace channel source encoded =
  let body =
    match encoded with
    | Ok body -> body
    | Error _ ->
        fail t ~message:"The emit's payload is not its channel's"
          Error_codes.Transport.Bad_request
  in
  let open Telemetry_facts in
  let name = Bus_registry.name channel in
  let attributes =
    (attr_bus_channel, Telemetry.String name)
    :: Option.to_list
         (Option.map
            (fun scope ->
              ( attr_bus_scope,
                Telemetry.String (Identifiers.Resource_id.to_string scope) ))
            scope)
  in
  let prefix, kind = bus_emit in
  let row = (prefix ^ name, kind) in
  (* An emit given no trace is sent in its own span's, begun through the
     installed tracer. A held job's is sent in its own span under the ambient
     span when that is of the job's trace and the span is recorded, and
     otherwise, as one given a trace to continue is, in that trace as given
     (WORKER-CONTRACT T1). *)
  let within f =
    match trace with
    | None -> traced t row attributes f
    | Some (Held held) when Traced.ambient_in held ->
        traced ~unrecorded:held t row attributes f
    | Some (Continuing given | Held given) ->
        Telemetry.around ~trace:given t.telemetry ~clock:t.clock row attributes
          (fun () -> f (Some given))
  in
  within (fun trace ->
      if Bus_log.active () then
        Bus_log.write Service_telemetry_log_lines.Emit ~channel:name
          ?scope:(Option.map Identifiers.Resource_id.to_string scope)
          ?correlation_id
          ?trace:
            (Option.bind trace (fun (trace : Records.Trace_carrier.t) ->
                 Bus_log.trace_id trace.traceparent))
          (Yojson.Safe.from_string source);
      Option.iter
        (fun (sink : Telemetry.t) ->
          sink.increment
            {
              name = xynolog_bus_sent;
              attributes;
              time = Clock.wall_now t.clock;
            })
        t.telemetry;
      let retry = t.timing.emit_retry in
      exchange t ~auth:true ~timeout_ms:Client_timing.emit_timeout_ms
        ~body:(whole body)
        ~headers:
          ([
             ("content-type", Gateway_http.Media.emit_on_bus_sends);
             (Gateway_http.Request_header.idempotency_key, t.key ());
           ]
          @ sent_in trace)
        ~attempts:retry.attempts ~initial_delay:retry.initial_delay_ms
        ~max_delay:retry.max_delay_ms ~jitter:true Gateway_http.emit_on_bus
        read_text)

let emit t ~client_id ?scope ?correlation_id ?trace channel source =
  posted t ?scope ?correlation_id ?trace channel source
    (Wire_stream.encode_emit ~client_id ?scope ?correlation_id channel source)

let reply t ~client_id ?correlation_id ?trace channel source =
  posted t ?correlation_id
    ?trace:(Option.map (fun given -> Continuing given) trace)
    channel source
    (Wire_stream.encode_envelope ~client_id ?correlation_id channel source)

let json_get t ?(auth = true) ?headers path =
  exchange t ~auth ?headers ~timeout_ms:t.timing.http_request_timeout_ms
    ~attempts:2 ~initial_delay:Client_timing.request_retry_pause_ms path
    read_text

let health t = json_get t ~auth:false Gateway_http.get_health
let status t = json_get t Gateway_http.get_status
let current_user t = json_get t Gateway_http.get_current_user

(* One [GET /api/users/me] for [token]: its answer, or [`Lost] when its
   connection failed or closed before any response came. *)
let ask_user t token =
  try
    let meth, path = Gateway_http.get_current_user in
    let check () =
      Switch.run (fun sw ->
          let status, _, stream =
            t.call ~sw ~meth ~path
              ~headers:(sized (bearer (Some token) []) (Some 0))
              ~body:(Eio.Flow.string_source "")
          in
          let body = body_text stream in
          if status >= 200 && status < 300 then Ok body
          else
            Error
              {
                code =
                  (if credential_refused status body then
                     Error_codes.Transport.Unauthorized
                   else Http_facts.status_code status);
                status = Some status;
                message = refusal status body;
                cause = None;
              })
    in
    `Answered
      (Fiber.first check (fun () ->
           sleep t (float t.timing.http_request_timeout_ms);
           Error
             {
               code = Error_codes.Transport.Unavailable;
               status = None;
               message = unanswered;
               cause = None;
             }))
  with Eio.Io _ | End_of_file -> `Lost

let lost =
  Error
    {
      code = Error_codes.Transport.Unavailable;
      status = None;
      message = unreachable;
      cause = None;
    }

let check_user t token =
  match ask_user t token with
  | `Answered answer -> answer
  | `Lost -> (
      sleep t (float Client_timing.request_retry_pause_ms);
      match ask_user t token with `Answered answer -> answer | `Lost -> lost)

let check_user_once t token =
  match ask_user t token with `Answered answer -> answer | `Lost -> lost

let protected_resource_metadata t =
  json_get t ~auth:false Gateway_http.get_protected_resource_metadata

let on_resource (meth, path) resource =
  let id = Identifiers.Resource_id.to_string resource in
  let at = String.index path '{' in
  let last = String.index_from path at '}' in
  ( meth,
    String.sub path 0 at ^ id
    ^ String.sub path (last + 1) (String.length path - last - 1) )

let resource_attrs resource =
  [
    ( Telemetry_facts.attr_resource_id,
      Telemetry.String (Identifiers.Resource_id.to_string resource) );
  ]

let content_line op ?trace payload =
  if Bus_log.active () then
    Bus_log.write op ~channel:"content"
      ?trace:
        (Option.bind trace (fun (trace : Records.Trace_carrier.t) ->
             Bus_log.trace_id trace.traceparent))
      (payload ())

(* A read's bus log line names the resource and, beside it, which read it is
   ([asked]), when it is other than the resource's content whole. *)
let read_line ?trace resource asked =
  content_line Service_telemetry_log_lines.Get ?trace (fun () ->
      `Assoc
        (("resourceId", `String (Identifiers.Resource_id.to_string resource))
        :: Option.to_list (Option.map (fun asked -> (asked, `Bool true)) asked)
        ))

let resource_json t row asked path resource =
  traced t row (resource_attrs resource) (fun trace ->
      read_line ?trace resource (Some asked);
      json_get t ~headers:(sent_in trace) (on_resource path resource))

let graph t =
  resource_json t Telemetry_facts.content_get_graph "graph"
    Gateway_http.get_resource_json_ld

let annotations t =
  resource_json t Telemetry_facts.content_get_annotations "annotations"
    Gateway_http.get_resource_annotations

let anchored_text t =
  resource_json t Telemetry_facts.content_get_anchored_text "anchoredText"
    Gateway_http.get_resource_anchored_text

let media_token t resource =
  let body =
    Yojson.Safe.to_string
      (`Assoc
         [
           ("resourceId", `String (Identifiers.Resource_id.to_string resource));
         ])
  in
  exchange t ~auth:true ~timeout_ms:t.timing.http_request_timeout_ms
    ~body:(whole body)
    ~headers:[ ("content-type", Gateway_http.Media.create_media_token_sends) ]
    Gateway_http.create_media_token read_text

let with_content t ?(streaming = true) resource consume =
  let attrs = resource_attrs resource in
  let attrs =
    if streaming then
      (Telemetry_facts.attr_content_stream, Telemetry.Bool true) :: attrs
    else attrs
  in
  traced t Telemetry_facts.content_get attrs (fun trace ->
      read_line ?trace resource (if streaming then Some "stream" else None);
      exchange t ~auth:true ~headers:(sent_in trace)
        ~timeout_ms:t.timing.http_request_timeout_ms ~attempts:2
        ~initial_delay:Client_timing.request_retry_pause_ms
        (on_resource Gateway_http.get_resource_representation resource)
        (fun headers stream ->
          let content_type =
            Option.value
              (header "content-type" headers)
              ~default:"application/octet-stream"
          in
          consume ~content_type stream))

(* Each member of an upload but its file, as its multipart part carries it,
   in the order RouteUploadResource lists them. The record is taken whole, so a
   member Protocol adds is a member this names or a build that fails. *)
let[@warning "+9"] upload_parts
    ({
       name = name_;
       file = _;
       format = format_;
       storage_uri = storage_uri_;
       language = language_;
       entity_types = entity_types_;
       source_annotation_id = source_annotation_id_;
       source_resource_id = source_resource_id_;
       generation_prompt = generation_prompt_;
       originated_from = originated_from_;
       generator = generator_;
       job_id = job_id_;
       is_draft = is_draft_;
       clone_token = clone_token_;
       archive_original = archive_original_;
     } :
      Records.Put_binary_request.t) =
  let open Gateway_http.Upload_field in
  List.filter_map
    (fun (field, value) -> Option.map (fun value -> (field, value)) value)
    [
      (name, Some name_);
      (format, Some format_);
      (storage_uri, Some storage_uri_);
      (language, language_);
      ( entity_types,
        match entity_types_ with
        | None | Some [] -> None
        | Some types ->
            Some
              (Strict_json.write (`List (List.map (fun t -> `String t) types)))
      );
      ( source_annotation_id,
        Option.map Identifiers.Annotation_id.to_string source_annotation_id_ );
      ( source_resource_id,
        Option.map Identifiers.Resource_id.to_string source_resource_id_ );
      (generation_prompt, generation_prompt_);
      ( originated_from,
        Option.map
          (fun o -> Strict_json.write (Table_codec.json_model o))
          originated_from_ );
      ( generator,
        Option.map
          (fun g -> Strict_json.write (Table_codec.json_model g))
          generator_ );
      (job_id, Option.map Identifiers.Job_id.to_string job_id_);
      (is_draft, Option.map string_of_bool is_draft_);
      (clone_token, clone_token_);
      (archive_original, Option.map string_of_bool archive_original_);
    ]

(* One sending of an upload's body: [before] its file, the opening of its
   source, then [after] it, each of the opening's bytes counted to [sent] as
   it is read, and the count at its end too. An opening that cannot be read,
   or gives more or fewer bytes than the [stated] length, fails the source. *)
module Sending = struct
  type t = {
    before : string;
    mutable at : int;  (** how much of [before], then of [after], is read *)
    opening : Eio.Flow.source_ty Eio.Resource.t;
    stated : int option;
    mutable read : bool;  (** whether the opening is read to its end *)
    after : string;
    sent : int -> unit;
    mutable count : int;
  }

  let short t =
    Option.iter
      (fun stated ->
        if t.count <> stated then
          raise
            (Source_failed
               ( Printf.sprintf "gave %d bytes, not the %d it states" t.count
                   stated,
                 None )))
      t.stated

  let long t =
    Option.iter
      (fun stated ->
        if t.count > stated then
          raise
            (Source_failed
               ( Printf.sprintf "gave more than the %d bytes it states" stated,
                 None )))
      t.stated

  let read_methods = []

  let from text t buffer =
    let length = min (Cstruct.length buffer) (String.length text - t.at) in
    Cstruct.blit_from_string text t.at buffer 0 length;
    t.at <- t.at + length;
    length

  let rec single_read t buffer =
    if not t.read then
      if t.at < String.length t.before then from t.before t buffer
      else
        match Eio.Flow.single_read t.opening buffer with
        | length ->
            t.count <- t.count + length;
            long t;
            t.sent t.count;
            length
        | exception End_of_file ->
            short t;
            t.sent t.count;
            t.read <- true;
            t.at <- 0;
            single_read t buffer
        | exception (Eio.Cancel.Cancelled _ as cancelled) -> raise cancelled
        | exception cause ->
            raise (Source_failed ("could not be read", Some cause))
    else if t.at < String.length t.after then from t.after t buffer
    else raise End_of_file
end

let sending =
  Eio.Resource.handler
    (Eio.Resource.bindings (Eio.Flow.Pi.source (module Sending)))

(* A held file opened on [sw], and its size, read from the file opened: one
   that is not a regular file, a directory among them, cannot be opened as
   one. *)
let open_held ~sw path =
  match
    let file = Eio.Path.open_in ~sw path in
    let stat = Eio.File.stat file in
    (file, stat)
  with
  | file, { Eio.File.Stat.kind = `Regular_file; size; _ } ->
      (file, Optint.Int63.to_int size)
  | file, _ ->
      Eio.Resource.close file;
      raise
        (Source_failed ("could not be opened: it is not a regular file", None))
  | exception (Eio.Cancel.Cancelled _ as cancelled) -> raise cancelled
  | exception cause -> raise (Source_failed ("could not be opened", Some cause))

(* Opens an upload's [source] for one sending, on [sw], which releases what it
   opens: a stream of its bytes. A held file's first sending reads [lent], the
   opening its length was taken from, while no sending has taken it; a later
   one opens it afresh. What cannot be opened fails the source, as does a held
   file found at other than the [length] it states. *)
let open_source ~sw ~length ~lent (source : Records.Byte_source.t) =
  match source with
  | Produced { open_; _ } -> (
      match open_ () with
      | Eio.Resource.T (opened, handler) as opening ->
          Option.iter
            (fun close -> Switch.on_release sw (fun () -> close opened))
            (Eio.Resource.get_opt handler Eio.Resource.Close);
          opening
      | exception (Eio.Cancel.Cancelled _ as cancelled) -> raise cancelled
      | exception cause ->
          raise (Source_failed ("could not be opened", Some cause)))
  | Held path ->
      let file =
        match !lent with
        | Some file ->
            lent := None;
            Switch.on_release sw (fun () -> Eio.Resource.close file);
            file
        | None -> (
            let file, size = open_held ~sw path in
            match length with
            | Some stated when size <> stated ->
                Eio.Resource.close file;
                raise
                  (Source_failed
                     ( Printf.sprintf "is %d bytes, not the %d it states" size
                         stated,
                       None ))
            | _ -> file)
      in
      (file :> Eio.Flow.source_ty Eio.Resource.t)

(* The length an upload's [source] states, the one it has throughout, and,
   for a held file, the opening, on [sw], its size was read from, which the
   first sending reads. A file that cannot be opened fails the source. *)
let starting ~sw (source : Records.Byte_source.t) =
  match source with
  | Produced { length; _ } -> (length, None)
  | Held path ->
      let file, size = open_held ~sw path in
      (Some size, Some file)

(* Each sending of an upload opens its source afresh, and reports how much of
   it has gone, never less than it last said: with the length the upload
   states when it has one, and with none when it does not, when it is sent
   with no Content-Length. *)
let put t (request : Records.Put_binary_request.t) ~on_progress =
  (* The upload's own switch closes a held file's first opening when no
     sending took it. *)
  Switch.run @@ fun upload ->
  let fields = upload_parts request in
  let format =
    (Telemetry_facts.attr_content_format, Telemetry.String request.format)
  in
  let length, first =
    match starting ~sw:upload request.file with
    | started -> started
    | exception Source_failed (how, cause) ->
        (* A held file that cannot be opened has no size: its upload begins
           stating none, and ends with its source's failure. *)
        traced t Telemetry_facts.content_put [ format ] (fun _ ->
            on_progress (Records.Upload_progress.Started { total_bytes = None });
            fail_with t (source_failure how cause))
  in
  let attrs =
    format
    :: Option.to_list
         (Option.map
            (fun length ->
              (Telemetry_facts.attr_content_size_bytes, Telemetry.Int length))
            length)
  in
  traced t Telemetry_facts.content_put attrs (fun trace ->
      (* An upload's line names it, where it is stored, and the size its
         source states. *)
      content_line Service_telemetry_log_lines.Put ?trace (fun () ->
          `Assoc
            ([
               ("name", `String request.name);
               ("format", `String request.format);
               ("storageUri", `String request.storage_uri);
             ]
            @ Option.to_list
                (Option.map (fun length -> ("sizeBytes", `Int length)) length)));
      let key = t.key () in
      let boundary = t.key () in
      let before =
        String.concat ""
          (List.map
             (fun (name, value) ->
               "--" ^ boundary ^ "\r\nContent-Disposition: form-data; name=\""
               ^ name ^ "\"\r\n\r\n" ^ value ^ "\r\n")
             fields)
        ^ "--" ^ boundary ^ "\r\nContent-Disposition: form-data; name=\""
        ^ Gateway_http.Upload_field.file
        ^ "\"; filename=\"upload\"\r\n\
           Content-Type: application/octet-stream\r\n\
           \r\n"
      and after = "\r\n--" ^ boundary ^ "--\r\n" in
      let reported = ref (-1) in
      let lent = ref first in
      let body ~sw =
        let opening = open_source ~sw ~length ~lent request.file in
        let sent count =
          if count > !reported then (
            reported := count;
            on_progress
              (Records.Upload_progress.Progress
                 { bytes_uploaded = count; total_bytes = length }))
        in
        ( Eio.Resource.T
            ( {
                Sending.before;
                at = 0;
                opening;
                stated = length;
                read = false;
                after;
                sent;
                count = 0;
              },
              sending ),
          Option.map
            (fun length -> String.length before + length + String.length after)
            length )
      in
      on_progress (Records.Upload_progress.Started { total_bytes = length });
      let answer =
        exchange t ~auth:true ~body
          ~headers:
            ([
               ( "content-type",
                 Gateway_http.Media.upload_resource_sends ^ "; boundary="
                 ^ boundary );
               (Gateway_http.Request_header.idempotency_key, key);
             ]
            @ sent_in trace)
          ~attempts:2 ~initial_delay:Client_timing.request_retry_pause_ms
          Gateway_http.upload_resource read_text
      in
      match
        Option.map
          (fun response ->
            Identifiers.Resource_id.of_string
              (Records.Create_resource_response.of_model response).resource_id)
          (read_body Models.create_resource_response answer)
      with
      | Some (Ok resource_id) ->
          on_progress (Records.Upload_progress.Finished { resource_id });
          answer
      | Some (Error _) | None ->
          fail t ~message:"The gateway's answer to the upload names no resource"
            Error_codes.Transport.Error)
