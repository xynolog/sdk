open Eio.Std
open Xynolog
module C = Client
module B = Bus_registry
module J = Yojson.Safe.Util

let field = J.member
let string name value = J.to_string (field name value)
let text value = `String value
let json = Yojson.Safe.to_string

let fields = function
  | `Assoc fields -> fields
  | `Null -> []
  | _ -> invalid_arg "object expected"

let get = function
  | Ok value -> value
  | Error _ -> failwith "invalid test input"

let member name fields = List.assoc_opt name fields
let option_text name value = Option.map J.to_string (member name (fields value))

let rec resolve fixtures = function
  | `Assoc [ ("$fixture", `String name) ] -> field name fixtures
  | `Assoc fields ->
      `Assoc
        (List.map (fun (key, value) -> (key, resolve fixtures value)) fields)
  | `List values -> `List (List.map (resolve fixtures) values)
  | value -> value

(* A JSON number is one value however it is written: a record types a
   [number] member as [float], and writes 10 as 10.0. *)
let rec normalize = function
  | `Assoc fields ->
      `Assoc
        (List.sort compare
           (List.map (fun (key, value) -> (key, normalize value)) fields))
  | `List values -> `List (List.map normalize values)
  | `Float number when Float.is_integer number && Float.abs number < 0x1p53 ->
      `Int (Float.to_int number)
  | value -> value

let check label expected actual =
  Alcotest.(check string)
    label
    (json (normalize expected))
    (json (normalize actual))

let await_open client =
  let bus = C.subscription client in
  let rec wait = function
    | Xynolog.Enums.Connection_state.Open -> ()
    | Xynolog.Enums.Connection_state.Closed ->
        failwith "test subscription closed"
    | previous -> wait (Subscription.await_state_change bus ~from:previous)
  in
  wait (Subscription.state bus)

type observation =
  | Bus of string * string option * Yojson.Safe.t
  | Http of string * string * string

module Surface = Protocol_cases.Client_surface

let resolved = resolve (Surface.fixtures_json Surface.table.fixtures)

(* Where a call is seen: on a channel of the bus, or as the HTTP request of
   the content or gateway operation it names. *)
type seen = On_bus of string | Over_http of string

let seen : Surface.item_via -> seen = function
  | Request { request = channel }
  | Emit { emit = channel }
  | Local { local = channel }
  | Observes { observes = channel } ->
      On_bus channel
  | Content { content = operation } | Gateway { gateway = operation } ->
      Over_http operation

let tests ~name ~(via : Surface.item_via) ~(row : Surface.cases_item) =
  Switch.run @@ fun sw ->
  let stream = Eio.Stream.create 32 in
  let bus = Served_body.create () in
  let clock =
    Clock.make ~wall:(Eio_mock.Clock.make ())
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let serial = ref 0 in
  let key () =
    incr serial;
    Printf.sprintf "surface-%d" !serial
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "test-token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let frame channel correlation payload =
    let body =
      `Assoc
        ([ ("channel", text channel); ("payload", payload) ]
        @ Option.to_list
            (Option.map (fun key -> ("correlationId", text key)) correlation))
    in
    Eio.Stream.add bus ("event: bus-event\ndata: " ^ json body ^ "\n\n")
  in
  let args = resolved row.args in
  let request =
    match via with Request { request } -> Some request | _ -> None
  in
  let observed =
    match via with Observes { observes } -> Some observes | _ -> None
  in
  let correlation = row.correlation_id in
  let sends = resolved row.sends in
  let remaining = ref (Option.to_list (Option.map resolved row.answers)) in
  let call ~sw:_ ~meth ~path ~headers:_ ~body =
    let body = Served_body.text body in
    let response status body =
      (status, [ ("content-type", "text/plain") ], Eio.Flow.string_source body)
    in
    match path with
    | "/bus/subscribe" -> (200, [], Served_body.source bus)
    | "/bus/emit" ->
        let envelope = Yojson.Safe.from_string body in
        let channel = string "channel" envelope in
        let key = option_text "correlationId" envelope in
        Eio.Stream.add stream (Bus (channel, key, field "payload" envelope));
        (match (!remaining, request) with
        | answer :: rest, Some requested when channel = requested ->
            remaining := rest;
            let operation =
              List.find
                (fun (B.Operation operation) ->
                  B.name (B.request operation) = channel)
                B.operations
            in
            let (B.Operation operation) = operation in
            let reply = B.result operation in
            let answer =
              match B.payload reply with
              | B.Empty | B.Void -> `Assoc []
              | _ -> `Assoc [ ("response", answer) ]
            in
            frame (B.name reply) key answer
        | _ -> ());
        response 202 {|{"subscribers":3}|}
    | _ ->
        Eio.Stream.add stream (Http (meth, path, body));
        if meth = "POST" && path = "/resources" then
          response 202 {|{"resourceId":"uploaded"}|}
        else response 200 {|{"annotations":[]}|}
  in
  let on_event = function
    | Ok (Wire_stream.Frame { route; payload = Ok payload; _ })
      when via = Local { local = route.channel } ->
        Eio.Stream.add stream
          (Bus
             ( route.channel,
               route.correlation_id,
               Yojson.Safe.from_string (B.encode payload) ))
    | _ -> ()
  in
  let client =
    C.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"surface" ~key ~call ~global:Bus_registry.bridged_channels
      ~on_event ()
  in
  let value name = member name (fields args) in
  let given name read =
    match value name with None | Some `Null -> None | Some v -> Some (read v)
  in
  let read descriptor of_model v =
    of_model (get (Models.decode descriptor (json v)))
  in
  let resource_id v = get (Identifiers.Resource_id.of_string (J.to_string v)) in
  let annotation_id v =
    get (Identifiers.Annotation_id.of_string (J.to_string v))
  in
  let job_id v = get (Identifiers.Job_id.of_string (J.to_string v)) in
  let strings v = List.map J.to_string (J.to_list v) in
  let resource () = resource_id (field "resourceId" args) in
  let annotation () = annotation_id (field "annotationId" args) in
  let input descriptor of_model =
    read descriptor of_model (field "input" args)
  in
  let written to_json value =
    Yojson.Safe.from_string (Yojson.Raw.to_string (to_json value))
  in
  let notify channel to_json event =
    Eio.Stream.add stream (Bus (channel, None, written to_json event))
  in
  let send_upload data =
    ignore
      (Upload.await
         (C.Yield.resource client
            (Upload_request.of_json data
               ~file:(Byte_source.byte_source_of (string "file" data)))
            ~on_progress:ignore))
  in
  let invoke () =
    match name with
    | "frame.addEntityType" ->
        ignore (C.Frame.add_entity_type client (string "type" args))
    | "frame.addEntityTypes" ->
        ignore (C.Frame.add_entity_types client (strings (field "types" args)))
    | "frame.addTagSchema" ->
        ignore
          (C.Frame.add_tag_schema client
             (read Models.tag_schema Records.Tag_schema.of_model
                (field "schema" args)))
    | "browse.resource" ->
        ignore (C.fresh (C.Browse.resource client (resource ())))
    | "browse.resources" ->
        ignore
          (C.fresh
             (C.Browse.resources client
                ?filters:
                  (given "filters"
                     (read Models.browse_resources_request
                        Records.Browse_resources_request.of_model))
                ()))
    | "browse.annotations" ->
        ignore (C.fresh (C.Browse.annotations client (resource ())))
    | "browse.annotation" ->
        ignore
          (C.fresh (C.Browse.annotation client (resource ()) (annotation ())))
    | "browse.entityTypes" -> ignore (C.fresh (C.Browse.entity_types client))
    | "browse.tagSchemas" -> ignore (C.fresh (C.Browse.tag_schemas client))
    | "browse.engines" -> ignore (C.fresh (C.Browse.engines client))
    | "browse.events" -> ignore (C.fresh (C.Browse.events client (resource ())))
    | "browse.resourceContent" ->
        ignore (C.Browse.resource_content client (resource ()))
    | "browse.resourceGraph" ->
        ignore (C.Browse.resource_graph client (resource ()))
    | "browse.resourceAnchoredText" ->
        ignore (C.Browse.resource_anchored_text client (resource ()))
    | "browse.resourceRepresentation" ->
        ignore (C.Browse.resource_representation client (resource ()))
    | "browse.resourceRepresentationStream" ->
        ignore
          (C.Browse.resource_representation_stream client (resource ())
             (fun _ -> ()))
    | "browse.resourceEvents" ->
        ignore (C.Browse.resource_events client (resource ()))
    | "browse.annotationHistory" ->
        ignore
          (C.Browse.annotation_history client (resource ()) (annotation ()))
    | "browse.files" ->
        ignore
          (C.Browse.files client
             ?dir_path:(given "dirPath" J.to_string)
             ?sort:
               (given "sort" (fun v ->
                    Option.get
                      (Records.Browse_directory_request.Sort.of_string
                         (J.to_string v))))
             ())
    | "browse.kb" -> ignore (C.Browse.kb client)
    | "browse.click" ->
        C.Browse.click client
          ?anchor_rect:
            (given "anchorRect"
               (read Models.anchor_rect Records.Anchor_rect.of_model))
          (annotation ())
    | "browse.openResource" -> C.Browse.open_resource client (resource ())
    | "browse.resourceViewed" -> C.Browse.resource_viewed client (resource ())
    | "mark.annotation" ->
        ignore
          (C.Mark.annotation client
             (input Models.create_annotation_request
                Records.Create_annotation_request.of_model))
    | "mark.delete" ->
        ignore (C.Mark.delete client (resource ()) (annotation ()))
    | "mark.archive" -> ignore (C.Mark.archive client (resource ()))
    | "mark.unarchive" -> ignore (C.Mark.unarchive client (resource ()))
    | "mark.updateEntityTypes" ->
        ignore
          (C.Mark.update_entity_types client (resource ())
             ~current:(strings (field "current" args))
             ~updated:(strings (field "updated" args)))
    | "mark.request" ->
        C.Mark.request client
          (resource_id (field "source" args))
          (read Models.annotation_selector Records.Annotation_selector.of_model
             (field "selector" args))
          (Option.get (Enums.Motivation.of_string (string "motivation" args)))
    | "mark.submit" ->
        C.Mark.submit client
          (input Models.mark_submit_event Records.Mark_submit_event.of_model)
    | "mark.reportDeleteError" ->
        C.Mark.report_delete_error client
          (input Models.resource_error_event
             Records.Resource_error_event.of_model)
    | "bind.body" ->
        ignore
          (C.Bind.body client (resource ()) (annotation ())
             (List.map
                (read Models.bind_body_operation
                   Records.Bind_body_operation.of_model)
                (J.to_list (field "operations" args))))
    | "bind.initiate" ->
        C.Bind.initiate client
          (input Models.bind_initiate_command
             Records.Bind_initiate_command.of_model)
    | "bind.reportBodyError" ->
        C.Bind.report_body_error client
          (input Models.resource_error_event
             Records.Resource_error_event.of_model)
    | "gather.annotation" ->
        ignore
          (Running.await
             (C.Gather.annotation client
                ?options:
                  (given "options"
                     (read Models.gather_annotation_options
                        Records.Gather_annotation_options.of_model))
                (resource ()) (annotation ())))
    | "gather.resource" ->
        ignore
          (C.Gather.resource client
             ?options:
               (given "options" (fun v ->
                    get (Records.Gather_resource_options.of_json v)))
             (resource ()))
    | "gather.referencedBy" ->
        ignore (C.fresh (C.Gather.referenced_by client (resource ())))
    | "match.search" ->
        ignore
          (Running.await
             (C.Match.search client
                ?options:
                  (given "options" (fun v ->
                       get (Records.Match_search_options.of_json v)))
                (resource ())
                (annotation_id (field "referenceId" args))
                (read Models.gathered_context Records.Gathered_context.of_model
                   (field "context" args))))
    | "match.requestSearch" ->
        C.Match.request_search client
          (input Models.match_search_request
             Records.Match_search_request.of_model)
          (string "correlationId" args)
    | "match.resources" ->
        ignore
          (C.fresh
             (C.Match.resources client
                ?filters:
                  (given "filters" (fun v ->
                       get (Records.Resource_search_filters.of_json v)))
                (string "search" args)))
    | "yield.resource" -> send_upload (field "data" args)
    | "yield.delegate" ->
        let _release =
          C.Yield.delegate client
            ?stall_deadline_ms:(given "stallDeadlineMs" J.to_int)
            (read Models.generation_job_params
               Records.Generation_job_params.of_model (field "params" args))
            ~on_report:ignore ~on_failure:ignore ~on_close:ignore ()
        in
        ()
    | "yield.cloneToken" -> ignore (C.Yield.clone_token client (resource ()))
    | "yield.fromToken" ->
        ignore (C.Yield.from_token client (string "token" args))
    | "yield.createFromToken" ->
        ignore
          (C.Yield.create_from_token client
             (get
                (Records.Create_from_token_options.of_json
                   (field "options" args))))
    | "yield.clone" -> C.Yield.clone client
    | "mark.delegate" ->
        let _release =
          C.Mark.delegate client (resource ())
            (read Models.mark_job_params Records.Mark_job_params.of_model
               (field "params" args))
            ~on_report:ignore ~on_failure:ignore ~on_close:ignore ()
        in
        ()
    | "beckon.attention" ->
        ignore
          (C.Beckon.attention client
             ?annotation_id:(given "annotationId" annotation_id)
             (resource ()))
    | "beckon.click" -> ignore (C.Beckon.click client (annotation ()))
    | "beckon.openResource" ->
        ignore (C.Beckon.open_resource client (resource ()))
    | "beckon.sparkleAll" ->
        ignore (C.Beckon.sparkle_all client (annotation ()))
    | "beckon.hover" ->
        C.Beckon.hover client (given "annotationId" annotation_id)
    | "beckon.sparkle" -> C.Beckon.sparkle client (annotation ())
    | "job.queued" | "job.progress" | "job.complete" | "job.fail" ->
        let channel = Option.get observed in
        let _release =
          match name with
          | "job.queued" ->
              C.Job.queued client
                (notify channel Records.Job_queued_event.to_json)
          | "job.progress" ->
              C.Job.progress client
                (notify channel Records.Job_report_progress_command.to_json)
          | "job.complete" ->
              C.Job.complete client
                (notify channel Records.Job_complete_command.to_json)
          | _ ->
              C.Job.fail client
                (notify channel Records.Job_fail_command.to_json)
        in
        await_open client;
        frame channel None sends
    | "job.status" -> ignore (C.Job.status client (job_id (field "jobId" args)))
    | "job.pollUntilComplete" ->
        ignore
          (C.Job.poll_until_complete client
             ~options:{ every_ms = None; within_ms = Some 1000 }
             (job_id (field "jobId" args)))
    | "job.cancel" -> ignore (C.Job.cancel client (job_id (field "jobId" args)))
    | "job.claim" ->
        ignore
          (Claims.next
             (C.Job.claim client
                (get (Records.Claim_options.of_json (field "options" args)))))
    | "auth.me" -> ignore (C.Auth.me client)
    | "auth.mediaToken" -> ignore (C.Auth.media_token client (resource ()))
    | "auth.protectedResourceMetadata" ->
        ignore (C.Auth.protected_resource_metadata client)
    | "system.healthCheck" -> ignore (C.System.health_check client)
    | "system.status" -> ignore (C.System.status client)
    | name -> failwith ("missing surface case dispatch for " ^ name)
  in
  let expect ~seen sends =
    let next () = Eio.Stream.take stream in
    match seen with
    | On_bus channel ->
        let matching () =
          match next () with
          | Bus (actual, key, payload) ->
              Alcotest.(check string) "channel" channel actual;
              Option.iter
                (fun key' ->
                  Alcotest.(check (option string))
                    "correlation id" (Some key') key)
                correlation;
              check "payload" sends payload
          | _ -> failwith "expected a bus operation"
        in
        matching ()
    | Over_http operation -> (
        let id = Option.value (option_text "resourceId" sends) ~default:"" in
        let expected =
          match operation with
          | "getAnnotations" -> ("GET", "/resources/" ^ id ^ "/annotations")
          | "getResourceGraph" -> ("GET", "/resources/" ^ id ^ "/jsonld")
          | "getAnchoredText" -> ("GET", "/resources/" ^ id ^ "/anchored-text")
          | "getBinary" | "getBinaryStream" -> ("GET", "/resources/" ^ id)
          | "putBinary" -> ("POST", "/resources")
          | "getCurrentUser" -> ("GET", "/api/users/me")
          | "getMediaToken" -> ("POST", "/api/tokens/media")
          | "getProtectedResourceMetadata" ->
              ("GET", "/.well-known/oauth-protected-resource")
          | "healthCheck" -> ("GET", "/api/health")
          | "getStatus" -> ("GET", "/api/status")
          | _ -> failwith "unknown HTTP surface operation"
        in
        match next () with
        | Http (meth, path, body) ->
            Alcotest.(check (pair string string))
              "HTTP request" expected (meth, path);
            if path = "/api/tokens/media" then
              check "HTTP payload" sends (Yojson.Safe.from_string body);
            if path = "/resources" then
              List.iter
                (fun (name, value) ->
                  let value = J.to_string value in
                  let substring =
                    if name = "content" then "\r\n\r\n" ^ value ^ "\r\n"
                    else "name=\"" ^ name ^ "\"\r\n\r\n" ^ value ^ "\r\n"
                  in
                  let rec contains i =
                    i + String.length substring <= String.length body
                    && (String.sub body i (String.length substring) = substring
                       || contains (i + 1))
                  in
                  if not (contains 0) then
                    Alcotest.fail ("missing multipart field " ^ name))
                (fields sends)
        | _ -> failwith "expected an HTTP request")
  in
  let expected () =
    expect ~seen:(seen via) sends;
    (if name = "browse.engines" then
       let limits =
         List.init 3 (fun _ ->
             match Eio.Stream.take stream with
             | Bus (channel, _, payload) ->
                 check "limits payload" (`Assoc []) payload;
                 channel
             | _ -> failwith "expected inference limits request")
         |> List.sort String.compare
       in
       Alcotest.(check (list string))
         "all limits follow metadata"
         [
           "gather:limits-requested";
           "job:limits-requested";
           "match:limits-requested";
         ]
         limits);

    List.iter
      (fun (step : Surface.then_item) ->
        match step with
        | Request { request; sends } ->
            expect ~seen:(On_bus request) (resolved sends)
        | Content { content; sends } ->
            expect ~seen:(Over_http content) (resolved sends))
      (Option.value row.then_ ~default:[])
  in
  let pending, _ = Promise.create () in
  Fiber.first
    (fun () ->
      invoke ();
      Promise.await pending)
    expected;
  C.close client;
  Session.close session

