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

(* An object's members in order of their names. *)
let rec normalize = function
  | `Assoc fields ->
      `Assoc
        (List.sort compare
           (List.map (fun (key, value) -> (key, normalize value)) fields))
  | `List values -> `List (List.map normalize values)
  | value -> value

let check label expected actual =
  Alcotest.(check string)
    label
    (json (normalize expected))
    (json (normalize actual))

(* Every value the client was found to have made for itself, in any case: no two
   cases, nor two names of one, are given the same. *)
let ever_made = Hashtbl.create 16

(* [stated] with each [{"$fresh": name}] in it replaced by the value [sent] has
   in its place, held to be one. [made] is what each name of the case at hand
   stands for: a name stands for one value wherever it is in its case. *)
let rec read_in made stated sent =
  match (stated, sent) with
  | `Assoc [ ("$fresh", `String name) ], `String value when value <> "" ->
      if not (Hashtbl.mem made name) then (
        if Hashtbl.mem ever_made value then
          Alcotest.failf "the %s %s was made before" name value;
        Hashtbl.add ever_made value ();
        Hashtbl.add made name value);
      `String (Hashtbl.find made name)
  | `Assoc [ ("$fresh", `String name) ], sent ->
      Alcotest.failf "no %s was made: %s" name (json sent)
  | `Assoc fields, `Assoc sent ->
      `Assoc
        (List.map
           (fun (name, value) ->
             ( name,
               read_in made value
                 (Option.value (List.assoc_opt name sent) ~default:`Null) ))
           fields)
  | `List values, `List sent when List.compare_lengths values sent = 0 ->
      `List (List.map2 (read_in made) values sent)
  | stated, _ -> stated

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
  | Http of {
      meth : string;
      path : string;
      query : (string * string) list;
      body : string;
    }

module Surface = Protocol_data.Client_surface

let client_surface = Protocol_data.client_surface Protocol_root.root
let resolved = resolve (Surface.fixtures_json client_surface.fixtures)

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

(* The name and the media type a file's part states, of the content operation
   that sends it: a message's own, those of the text a model is given, and one
   of each for every file of a resource. *)
let file_part operation sends =
  match operation with
  | "putMessage" -> (string "name" sends, string "format" sends)
  | "putAnchoredText" ->
      ("anchored-text", "application/vnd.xynolog.anchored-text+json")
  | "putGivenText" -> (string "madeAs" sends, "text/plain")
  | _ -> ("upload", "application/octet-stream")

(* The form [body] carries what an upload [sends]: each text under its own
   name, any other member as its JSON text, the bytes of its file, and those of
   each further one, with what the upload states of them. *)
let check_form operation body sends =
  let stated = function `String value -> value | value -> json value in
  let part name head value =
    let part = "name=\"" ^ name ^ "\"" ^ head ^ "\r\n\r\n" ^ value ^ "\r\n" in
    let rec contains i =
      i + String.length part <= String.length body
      && (String.sub body i (String.length part) = part || contains (i + 1))
    in
    if not (contains 0) then Alcotest.fail ("missing multipart field " ^ name)
  in
  let filename, media_type = file_part operation sends in
  let file name value =
    part name
      ("; filename=\"" ^ filename ^ "\"\r\nContent-Type: " ^ media_type)
      value
  in
  List.iter
    (function
      | ("resourceId" | "conversationId" | "turnId"), _ -> ()
      | "content", value -> file "file" (J.to_string value)
      | "representations", further ->
          let further = J.to_list further in
          List.iter
            (fun added -> file "representation" (string "content" added))
            further;
          part "representationFields" ""
            (json
               (`List
                  (List.map
                     (fun added ->
                       `Assoc
                         (List.map
                            (fun (name, value) -> (name, text (stated value)))
                            (List.remove_assoc "content" (fields added))))
                     further)))
      | name, value -> part name "" (stated value))
    (fields sends)

