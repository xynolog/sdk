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
  gateway : Uri.t;
  call :
    sw:Switch.t ->
    meth:string ->
    path:string ->
    query:(string * string) list ->
    headers:(string * string) list ->
    body:Eio.Flow.source_ty Eio.Resource.t ->
    int * (string * string) list * Eio.Flow.source_ty Eio.Resource.t;
}

let without_trailing_slash address =
  if String.ends_with ~suffix:"/" address then
    String.sub address 0 (String.length address - 1)
  else address

(* [path], an operation's, after the gateway's own. *)
let under gateway path = Uri.path gateway ^ path

let make ~timing ?telemetry ~clock ~session ~key ~on_error ~gateway ~call () =
  let gateway = Uri.of_string (without_trailing_slash gateway) in
  let call ~sw ~meth ~path = call ~sw ~meth ~path:(under gateway path) in
  { timing; telemetry; clock; session; key; on_error; gateway; call }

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

let unreadable ?status ?fault what =
  let why =
    Option.fold ~none:"" ~some:(fun fault -> ": " ^ Refusals.said fault) fault
  in
  {
    code = Error_codes.Transport.Error;
    status;
    message = "The reply does not read as " ^ what ^ why ^ ".";
    cause = None;
  }

(* A body the gateway answered, read as the schema [descriptor] names, as
   Client_core.gateway reads a reply, or its first fault. *)
let read_body descriptor body =
  match Strict_json.parse body with
  | Ok json -> Models.read descriptor json
  | Error message -> Error (Refusals.fault_of (Models.Invalid_json message))

(* A refusal in the gateway's own words when its body states them, as an
   ErrorResponse's error, and by its status when it does not. *)
let refusal status body =
  match read_body Models.error_response body with
  | Ok response -> (Records.Error_response.of_model response).error
  | Error _ -> "HTTP " ^ string_of_int status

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
         | Ok refusal ->
             Records.Limit_refusal.Code.to_string
               (Records.Limit_refusal.of_model refusal).code
             = code
         | Error _ -> false)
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
    t.call ~sw ~meth ~path ~query:[]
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

(* What a refusal answers, where [refused] makes an answer of its status and its
   body, is given as one, and is no failure.

   Each sending opens its [body] on a switch of its own, which releases what it
   opened when the sending ends: answered, failed or cancelled. What cannot be
   released is reported, and the sending ends as it would have. *)
let exchange t ~auth ?timeout_ms ?(query = []) ?(headers = [])
    ?(body = whole "") ?(attempts = 1) ?(initial_delay = 0) ?(max_delay = 0)
    ?(jitter = false) ?(refused = fun _ _ -> None) (meth, path) read =
  let keyed =
    Option.is_some (header Gateway_http.Request_header.idempotency_key headers)
  in
  let initial = if auth then Session.credential t.session else None in
  let rec attempt token renewed left delay =
    let send () =
      let sent = ref None in
      (try
         Switch.run @@ fun holding ->
         sent :=
           Some
             (match
                let opening, length = body ~sw:holding in
                Switch.run @@ fun sw ->
                let status, headers, stream =
                  t.call ~sw ~meth ~path ~query
                    ~headers:(sized (bearer token headers) length)
                    ~body:opening
                in
                if status >= 200 && status < 300 then
                  Ok (read status headers stream)
                else Error (status, headers, body_text stream)
              with
             | answered -> Ok answered
             | exception failed -> Error (failed, Printexc.get_raw_backtrace ()))
       with cause when Option.is_some !sent ->
         t.on_error (source_failure "could not be released" (Some cause)));
      (* Set whenever the sending was begun: one cancelled before that raised
         above. *)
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
    | `Lost when left > 1 && Retry.repeatable ~meth ~keyed -> retry 0.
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
        else
          match refused status detail with
          | Some answer -> answer
          | None -> fail t ~status ~message (Http_facts.status_code status)
  in
  attempt initial false attempts initial_delay

let read_text _ _ stream = body_text stream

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

let emit t ~client_id ?scope ?correlation_id ?trace channel source =
  let body =
    match
      Wire_stream.encode_emit ~client_id ?scope ?correlation_id channel source
    with
    | Ok body -> body
    | Error Not_emittable ->
        fail t
          ~message:("Nobody may emit " ^ Bus_registry.name channel)
          Error_codes.Transport.Bad_request
    | Error (Invalid_payload _ | Invalid_envelope _) ->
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
            t.call ~sw ~meth ~path ~query:[]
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

(* [route] with each of its path's parameters given the id [ids] names it. *)
let filled (meth, path) ids =
  let segment text =
    if String.starts_with ~prefix:"{" text then
      List.assoc (String.sub text 1 (String.length text - 2)) ids
    else text
  in
  (meth, String.concat "/" (List.map segment (String.split_on_char '/' path)))

let of_resource resource =
  [ ("id", Identifiers.Resource_id.to_string resource) ]

let of_conversation conversation =
  [ ("conversationId", Identifiers.Conversation_id.to_string conversation) ]

let of_turn conversation turn =
  of_conversation conversation
  @ [ ("turnId", Identifiers.Turn_id.to_string turn) ]

let of_run conversation run =
  of_conversation conversation @ [ ("runId", Identifiers.Run_id.to_string run) ]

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

let named resource =
  ("resourceId", `String (Identifiers.Resource_id.to_string resource))

