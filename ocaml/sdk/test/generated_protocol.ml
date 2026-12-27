module Bus = Xynolog.Bus_registry
module R = Xynolog.Enums.Frame_refusal_reason
module Selector = Xynolog.Selector

let selector json =
  let parsed = Yojson.Safe.from_string json in
  match Selector.of_json parsed with
  | Error _ -> Alcotest.fail "valid selector was refused"
  | Ok decoded ->
      Alcotest.(check string)
        "selector round trip" json
        (Yojson.Safe.to_string (Selector.to_json decoded))

let refuses json member reason =
  match Selector.of_json (Yojson.Safe.from_string json) with
  | Ok _ -> Alcotest.fail "invalid selector was accepted"
  | Error fault ->
      Alcotest.(check string) "fault member" member fault.member;
      Alcotest.(check bool) "fault reason" true (reason = fault.reason)

let selectors () =
  selector {|{"type":"TextPositionSelector","start":0,"end":9007199254740991}|};
  selector {|{"type":"TextQuoteSelector","exact":"a","suffix":"b"}|};
  selector {|{"type":"SvgSelector","value":"<svg/>"}|};
  selector {|{"type":"FragmentSelector","value":"page=1"}|};
  Alcotest.(check string)
    "a member no selector's schema names is dropped"
    {|{"type":"TextQuoteSelector","exact":"a"}|}
    (match
       Selector.of_json
         (Yojson.Safe.from_string
            {|{"type":"TextQuoteSelector","exact":"a","extension":1}|})
     with
    | Ok decoded -> Yojson.Safe.to_string (Selector.to_json decoded)
    | Error _ -> Alcotest.fail "valid selector was refused");
  refuses {|{"type":"Unknown"}|} "type" R.Malformed;
  refuses {|{"type":"TextQuoteSelector","exact":"a","suffix":null}|} "suffix"
    R.Malformed;
  refuses {|{"type":"TextPositionSelector","start":-1,"end":2}|} "start"
    R.Malformed;
  refuses {|{"type":"TextPositionSelector","start":0}|} "end" R.Lacks;
  refuses {|{"type":"TextPositionSelector","start":0,"end":9007199254740992}|}
    "end" R.Malformed

let operations () =
  Alcotest.(check bool)
    "browse operation reads" true
    ((Bus.facts Bus.Channels.browse_resource_requested).effect_ = Some Reads);
  Alcotest.(check bool)
    "creation is broadcast" true
    ((Bus.facts Bus.Channels.yield_created).audience = Some Everyone);
  let registered = Hashtbl.create 256 in
  List.iter
    (fun (Bus.Channel channel) ->
      let name = Bus.name channel in
      if Hashtbl.mem registered name then
        Alcotest.fail ("duplicate channel " ^ name);
      Hashtbl.add registered name ())
    Bus.channels;
  List.iter
    (fun (Bus.Operation operation) ->
      let request = Bus.request operation in
      let result = Bus.result operation in
      let failure = Bus.failure operation in
      Alcotest.(check bool)
        "somebody may emit an operation's request" true
        ((Bus.facts request).may_emit <> Nobody);
      List.iter
        (fun name ->
          Alcotest.(check bool)
            "operation channel is registered" true
            (Hashtbl.mem registered name))
        [ Bus.name request; Bus.name result; Bus.name failure ];
      Alcotest.(check bool)
        "operation replies are correlated" true
        ((Bus.facts result).delivery = Some Correlated
        && (Bus.facts failure).delivery = Some Correlated))
    Bus.operations

