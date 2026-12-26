(* The bus as the OCaml SDK holds it (ocaml/sdk/lib/bus_registry.ml): every
   channel, typed by its payload's component, with every fact of it
   (Channel_facts); every operation, typed by its channels; and the sets of
   channels a program names. No two channels are one OCaml name. *)

module R = Tables.Bus_registry
module O = Ocaml_syntax
module Registry = Bus.Registry

let name_of = String.map (function ':' | '-' -> '_' | c -> c)

(* [f] applied to [args], with [~label:value] for each of [labeled] before
   the unit that ends it. *)
let labeled_call f labeled =
  Ast_helper.Exp.apply (O.ident f)
    (List.map (fun (label, value) -> (Asttypes.Labelled label, value)) labeled
    @ [ (Asttypes.Nolabel, O.unit) ])

type row = {
  record : Registry.channel;
  name : string;
  type_ : Parsetree.core_type;
}

let files (spec : Spec.t) (bus : Registry.t) =
  let reg = bus.registry in
  let refusals = ref [] in
  let refuse ?(file = Registry.file) pointer message =
    refusals := { Decode.file; pointer; message } :: !refusals
  in
  let event =
    match
      List.assoc_opt "components/schemas/BusEventMessage.json" spec.schemas
    with
    | Some (Schema.Schema { properties = Some p; _ }) -> (
        match List.assoc_opt "event" p with
        | Some (Schema.Schema { enum = Some [ String_literal e ]; _ }) -> e
        | _ -> "")
    | _ -> ""
  in
  if event = "" then
    refuse ~file:"components/schemas/BusEventMessage.json"
      "/properties/event/enum" "is not one event name";
  let index name = O.tags [ name ] in
  let rows =
    List.map
      (fun (c : Registry.channel) ->
        {
          record = c;
          name = name_of c.name;
          type_ =
            (match c.shape with
            | Schema { component } ->
                O.type_ "component" ~args:[ index component ]
            | Envelope { component } ->
                O.type_ "envelope" ~args:[ index component ]
            | Stored_event { enriched; payload; _ } ->
                O.type_ "recorded"
                  ~args:
                    [
                      O.type_tuple
                        [
                          index (Registry.stored_event_component ~enriched);
                          index payload;
                        ];
                    ]
            | Void -> O.type_ "void"
            | Empty -> O.type_ "empty");
        })
      bus.channels
  in
  let names = List.map (fun r -> r.name) rows in
  if List.length (List.sort_uniq compare names) <> List.length names then
    refuse "/channels" "names two channels one OCaml name";
  let row channel = List.find (fun r -> r.record.name = channel) rows in
  let operations =
    List.map
      (fun (o : R.operations_item) ->
        ( o,
          O.type_ "operation"
            ~args:
              (List.map
                 (fun c -> (row c).type_)
                 [ o.request; o.result; o.failure ]) ))
      reg.operations
  in
  let banner source = Banner.ocaml ~from_:source __FILE__ in
  let registry_banner =
    banner (Registry.file ^ " and its OpenAPI components")
  in
  let a = O.type_var "a" in
  let channel_of_a = O.type_ "channel" ~args:[ a ] in
  let triple = [ "request"; "result"; "failure" ] in
  let operation_of_triple =
    O.type_ "operation" ~args:(List.map O.type_var triple)
  in
  let string = O.type_ "string" in
  let abstract ?params name = O.type_declaration ?params name Abstract in
  let list_of name = O.type_ "list" ~args:[ O.type_ name ] in
  let types ~documented =
    [
      abstract ~params:[ "schema" ] "component";
      abstract ~params:[ "schema" ] "envelope";
      abstract ~params:[ "schemas" ] "recorded";
      abstract "empty";
      abstract "void";
    ]
    @ Channel_facts.types ~documented bus
  in
  let packed =
    [
      O.type_declaration "packed_channel"
        (Variant
           [
             O.constructor "Channel" ~args:[ channel_of_a ]
               ~result:(O.type_ "packed_channel");
           ]);
      O.type_declaration "packed_operation"
        (Variant
           [
             O.constructor "Operation" ~args:[ operation_of_triple ]
               ~result:(O.type_ "packed_operation");
           ]);
    ]
  in
  let decoded = O.type_ "decoded" ~args:[ a ] in
  let decode_type =
    O.arrow channel_of_a
      (O.arrow string
         (O.type_ "result" ~args:[ decoded; O.type_ "decode_error" ]))
  in
  let of_channel t = O.arrow channel_of_a t in
  let of_operation t = O.arrow operation_of_triple t in
  let api =
    List.map O.type_spec
      [
        abstract ~params:[ "a" ] "decoded";
        O.type_declaration "decode_error" Required.Ocaml.decode_error;
      ]
    @ [
        O.val_ "encode" (O.arrow decoded string);
        O.val_ "json" (O.arrow decoded (O.type_ "Yojson.Raw.t"));
      ]
    @ List.map O.type_spec
        ([
           abstract ~params:[ "a" ] "channel";
           abstract ~params:triple "operation";
         ]
        @ packed)
    @ [
        O.val_ "decode" decode_type;
        O.val_ "decode_received" decode_type;
        O.val_ "name" (of_channel string);
        O.val_ "facts" (of_channel (O.type_ Channel_facts.facts));
      ]
    @ List.map
        (fun field ->
          O.val_ field
            (of_operation (O.type_ "channel" ~args:[ O.type_var field ])))
        triple
    @ [
        O.val_ "reply_names" (of_operation (O.type_ "list" ~args:[ string ]));
        O.val_ "failure_names" (of_operation (O.type_ "list" ~args:[ string ]));
        O.val_ "trace_field" string;
        O.val_
          ~about:
            "The member of a payload that a gateway stamps with who emitted it."
          "user_field" string;
        O.val_ "stream_event" string;
        O.val_ ~about:"Every channel, in the order of the registry's event map."
          "channels" (list_of "packed_channel");
        O.val_ "operations" (list_of "packed_operation");
        O.val_
          ~about:
            "The global channels a full client subscribes to: the replies to \
             its requests, and what every client is told."
          "bridged_channels" (list_of "packed_channel");
        O.val_
          ~about:
            "The channels a subscriber hears by holding their resource's scope."
          "scoped_channels" (list_of "packed_channel");
        O.val_ ~about:"The types of the events of the record."
          "persisted_event_types"
          (O.type_ "list" ~args:[ string ]);
        O.val_
          ~about:
            "The operations that ask what an inference engine's limits are."
          "limits_operations"
          (list_of "packed_operation");
        O.val_ ~about:"Every channel's facts, by its name." Channel_facts.facts
          (O.type_ "list"
             ~args:[ O.type_tuple [ string; O.type_ Channel_facts.facts ] ]);
      ]
  in
  let shape_of channel = O.field (O.field (O.ident channel) "facts") "shape" in
  let reference name = O.call "reference" [ O.ident name ] in
  let of_component name =
    O.Pattern.construct name
      ~arg:(O.Pattern.record [ ("component", O.Pattern.var "component") ])
  in
  (* The component a stored event is, by whether it is [enriched]. *)
  let stored_event =
    O.if_ (O.ident "enriched")
      (O.string (Registry.stored_event_component ~enriched:true))
      (O.string (Registry.stored_event_component ~enriched:false))
  in
  let schema_shape =
    O.define "schema_shape" [ "channel" ]
      (O.open_in "Schema_shape"
         (O.match_ (shape_of "channel")
            [
              O.case (of_component "Schema") (reference "component");
              O.case
                (O.Pattern.construct "Stored_event"
                   ~arg:
                     (O.Pattern.record ~open_:true
                        [
                          ("payload", O.Pattern.var "payload");
                          ("enriched", O.Pattern.var "enriched");
                        ]))
                (O.record ~with_:(O.ident "any")
                   [
                     ( "all_of",
                       O.list
                         [
                           O.call "reference" [ stored_event ];
                           labeled_call "object_"
                             [
                               ( "members",
                                 O.list
                                   [
                                     O.tuple
                                       [
                                         O.string "payload"; reference "payload";
                                       ];
                                   ] );
                             ];
                         ] );
                   ]);
              O.case (of_component "Envelope")
                (labeled_call "object_"
                   [
                     ("required", O.list [ O.string "response" ]);
                     ( "members",
                       O.list
                         [
                           O.tuple
                             [ O.string "response"; reference "component" ];
                         ] );
                     ("closed", O.list [ O.string "response" ]);
                   ]);
              O.case
                (O.Pattern.or_
                   (O.Pattern.construct "Empty")
                   (O.Pattern.construct "Void"))
                (labeled_call "object_" [ ("closed", O.list []) ]);
            ]))
  in
  let impl =
    List.map O.type_item
      ([
         O.type_declaration "channel" ~params:[ "a" ]
           (Record [ ("name", string); ("facts", O.type_ Channel_facts.facts) ]);
         O.type_declaration "operation" ~params:triple
           (Record
              (List.map
                 (fun field ->
                   (field, O.type_ "channel" ~args:[ O.type_var field ]))
                 triple
              @ [
                  ("reply_names", O.type_ "list" ~args:[ string ]);
                  ("failure_names", O.type_ "list" ~args:[ string ]);
                ]));
         O.type_declaration "decoded" ~params:[ "a" ]
           ~manifest:(O.type_ "Yojson.Raw.t") Abstract;
         O.type_declaration "decode_error"
           ~manifest:(O.type_ "Schema_codec.error")
           Required.Ocaml.decode_error;
       ]
      @ packed)
    @ [
        O.define "json" [ "value" ] (O.ident "value");
        O.define "encode" [ "value" ]
          (O.call "Yojson.Raw.to_string" [ O.ident "value" ]);
        schema_shape;
        O.define "decode" [ "channel" ]
          (O.call "Schema_codec.decode"
             [ O.call "schema_shape" [ O.ident "channel" ] ]);
        O.define "decode_received" [ "channel" ]
          (O.let_in "shape"
             (O.match_ (shape_of "channel")
                [
                  O.case
                    (O.Pattern.construct "Stored_event"
                       ~arg:
                         (O.Pattern.record ~open_:true
                            [ ("enriched", O.Pattern.var "enriched") ]))
                    (O.call "Schema_shape.reference" [ stored_event ]);
                  O.case O.Pattern.any
                    (O.call "schema_shape" [ O.ident "channel" ]);
                ])
             (O.call "Schema_codec.decode_received"
                [
                  O.field (O.field (O.ident "channel") "facts") "stamps";
                  O.ident "shape";
                ]));
      ]
    @ List.map
        (fun f -> O.define f [ "value" ] (O.field (O.ident "value") f))
        [
          "name";
          "facts";
          "request";
          "result";
          "failure";
          "reply_names";
          "failure_names";
        ]
    @ [
        O.let_ "trace_field" (O.string reg.trace.field);
        O.let_ "user_field" (O.string bus.user_field);
        O.let_ "stream_event" (O.string event);
      ]
  in
  let channels =
    List.map
      (fun r ->
        let name, facts = Channel_facts.Facts.of_channel r.record in
        O.let_ r.name (O.record [ ("name", O.string name); ("facts", facts) ]))
      rows
  in
  let operation_values =
    List.map
      (fun ((o : R.operations_item), _) ->
        let channel c = O.ident ("Channels." ^ name_of c) in
        O.let_ (name_of o.request)
          (O.record
             [
               ("request", channel o.request);
               ("result", channel o.result);
               ("failure", channel o.failure);
               ( "reply_names",
                 O.list
                   (List.map O.string (List.assoc o.request bus.reply_names)) );
               ( "failure_names",
                 O.list
                   (List.map O.string (List.assoc o.request bus.failure_names))
               );
             ]))
      operations
  in
  let packed constructor names =
    O.list (List.map (fun n -> O.construct constructor ~arg:(O.ident n)) names)
  in
  let set name holds =
    O.let_ name
      (packed "Channel"
         (List.map
            (fun c -> "Channels." ^ name_of c)
            (Registry.names_of bus holds)))
  in
  let asking name operations =
    O.let_ name
      (packed "Operation"
         (List.map
            (fun (o : R.operations_item) -> "Operations." ^ name_of o.request)
            operations))
  in
  let registry_ml =
    List.map O.type_item (types ~documented:false)
    @ impl
    @ [
        O.module_ "Channels" channels;
        O.module_ "Operations" operation_values;
        set "channels" (fun _ -> true);
        asking "operations" reg.operations;
        set "bridged_channels" Registry.bridged;
        set "scoped_channels" Registry.resource_scoped;
        O.let_ "persisted_event_types"
          (O.list
             (List.map O.string (Registry.names_of bus Registry.persisted)));
        asking "limits_operations"
          (let first, rest = bus.limits in
           first :: rest);
        O.let_ Channel_facts.facts
          (O.call "List.map"
             [
               O.fun_
                 [
                   O.Pattern.construct "Channel" ~arg:(O.Pattern.var "channel");
                 ]
                 (O.tuple
                    (List.map (O.field (O.ident "channel")) [ "name"; "facts" ]));
               O.ident "channels";
             ]);
      ]
  in
  let registry_mli =
    List.map O.type_spec (types ~documented:true)
    @ api
    @ [
        O.module_spec "Channels"
          (List.map
             (fun r ->
               O.val_
                 ?about:(Channel_facts.about r.record)
                 r.name
                 (O.type_ "channel" ~args:[ r.type_ ]))
             rows);
        O.module_spec "Operations"
          (List.map
             (fun ((o : R.operations_item), t) -> O.val_ (name_of o.request) t)
             operations);
      ]
  in
  match List.rev !refusals with
  | [] ->
      Ok
        [
          O.implementation ~path:"ocaml/sdk/lib/bus_registry.ml"
            ~banner:registry_banner registry_ml;
          O.interface ~path:"ocaml/sdk/lib/bus_registry.mli"
            ~banner:registry_banner registry_mli;
        ]
  | errors -> Error errors
