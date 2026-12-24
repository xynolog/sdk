open Xynolog
module J = Yojson.Safe.Util

let field = J.member
let text value = `String value
let nullable f value = Option.fold ~none:`Null ~some:f value

let rec normalized = function
  | `Assoc fields ->
      `Assoc
        (List.sort compare
           (List.map (fun (name, value) -> (name, normalized value)) fields))
  | `List values -> `List (List.map normalized values)
  | value -> value

let check label expected actual =
  Alcotest.(check string)
    label
    (Yojson.Safe.to_string (normalized expected))
    (Yojson.Safe.to_string (normalized actual))

module Frames = Xynolog.Protocol_data.Bus_frame_cases

let bus_frame_cases = Xynolog.Protocol_data.bus_frame_cases Protocol_root.root

module Readers = Xynolog.Protocol_data.Annotations_reader_cases

let annotations_reader_cases =
  Xynolog.Protocol_data.annotations_reader_cases Protocol_root.root

module Resource_cases = Xynolog.Protocol_data.Resources_reader_cases

let resources_reader_cases =
  Xynolog.Protocol_data.resources_reader_cases Protocol_root.root

module Builders = Xynolog.Protocol_data.Annotations_builder_cases

let annotations_builder_cases =
  Xynolog.Protocol_data.annotations_builder_cases Protocol_root.root

module Ids = Xynolog.Protocol_data.Annotations_id_cases

let annotations_id_cases =
  Xynolog.Protocol_data.annotations_id_cases Protocol_root.root

module Reconcile = Xynolog.Protocol_data.Annotations_reconcile_cases

let annotations_reconcile_cases =
  Xynolog.Protocol_data.annotations_reconcile_cases Protocol_root.root

module Locate = Xynolog.Protocol_data.Annotations_pdf_locate_cases

let annotations_pdf_locate_cases =
  Xynolog.Protocol_data.annotations_pdf_locate_cases Protocol_root.root

module Job_retry = Xynolog.Protocol_data.Jobs_retry_cases

let jobs_retry_cases = Xynolog.Protocol_data.jobs_retry_cases Protocol_root.root

let request_routing ~request ~member source =
  let open Eio.Std in
  match request with
  | None -> ()
  | Some (verdict : Frames.request) ->
      Eio_mock.Backend.run @@ fun () ->
      Switch.run @@ fun sw ->
      let bus = Served_body.create () in
      let clock =
        Clock.make
          ~monotonic:(Eio_mock.Clock.Mono.make ())
          ~wall:(Eio_mock.Clock.make ())
          ~jitter:(Random.State.make [| 1 |])
      in
      let seen, observe = Promise.create () in
      let operation = Bus_registry.Operations.browse_resource_requested in
      let global = Bus.reply_channels_for operation in
      let sub =
        Subscription.start ~timing:Client_timing.transport_defaults ~sw ~clock
          ~client_id:"test" ~global ~scopes:[]
          ~connect:(fun ~sw:_ _ ->
            Ok (Eio.Buf_read.of_flow ~max_size:65536 (Served_body.source bus)))
          ~on_event:(fun _ ->
            if not (Promise.is_resolved seen) then Promise.resolve observe ())
          ()
      in
      let request =
        Fiber.fork_promise ~sw (fun () ->
            Subscription.request sub
              ~timeout_ms:Client_timing.client_defaults.bus_request_timeout_ms
              ~correlation_id:"c-1"
              Bus_registry.Operations.browse_resource_requested ~send:(fun () ->
                Eio.Stream.add bus source))
      in
      Fun.protect
        ~finally:(fun () ->
          Subscription.close sub;
          Subscription.await_closed sub)
        (fun () ->
          Promise.await seen;
          if verdict = Fails then
            match Promise.await_exn request with
            | Error (Subscription.Frame_refusal fault) ->
                Alcotest.(check string)
                  "request fault member" member fault.member
            | _ -> Alcotest.fail "request did not receive the frame fault"
          else
            Alcotest.(check bool)
              "request is still pending" false
              (Promise.is_resolved request))