(* The surface's refusals module, as OCaml has each member of it: [said]
   says each fault as the module's docs say every SDK says it, and the fault
   [faultOf] finds is the one Refusals.of_error takes from what refused a
   read. A member OCaml lacks is named in codegen's Surface_coverage, and one
   this test does not know fails it. *)
let refusals () =
  let refusals =
    List.find
      (fun (m : Surface.modules_item) -> m.module_ = "refusals")
      Surface.table.modules
  in
  let contains text part =
    let n = String.length text and m = String.length part in
    let rec from i =
      i + m <= n && (String.sub text i m = part || from (i + 1))
    in
    from 0
  in
  List.iter
    (function
      | Surface.Function { member = "said"; _ } ->
          List.iter
            (fun (fault : Fault.t) ->
              let said = Refusals.said fault in
              if not (contains refusals.docs ("`" ^ said ^ "`")) then
                Alcotest.failf "the refusals module does not say %S" said)
            [
              { member = "x"; reason = Lacks };
              { member = "x"; reason = Malformed };
              { member = ""; reason = Malformed };
            ]
      | Surface.Function { member = "faultOf"; _ } -> (
          match Models.decode Models.persisted_event_id {|{}|} with
          | Ok _ -> Alcotest.fail "an object was read as a PersistedEventId"
          | Error refused ->
              Alcotest.(check string)
                "the fault of what refused a read" "it is malformed"
                (Refusals.said (Refusals.of_error refused)))
      | Surface.Function { member = "faultSaid"; _ }
      | Surface.Type { member = "Fault"; _ } ->
          ()
      | Surface.Reader { member; _ }
      | Surface.Function { member; _ }
      | Surface.Type { member; _ }
      | Surface.Constant { member; _ } ->
          Alcotest.failf "refusals.%s: OCaml's surface test does not know it"
            member)
    refusals.members

let () =
  let suites =
    List.map
      (fun (namespace : Surface.namespaces_item) ->
        let prefix = namespace.namespace in
        ( prefix,
          List.concat_map
            (fun (method_ : Surface.methods_item) ->
              let name = prefix ^ "." ^ method_.method_ in
              List.mapi
                (fun index row ->
                  Alcotest.test_case
                    (Printf.sprintf "%s %d" name (index + 1))
                    `Quick
                    (fun () ->
                      Eio_mock.Backend.run (fun () ->
                          tests ~name ~via:method_.via ~row)))
                method_.cases)
            namespace.methods ))
      Surface.table.namespaces
  in
  Alcotest.run "OCaml client surface"
    (("refusals", [ Alcotest.test_case "each member OCaml has" `Quick refusals ])
    :: suites)