(* A path's [ids] as a bus log line states them. *)
let stated ids = List.map (fun (name, id) -> (name, `String id)) ids

(* A read's bus log line names the resource and, beside it, which read it is
   ([asked]), when it is other than the resource's content whole, and the
   [checksum] of the representation it asks for, when it names one. *)
let read_line ?trace ?checksum resource asked =
  content_line Service_telemetry_log_lines.Get ?trace (fun () ->
      `Assoc
        (named resource
         :: Option.to_list (Option.map (fun asked -> (asked, `Bool true)) asked)
        @ Option.to_list
            (Option.map
               (fun checksum -> ("checksum", `String checksum))
               checksum)))

let accepting media_type = [ ("accept", media_type) ]

let resource_json t ?(headers = []) row asked path resource =
  traced t row (resource_attrs resource) (fun trace ->
      read_line ?trace resource (Some asked);
      json_get t
        ~headers:(headers @ sent_in trace)
        (filled path (of_resource resource)))

let graph t =
  resource_json t
    ~headers:
      (accepting Gateway_http.Media.get_resource_representation_as_ld_json_answers)
    Telemetry_facts.content_get_graph "graph"
    Gateway_http.get_resource_representation_as_ld_json

let annotations t =
  resource_json t Telemetry_facts.content_get_annotations "annotations"
    Gateway_http.get_resource_annotations

(* A read of a conversation, or of a run over one, has no span of its own: it
   is sent, and its bus log line written, in the ambient one's trace. *)
let conversation_json t route ids =
  let trace = Traced.ambient () in
  content_line Service_telemetry_log_lines.Get ?trace (fun () ->
      `Assoc (stated ids));
  json_get t ~headers:(sent_in trace) (filled route ids)

let conversation t id =
  conversation_json t Gateway_http.get_conversation (of_conversation id)

let conversation_run t id run =
  conversation_json t Gateway_http.get_conversation_run (of_run id run)

let media_url t resource ~checksum : Records.Media_url.t =
  let request : Records.Media_token_request.t =
    { resource_id = Identifiers.Resource_id.to_string resource; checksum }
  in
  let status, answer =
    exchange t ~auth:true ~timeout_ms:t.timing.http_request_timeout_ms
      ~body:
        (whole
           (Yojson.Raw.to_string (Records.Media_token_request.to_json request)))
      ~headers:[ ("content-type", Gateway_http.Media.create_media_token_sends) ]
      Gateway_http.create_media_token
      (fun status _ stream -> (status, body_text stream))
  in
  let answered = Models.media_token_response in
  match read_body answered answer with
  | Error fault ->
      fail_with t (unreadable ~status ~fault (Models.name answered))
  | Ok response ->
      let minted = Records.Media_token_response.of_model response in
      let _, path =
        filled Gateway_http.get_resource_representation_with_media_token
          (of_resource resource)
      in
      let url =
        Uri.with_query'
          (Uri.with_path t.gateway (under t.gateway path))
          [
            (Gateway_http.Query_parameter.checksum, checksum);
            (Gateway_http.Query_parameter.media_token, minted.token);
          ]
      in
      {
        url = Uri.to_string url;
        expires_in_seconds = minted.expires_in_seconds;
      }

(* The bytes of one of a resource's files, for [consume] to read. *)
let bytes_of t ?refused ~query ~headers resource consume =
  exchange t ~auth:true ~query ~headers
    ~timeout_ms:t.timing.http_request_timeout_ms ~attempts:2
    ~initial_delay:Client_timing.request_retry_pause_ms ?refused
    (filled Gateway_http.get_resource_representation (of_resource resource))
    (fun _ headers stream ->
      let content_type =
        Option.value
          (header "content-type" headers)
          ~default:"application/octet-stream"
      in
      consume ~content_type stream)

let with_content t ?(streaming = true) ?checksum resource consume =
  let attrs = resource_attrs resource in
  let attrs =
    if streaming then
      (Telemetry_facts.attr_content_stream, Telemetry.Bool true) :: attrs
    else attrs
  in
  traced t Telemetry_facts.content_get attrs (fun trace ->
      read_line ?trace ?checksum resource
        (if streaming then Some "stream" else None);
      bytes_of t
        ~query:
          (Option.to_list
             (Option.map
                (fun checksum ->
                  (Gateway_http.Query_parameter.checksum, checksum))
                checksum))
        ~headers:(sent_in trace) resource consume)

(* The media type of a packed anchored text: what one is uploaded as, and asked
   for by. *)
let anchored_text_format =
  Records.Anchored_text_fields.Format.(
    to_string Application_vnd_xynolog_anchored_text_plusjson)

(* Why a resource has no anchored text to give, where a refusal says so. *)
let why_absent status detail =
  let said descriptor of_model =
    Option.map of_model (Result.to_option (read_body descriptor detail))
  in
  match status with
  | 406 ->
      said Models.representation_not_acceptable
        Records.Representation_not_acceptable.of_model
      |> Option.map (fun (said : Records.Representation_not_acceptable.t) ->
          match said.code with
          | Not_yet -> Records.Anchored_text_absent.Kind.Not_yet
          | No_such_type -> No_map)
  | 404 -> (
      match
        said Models.representation_not_found
          Records.Representation_not_found.of_model
      with
      | Some { code = Representation; _ } ->
          Some Records.Anchored_text_absent.Kind.No_map
      | Some { code = Resource; _ } | None -> None)
  | _ -> None

let anchored_text t resource =
  traced t Telemetry_facts.content_get (resource_attrs resource) (fun trace ->
      content_line Service_telemetry_log_lines.Get ?trace (fun () ->
          `Assoc [ named resource; ("accept", `String anchored_text_format) ]);
      let read =
        bytes_of t ~query:[]
          ~headers:(accepting anchored_text_format @ sent_in trace)
          ~refused:(fun status detail ->
            Option.map
              (fun kind -> `Absent { Records.Anchored_text_absent.kind })
              (why_absent status detail))
          resource
          (fun ~content_type:_ stream ->
            `Packed
              (Eio.Buf_read.parse_exn ~max_size:max_int Eio.Buf_read.take_all
                 stream))
      in
      match read with
      | `Absent absent ->
          Records.Anchored_text_answer.AnchoredTextAbsent absent
      | `Packed packed -> (
          match Resources.unpack_anchored_text packed with
          | Ok (ExtractedText text) -> ExtractedText text
          | Ok (ExtractionDeclined declined) -> ExtractionDeclined declined
          | Error { message; _ } ->
              fail t ~message Error_codes.Transport.Error))

(* A part of an upload's form, or a stretch of the body that carries it: text,
   or a file's bytes. *)
type 'file part = Text of string | File of 'file

(* A file as its part carries it: the name and the media type the part's header
   states, and its bytes. *)
type 'bytes attached = {
  filename : string;
  media_type : string;
  bytes : 'bytes;
}

(* A file of a resource. Its part states only that it is a file, under one name
   and one media type for all: the form's texts say where each goes and its
   format. *)
let unnamed bytes =
  File { filename = "upload"; media_type = "application/octet-stream"; bytes }

(* [name] as a part's header quotes it: what would end the value, or the line,
   is escaped. *)
let quoted name =
  String.to_seq name
  |> Seq.map (function
    | '\\' -> "\\\\"
    | '"' -> "\\\""
    | '\r' -> "%0D"
    | '\n' -> "%0A"
    | character -> String.make 1 character)
  |> List.of_seq |> String.concat ""

(* A file whose part states its name and its media type. One whose media type
   holds a line break is refused: the rest of it would head the part as a line
   of its own. *)
let attached t ~filename ~media_type bytes =
  if String.exists (fun c -> c = '\r' || c = '\n') media_type then
    fail t
      ~message:(Printf.sprintf "The format %S holds a line break" media_type)
      Error_codes.Transport.Error
  else File { filename = quoted filename; media_type; bytes }

let texts fields =
  List.filter_map
    (fun (field, value) -> Option.map (fun text -> (field, Text text)) value)
    fields

(* What a file was made with, as an upload's form says it. An empty list is said
   as it is given, for the gateway to refuse. *)
let instrument_text =
  Option.map (fun used ->
      Strict_json.write (Table_codec.json_list Table_codec.json_model used))

(* The attempt of its job a file was made in, as an upload's form says it. *)
let attempt_text =
  Option.map (fun (Records.Job_attempt.Job_attempt number) ->
      string_of_int number)

(* The language a file is stated in: an empty one is none. *)
let stated_language language = if language = Some "" then None else language

(* What an upload states of a file beside the display. The record is taken whole, as [resource_parts] takes its own. *)
let[@warning "+9"] fields_of
    ({ file = _; format; rel; storage_uri; language; instrument } :
      Records.Put_representation_request.t) : Records.Representation_fields.t =
  {
    format;
    rel;
    storage_uri;
    language = stated_language language;
    instrument = instrument_text instrument;
  }

(* Each member of an upload, as its multipart part carries it: the texts, then
   the display's file, then each further one's, in the order
   representationFields describes them. The record is taken whole, so a member
   Protocol adds is a member this names or a build that fails. *)
let[@warning "+9"] resource_parts
    ({
       name = name_;
       file = file_;
       format = format_;
       storage_uri = storage_uri_;
       language = language_;
       representations = representations_;
       entity_types = entity_types_;
       source_annotation_id = source_annotation_id_;
       source_resource_id = source_resource_id_;
       generation_prompt = generation_prompt_;
       originated_from = originated_from_;
       instrument = instrument_;
       job_id = job_id_;
       attempt = attempt_;
       is_draft = is_draft_;
       clone_token = clone_token_;
       archive_original = archive_original_;
     } :
      Records.Put_binary_request.t) =
  let open Gateway_http.Resource_upload_field in
  let further = Option.value representations_ ~default:[] in
  texts
    [
      (name, Some name_);
      (format, Some format_);
      (storage_uri, Some storage_uri_);
      (language, language_);
      ( representation_fields,
        match further with
        | [] -> None
        | _ ->
            Some
              (Yojson.Raw.to_string
                 (`List
                    (List.map
                       (fun added ->
                         Records.Representation_fields.to_json (fields_of added))
                       further))) );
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
      (instrument, instrument_text instrument_);
      (job_id, Option.map Identifiers.Job_id.to_string job_id_);
      (attempt, attempt_text attempt_);
      (is_draft, Option.map string_of_bool is_draft_);
      (clone_token, clone_token_);
      (archive_original, Option.map string_of_bool archive_original_);
    ]
  @ (file, unnamed file_)
    :: List.map
         (fun (added : Records.Put_representation_request.t) ->
           (representation, unnamed added.file))
         further

(* Each member of an upload of a file added to a resource, as
   [resource_parts] gives a resource's: what [fields_of] states of it, and the
   file. *)
let[@warning "+9"] representation_parts
    (added : Records.Put_representation_request.t) =
  let ({
         format = format_;
         rel = rel_;
         storage_uri = storage_uri_;
         language = language_;
         instrument = instrument_;
       }
        : Records.Representation_fields.t) =
    fields_of added
  in
  let open Gateway_http.Representation_upload_field in
  texts
    [
      (format, Some format_);
      (rel, Some (Enums.Added_representation_role.to_string rel_));
      (storage_uri, Some storage_uri_);
      (language, language_);
      (instrument, instrument_);
    ]
  @ [ (file, unnamed added.file) ]

let anchored_text_rel =
  Records.Anchored_text_fields.Rel.(to_string Anchored_text)

(* Each member of an upload of an anchored text, in the form's order: its type
   and its role, which no caller says, and what the request says of it. Its
   file is named by that role. The record is taken whole, as [resource_parts]
   takes its own. *)
let[@warning "+9"] anchored_text_parts t
    ({
       file = file_;
       instrument = instrument_;
       job_id = job_id_;
       attempt = attempt_;
       content_checksum = content_checksum_;
       replaces = replaces_;
       language = language_;
     } :
      Records.Put_anchored_text_request.t) =
  let open Gateway_http.Anchored_text_upload_field in
  texts
    [
      (format, Some anchored_text_format);
      (rel, Some anchored_text_rel);
      (content_checksum, Some content_checksum_);
      (replaces, replaces_);
      (job_id, Option.map Identifiers.Job_id.to_string job_id_);
      (attempt, attempt_text attempt_);
      (language, stated_language language_);
      (instrument, instrument_text instrument_);
    ]
  @ [
      ( file,
        attached t ~filename:anchored_text_rel ~media_type:anchored_text_format
          file_ );
    ]

(* Each member of an upload of a message, in the form's order. The record is
   taken whole, as [resource_parts] takes its own. *)
let[@warning "+9"] message_parts t
    ({
       name = name_;
       file = file_;
       format = format_;
       prior_turn_id = prior_turn_id_;
       run_id = run_id_;
       instrument = instrument_;
     } :
      Records.Put_message_request.t) =
  let open Gateway_http.Message_upload_field in
  texts [ (name, Some name_) ]
  @ (file, attached t ~filename:name_ ~media_type:format_ file_)
    :: texts
         [
           (format, Some format_);
           ( prior_turn_id,
             Option.map Identifiers.Turn_id.to_string prior_turn_id_ );
           (run_id, Option.map Identifiers.Run_id.to_string run_id_);
           (instrument, instrument_text instrument_);
         ]

(* Each member of an upload of a text a model is given, in the form's order.
   The upload names no file, so its part is named by which text it is. The
   record is taken whole, as [resource_parts] takes its own. *)
let[@warning "+9"] given_text_parts t
    ({ made_as = made_as_; file = file_ } : Records.Put_given_text_request.t) =
  let word = Enums.Given_text_kind.to_string made_as_ in
  let open Gateway_http.Given_text_upload_field in
  texts [ (made_as, Some word) ]
  @ [
      ( file,
        attached t ~filename:word
          ~media_type:(Gateway_http.given_text_format made_as_)
          file_ );
    ]

(* The multipart body of a form's [parts], each file between the texts around
   it. *)
let form ~boundary parts =
  let text, stretches =
    List.fold_left
      (fun (text, stretches) (name, part) ->
        let text =
          text ^ "--" ^ boundary ^ "\r\nContent-Disposition: form-data; name=\""
          ^ name ^ "\""
        in
        match part with
        | Text value -> (text ^ "\r\n\r\n" ^ value ^ "\r\n", stretches)
        | File { filename; media_type; bytes } ->
            let text =
              text ^ "; filename=\"" ^ filename ^ "\"\r\nContent-Type: "
              ^ media_type ^ "\r\n\r\n"
            in
            ("\r\n", File bytes :: Text text :: stretches))
      ("", []) parts
  in
  List.rev (Text (text ^ "--" ^ boundary ^ "--\r\n") :: stretches)

(* The sum of [lengths], stated only when each of them is. *)
let sum lengths =
  List.fold_left
    (fun total length ->
      match (total, length) with
      | Some total, Some length -> Some (total + length)
      | _ -> None)
    (Some 0) lengths

(* A file of an upload: its [source], the [length] that states, the one it has
   throughout, and, for a held file, the opening its size was read from, while
   no sending has taken it. *)
type file = {
  source : Records.Byte_source.t;
  length : int option;
  mutable lent : Eio.File.ro_ty Eio.Resource.t option;
}

(* A file's opening for one sending, and the length its source states. *)
type opened = {
  opening : Eio.Flow.source_ty Eio.Resource.t;
  stated : int option;
}

(* One sending of an upload's body: what is [left] of it, each byte of its
   files counted to [sent] as it is read, and the count at each file's end too.
   An opening that cannot be read, or gives more or fewer bytes than its
   [stated] length, fails the source. *)
module Sending = struct
  type t = {
    mutable left : opened part list;
    mutable at : int;  (** how much of the first of [left] is read *)
    mutable count : int;  (** how many of the files' bytes are read *)
    sent : int -> unit;
  }

  let short t stated =
    if t.at <> stated then
      raise
        (Source_failed
           ( Printf.sprintf "gave %d bytes, not the %d it states" t.at stated,
             None ))

  let long t stated =
    if t.at > stated then
      raise
        (Source_failed
           (Printf.sprintf "gave more than the %d bytes it states" stated, None))

  let read_methods = []

  let rec single_read t buffer =
    match t.left with
    | [] -> raise End_of_file
    | Text text :: rest when t.at = String.length text -> after t rest buffer
    | Text text :: _ ->
        let length = min (Cstruct.length buffer) (String.length text - t.at) in
        Cstruct.blit_from_string text t.at buffer 0 length;
        t.at <- t.at + length;
        length
    | File { opening; stated } :: rest -> (
        match Eio.Flow.single_read opening buffer with
        | length ->
            t.at <- t.at + length;
            Option.iter (long t) stated;
            t.count <- t.count + length;
            t.sent t.count;
            length
        | exception End_of_file ->
            Option.iter (short t) stated;
            t.sent t.count;
            after t rest buffer
        | exception (Eio.Cancel.Cancelled _ as cancelled) -> raise cancelled
        | exception cause ->
            raise (Source_failed ("could not be read", Some cause)))

  and after t rest buffer =
    t.left <- rest;
    t.at <- 0;
    single_read t buffer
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

(* Opens [file] for one sending, on [sw], which releases what it opens: a
   stream of its bytes. A held file's first sending reads the opening its
   length was taken from; a later one opens it afresh. What cannot be opened
   fails the source, as does a held file found at other than the length it
   states. *)
let open_file ~sw file =
  match file.source with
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
      let opening =
        match file.lent with
        | Some opening ->
            file.lent <- None;
            Switch.on_release sw (fun () -> Eio.Resource.close opening);
            opening
        | None -> (
            let opening, size = open_held ~sw path in
            match file.length with
            | Some stated when size <> stated ->
                Eio.Resource.close opening;
                raise
                  (Source_failed
                     ( Printf.sprintf "is %d bytes, not the %d it states" size
                         stated,
                       None ))
            | _ -> opening)
      in
      (opening :> Eio.Flow.source_ty Eio.Resource.t)

(* The file whose bytes are [source]'s, as its upload begins. A held one is
   opened on [sw] for its size; one that cannot be opened fails the source. *)
let starting ~sw (source : Records.Byte_source.t) =
  match source with
  | Produced { length; _ } -> { source; length; lent = None }
  | Held path ->
      let opening, size = open_held ~sw path in
      { source; length = Some size; lent = Some opening }

(* Sends a form of [parts] to [route], its path's parameters given [ids], as
   [sends], its media type. A route that takes an Idempotency-Key is sent one,
   the same on every sending, and no other route is. Each sending opens every
   file's source afresh, and the upload reports how much of all of them has
   gone, never less than it last said: with their whole length when each source
   states its own, and with none when one does not, when it is sent with no
   Content-Length. [format] is the format its span carries, [line] what its bus
   log line says of it before its size, and [resource_of] the resource an answer
   is of, or none when it does not name the [made] it must. *)
let upload t route ~ids ~sends ~parts ~format ~line ~made ~resource_of
    ~on_progress =
  (* The upload's own switch closes a held file's first opening when no
     sending took it. *)
  Switch.run @@ fun upload ->
  let format = (Telemetry_facts.attr_content_format, Telemetry.String format) in
  let parts =
    match
      List.map
        (fun (name, part) ->
          ( name,
            match part with
            | Text text -> Text text
            | File attached ->
                File
                  { attached with bytes = starting ~sw:upload attached.bytes }
          ))
        parts
    with
    | parts -> parts
    | exception Source_failed (how, cause) ->
        (* A held file that cannot be opened has no size: its upload begins
           stating none, and ends with its source's failure. *)
        traced t Telemetry_facts.content_put [ format ] (fun _ ->
            on_progress (Records.Upload_progress.Started { total_bytes = None });
            fail_with t (source_failure how cause))
  in
  let total =
    sum
      (List.filter_map
         (function
           | _, Text _ -> None | _, File { bytes; _ } -> Some bytes.length)
         parts)
  in
  let attrs =
    format
    :: Option.to_list
         (Option.map
            (fun total ->
              (Telemetry_facts.attr_content_size_bytes, Telemetry.Int total))
            total)
  in
  traced t Telemetry_facts.content_put attrs (fun trace ->
      content_line Service_telemetry_log_lines.Put ?trace (fun () ->
          `Assoc
            (line
            @ Option.to_list
                (Option.map (fun total -> ("sizeBytes", `Int total)) total)));
      let idempotency_key =
        if List.mem route Gateway_http.keyed then
          [ (Gateway_http.Request_header.idempotency_key, t.key ()) ]
        else []
      in
      let boundary = t.key () in
      let stretches = form ~boundary parts in
      let length =
        sum
          (List.map
             (function
               | Text text -> Some (String.length text)
               | File file -> file.length)
             stretches)
      in
      let reported = ref (-1) in
      let sent count =
        if count > !reported then (
          reported := count;
          on_progress
            (Records.Upload_progress.Progress
               { bytes_uploaded = count; total_bytes = total }))
      in
      let body ~sw =
        let left =
          List.map
            (function
              | Text text -> Text text
              | File file ->
                  File { opening = open_file ~sw file; stated = file.length })
            stretches
        in
        ( Eio.Resource.T ({ Sending.left; at = 0; count = 0; sent }, sending),
          length )
      in
      on_progress (Records.Upload_progress.Started { total_bytes = total });
      let answer =
        exchange t ~auth:true ~body
          ~headers:
            (("content-type", sends ^ "; boundary=" ^ boundary)
             :: idempotency_key
            @ sent_in trace)
          ~attempts:2 ~initial_delay:Client_timing.request_retry_pause_ms
          (filled route ids) read_text
      in
      match resource_of answer with
      | Some resource_id ->
          on_progress (Records.Upload_progress.Finished { resource_id });
          answer
      | None ->
          fail t
            ~message:("The gateway's answer to the upload names no " ^ made)
            Error_codes.Transport.Error)