let payload_codecs () =
  let round_trip channel source =
    let decoded = Result.get_ok (Bus.decode channel source) in
    Alcotest.(check string) "wire literal preserved" source (Bus.encode decoded)
  in
  let refuse channel source member reason =
    match Bus.decode channel source with
    | Error (Bus.Invalid_payload fault) ->
        Alcotest.(check string) "fault member" member fault.member;
        Alcotest.(check bool) "fault reason" true (fault.reason = reason)
    | _ -> Alcotest.fail "expected a payload fault"
  in
  let module C = Bus.Channels in
  Alcotest.(check string)
    "a carried number written as the float nearest it"
    {|{"resourceId":"res-1","extension":[null,0.12345678901234568]}|}
    (Bus.encode
       (Result.get_ok
          (Bus.decode C.browse_resource_requested
             {|{"resourceId":"res-1","extension":[null,0.123456789012345678901]}|})));
  Alcotest.(check bool)
    "a carried number past every finite float is no JSON" true
    (match
       Bus.decode C.browse_resource_requested
         {|{"resourceId":"res-1","extension":[null,1e1000000000]}|}
     with
    | Error (Bus.Invalid_json _) -> true
    | _ -> false);
  let cancel_reply =
    Printf.sprintf
      {|{"response":{"accepted":%s,"job":{"status":"pending","metadata":{"id":"job-1","type":"mark","userId":"did:web:example:alice","created":"2026-11-07","revision":1,"retryCount":0,"maxRetries":1},"params":{"resourceId":"res-1"}}}}|}
  in
  round_trip C.job_cancel_ok (cancel_reply "true");
  round_trip C.mark_archive_ok "{}";
  round_trip C.yield_created
    {|{"id":"event","type":"yield:created","timestamp":"2026-11-07","userId":"did:web:example:alice","version":1,"payload":{"name":"a","format":"text/plain","contentChecksum":"hash","generator":{"@type":"Person","@id":"did:web:example:alice"},"creator":{"@type":"Person","@id":"did:web:example:alice"},"wasAttributedTo":{"@type":"Person","@id":"did:web:example:alice"}},"metadata":{"sequenceNumber":1}}|};
  refuse C.yield_created
    {|{"id":"event","type":"yield:created","timestamp":"2026-11-07","userId":"did:web:example:alice","version":1,"payload":{},"metadata":{"sequenceNumber":1}}|}
    "payload.name" R.Lacks;
  refuse C.browse_resource_requested {|{"resourceId":null}|} "resourceId"
    R.Lacks;
  refuse C.browse_resource_requested {|{"resourceId":"bad/path"}|} "resourceId"
    R.Malformed;
  refuse C.job_cancel_ok (cancel_reply {|"yes"|}) "response.accepted"
    R.Malformed;
  refuse C.job_cancel_ok {|{}|} "response" R.Lacks;
  refuse C.mark_archive_ok {|{"z":0,"a":0}|} "a" R.Malformed;
  match Bus.decode C.mark_archive_ok "{/* comment */}" with
  | Error (Bus.Invalid_json _) -> ()
  | _ -> Alcotest.fail "expected a strict JSON fault"

let component_codecs () =
  let module M = Xynolog.Models in
  let round_trip model source written =
    Alcotest.(check string)
      "component written back" written
      (M.encode (Result.get_ok (M.decode model source)))
  in
  round_trip M.bus_frame {|{"channel":"mark:archive-ok","payload":{}}|}
    {|{"channel":"mark:archive-ok","payload":{}}|};
  round_trip M.selector
    {|{"type":"TextPositionSelector","start":0.0,"end":9.007199254740991e15}|}
    {|{"type":"TextPositionSelector","start":0,"end":9007199254740991}|};
  (match
     M.decode M.selector
       {|{"type":"TextPositionSelector","start":0,"end":9.007199254740992e15}|}
   with
  | Error (M.Invalid_payload { member = "end"; reason = R.Malformed }) -> ()
  | _ -> Alcotest.fail "expected an integer above its maximum refused at end");
  match
    M.decode M.selector
      {|{"type":"TextPositionSelector","start":-0.00000000000000000001,"end":1}|}
  with
  | Error (M.Invalid_payload { member = "start"; reason = R.Malformed }) -> ()
  | _ -> Alcotest.fail "expected a union branch fault at start"