(* The channels the table's delivered frames are read on by type. *)
let typed_channels =
  let open Bus_registry in
  List.map
    (fun (Channel channel) -> name channel)
    [
      Channel Channels.beckon_focus;
      Channel Channels.browse_resource_failed;
      Channel Channels.gather_failed;
    ]

(* Shared cases from bus/frame-cases.json. *)
let frame (row : Frames.cases_item) =
  let source, request, member =
    match row with
    | Delivered { frame; _ } ->
        (Yojson.Safe.to_string (Frames.bus_frame_json frame), None, "")
    | Frame_refused { frame; request; member; _ } ->
        (Yojson.Safe.to_string frame, request, member)
    | Line_refused { data; request; member; _ } -> (data, request, member)
  in
  let message = "event: bus-event\ndata: " ^ source ^ "\n\n" in
  request_routing ~request ~member message;
  let input = Eio.Flow.string_source message in
  let raw =
    Wire_stream.read (Eio.Buf_read.of_flow ~max_size:65536 input) |> Option.get
  in
  let refused ~member ~reason ~told ~correlation_id ~payload =
    let told_as recipient (fault : Fault.t) correlation =
      Alcotest.(check string) "member" member fault.member;
      Alcotest.(check string)
        "reason"
        (Frames.frame_refusal_reason_value reason)
        (Enums.Frame_refusal_reason.to_string fault.reason);
      Alcotest.(check string) "recipient" (Frames.told_value told) recipient;
      Alcotest.(check (option string)) "correlation" correlation_id correlation
    in
    let written value = Yojson.Safe.to_string (normalized value) in
    match Wire_stream.normalized raw with
    | Error (Wire_stream.Refused refusal) ->
        told_as "readers"
          { member = refusal.member; reason = refusal.reason }
          refusal.correlation_id;
        Alcotest.(check (option string))
          "payload"
          (Option.map written payload)
          (Option.map written refusal.payload)
    | Error (Wire_stream.Not_a_frame fault) ->
        told_as "failure-report" fault None;
        Alcotest.(check (option string))
          "payload" None
          (Option.map written payload)
    | Ok _ -> Alcotest.fail "the frame was not refused"
  in
  match row with
  | Frame_refused { frame; member; reason; told; correlation_id; payload; _ } ->
      refused ~member ~reason ~told ~correlation_id
        ~payload:
          (match (payload, frame) with
          | Frames.As_it_came, `Assoc members ->
              List.assoc_opt "payload" members
          | Frames.As_it_came, _ | Frames.None, _ -> None)
  | Line_refused { member; reason; told; correlation_id; payload; _ } ->
      refused ~member ~reason ~told ~correlation_id
        ~payload:
          (match payload with
          | "none" -> None
          | column -> Alcotest.failf "a line refused with payload %S" column)
  | Delivered { frame = expected; read; _ } -> (
      (* Envelope acceptance is distinct from the typed payload result. *)
      match Result.get_ok raw with
      | Wire_stream.Frame { route; payload; _ } -> (
          Alcotest.(check string) "channel" expected.channel route.channel;
          Alcotest.(check (option string))
            "correlation" expected.correlation_id route.correlation_id;
          Alcotest.(check (option string))
            "scope" expected.scope
            (Option.map Identifiers.Resource_id.to_string route.scope);
          match (List.mem route.channel typed_channels, payload) with
          | true, Ok payload ->
              (* A frame that states no read is read as its payload. *)
              check "read"
                (Option.value read ~default:expected.payload)
                (Yojson.Safe.from_string (Bus_registry.encode payload))
          | true, Error _ ->
              Alcotest.fail "the typed reader refused the payload"
          | false, _ when Option.is_some read ->
              Alcotest.fail "a read is stated on a channel not read by type"
          | false, _ -> ()))

(* Protocol's first delivered frame, its payload carrying [carrier] as its
   trace: the frame's trace, read from it, and its payload, read without it. *)
let read_traced carrier =
  let frame =
    match
      List.find_map
        (function Frames.Delivered { frame; _ } -> Some frame | _ -> None)
        bus_frame_cases.cases
    with
    | Some frame -> frame
    | None -> Alcotest.fail "bus/frame-cases.json delivers no frame"
  in
  let payload =
    match frame.payload with
    | `Assoc members -> `Assoc ((Bus_registry.trace_field, carrier) :: members)
    | _ -> Alcotest.fail "a delivered frame's payload is no object"
  in
  let source =
    Yojson.Safe.to_string (Frames.bus_frame_json { frame with payload })
  in
  let input =
    Eio.Flow.string_source ("event: bus-event\ndata: " ^ source ^ "\n\n")
  in
  match
    Wire_stream.read (Eio.Buf_read.of_flow ~max_size:65536 input) |> Option.get
  with
  | Ok (Wire_stream.Frame { trace; payload; _ }) ->
      ( Option.map
          (fun (t : Records.Trace_carrier.t) -> (t.traceparent, t.tracestate))
          trace,
        Result.map Bus_registry.encode payload )
  | _ -> Alcotest.fail "the traced frame was not delivered"

let trace_read = Alcotest.(option (pair string (option string)))

let traced () =
  let carrier =
    `Assoc
      [ ("traceparent", `String "00-a-b-01"); ("tracestate", `String "k=v") ]
  in
  let trace, _ = read_traced carrier in
  Alcotest.check trace_read "trace" (Some ("00-a-b-01", Some "k=v")) trace

(* A trace the required table refuses, its tracestate empty: the frame
   carries no trace, and its payload is read without it. *)
let refused_trace () =
  let carrier =
    `Assoc [ ("traceparent", `String "00-a-b-01"); ("tracestate", `String "") ]
  in
  let trace, payload = read_traced carrier in
  Alcotest.check trace_read "trace" None trace;
  match Result.map Yojson.Safe.from_string payload with
  | Ok (`Assoc members) ->
      Alcotest.(check bool)
        "the payload carries no trace" false
        (List.mem_assoc Bus_registry.trace_field members)
  | _ -> Alcotest.fail "the untraced frame's payload was not read"

(* What [data], one bus event's frame, is as its transport carried it to a
   reader. *)
let carried data =
  Wire_stream.normalized
    (Wire_stream.read
       (Eio.Buf_read.of_string ("event: bus-event\ndata: " ^ data ^ "\n\n"))
    |> Option.get)

(* A frame of [beckon:focus], one whose payload is not that channel's, and the
   refusal of one its transport refused. *)
let focus_refusal : Records.Frame_refusal.t =
  {
    channel = "beckon:focus";
    member = "correlationId";
    reason = Enums.Frame_refusal_reason.Malformed;
    payload = None;
    scope = None;
    correlation_id = None;
  }

let focus_carried () =
  [
    carried
      {|{"channel":"beckon:focus","correlationId":"c-1","payload":{"resourceId":"res-1","annotationId":"ann-1","_userId":"did:web:example.org:users:alice"}}|};
    carried {|{"channel":"beckon:focus","payload":{"resourceId":1998}}|};
    Error (Wire_stream.Refused focus_refusal);
  ]

let heard_as_its_channel () =
  match
    List.map (Bus.heard Bus_registry.Channels.beckon_focus) (focus_carried ())
  with
  | [ Ok delivered; Error unread; Error refused ] ->
      (* The gateway's stamp is the payload's as its channel reads it. *)
      check "payload"
        (`Assoc
           [
             ("resourceId", `String "res-1");
             ("annotationId", `String "ann-1");
             ("_userId", `String "did:web:example.org:users:alice");
           ])
        (Yojson.Safe.from_string (Bus_registry.encode delivered.payload));
      Alcotest.(check (option string))
        "correlation" (Some "c-1") delivered.correlation_id;
      Alcotest.(check (option string))
        "user" (Some "did:web:example.org:users:alice")
        (Option.map Identifiers.User_id.to_string delivered.user_id);
      Alcotest.(check (pair string string))
        "fault"
        ("payload.resourceId", "malformed")
        (unread.member, Enums.Frame_refusal_reason.to_string unread.reason);
      Alcotest.(check bool)
        "the refusal as it came" true (refused = focus_refusal)
  | _ ->
      Alcotest.fail "heard did not give what a typed read of its channel gives"