(* The resource an upload's [answer] names. *)
let created answer =
  match read_body Models.create_resource_response answer with
  | Ok response ->
      Result.to_option
        (Identifiers.Resource_id.of_string
           (Records.Create_resource_response.of_model response).resource_id)
  | Error _ -> None

let put t (request : Records.Put_binary_request.t) ~on_progress =
  upload t Gateway_http.upload_resource ~ids:[]
    ~sends:Gateway_http.Media.upload_resource_sends
    ~parts:(resource_parts request) ~format:request.format
    ~line:
      [
        ("name", `String request.name);
        ("format", `String request.format);
        ("storageUri", `String request.storage_uri);
      ]
    ~made:"resource" ~resource_of:created ~on_progress

(* The resource an upload added a file to, once its [answer] names the file. *)
let added_to resource answer =
  match read_body Models.add_representation_response answer with
  | Ok _ -> Some resource
  | Error _ -> None

let put_representation t resource
    (request : Records.Put_representation_request.t) ~on_progress =
  upload t Gateway_http.upload_representation ~ids:(of_resource resource)
    ~sends:Gateway_http.Media.upload_representation_sends
    ~parts:(representation_parts request)
    ~format:request.format
    ~line:
      [
        named resource;
        ("format", `String request.format);
        ("rel", `String (Enums.Added_representation_role.to_string request.rel));
        ("storageUri", `String request.storage_uri);
      ]
    ~made:"representation" ~resource_of:(added_to resource) ~on_progress

let put_anchored_text t resource (request : Records.Put_anchored_text_request.t)
    ~on_progress =
  upload t Gateway_http.upload_representation ~ids:(of_resource resource)
    ~sends:Gateway_http.Media.upload_representation_sends
    ~parts:(anchored_text_parts t request)
    ~format:anchored_text_format
    ~line:
      [
        named resource;
        ("format", `String anchored_text_format);
        ("rel", `String anchored_text_rel);
        ("contentChecksum", `String request.content_checksum);
      ]
    ~made:"representation" ~resource_of:(added_to resource) ~on_progress

let put_message t conversation turn (request : Records.Put_message_request.t)
    ~on_progress =
  let ids = of_turn conversation turn in
  upload t Gateway_http.upload_message ~ids
    ~sends:Gateway_http.Media.upload_message_sends
    ~parts:(message_parts t request) ~format:request.format
    ~line:
      (stated ids
      @ [ ("name", `String request.name); ("format", `String request.format) ])
    ~made:"resource" ~resource_of:created ~on_progress

let put_given_text t (request : Records.Put_given_text_request.t) ~on_progress =
  let format = Gateway_http.given_text_format request.made_as in
  upload t Gateway_http.upload_given_text ~ids:[]
    ~sends:Gateway_http.Media.upload_given_text_sends
    ~parts:(given_text_parts t request)
    ~format
    ~line:
      [
        ("madeAs", `String (Enums.Given_text_kind.to_string request.made_as));
        ("format", `String format);
      ]
    ~made:"resource" ~resource_of:created ~on_progress