let required_table () =
  let module M = Xynolog.Models in
  let accepts model source =
    match M.decode model source with
    | Ok _ -> ()
    | Error _ -> Alcotest.fail ("refused " ^ source)
  in
  let refuses model source =
    match M.decode model source with
    | Error (M.Invalid_payload _) -> ()
    | _ -> Alcotest.fail ("expected a payload fault in " ^ source)
  in
  let faults model source member reason =
    match M.decode model source with
    | Error (M.Invalid_payload fault) ->
        Alcotest.(check string) "fault member" member fault.member;
        Alcotest.(check bool) "fault reason" true (fault.reason = reason)
    | _ -> Alcotest.fail ("expected a payload fault in " ^ source)
  in
  (* A step's wire is ^(GET|POST|PUT|DELETE|PATCH) /, its end unanchored. *)
  accepts M.conformance_step {|{"wire":"GET /resources"}|};
  accepts M.conformance_step {|{"wire":"PATCH /"}|};
  accepts M.conformance_step {|{"wire":"DELETE /a b\nc"}|};
  refuses M.conformance_step {|{"wire":"HEAD /"}|};
  refuses M.conformance_step {|{"wire":"GETPOST /"}|};
  refuses M.conformance_step {|{"wire":"GET/"}|};
  (* An error's code is one of errors/codes.json's control codes. *)
  accepts M.error_data {|{"code":"control.failed","retryable":false}|};
  faults M.error_data {|{"code":"control.unknown","retryable":false}|} "code"
    R.Malformed;
  faults M.error_data {|{"code":"bus.timeout","retryable":false}|} "code"
    R.Malformed;
  (* A claim's refusal is one of the bus request codes, or null. *)
  accepts M.claim_refusal {|{"code":"bus.unauthorized","message":"no"}|};
  accepts M.claim_refusal {|{"code":null,"message":"no"}|};
  faults M.claim_refusal {|{"code":"control.failed","message":"no"}|} "code"
    R.Malformed;
  (* A name is ^[0-9a-z]([-0-9a-z]*[0-9a-z])?$: the step in the group gives
     back the point the step after it takes. *)
  accepts M.metadata {|{"name":"a"}|};
  accepts M.metadata {|{"name":"a-b"}|};
  faults M.metadata {|{"name":"a-"}|} "name" R.Malformed;
  (* A driver step does not carry both returns and fails, whatever each
     holds. *)
  accepts M.conformance_step {|{"driver":"d","returns":{}}|};
  refuses M.conformance_step {|{"driver":"d","returns":{},"fails":{}}|};
  refuses M.conformance_step {|{"driver":"d","returns":{},"fails":null}|};
  (* A let step binds one name or more. *)
  accepts M.conformance_step {|{"let":{"a":1}}|};
  faults M.conformance_step {|{"let":{}}|} "let" R.Malformed;
  let inference providers =
    {|{"apiVersion":"xynolog.org/v1alpha1","kind":"Inference","metadata":{"name":"stack"},"spec":{"engines":{"jobs":{},"actors":{}},"providers":|}
    ^ providers ^ "}}"
  in
  accepts M.inference (inference {|{"ollama":{}}|});
  faults M.inference (inference "{}") "spec.providers" R.Malformed;
  faults M.inference
    (inference {|{"ollama":{},"ollma":{}}|})
    "spec.providers.ollma" R.Malformed;
  (* A name not of [names] is found before a value not of [values]. *)
  faults M.inference
    (inference {|{"ollma":{"bogus":1}}|})
    "spec.providers.ollma" R.Malformed;
  faults M.inference
    (inference {|{"ollama":{"bogus":1}}|})
    "spec.providers.bogus" R.Malformed

let record_views () =
  let module M = Xynolog.Models in
  let module R = Xynolog.Records in
  let annotations source =
    (Result.get_ok (M.decode M.get_annotations_response source)
    |> R.Get_annotations_response.of_model)
      .motivation
  in
  (match
     M.decode M.bus_frame
       {|{"channel":"mark:archive-ok","correlationId":null,"payload":{}}|}
   with
  | Error (M.Invalid_payload fault) ->
      Alcotest.(check string)
        "a null correlationId is a fault of it" "correlationId" fault.member;
      Alcotest.(check bool)
        "a null correlationId is malformed" true
        (fault.reason = Xynolog.Enums.Frame_refusal_reason.Malformed)
  | _ -> Alcotest.fail "a null correlationId was read");
  (match
     M.decode M.get_annotations_response
       {|{"annotations":[],"total":0,"motivation":null}|}
   with
  | Error (M.Invalid_payload fault) ->
      Alcotest.(check string)
        "a null motivation is a fault of it" "motivation" fault.member;
      Alcotest.(check bool)
        "a null motivation is malformed" true
        (fault.reason = Xynolog.Enums.Frame_refusal_reason.Malformed)
  | _ -> Alcotest.fail "a null motivation was read");
  Alcotest.(check bool)
    "an absent motivation is None" true
    (annotations {|{"annotations":[],"total":0}|} = None);
  Alcotest.(check bool)
    "a motivation is its value" true
    (annotations {|{"annotations":[],"total":0,"motivation":"highlighting"}|}
    = Some Xynolog.Enums.Motivation.Highlighting);
  let endpoint =
    Result.get_ok
      (M.decode M.kb_endpoint
         {|{"kind":"http","host":"example.org","port":443,"protocol":"https","hint":null}|})
    |> R.Kb_endpoint.of_model
  in
  (match endpoint with
  | R.Kb_endpoint.HttpEndpoint view ->
      Alcotest.(check string) "typed union selects HTTP" "example.org" view.host;
      Alcotest.(check bool)
        "a member the schema does not name is dropped" false
        (List.mem "hint"
           (Yojson.Safe.Util.keys
              (Yojson.Safe.from_string
                 (Yojson.Raw.to_string (R.Http_endpoint.to_json view)))))
  | _ -> Alcotest.fail "expected HTTP endpoint variant");
  let outcome =
    Result.get_ok
      (M.decode M.extraction_outcome
         {|{"kind":"extracted","method":"ocr","text":"sample","items":[]}|})
    |> R.Extraction_outcome.of_model
  in
  match outcome with
  | R.Extraction_outcome.ExtractedText view ->
      Alcotest.(check string) "composed record inherits text" "sample" view.text;
      Alcotest.(check bool)
        "composed record keeps branch method" true
        (view.method_ = Xynolog.Enums.Extraction_method.Ocr)
  | _ -> Alcotest.fail "expected extracted variant"

let () =
  Alcotest.run "generated protocol"
    [
      ( "models",
        [ Alcotest.test_case "selector records and union" `Quick selectors ] );
      ( "bus",
        [
          Alcotest.test_case "typed operation facts" `Quick operations;
          Alcotest.test_case "payload codecs" `Quick payload_codecs;
        ] );
      ( "components",
        [
          Alcotest.test_case "component codecs" `Quick component_codecs;
          Alcotest.test_case "required table" `Quick required_table;
          Alcotest.test_case "record and variant views" `Quick record_views;
        ] );
    ]