let heard_elsewhere () =
  List.iter
    (fun one ->
      match Bus.heard Bus_registry.Channels.browse_resource_failed one with
      | exception Http_wire.Failed failure ->
          Alcotest.(check bool)
            "code" true
            (failure.code = Error_codes.Transport.Error);
          Alcotest.(check string)
            "message"
            "a frame on beckon:focus read as one on browse:resource-failed"
            failure.message
      | _ -> Alcotest.fail "heard read another channel's frame as its own")
    (focus_carried ())

(* Shared cases from annotations/reader-cases.json. *)
let annotation (row : Readers.cases_item) =
  let module A = Annotations in
  let annotation =
    Models.decode Models.annotation (Yojson.Safe.to_string row.annotation)
    |> Result.get_ok |> A.of_model
  in
  let selection = A.target_selector annotation in
  let reads = row.reads in
  let strings = Alcotest.(list string)
  and optional = Alcotest.(option string) in
  let flag label expected actual =
    Alcotest.(check bool) label expected actual
  in
  Alcotest.(check optional)
    "bodySource" reads.body_source (A.body_source annotation);
  Alcotest.(check string)
    "targetSource" reads.target_source
    (A.target_source annotation);
  check "targetSelector"
    (nullable Fun.id reads.target_selector)
    (nullable Fun.id selection);
  flag "isBodyResolved" reads.is_body_resolved (A.is_body_resolved annotation);
  flag "isHighlight" reads.is_highlight (A.is_highlight annotation);
  flag "isReference" reads.is_reference (A.is_reference annotation);
  flag "isAssessment" reads.is_assessment (A.is_assessment annotation);
  flag "isComment" reads.is_comment (A.is_comment annotation);
  flag "isTag" reads.is_tag (A.is_tag annotation);
  Alcotest.(check optional)
    "commentText" reads.comment_text
    (A.comment_text annotation);
  flag "isStubReference" reads.is_stub_reference
    (A.is_stub_reference annotation);
  flag "isResolvedReference" reads.is_resolved_reference
    (A.is_resolved_reference annotation);
  Alcotest.(check string) "exactText" reads.exact_text (A.exact_text selection);
  Alcotest.(check string)
    "annotationExactText" reads.annotation_exact_text
    (A.annotation_exact_text annotation);
  check "textQuoteSelector"
    (nullable Fun.id reads.text_quote_selector)
    (nullable
       (fun s -> Selector.to_json (TextQuoteSelector s))
       (Option.bind selection A.text_quote_selector));
  Alcotest.(check strings)
    "entityTypes" reads.entity_types
    (A.entity_types annotation);
  Alcotest.(check optional)
    "tagCategory" reads.tag_category
    (A.tag_category annotation);
  Alcotest.(check optional)
    "tagSchemaId" reads.tag_schema_id
    (A.tag_schema_id annotation)

