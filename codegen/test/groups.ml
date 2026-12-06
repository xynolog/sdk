(* Each group refuses a spec that breaks a rule its files rely on, naming the
   file and the place; and the drift gate reports a file that is not what its
   group writes. *)

open Xynolog_codegen
module R = Tables.Bus_registry

let docs : R.docs = { lead = []; trailing = "" }
let prose : R.event_name_item list = [ String "Words." ]

let carrying channel schema : R.channels_item =
  Schema { channel; schema; validate = Some schema; docs; schema_docs = docs }

(* One operation, one event, one in-process channel: a registry every rule
   holds, its operation asking with [request]. *)
let registry ~request : R.t =
  {
    comment = "c";
    channel_order =
      {
        event_map =
          [
            request;
            "demo:limits-result";
            "demo:limits-failed";
            "demo:happened";
            "demo:internal";
          ];
        schemas = [];
      };
    channels =
      [
        carrying request "DemoRequest";
        carrying "demo:limits-result" "DemoResult";
        carrying "demo:limits-failed" "CommandError";
        carrying "demo:happened" "DemoEvent";
        carrying "demo:internal" "DemoInternal";
      ];
    operations =
      [
        {
          request;
          result = "demo:limits-result";
          failure = "demo:limits-failed";
          answered_by = Archivist;
          docs;
        };
      ];
    docs =
      {
        event_name = prose;
        enriched_events = prose;
        channel_schemas = prose;
        emittable_channel = prose;
      };
    in_process = { doc = prose; channels = [ "demo:internal" ] };
    kind = { doc = prose; command = []; event = [ "demo:happened" ] };
    audience =
      {
        doc = prose;
        everyone = [ "demo:happened" ];
        scoped = [];
        declared = [];
      };
    effect_ = { doc = prose; writes = [ request ]; reads = [] };
    trace =
      {
        meaning = "Where a relayed frame carries its trace.";
        field = "_carried";
      };
    stamps =
      {
        meaning = "The members of a payload the gateway writes.";
        emitter = "_userId";
        roles = "_roles";
      };
  }

let base = registry ~request:"demo:limits-requested"
let object_schema = Author.schema ~type_:[ Object ] ()

let base_schemas =
  [
    ("DemoRequest", object_schema);
    ("DemoResult", object_schema);
    ("CommandError", object_schema);
    ("DemoEvent", object_schema);
    ("DemoInternal", object_schema);
    ("DemoExtra", object_schema);
  ]

(* A registry with one of its parts changed. *)
let channels f (r : R.t) = { r with channels = f r.channels }
let operations f (r : R.t) = { r with operations = f r.operations }

let event_map f (r : R.t) =
  {
    r with
    channel_order =
      { r.channel_order with event_map = f r.channel_order.event_map };
  }

let in_process f (r : R.t) =
  {
    r with
    in_process = { r.in_process with channels = f r.in_process.channels };
  }

(* [items] with the one at [index] changed. *)
let nth index f items =
  List.mapi (fun i item -> if i = index then f item else item) items

let derived ?(schemas = base_schemas) registry =
  let component name =
    Option.map (Fixture.written "schema.json") (List.assoc_opt name schemas)
  in
  let ids =
    Result.get_ok
      (Decode.ids
         (List.map
            (fun (name, _) ->
              ( Decode.base ^ name ^ ".json",
                "components/schemas/" ^ name ^ ".json" ))
            schemas))
  in
  match Bus.Registry.derive ~ids ~component ~user_field:"_userId" registry with
  | Ok bus -> Ok bus
  | Error errors -> Error (List.map Decode.error_to_string errors)

let refusals ?schemas registry =
  match derived ?schemas registry with Ok _ -> [] | Error errors -> errors

let refuses ?schemas registry expected () =
  let found = refusals ?schemas registry in
  if not (List.mem ("bus/registry.json: " ^ expected) found) then
    Alcotest.failf "expected the refusal\n  %s\nfound\n  %s" expected
      (String.concat "\n  " found)

