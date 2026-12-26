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
    may_emit =
      {
        doc = prose;
        anyone = [ request ];
        roles = [ { role = "xynolog-worker"; channels = [ "demo:happened" ] } ];
        nobody = [];
        replies = "xynolog-service";
      };
    instrument =
      {
        doc = prose;
        field = "tools";
        takes = [ request ];
        takes_none = [ { why = "Words."; channels = [ "demo:happened" ] } ];
      };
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
    ("StoredEventResponse", object_schema);
    ("EnrichedResourceEvent", object_schema);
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
                stream = { kind = Vocabulary; named_by = None };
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
                     stream = { kind = Resource; named_by = Some "/resourceId" };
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
              (bus.channel "demo:happened").stamps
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
              "stamps" [ "_userId" ] (bus.channel "demo:happened").stamps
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
            |> event_map (fun names ->
                names
                @ [
                    "other:limits-requested";
                    "other:limits-result";
                    "other:limits-failed";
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
            may_emit =
              {
                r.may_emit with
                anyone = r.may_emit.anyone @ [ "other:limits-requested" ];
              };
          })
         "/operations: the limits operations do not all ask and answer the \
          same: demo:limits-requested, other:limits-requested");
  ]

(* The census of the registry's members: each member of Protocol's model of
   the bus registry (Tables.Bus_registry) is carried by the record of a
   channel (Bus.Registry.channel), or is named here as no fact of one channel,
   with why. Its patterns name every member, with no [_] for the rest, and
   warnings 8 and 9 are errors here, whatever the build's profile: a member,
   or a shape of channel, that Protocol's model gains fails this file's build
   until it is placed. A member on the record is checked against the record
   [derive] gives of a registry that holds every shape and every place on
   each axis.

   A pattern is the gate, not a list of names a test compares with the
   schema's: the model's types are what the generator decodes the registry
   into, so a member of them cannot be missed, and the compiler names it, and
   where it must be placed. *)