(* Shared cases from resources/reader-cases.json. *)
let resource (row : Resource_cases.cases_item) =
  let decode resource =
    Models.decode Models.resource_descriptor (Yojson.Safe.to_string resource)
  in
  match row with
  | Refused { resource; member; reason; _ } -> (
      match decode resource with
      | Error (Models.Invalid_payload fault) ->
          Alcotest.(check string) "member" member fault.member;
          Alcotest.(check string)
            "reason"
            (Resource_cases.reason_value reason)
            (Enums.Frame_refusal_reason.to_string fault.reason)
      | _ -> Alcotest.fail "the resource was not refused")
  | Read
      { resource; primary_representation; primary_media_type; entity_types; _ }
    -> (
      match
        Result.map Records.Resource_descriptor.of_model (decode resource)
      with
      | Ok descriptor ->
          check "primary representation"
            (nullable Fun.id primary_representation)
            (nullable
               (fun value ->
                 Yojson.Safe.from_string
                   (Yojson.Raw.to_string (Records.Representation.to_json value)))
               (Resources.primary_representation descriptor));
          Alcotest.(check (option string))
            "primary media type" primary_media_type
            (Resources.primary_media_type descriptor);
          Alcotest.(check (list string))
            "entity types" entity_types
            (Resources.entity_types descriptor)
      | Error _ -> Alcotest.fail "the resource was refused")