let accepts ?schemas registry () =
  Alcotest.(check (list string)) "refusals" [] (refusals ?schemas registry)

(* The base registry with one more channel, demo:extra, in-process and in the
   EventMap. *)
let with_channel channel =
  base
  |> channels (fun cs -> cs @ [ channel ])
  |> event_map (fun names -> names @ [ "demo:extra" ])
  |> in_process (fun names -> names @ [ "demo:extra" ])

let case name test = Alcotest.test_case name `Quick test

let axes =
  [
    case "the base registry holds every rule" (accepts base);
    case "prose of paragraphs and items, and a lead of every block"
      (accepts
         {
           (base
           |> operations
                (nth 0 (fun (o : R.operations_item) ->
                     {
                       o with
                       docs =
                         {
                           o.docs with
                           lead =
                             [
                               Section { section = "Part" };
                               String;
                               Comment { comment = prose };
                               Doc { doc = prose };
                             ];
                         };
                     })))
           with
           kind =
             {
               base.kind with
               doc = [ String "Words."; Object { items = [ "a"; "b" ] } ];
             };
         });
  ]

let payloads =
  [
    case "a channel of each shape" (fun () ->
        let channel = "demo:extra" and schema_docs = docs in
        List.iter
          (fun extra -> accepts (with_channel extra) ())
          [
            R.Schema
              {
                channel;
                schema = "DemoExtra";
                validate = None;
                docs;
                schema_docs;
              };
            Envelope
              {
                channel;
                schema = "DemoExtra";
                validate = None;
                docs;
                schema_docs;
              };
            Void { channel; validate = None; docs; schema_docs };
            Empty { channel; validate = None; docs; schema_docs };
            Stored_event
              {
                channel;
                event = "demo:extra";
                payload = "DemoPayload";
                validate = None;
                system = Some ();
                enriched = Some ();
                docs;
                schema_docs;
              };
          ]);
  ]

let with_schemas changes =
  changes
  @ List.filter (fun (n, _) -> not (List.mem_assoc n changes)) base_schemas

(* The registry derives, and its one operation's result names nothing beside
   its response. *)
let names_nothing ~schemas registry =
  match derived ~schemas registry with
  | Ok bus ->
      Alcotest.(check (list (pair string (list string))))
        "reply names"
        [ ("demo:limits-requested", []) ]
        bus.reply_names
  | Error errors -> Alcotest.fail (String.concat "\n" errors)

let derivations =
  [
    case "a reply names what its schema requires beside its response" (fun () ->
        match
          derived
            ~schemas:
              (with_schemas
                 [
                   ( "DemoResult",
                     Author.schema ~type_:[ Object ]
                       ~properties:
                         [
                           ("response", Author.schema ());
                           ("demoId", Author.schema ~type_:[ String ] ());
                         ]
                       ~required:[ "response"; "demoId" ] () );
                   ( "DemoRequest",
                     Author.schema ~type_:[ Object ]
                       ~properties:
                         [ ("demoId", Author.schema ~type_:[ String ] ()) ]
                       () );
                 ])
            base
        with
        | Ok bus ->
            Alcotest.(check (list (pair string (list string))))
              "reply names"
              [ ("demo:limits-requested", [ "demoId" ]) ]
              bus.reply_names
        | Error errors -> Alcotest.fail (String.concat "\n" errors));
    case "a reply that requires its response alone, or nothing, names nothing"
      (fun () ->
        List.iter
          (fun result ->
            names_nothing
              ~schemas:(with_schemas [ ("DemoResult", result) ])
              base)
          [
            Author.schema ~type_:[ Object ]
              ~properties:[ ("response", Author.schema ()) ]
              ~required:[ "response" ] ();
            Author.schema ~type_:[ Object ] ~properties:[] ();
          ]);
    case "a property a reply may state and does not require is no name"
      (fun () ->
        names_nothing
          ~schemas:
            (with_schemas
               [
                 ( "DemoResult",
                   Author.schema ~type_:[ Object ]
                     ~properties:
                       [
                         ("response", Author.schema ());
                         ("demoId", Author.schema ~type_:[ String ] ());
                       ]
                     ~required:[ "response" ] () );
               ])
          base);
    case "a reply of no schema names nothing, and no schema is read for it"
      (fun () ->
        let unread =
          List.filter (fun (name, _) -> name <> "DemoResult") base_schemas
        in
        let channel = "demo:limits-result" and schema_docs = docs in
        List.iter
          (fun result ->
            names_nothing ~schemas:unread
              (channels (nth 1 (fun _ -> result)) base))
          [
            R.Envelope
              {
                channel;
                schema = "DemoResult";
                validate = None;
                docs;
                schema_docs;
              };
            Empty { channel; validate = None; docs; schema_docs };
            Void { channel; validate = None; docs; schema_docs };
          ]);
    case "a reply whose schema is composed"
      (refuses
         ~schemas:
           (with_schemas
              [
                ( "DemoResult",
                  Author.schema
                    ~all_of:[ Author.schema ~type_:[ Object ] () ]
                    () );
              ])
         base
         "/operations/0: demo:limits-result carries DemoResult, which is \
          composed with allOf: what it requires is not read from its own \
          required");
    case "a reply naming what its request does not state"
      (refuses
         ~schemas:
           (with_schemas
              [
                ( "DemoResult",
                  Author.schema ~type_:[ Object ]
                    ~properties:[ ("demoId", Author.schema ()) ]
                    ~required:[ "demoId" ] () );
              ])
         base
         "/operations/0: demo:limits-result names \"demoId\" beside its \
          response, which demo:limits-requested does not state");
    case "a reply that is a stored event"
      (refuses
         (channels
            (nth 1 (fun _ : R.channels_item ->
                 Stored_event
                   {
                     channel = "demo:limits-result";
                     event = "demo:limits-result";
                     payload = "DemoPayload";
                     enriched = None;
                     system = None;
                     validate = None;
                     docs;
                     schema_docs = docs;
                   }))
            base)
         "/operations/0: demo:limits-result is the reply to \
          demo:limits-requested and is a stored event, which states no \
          response to name anything beside");
    case "a payload's stamps, through its composition" (fun () ->
        match
          derived
            ~schemas:
              (with_schemas
                 [
                   ( "DemoEvent",
                     Author.schema
                       ~properties:
                         [
                           ("_userId", Author.schema ());
                           ("name", Author.schema ());
                         ]
                       ~all_of:
                         [
                           Author.schema
                             ~ref_:
                               (Fixture.r
                                  "https://xynolog.org/protocol/Stamped.json")
                             ();
                         ]
                       () );
                   ( "Stamped",
                     Author.schema
                       ~properties:
                         [
                           ("_roles", Author.schema ());
                           ("_userId", Author.schema ());
                         ]
                       () );
                 ])
            base
        with
        | Ok bus ->
            Alcotest.(check (list string))
              "stamps" [ "_roles"; "_userId" ]
              (List.assoc "demo:happened" bus.stamps)
        | Error errors -> Alcotest.fail (String.concat "\n" errors));
    case "a union whose members declare different stamps"
      (refuses
         ~schemas:
           (with_schemas
              [
                ( "DemoEvent",
                  Author.schema
                    ~one_of:
                      [
                        Author.schema
                          ~ref_:
                            (Fixture.r
                               "https://xynolog.org/protocol/Signed.json")
                          ();
                        Author.schema
                          ~ref_:
                            (Fixture.r "https://xynolog.org/protocol/Plain.json")
                          ();
                      ]
                    () );
                ( "Signed",
                  Author.schema
                    ~properties:
                      [
                        ("_userId", Author.schema ()); ("kind", Author.schema ());
                      ]
                    () );
                ( "Plain",
                  Author.schema ~properties:[ ("kind", Author.schema ()) ] () );
              ])
         base
         "/channelOrder/eventMap/3: DemoEvent: its members do not declare the \
          same stamps ([_userId]; []), and a stamp is kept or dropped before \
          it is known which member a frame is");
    case "a union whose members declare the same stamps" (fun () ->
        match
          derived
            ~schemas:
              (with_schemas
                 [
                   ( "DemoEvent",
                     Author.schema
                       ~any_of:
                         [
                           Author.schema
                             ~ref_:
                               (Fixture.r
                                  "https://xynolog.org/protocol/Signed.json")
                             ();
                           Author.schema
                             ~ref_:
                               (Fixture.r
                                  "https://xynolog.org/protocol/Also.json")
                             ();
                         ]
                       () );
                   ( "Signed",
                     Author.schema
                       ~properties:
                         [
                           ("_userId", Author.schema ());
                           ("kind", Author.schema ());
                         ]
                       () );
                   ( "Also",
                     Author.schema
                       ~properties:[ ("_userId", Author.schema ()) ]
                       () );
                 ])
            base
        with
        | Ok bus ->
            Alcotest.(check (list string))
              "stamps" [ "_userId" ]
              (List.assoc "demo:happened" bus.stamps)
        | Error errors -> Alcotest.fail (String.concat "\n" errors));
    case "a payload schema referring to no component"
      (refuses
         ~schemas:
           (with_schemas
              [
                ( "DemoEvent",
                  Author.schema
                    ~all_of:
                      [ Author.schema ~ref_:(Fixture.r "Stamped.json") () ]
                    () );
              ])
         base
         "/channelOrder/eventMap/3: a payload schema refers to \
          \"Stamped.json\", which names no component schema");
    case "a payload naming a schema Protocol lacks"
      (refuses
         ~schemas:(List.remove_assoc "DemoEvent" base_schemas)
         base
         "/channelOrder/eventMap/3: names the schema DemoEvent, which Protocol \
          does not have");
    case "no limits operation"
      (refuses
         (registry ~request:"demo:requested")
         "/operations: no operation is named <flow>:limits-requested");
    case "limits operations that answer differently"
      (refuses
         (let r =
            base
            |> channels (fun cs ->
                cs
                @ [
                    carrying "other:limits-requested" "OtherRequest";
                    Envelope
                      {
                        channel = "other:limits-result";
                        schema = "OtherResult";
                        validate = None;
                        docs;
                        schema_docs = docs;
                      };
                    carrying "other:limits-failed" "CommandError";
                  ])
            |> operations (fun os ->
                os
                @ [
                    {
                      request = "other:limits-requested";
                      result = "other:limits-result";
                      failure = "other:limits-failed";
                      answered_by = Archivist;
                      docs;
                    };
                  ])
          in
          {
            r with
            effect_ =
              {
                r.effect_ with
                writes = r.effect_.writes @ [ "other:limits-requested" ];
              };
          })
         "/operations: the limits operations do not all ask and answer the \
          same: demo:limits-requested, other:limits-requested");
  ]

let names =
  let colliding =
    base
    |> channels (fun cs ->
        cs
        @ [ carrying "demo:x-y" "DemoExtra"; carrying "demo:x:y" "DemoExtra" ])
    |> event_map (fun names -> names @ [ "demo:x-y"; "demo:x:y" ])
    |> in_process (fun names -> names @ [ "demo:x-y"; "demo:x:y" ])
  in
  let refusal files =
    match derived colliding with
    | Error errors -> Alcotest.fail (String.concat "\n" errors)
    | Ok bus -> (
        match files bus with
        | Ok _ -> Alcotest.fail "accepted two channels of one name"
        | Error errors -> List.map Decode.error_to_string errors)
  in
  [
    case "two channels of one Go name" (fun () ->
        Alcotest.(check (list string))
          "refusals"
          [
            "bus/registry.json: /channels: \"demo:x-y\" and \"demo:x:y\" would \
             both be the Go name DemoXY";
          ]
          (refusal Bus.Go.files));
    case "two channels of one Python constant" (fun () ->
        Alcotest.(check (list string))
          "refusals"
          [
            "bus/registry.json: /channels: \"demo:x-y\" and \"demo:x:y\" would \
             both be the Python constant DEMO_X_Y";
          ]
          (refusal Bus.Python.files));
    case "Go names and Python constants" (fun () ->
        Alcotest.(check (list string))
          "Go"
          [ "MarkDelegateTimeout"; "JobQueued" ]
          (List.map Bus.Go.name [ "mark:delegate-timeout"; "job:queued" ]);
        Alcotest.(check (list string))
          "Python"
          [ "MARK_DELEGATE_TIMEOUT"; "EMIT_RETRY"; "A_B_" ]
          (List.map Bus.Python.constant
             [ "mark:delegate-timeout"; "emitRetry"; "a--b?" ]));
  ]

let text =
  [
    case "a width in code points" (fun () ->
        Alcotest.(check (list string))
          "padded"
          [ "\226\134\146  "; "abcd "; "\240\159\152\128  " ]
          [
            Text.pad "\226\134\146" 3;
            Text.pad "abcd" 3;
            Text.pad "\240\159\152\128" 3;
          ]);
    case "words wrapped to their width behind a lead" (fun () ->
        Alcotest.(check (list string))
          "wrapped"
          [ "one two"; "three"; "fourfourfour" ]
          (Text.wrapped ~lead:"// " ~width:12 "one  two\nthree fourfourfour"));
    case "a no-break space joins its words" (fun () ->
        Alcotest.(check (list string))
          "wrapped"
          [ "one"; "two\194\160three" ]
          (Text.wrapped ~lead:"// " ~width:12 "one two\194\160three"));
  ]

let output =
  [
    case "a write replaces each file that differs" (fun () ->
        let root = Filename.temp_dir "groups" "" in
        let file path text = { Output.path; text } in
        Output.write ~root
          [ file "a/same.txt" "same\n"; file "a/differs.txt" "old\n" ];
        let files =
          [
            file "a/same.txt" "same\n";
            file "a/differs.txt" "new\n";
            file "b/absent.txt" "x\n";
            file "c/laid-out.ts" "export const x = 1\n";
          ]
        in
        Output.write ~root files;
        Alcotest.(check (list (option string)))
          "written"
          (List.map (fun (f : Output.file) -> Some f.text) files)
          (List.map (Output.committed ~root) files));
    case "Prettier lays out the TypeScript files" (fun () ->
        Alcotest.(check (list bool))
          "laid out" [ true; false; false ]
          (List.map
             (fun path -> Output.prettier { Output.path; text = "" })
             [
               "typescript/core/src/a.ts";
               "go/a.go";
               "typescript/core/README.md";
             ]));
  ]

(* The stamp is the one "_" property of the UserId kind, or a refusal. *)
let stamp =
  let read properties =
    let kinds : Tables.Identifiers_kinds.t =
      {
        comment = "The UserId kind alone.";
        kinds =
          [ { schema = "UserId"; properties; accepts = []; refuses = [] } ];
        others = [];
      }
    in
    match User_stamp.field kinds with
    | Ok field -> Ok field
    | Error errors -> Error (List.map Decode.error_to_string errors)
  in
  let refused =
    "identifiers/kinds.json: /kinds/0/properties: names no stamp, or more than \
     one: a property beginning with \"_\""
  in
  [
    case "the UserId kind's one stamp" (fun () ->
        Alcotest.(check (result string (list string)))
          "stamp" (Ok "_userId")
          (read [ "_userId"; "userId" ]));
    case "no stamp" (fun () ->
        Alcotest.(check (result string (list string)))
          "stamp" (Error [ refused ]) (read [ "userId" ]));
    case "two stamps" (fun () ->
        Alcotest.(check (result string (list string)))
          "stamp" (Error [ refused ])
          (read [ "_userId"; "_holder" ]));
  ]

let () =
  Alcotest.run "groups"
    [
      ("bus axes", axes);
      ("bus payloads", payloads);
      ("bus derivations", derivations);
      ("bus names", names);
      ("user stamp", stamp);
      ("text", text);
      ("output", output);
    ]