let tests ~name ~(via : Surface.item_via) ~(row : Surface.cases_item) =
  Switch.run @@ fun sw ->
  let stream = Eio.Stream.create 32 in
  let bus = Served_body.create () in
  let clock =
    Clock.make ~wall:(Eio_mock.Clock.make ())
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let made = Hashtbl.create 2 in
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
  let call ~sw:_ ~meth ~path ~query ~headers:_ ~body =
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
              match (B.facts reply).shape with
              | Empty | Void -> `Assoc []
              | _ -> `Assoc [ ("response", answer) ]
            in
            frame (B.name reply) key answer
        | _ -> ());
        response 202 {|{"subscribers":3}|}
    | _ ->
        Eio.Stream.add stream (Http { meth; path; query; body });
        if
          meth = "PUT"
          || (meth = "POST" && List.mem path [ "/resources"; "/given-texts" ])
        then response 202 {|{"resourceId":"uploaded"}|}
        else if
          meth = "POST" && String.ends_with ~suffix:"/representations" path
        then
          response 202
            {|{"representation":{"mediaType":"text/plain","rel":"other"}}|}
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
      ~client_id:"surface" ~key ~gateway:Unread_gateway.address ~call
      ~global:Bus_registry.bridged_channels ~on_event ()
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
  let user_id v = get (Identifiers.User_id.of_string (J.to_string v)) in
  let conversation () =
    get (Identifiers.Conversation_id.of_string (string "conversationId" args))
  in
  let run () = get (Identifiers.Run_id.of_string (string "runId" args)) in
  let turn_id v = get (Identifiers.Turn_id.of_string (J.to_string v)) in
  let turn name = turn_id (field name args) in
  let strings v = List.map J.to_string (J.to_list v) in
  let resource () = resource_id (field "resourceId" args) in
  let annotation () = annotation_id (field "annotationId" args) in
  let instrument =
    given "instrument" (fun used ->
        List.map
          (read Models.instrument Records.Instrument.of_model)
          (J.to_list used))
  in
  let input descriptor of_model =
    read descriptor of_model (field "input" args)
  in
  let asked_of = given "askedOf" user_id in
  let job () = read Models.job Records.Job.of_model (field "job" args) in
  let held () =
    match job () with
    | JobRunning job -> job
    | _ -> failwith "only a job that runs is ended"
  in
  let written to_json value =
    Yojson.Safe.from_string (Yojson.Raw.to_string (to_json value))
  in
  let notify channel to_json event =
    Eio.Stream.add stream (Bus (channel, None, written to_json event))
  in
  let file data = Byte_source.byte_source_of (string "file" data) in
  let uploaded upload =
    match Upload.await (upload ~on_progress:ignore) with
    | Ok _ -> ()
    | Error (failure : Request_failure.t) -> Alcotest.fail failure.message
  in
  let invoke () =
    match name with
    | "frame.addEntityType" ->
        ignore (C.Frame.add_entity_type client ?instrument (string "type" args))
    | "frame.addEntityTypes" ->
        ignore
          (C.Frame.add_entity_types client ?instrument
             (strings (field "types" args)))
    | "frame.addTagSchema" ->
        ignore
          (C.Frame.add_tag_schema client ?instrument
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
    | "browse.conversations" ->
        ignore
          (C.fresh
             (C.Browse.conversations client
                ?filters:
                  (given "filters"
                     (read Models.browse_conversations_request
                        Records.Browse_conversations_request.of_model))
                ()))
    | "browse.conversation" ->
        ignore (C.fresh (C.Browse.conversation client (conversation ())))
    | "browse.conversationRun" ->
        ignore
          (C.fresh
             (C.Browse.conversation_run client (conversation ()) (run ())))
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
        ignore
          (C.Browse.resource_representation client
             ?checksum:(given "checksum" J.to_string)
             (resource ()))
    | "browse.resourceRepresentationStream" ->
        ignore
          (C.Browse.resource_representation_stream client
             ?checksum:(given "checksum" J.to_string) (resource ()) (fun _ ->
               ()))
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
    | "browse.profiles" ->
        ignore
          (C.Browse.profiles client
             ?dids:(given "dids" (fun dids -> List.map user_id (J.to_list dids)))
             ())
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
          (C.Mark.annotation client ?instrument
             (input Models.mark_annotation_request
                Records.Mark_annotation_request.of_model))
    | "mark.delete" ->
        ignore (C.Mark.delete client ?instrument (resource ()) (annotation ()))
    | "mark.archive" -> ignore (C.Mark.archive client ?instrument (resource ()))
    | "mark.unarchive" ->
        ignore (C.Mark.unarchive client ?instrument (resource ()))
    | "mark.updateEntityTypes" ->
        ignore
          (C.Mark.update_entity_types client ?instrument (resource ())
             ~current:(strings (field "current" args))
             ~updated:(strings (field "updated" args)))
    | "mark.nameConversation" ->
        ignore
          (C.Mark.name_conversation client ?instrument (conversation ())
             (string "name" args))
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
          (C.Bind.body client ?instrument (resource ()) (annotation ())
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
        ignore
          (C.fresh
             (C.Gather.referenced_by client
                ?filters:
                  (given "filters" (fun v ->
                       get (Records.Referenced_by_filters.of_json v)))
                (resource ())))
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
    | "yield.resource" ->
        let data = field "data" args in
        uploaded
          (C.Yield.resource client
             (Upload_request.of_json data ~file:(file data) ~further:file))
    | "yield.representation" ->
        let data = field "data" args in
        uploaded
          (C.Yield.representation client (resource ())
             (Upload_request.representation_of_json data ~file:(file data)))
    | "yield.anchoredText" ->
        let data = field "data" args in
        uploaded
          (C.Yield.anchored_text client (resource ())
             (Upload_request.anchored_text_of_json data ~file:(file data)))
    | "yield.message" ->
        let data = field "data" args in
        uploaded
          (C.Yield.message client (conversation ()) (turn "turnId")
             (Upload_request.message_of_json data ~file:(file data)))
    | "yield.turn" ->
        ignore
          (C.Yield.turn client
             ?prior_turn_id:(given "priorTurnId" turn_id)
             ?run_id:(given "runId" (fun _ -> run ()))
             ?instrument (conversation ()) (turn "turnId") (resource ()))
    | "yield.givenText" ->
        let data = field "data" args in
        uploaded
          (C.Yield.given_text client
             (Upload_request.given_text_of_json data ~file:(file data)))
    | "yield.delegate" ->
        let _release =
          C.Yield.delegate client ?asked_of
            (read Models.generation_job_params
               Records.Generation_job_params.of_model (field "params" args))
            ~on_report:ignore ~on_failure:ignore ~on_close:ignore ()
        in
        ()
    | "yield.delegateAnchoredText" ->
        let _release =
          C.Yield.delegate_anchored_text client ?asked_of (resource ())
            (read Models.anchored_text_job_params
               Records.Anchored_text_job_params.of_model (field "params" args))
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
          C.Mark.delegate client ?asked_of (resource ())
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
    | "job.announce" ->
        let _release =
          C.Job.announce client
            (notify (Option.get observed) Records.Job_announcement.to_json)
        in
        await_open client;
        frame (Option.get observed) None sends
    | "job.status" -> ignore (C.Job.status client (job_id (field "jobId" args)))
    | "job.list" ->
        ignore
          (C.Job.list client
             (read Models.job_list_request Records.Job_list_request.of_model
                (field "page" args)))
    | "job.create" ->
        ignore
          (C.Job.create client ?asked_of
             (read Models.job_description Records.Job_description.of_model
                (field "job" args)))
    | "job.take" -> ignore (C.Job.take client ?instrument (job ()))
    | "job.complete" ->
        ignore
          (C.Job.complete client
             ?result:
               (given "result"
                  (read Models.job_result Records.Job_result.of_model))
             ?instrument (held ()))
    | "job.release" ->
        ignore
          (C.Job.release client
             ?reached:
               (given "reached" (fun v -> get (Records.Job_reached.of_json v)))
             ?instrument (held ()))
    | "job.cancel" ->
        ignore (C.Job.cancel client ?instrument (job_id (field "jobId" args)))
    | "job.workers" -> ignore (C.Job.workers client)
    | "job.claim" ->
        let worker = field "worker" args in
        let claims =
          C.Job.claim client
            (Worker.make
               ?engine:
                 (Option.map
                    (read Models.engine Records.Engine.of_model)
                    (member "engine" (fields worker)))
               (List.map
                  (read Models.job_filter Records.Job_filter.of_model)
                  (J.to_list (field "accepts" worker))))
        in
        ignore (Claims.next ~sw claims)
    | "conversation.startRun" ->
        ignore
          (C.Conversation.start_run client
             ?calls_shown_from_turn_id:(given "callsShownFromTurnId" turn_id)
             ?instrument (conversation ()) (run ())
             ~answers_turn_id:(turn "answersTurnId")
             ~shown_from_turn_id:(turn "shownFromTurnId")
             (strings (field "givenResourceIds" args)))
    | "conversation.callTools" ->
        ignore
          (C.Conversation.call_tools client ?said:(given "said" J.to_string)
             ?instrument (conversation ()) (run ())
             (List.map
                (read Models.tool_call Records.Tool_call.of_model)
                (J.to_list (field "calls" args))))
    | "conversation.returnTool" ->
        ignore
          (C.Conversation.return_tool client ?instrument (conversation ())
             (run ())
             (get (Identifiers.Call_id.of_string (string "callId" args)))
             (Option.get
                (Enums.Tool_call_outcome.of_string (string "outcome" args)))
             (string "told" args))
    | "conversation.endRun" ->
        ignore
          (C.Conversation.end_run client
             ?reason:(given "reason" J.to_string)
             ?instrument (conversation ()) (run ())
             (Option.get (Enums.Run_end.of_string (string "outcome" args))))
    | "auth.me" -> ignore (C.Auth.me client)
    | "auth.mediaUrl" ->
        ignore (C.Auth.media_url client (resource ()) (string "checksum" args))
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
              check "payload" (read_in made sends payload) payload
          | _ -> failwith "expected a bus operation"
        in
        matching ()
    | Over_http operation -> (
        let id = Option.value (option_text "resourceId" sends) ~default:"" in
        let conversation () =
          "/conversations/" ^ string "conversationId" sends
        in
        let expected =
          match operation with
          | "getAnnotations" -> ("GET", "/resources/" ^ id ^ "/annotations")
          | "getResourceGraph" -> ("GET", "/resources/" ^ id ^ "/jsonld")
          | "getBinary" | "getBinaryStream" -> ("GET", "/resources/" ^ id)
          | "putBinary" -> ("POST", "/resources")
          | "putRepresentation" | "putAnchoredText" ->
              ("POST", "/resources/" ^ id ^ "/representations")
          | "putMessage" ->
              ("PUT", conversation () ^ "/turns/" ^ string "turnId" sends)
          | "putGivenText" -> ("POST", "/given-texts")
          | "getConversation" -> ("GET", conversation ())
          | "getConversationRun" ->
              ("GET", conversation () ^ "/runs/" ^ string "runId" sends)
          | "getCurrentUser" -> ("GET", "/api/users/me")
          | "getMediaUrl" -> ("POST", "/api/tokens/media")
          | "getProtectedResourceMetadata" ->
              ("GET", "/.well-known/oauth-protected-resource")
          | "healthCheck" -> ("GET", "/api/health")
          | "getStatus" -> ("GET", "/api/status")
          | _ -> failwith "unknown HTTP surface operation"
        in
        match next () with
        | Http { meth; path; query; body } -> (
            Alcotest.(check (pair string string))
              "HTTP request" expected (meth, path);
            Alcotest.(check (list (pair string string)))
              "HTTP query"
              (match (operation, option_text "checksum" sends) with
              | "getMediaUrl", _ | _, None -> []
              | _, Some checksum -> [ ("checksum", checksum) ])
              query;
            match operation with
            | "getMediaUrl" ->
                check "HTTP payload" sends (Yojson.Safe.from_string body)
            | "putBinary" | "putRepresentation" | "putAnchoredText"
            | "putMessage" | "putGivenText" ->
                check_form operation body sends
            | _ -> ())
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
   says each fault in the words of Protocol's table (Fault_said_rows), and
   [fault_of] takes the fault from what refused a read. A member OCaml lacks is named in codegen's Surface_coverage, and one
   this test does not know fails it. *)
let refusals () =
  let refusals =
    List.find
      (fun (m : Surface.modules_item) -> m.module_ = "refusals")
      client_surface.modules
  in
  List.iter
    (function
      | Surface.Function { member = "said"; _ } ->
          List.iter
            (fun (fault, said) ->
              Alcotest.(check string)
                "what is said of a fault" said (Refusals.said fault))
            Fault_said_rows.rows
      | Surface.Function { member = "faultOf"; _ } -> (
          match Models.decode Models.persisted_event_id {|{}|} with
          | Ok _ -> Alcotest.fail "an object was read as a PersistedEventId"
          | Error refused ->
              Alcotest.(check string)
                "the fault of what refused a read" "it is malformed"
                (Refusals.said (Refusals.fault_of refused)))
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
      client_surface.namespaces
  in
  Alcotest.run "OCaml client surface"
    (("refusals", [ Alcotest.test_case "each member OCaml has" `Quick refusals ])
    :: suites)