let parse schema value =
  Models.decode schema (Yojson.Safe.to_string value) |> Result.get_ok

(* A quoted text the model leaves as the JSON of Protocol's own schema. *)
let quote value : Records.Quoted_text.t =
  {
    exact = J.to_string (field "exact" value);
    prefix = J.to_string_option (field "prefix" value);
    suffix = J.to_string_option (field "suffix" value);
  }

let motivation value =
  Enums.Motivation.of_string (Builders.motivation_value value) |> Option.get

(* The derivation's refusal of a body holding a whole number past 2^53. *)
let past_2_53 =
  Invalid_argument "annotation body numbers must be at most 2^53 in magnitude"

(* Shared deterministic IDs from annotations/id-cases.json, each body's whole
   numbers at the exact values its text states, as Protocol_data reads them. *)
let identity = function
  | Ids.Derived row ->
      Alcotest.(check string)
        "id" row.id
        (Annotation_id.derive ~resource_id:row.resource_id
           ~motivation:(Ids.motivation_value row.motivation)
           ~anchor:row.anchor row.body)
  | Ids.Refused row ->
      Alcotest.check_raises "refused" past_2_53 (fun () ->
          ignore
            (Annotation_id.derive ~resource_id:row.resource_id
               ~motivation:(Ids.motivation_value row.motivation)
               ~anchor:row.anchor (Some row.body)))

(* A span's offset, which a refused case may state as no integer. *)
let offset value = if Float.is_integer value then int_of_float value else -1

(* A span the model leaves as the JSON of Protocol's own schema. *)
let span_of_json value : Records.Text_span.t =
  let { Records.Quoted_text.exact; prefix; suffix } = quote value in
  {
    start = offset (J.to_number (field "start" value));
    end_ = offset (J.to_number (field "end" value));
    exact;
    prefix;
    suffix;
  }

let span_of_row ({ start; end_; exact; prefix; suffix } : Builders.span) :
    Records.Text_span.t =
  { start = offset start; end_ = offset end_; exact; prefix; suffix }

let created = "2026-01-01T00:00:00.000Z"

(* A text's repetitions are more than a reader that calls itself for each of
   them reads. *)
let text_of_any_length () =
  let repeated = "a" ^ String.concat "" (List.init 100_000 (fun _ -> "-b")) in
  let read text =
    Result.is_ok
      (Models.decode Models.run_instance (Yojson.Safe.to_string (`String text)))
  in
  Alcotest.(check bool) "read" true (read repeated);
  Alcotest.(check bool) "refused" false (read (repeated ^ "-"))

(* A body given as the caller's own values: a double or an int past 2^53 is
   refused, by a builder too, and 2^53 as a double is written as its digits. *)
let caller_values () =
  let derive number =
    Annotation_id.derive ~resource_id:"res-1" ~motivation:"commenting"
      ~anchor:"0:12:Ada Lovelace"
      (Some (`Assoc [ ("n", number) ]))
  in
  List.iter
    (fun number ->
      Alcotest.check_raises "refused" past_2_53 (fun () ->
          ignore (derive number)))
    [ `Float 9007199254740994.; `Float 1e21; `Int ((1 lsl 53) + 1) ];
  Alcotest.(check string)
    "2^53 as a double"
    (derive (`Int (1 lsl 53)))
    (derive (`Float 0x1p53));
  Alcotest.check_raises "a builder" past_2_53 (fun () ->
      ignore
        (Annotations.annotation_of_resource ~created
           ~resource:(Identifiers.Resource_id.of_string "res-1" |> Result.get_ok)
           ~motivation:Enums.Motivation.Commenting
           ~body:(`Assoc [ ("n", `Float 1e21) ])
           ()))

(* What a builder made, held to the annotation a case states, or to the
   refusal it states. *)
let built expected build =
  match build () with
  | Ok model -> (
      match expected with
      | `Annotation annotation ->
          let fields =
            Yojson.Safe.from_string (Models.encode model) |> J.to_assoc
          in
          check "created" (text created) (List.assoc "created" fields);
          check "annotation" annotation
            (`Assoc (List.remove_assoc "created" fields))
      | `Refused _ -> Alcotest.fail "the builder made a refused span")
  | Error _ -> Alcotest.fail "builder produced an invalid annotation"
  | exception Annotations.Span_refused { code } -> (
      match expected with
      | `Refused refused ->
          Alcotest.(check string)
            "refusal" refused
            (Error_codes.Span_refusal.code code)
      | `Annotation _ -> Alcotest.fail "the builder refused the span")

(* Shared span builders from annotations/builder-cases.json. *)
let span_builder (row : Builders.cases_item) =
  let module A = Annotations in
  let build ~resource_id ~motivation:m ~generator ~body content selection () =
    A.annotation_of_span ~created
      ~resource:(Identifiers.Resource_id.of_string resource_id |> Result.get_ok)
      ~motivation:(motivation m)
      ~generator:(Builders.generator_json generator)
      ?body content selection
  in
  match row with
  | Text_built
      { text; resource_id; generator; motivation; span; body; annotation; _ } ->
      built (`Annotation annotation)
        (build ~resource_id ~motivation ~generator ~body (A.Text text)
           (span_of_json span))
  | Text_refused
      { text; resource_id; generator; motivation; span; body; refused; _ } ->
      built (`Refused refused)
        (build ~resource_id ~motivation ~generator ~body (A.Text text)
           (span_of_row span))
  | Pdf_built
      {
        anchored;
        resource_id;
        generator;
        motivation;
        span;
        body;
        annotation;
        _;
      } ->
      built (`Annotation annotation)
        (build ~resource_id ~motivation ~generator ~body
           (A.Pdf (parse Models.anchored_text anchored))
           (span_of_json span))
  | Pdf_refused
      { anchored; resource_id; generator; motivation; span; body; refused; _ }
    ->
      built (`Refused refused)
        (build ~resource_id ~motivation ~generator ~body
           (A.Pdf (parse Models.anchored_text anchored))
           (span_of_row span))

(* Shared whole-resource builders from annotations/builder-cases.json. *)
let resource_builder (row : Builders.resources_item) =
  built (`Annotation row.annotation) (fun () ->
      Annotations.annotation_of_resource ~created
        ~resource:
          (Identifiers.Resource_id.of_string row.resource_id |> Result.get_ok)
        ~motivation:(motivation row.motivation)
        ?generator:(Option.map Builders.generator_json row.generator)
        ?body:row.body ())

(* Shared Unicode anchors from annotations/reconcile-cases.json. *)
let reconcile (row : Reconcile.cases_item) =
  let module A = Annotations in
  let actual = A.reconcile row.text (quote row.quoted) in
  let to_json (result : Records.Reconciled_span.t) =
    let field name value =
      Option.to_list (Option.map (fun value -> (name, text value)) value)
    in
    let span ~start ~end_ ~exact ~prefix ~suffix anchor_method quality =
      `Assoc
        ([
           ("start", `Int start);
           ("end", `Int end_);
           ("exact", text exact);
           ("anchorMethod", text (Enums.Anchor_method.to_string anchor_method));
         ]
        @ field "prefix" prefix @ field "suffix" suffix
        @ field "matchQuality"
            (Option.map Enums.Match_quality.to_string quality))
    in
    match result with
    | UniqueMatch { start; end_; exact; prefix; suffix } ->
        span ~start ~end_ ~exact ~prefix ~suffix
          Enums.Anchor_method.Unique_match None
    | ContextRecovered { start; end_; exact; prefix; suffix } ->
        span ~start ~end_ ~exact ~prefix ~suffix
          Enums.Anchor_method.Context_recovered None
    | FirstOfMany { start; end_; exact; prefix; suffix } ->
        span ~start ~end_ ~exact ~prefix ~suffix
          Enums.Anchor_method.First_of_many None
    | FuzzyMatch { start; end_; exact; prefix; suffix; match_quality } ->
        span ~start ~end_ ~exact ~prefix ~suffix Enums.Anchor_method.Fuzzy_match
          (Some match_quality)
  in
  check "reconciled span"
    (nullable Fun.id row.reconciled)
    (nullable to_json actual)

(* SDK geometry cases from annotations/pdf-locate-cases.json. *)
let pdf (row : Locate.cases_item) =
  let module A = Annotations in
  let read item =
    Records.Pdf_text_item.of_model
      (Result.get_ok
         (Models.decode Models.pdf_text_item (Yojson.Safe.to_string item)))
  in
  let entries =
    List.map
      (fun raw -> (read raw, raw))
      (J.to_list (field "items" row.anchored))
  in
  let overlaps, rectangles =
    A.locate_pdf (List.map fst entries) row.span.start row.span.end_
  in
  check "overlaps" (`List row.overlapping)
    (`List (List.map (fun item -> List.assq item entries) overlaps));
  let expected (r : Locate.pdf_coordinate) =
    (r.page, [ r.x; r.y; r.width; r.height ])
  and actual (r : Records.Pdf_coordinate.t) =
    (r.page, [ r.x; r.y; r.width; r.height ])
  in
  Alcotest.(check (list (pair int (list (float 0.)))))
    "rectangles"
    (List.map expected row.rects)
    (List.map actual rectangles);
  Alcotest.(check (list string))
    "fragments" row.fragments
    (List.map A.fragment rectangles)

(* Shared failure retry decisions from jobs/retry-cases.json. *)
let retry (row : Job_retry.cases_item) =
  let classification =
    Option.map
      (fun c ->
        Enums.Failure_class.of_string (Job_retry.failure_class_value c)
        |> Option.get)
      row.failure_class
  in
  Alcotest.(check bool)
    "retries" row.retries
    (Claims.will_retry_after ~retry_count:row.retry_count
       ~max_retries:row.max_retries classification)

(* Each row, a test case by its why. *)
let cases rows why test =
  List.map
    (fun row -> Alcotest.test_case (why row) `Quick (fun () -> test row))
    rows

let () =
  Alcotest.run "OCaml reader helpers"
    [
      ( "frames",
        cases bus_frame_cases.cases
          (function
            | Frames.Delivered { why; _ }
            | Frame_refused { why; _ }
            | Line_refused { why; _ } ->
                why)
          frame
        @ [
            Alcotest.test_case "a frame's trace" `Quick traced;
            Alcotest.test_case "a refused trace" `Quick refused_trace;
            Alcotest.test_case "heard as a typed read of its channel gives it"
              `Quick heard_as_its_channel;
            Alcotest.test_case "never heard as another channel's" `Quick
              heard_elsewhere;
          ] );
      ( "annotations",
        cases annotations_reader_cases.cases
          (fun (r : Readers.cases_item) -> r.why)
          annotation );
      ( "resources",
        cases resources_reader_cases.cases
          (function
            | Resource_cases.Read { why; _ } | Refused { why; _ } -> why)
          resource );
      ( "span builders",
        cases annotations_builder_cases.cases
          (function
            | Builders.Text_built { why; _ }
            | Text_refused { why; _ }
            | Pdf_built { why; _ }
            | Pdf_refused { why; _ } ->
                why)
          span_builder );
      ( "resource builders",
        cases annotations_builder_cases.resources
          (fun (r : Builders.resources_item) -> r.why)
          resource_builder );
      ( "annotation ids",
        cases annotations_id_cases.cases
          (function Ids.Derived { why; _ } | Refused { why; _ } -> why)
          identity
        @ [ Alcotest.test_case "a caller's own values" `Quick caller_values ] );
      ( "patterns",
        [ Alcotest.test_case "a text of any length" `Quick text_of_any_length ]
      );
      ( "reconciliation",
        cases annotations_reconcile_cases.cases
          (fun (r : Reconcile.cases_item) -> r.why)
          reconcile );
      ( "PDF locations",
        cases annotations_pdf_locate_cases.cases
          (fun (r : Locate.cases_item) -> r.why)
          pdf );
      ( "job retry",
        cases jobs_retry_cases.cases
          (fun (r : Job_retry.cases_item) -> r.why)
          retry );
    ]