module Census = struct
  [@@@ocaml.warning "@8@9"]

  module B = Bus.Registry

  let holds what ok = if not ok then Alcotest.failf "%s" what

  (* An entry of channels[], against its channel's record. [event] is always
     its channel's own name, Protocol refuses another, so the record's name
     carries it. *)
  let entry (bus : B.t) (c : R.channels_item) =
    let same name shape validate docs schema_docs =
      let r = bus.channel name in
      holds (name ^ ": shape") (r.shape = shape);
      holds (name ^ ": validate") (r.validate = validate);
      holds (name ^ ": docs") (r.docs = docs);
      holds (name ^ ": schemaDocs") (r.schema_docs = schema_docs)
    in
    match c with
    | Schema { channel; schema; validate; docs; schema_docs } ->
        same channel (B.Schema { component = schema }) validate docs schema_docs
    | Envelope { channel; schema; validate; docs; schema_docs } ->
        same channel
          (B.Envelope { component = schema })
          validate docs schema_docs
    | Stored_event
        {
          channel;
          event;
          payload;
          enriched;
          stream = { kind; named_by };
          validate;
          docs;
          schema_docs;
        } ->
        holds (channel ^ ": event") ((bus.channel event).name = channel);
        same channel
          (B.Stored_event
             {
               payload;
               enriched = Option.is_some enriched;
               stream = { kind; named_by };
             })
          validate docs schema_docs
    | Void { channel; validate; docs; schema_docs } ->
        same channel B.Void validate docs schema_docs
    | Empty { channel; validate; docs; schema_docs } ->
        same channel B.Empty validate docs schema_docs

  (* Each channel is in [list] exactly when its record holds [value]. *)
  let axis (bus : B.t) what field values =
    List.iter
      (fun (r : B.channel) ->
        List.iter
          (fun (value, list) ->
            holds
              (Printf.sprintf "%s: %s" r.name what)
              (List.mem r.name list = (field r = Some value)))
          values)
      bus.channels

  let registry (bus : B.t) =
    let {
      R.comment = _ (* The table's note on itself. *);
      channel_order = { event_map; schemas = _ };
      (* The order of a list of each channel's validate. No SDK has one: the
         validate is a field of the channel's record, and the records are in
         event_map's order. *)
      channels;
      operations;
      docs =
        {
          event_name = _;
          enriched_events = _;
          channel_schemas = _;
          emittable_channel = _;
        };
      (* Prose of what a language names for every channel together:
         TypeScript's list of the enriched events prints its own, and no SDK
         names what the other three are of. *)
      in_process = { doc = _; channels = in_process };
      kind = { doc = _; command; event };
      audience = { doc = _; everyone; scoped; declared };
      effect_ = { doc = _; writes; reads };
      may_emit = { doc = _; anyone; roles; nobody; replies };
      (* One member, which the record's may_emit carries: Protocol's May_emit
         derives it of these, the operations and the in-process channels. *)
      instrument = { doc = _; field = _; takes; takes_none };
      (* Whether a channel takes one is all the record holds. field is one
         name, of no channel, which each payload's own schema has, and why a
         channel takes none is prose for the registry's reader. *)
      trace = { meaning = _; field = _ };
      (* One member of every frame a relay carries, of no channel. *)
      stamps = { meaning = _; emitter = _; roles = _ };
    (* One pair of member names the gateway writes on every emit, of no
         channel; the stamps a channel's payload declares are the record's,
         derived of its component schema. *)
    } =
      bus.registry
    in
    holds "the table is in channelOrder.eventMap's order"
      (List.map (fun (r : B.channel) -> r.name) bus.channels = event_map);
    List.iter (entry bus) channels;
    List.iter
      (fun (r : B.channel) ->
        holds (r.name ^ ": inProcess")
          (r.in_process = List.mem r.name in_process);
        (* No principal emits a channel that never reaches the gateway. *)
        if r.in_process then
          holds (r.name ^ ": mayEmit") (r.may_emit = May_emit.Nobody))
      bus.channels;
    (* Each channel a member of mayEmit names may be emitted as it names. *)
    let emitted_by may_emit names =
      List.iter
        (fun name ->
          holds (name ^ ": mayEmit") ((bus.channel name).may_emit = may_emit))
        names
    in
    emitted_by May_emit.Anyone anyone;
    List.iter
      (fun { R.role; channels } -> emitted_by (May_emit.Role role) channels)
      roles;
    emitted_by May_emit.Nobody nobody;
    List.iter
      (fun (r : B.channel) ->
        holds (r.name ^ ": instrument") (r.instrument = List.mem r.name takes))
      bus.channels;
    List.iter
      (fun { R.why = _; channels } ->
        List.iter
          (fun name ->
            holds (name ^ ": instrument") (not (bus.channel name).instrument))
          channels)
      takes_none;
    axis bus "kind" (fun r -> r.kind) [ (B.Command, command); (B.Event, event) ];
    axis bus "audience"
      (fun r -> r.audience)
      [ (B.Everyone, everyone); (B.Scoped, scoped); (B.Declared, declared) ];
    axis bus "effect"
      (fun r -> r.effect_)
      [ (B.Writes, writes); (B.Reads, reads) ];
    List.iter
      (fun {
             R.request;
             result;
             failure;
             answered_by = _;
             docs =
               { lead = _; trailing = _ }
               (* Each is the operation's, of none of its channels. *);
           } ->
        (* A channel's part in an operation, its request, its result or its
           failure, is the operation's to say, in each SDK's table of
           operations, and is no fact of the record. Delivery does not give
           it: a result and a failure are both correlated. It is derived of
           it, and is held to it here. *)
        holds (request ^ ": delivery")
          ((bus.channel request).delivery = Some B.Passing);
        List.iter
          (fun reply ->
            holds (reply ^ ": delivery")
              ((bus.channel reply).delivery = Some B.Correlated);
            (* Who may answer is the role that lists the reply, or else the
               one mayEmit.replies names. *)
            let answers =
              List.find_map
                (fun { R.role; channels } ->
                  if List.mem reply channels then Some role else None)
                roles
              |> Option.value ~default:replies
            in
            holds (reply ^ ": mayEmit")
              ((bus.channel reply).may_emit = May_emit.Role answers))
          [ result; failure ])
      operations
end

(* A registry that holds every shape of channel, every place on each axis and
   each way mayEmit decides who may emit, an operation a worker answers among
   them, beside the base's operation, event and in-process channel. Of what a
   shape may state or not, it holds one channel that does and one that does
   not: a stored event carried enriched, whose stream a member of it names, and
   one that is neither, and a schema that nothing is validated against. *)
let every =
  let docs : R.docs =
    {
      lead =
        [
          String;
          Section { section = "Of the listing" };
          Comment { comment = [ String "Of the lines after it." ] };
          Doc
            {
              doc =
                [
                  String "Of the channel itself.";
                  Object { items = [ "One thing."; "Another." ] };
                ];
            };
        ];
      trailing = "Of the event.";
    }
  and schema_docs : R.docs =
    {
      lead = [ Doc { doc = [ String "Of the channel's schema." ] } ];
      trailing = "Of the schema.";
    }
  in
  base
  |> operations (fun os ->
      os
      @ [
          {
            request = "demo:work-requested";
            result = "demo:work-result";
            failure = "demo:work-failed";
            answered_by = Worker;
            docs;
          };
        ])
  |> channels (fun cs ->
      cs
      @ [
          carrying "demo:work-requested" "DemoRequest";
          carrying "demo:work-result" "DemoResult";
          carrying "demo:work-failed" "CommandError";
          Envelope
            {
              channel = "demo:directed";
              schema = "DemoExtra";
              validate = None;
              docs;
              schema_docs;
            };
          Stored_event
            {
              channel = "demo:recorded";
              event = "demo:recorded";
              payload = "DemoPayload";
              enriched = Some ();
              stream = { kind = Principal; named_by = Some "/userId" };
              validate = None;
              docs;
              schema_docs;
            };
          Stored_event
            {
              channel = "demo:noted";
              event = "demo:noted";
              payload = "DemoPayload";
              enriched = None;
              stream = { kind = Vocabulary; named_by = None };
              validate = None;
              docs;
              schema_docs;
            };
          Schema
            {
              channel = "demo:told";
              schema = "DemoEvent";
              validate = None;
              docs;
              schema_docs;
            };
          Void
            { channel = "demo:signalled"; validate = None; docs; schema_docs };
          Empty { channel = "demo:emptied"; validate = None; docs; schema_docs };
        ])
  |> event_map (fun names ->
      names
      @ [
          "demo:work-requested";
          "demo:work-result";
          "demo:work-failed";
          "demo:directed";
          "demo:recorded";
          "demo:noted";
          "demo:told";
          "demo:signalled";
          "demo:emptied";
        ])
  |> in_process (fun names -> names @ [ "demo:signalled" ])
  |> fun r ->
  {
    r with
    kind =
      {
        r.kind with
        command = [ "demo:directed" ];
        event =
          r.kind.event
          @ [ "demo:recorded"; "demo:noted"; "demo:told"; "demo:emptied" ];
      };
    audience =
      {
        r.audience with
        everyone = r.audience.everyone @ [ "demo:noted" ];
        scoped = [ "demo:recorded" ];
        declared = [ "demo:directed"; "demo:told"; "demo:emptied" ];
      };
    effect_ =
      { r.effect_ with reads = [ "demo:work-requested"; "demo:directed" ] };
    may_emit =
      {
        r.may_emit with
        anyone = r.may_emit.anyone @ [ "demo:work-requested"; "demo:directed" ];
        roles =
          [
            {
              role = "xynolog-worker";
              channels =
                [
                  "demo:happened";
                  "demo:recorded";
                  "demo:noted";
                  "demo:work-result";
                  "demo:work-failed";
                ];
            };
          ];
        nobody = [ "demo:told"; "demo:emptied" ];
      };
    instrument =
      {
        r.instrument with
        takes = r.instrument.takes @ [ "demo:recorded" ];
        takes_none =
          r.instrument.takes_none
          @ [ { why = "Words."; channels = [ "demo:directed" ] } ];
      };
  }

(* The stored form of an enriched event declares a stamp. *)
let every_schemas =
  with_schemas
    [
      ( "EnrichedResourceEvent",
        Author.schema ~type_:[ Object ]
          ~properties:[ ("_userId", Author.schema ()) ]
          () );
    ]

let every_derived () =
  match derived ~schemas:every_schemas every with
  | Ok bus -> bus
  | Error errors -> Alcotest.fail (String.concat "\n" errors)

(* Each value a channel of the pinned registry has on an axis is in the axis's
   list (Bus.Fact_words), which a writer declares a language's values from: the
   list can miss one that the axis has words for, and the compiler does not
   say so. *)
let each_value_is_listed (bus : Bus.Registry.t) =
  let module B = Bus.Registry in
  let module W = Bus.Fact_words in
  let listed what (axis : _ W.axis) value =
    List.iter
      (fun (c : B.channel) ->
        Option.iter
          (fun value ->
            if not (List.mem value axis.values) then
              Alcotest.failf "%s: %s: %s is not listed" c.name what
                (axis.in_words value).wire)
          (value c))
      bus.channels
  in
  listed "stream" W.stream_kind (fun c ->
      Option.map
        (fun (event : B.stored_event) -> event.stream.kind)
        (B.recorded_event c));
  listed "kind" W.kind (fun c -> c.kind);
  listed "audience" W.audience (fun c -> c.audience);
  listed "effect" W.effect_ (fun c -> c.effect_);
  listed "delivery" W.delivery (fun c -> c.delivery)

let pinned () =
  match
    Result.bind Pinned.protocol (fun { Protocol.spec; _ } ->
        Bus.Registry.of_spec spec)
  with
  | Ok bus -> bus
  | Error errors ->
      Alcotest.fail
        (String.concat "\n" (List.map Decode.error_to_string errors))

let census =
  [
    case "the record carries every member of the registry's model" (fun () ->
        Census.registry (every_derived ()));
    case "the record carries every member of the pinned registry" (fun () ->
        Census.registry (pinned ()));
    case "every value a channel has is in its axis's list" (fun () ->
        each_value_is_listed (pinned ()));
    case "the channel the facts' words name is the registry's" (fun () ->
        let named = Bus.Fact_words.resume_gap in
        Alcotest.(check (list string))
          "named" [ named ]
          (List.filter_map
             (fun (c : Bus.Registry.channel) ->
               if c.name = named then Some c.name else None)
             (pinned ()).channels));
    case "the member the facts' words name is the enriched event's" (fun () ->
        let spec =
          match Pinned.protocol with
          | Ok { Protocol.spec; _ } -> spec
          | Error errors ->
              Alcotest.fail
                (String.concat "\n" (List.map Decode.error_to_string errors))
        in
        let component = Bus.Registry.stored_event_component ~enriched:true in
        let rec declared (schema : Schema.t) =
          Bus.Registry.properties schema
          @
          match schema with
          | Schema { all_of = Some parts; _ } -> List.concat_map declared parts
          | Schema _ | Boolean_schema _ -> []
        in
        Alcotest.(check bool)
          "declared" true
          (match Bus.Registry.component spec component with
          | Some schema ->
              List.mem Bus.Fact_words.enriched_member (declared schema)
          | None -> false));
    case "Rust's type of a channel says what the registry says of it" (fun () ->
        let text =
          match Bus.Rust.channels (every_derived ()) with
          | Ok { Output.text; _ } -> text
          | Error _ -> Alcotest.fail "Rust refuses the registry"
        in
        let before_type =
          let lines = String.split_on_char '\n' text in
          let rec until above = function
            | "pub struct DemoRecorded;" :: _ -> above
            | line :: rest when String.starts_with ~prefix:"///" line ->
                until (line :: above) rest
            | _ :: rest -> until [] rest
            | [] -> Alcotest.fail "no type is DemoRecorded"
          in
          List.rev (until [] lines)
        in
        Alcotest.(check (list string))
          "its doc"
          [
            "/// `demo:recorded`";
            "///";
            "/// Of the channel itself.";
            "///";
            "/// - One thing.";
            "/// - Another.";
            "///";
            "/// Of the channel's schema.";
          ]
          before_type);
    case "Python's constant of a channel says what the registry says of it"
      (fun () ->
        let text =
          match Bus.Python.files (every_derived ()) with
          | Ok ({ Output.text; _ } :: _) -> text
          | Ok [] | Error _ -> Alcotest.fail "Python refuses the registry"
        in
        let rec after = function
          | line :: rest when not (String.ends_with ~suffix:"\"\"\"" line) ->
              line :: after rest
          | last -> List.filteri (fun i _ -> i = 0) last
        in
        let rec under = function
          | line :: rest
            when String.starts_with ~prefix:"DEMO_RECORDED: Final" line ->
              after rest
          | _ :: rest -> under rest
          | [] -> Alcotest.fail "no constant is DEMO_RECORDED"
        in
        Alcotest.(check (list string))
          "its doc"
          [
            "\"\"\"Of the channel itself.";
            "";
            "- One thing.";
            "- Another.";
            "";
            "Of the channel's schema.\"\"\"";
          ]
          (under (String.split_on_char '\n' text)));
    case "Go's value of a channel says what the registry says of it" (fun () ->
        let text =
          match Bus.Go.files (every_derived ()) with
          | Ok ({ Output.text; _ } :: _) -> text
          | Ok [] | Error _ -> Alcotest.fail "Go refuses the registry"
        in
        let is_doc line = String.starts_with ~prefix:"\t//" line in
        let rec before above = function
          | line :: _ when String.starts_with ~prefix:"\tDemoRecorded " line ->
              List.rev above
          | line :: rest ->
              before (if is_doc line then line :: above else []) rest
          | [] -> Alcotest.fail "no value is DemoRecorded"
        in
        Alcotest.(check (list string))
          "its doc"
          [
            "\t// DemoRecorded: Of the channel itself.";
            "\t//";
            "\t//   - One thing.";
            "\t//   - Another.";
            "\t//";
            "\t// Of the channel's schema.";
          ]
          (before [] (String.split_on_char '\n' text)));
    case "C#'s value of a channel says what the registry says of it" (fun () ->
        let lines =
          String.split_on_char '\n' (Bus.Csharp.file (every_derived ())).text
        in
        let rec before above = function
          | line :: _
            when List.mem "DemoRecorded" (String.split_on_char ' ' line) ->
              above
          | line :: rest -> before line rest
          | [] -> Alcotest.fail "no value is DemoRecorded"
        in
        Alcotest.(check string)
          "its doc"
          "    /// <summary>Of the channel itself. One thing. Another. Of the \
           channel's schema.</summary>"
          (before "" lines));
    case "TypeScript's map of the channels says of each what the registry does"
      (fun () ->
        let text =
          match Bus.Typescript.files (every_derived ()) with
          | { Output.text; _ } :: _ -> text
          | [] -> Alcotest.fail "TypeScript writes no file of the bus"
        in
        let rec before above = function
          | line :: _ when String.starts_with ~prefix:"  'demo:recorded':" line
            ->
              List.rev above
          | ("  /**" as line) :: rest -> before [ line ] rest
          | line :: rest -> before (line :: above) rest
          | [] -> Alcotest.fail "no channel is demo:recorded"
        in
        Alcotest.(check (list string))
          "its doc"
          [
            "  /**";
            "   * Of the channel itself.";
            "   *";
            "   * - One thing.";
            "   * - Another.";
            "   *";
            "   * Of the channel's schema.";
            "   */";
          ]
          (before [] (String.split_on_char '\n' text)));
    case "Swift's value of a channel says what the registry says of it"
      (fun () ->
        let value =
          Swift_sdk.Channel_facts.value
            ((every_derived ()).channel "demo:recorded")
            ~payload:(Swift_syntax.Named "Demo")
        in
        Alcotest.(check (list string))
          "its doc"
          [
            "Of the channel itself.";
            "";
            "- One thing.";
            "- Another.";
            "";
            "Of the channel's schema.";
          ]
          value.doc);
    case "Haskell's constructor of a channel says what the registry says of it"
      (fun () ->
        Alcotest.(check (list string))
          "its doc"
          [
            "Of the channel itself.";
            "";
            "One thing.";
            "";
            "Another.";
            "";
            "Of the channel's schema.";
          ]
          (Haskell_sdk.Channel_facts.about
             ((every_derived ()).channel "demo:recorded")));
    case "OCaml's value of a channel says what the registry says of it"
      (fun () ->
        Alcotest.(check (option string))
          "its doc"
          (Some
             "Of the channel itself.\n\n\
              One thing.\n\n\
              Another.\n\n\
              Of the channel's schema.")
          (Ocaml_sdk.Channel_facts.about
             ((every_derived ()).channel "demo:recorded")));
    case "each channel's delivery" (fun () ->
        let bus = every_derived () in
        Alcotest.(check (list (pair string (option string))))
          "delivery"
          [
            ("demo:limits-requested", Some "passing");
            ("demo:limits-result", Some "correlated");
            ("demo:limits-failed", Some "correlated");
            ("demo:happened", Some "passing");
            ("demo:internal", None);
            ("demo:work-requested", Some "passing");
            ("demo:work-result", Some "correlated");
            ("demo:work-failed", Some "correlated");
            ("demo:directed", Some "passing");
            ("demo:recorded", Some "positioned");
            ("demo:noted", Some "passing");
            ("demo:told", Some "passing");
            ("demo:signalled", None);
            ("demo:emptied", Some "passing");
          ]
          (List.map
             (fun (r : Bus.Registry.channel) ->
               ( r.name,
                 Option.map
                   (function
                     | Bus.Registry.Positioned -> "positioned"
                     | Correlated -> "correlated"
                     | Passing -> "passing")
                   r.delivery ))
             bus.channels));
    case "who may emit each channel" (fun () ->
        let bus = every_derived () in
        Alcotest.(check (list (pair string string)))
          "mayEmit"
          [
            ("demo:limits-requested", "anyone");
            ("demo:limits-result", "role xynolog-service");
            ("demo:limits-failed", "role xynolog-service");
            ("demo:happened", "role xynolog-worker");
            ("demo:internal", "nobody");
            ("demo:work-requested", "anyone");
            ("demo:work-result", "role xynolog-worker");
            ("demo:work-failed", "role xynolog-worker");
            ("demo:directed", "anyone");
            ("demo:recorded", "role xynolog-worker");
            ("demo:noted", "role xynolog-worker");
            ("demo:told", "nobody");
            ("demo:signalled", "nobody");
            ("demo:emptied", "nobody");
          ]
          (List.map
             (fun (r : Bus.Registry.channel) ->
               ( r.name,
                 match r.may_emit with
                 | May_emit.Anyone -> "anyone"
                 | Role role -> "role " ^ role
                 | Nobody -> "nobody" ))
             bus.channels));
    case "each set of channels an SDK names" (fun () ->
        let bus = every_derived () in
        Alcotest.(check (list (pair string (list string))))
          "sets"
          [
            ("broadcast", [ "demo:happened"; "demo:noted" ]);
            ( "bridged",
              [
                "demo:limits-result";
                "demo:limits-failed";
                "demo:happened";
                "demo:work-result";
                "demo:work-failed";
                "demo:noted";
              ] );
            ("resource-scoped", [ "demo:recorded" ]);
            ("persisted", [ "demo:recorded"; "demo:noted" ]);
            ("enriched", [ "demo:recorded" ]);
            ("in no resource's stream", [ "demo:recorded"; "demo:noted" ]);
          ]
          (List.map
             (fun (set, holds) -> (set, Bus.Registry.names_of bus holds))
             Bus.Registry.
               [
                 ("broadcast", broadcast);
                 ("bridged", bridged);
                 ("resource-scoped", resource_scoped);
                 ("persisted", persisted);
                 ("enriched", enriched);
                 ("in no resource's stream", in_no_resource);
               ]));
    case "which channels take an instrument" (fun () ->
        let bus = every_derived () in
        Alcotest.(check (list string))
          "instrument"
          [ "demo:limits-requested"; "demo:recorded" ]
          (List.filter_map
             (fun (r : Bus.Registry.channel) ->
               if r.instrument then Some r.name else None)
             bus.channels));
    case "a stored event's stamps are those its stored form declares" (fun () ->
        let bus = every_derived () in
        Alcotest.(check (list (pair string (list string))))
          "stamps"
          [ ("demo:recorded", [ "_userId" ]); ("demo:directed", []) ]
          (List.map
             (fun name -> (name, (bus.channel name).stamps))
             [ "demo:recorded"; "demo:directed" ]));
    case "an operation's request nobody may emit"
      (refuses
         {
           base with
           may_emit =
             {
               base.may_emit with
               anyone = [];
               nobody = [ "demo:limits-requested" ];
             };
         }
         "/operations/0/request: is demo:limits-requested, which mayEmit lets \
          nobody emit, so nobody could ask");
    case "a stored event nobody may emit, which Go would send" (fun () ->
        let bus =
          match
            derived ~schemas:every_schemas
              {
                every with
                may_emit =
                  {
                    every.may_emit with
                    roles = [];
                    anyone =
                      every.may_emit.anyone @ [ "demo:happened"; "demo:noted" ];
                    nobody = every.may_emit.nobody @ [ "demo:recorded" ];
                  };
              }
          with
          | Ok bus -> bus
          | Error errors -> Alcotest.fail (String.concat "\n" errors)
        in
        Alcotest.(check (list string))
          "refusals"
          [
            "bus/registry.json: /mayEmit/nobody: demo:recorded carries an \
             event of the record, whose Go value is one Emit takes";
          ]
          (match Bus.Go.files bus with
          | Ok _ -> []
          | Error errors -> List.map Decode.error_to_string errors));
    case "a channel with no place in the event map"
      (refuses
         (base
         |> channels (fun cs -> cs @ [ carrying "demo:extra" "DemoExtra" ])
         |> in_process (fun names -> names @ [ "demo:extra" ]))
         "/channels/5: channel \"demo:extra\" has no place in \
          channelOrder.eventMap, whose order every SDK lists the channels in");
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
      ("bus census", census);
      ("bus names", names);
      ("user stamp", stamp);
      ("text", text);
      ("output", output);
    ]
