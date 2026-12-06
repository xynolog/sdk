(* The bus as the OCaml SDK holds it: every channel and operation, typed by
   its payload's component (ocaml/sdk/lib/bus_registry.ml). A payload names a
   component the required table holds; an operation's request can be emitted;
   and no two channels are one OCaml name. *)

module R = Tables.Bus_registry
module O = Ocaml_syntax

let name_of = String.map (function ':' | '-' -> '_' | c -> c)
let upper = String.capitalize_ascii
let some = function None -> O.none | Some v -> O.some (O.construct (upper v))

(* [f] applied to [args], with [~label:value] for each of [labeled] before
   the unit that ends it. *)
let labeled_call f labeled =
  Ast_helper.Exp.apply (O.ident f)
    (List.map (fun (label, value) -> (Asttypes.Labelled label, value)) labeled
    @ [ (Asttypes.Nolabel, O.unit) ])

type row = {
  channel : string;
  name : string;
  type_ : Parsetree.core_type;
  shape : Parsetree.expression;
  emittable : bool;
}

let files (spec : Spec.t) (bus : Bus.Registry.t) ~shapes =
  let reg = bus.registry in
  let refusals = ref [] in
  let refuse ?(file = Bus.Registry.file) pointer message =
    refusals := { Decode.file; pointer; message } :: !refusals
  in
  let known name = List.mem_assoc name shapes in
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
  let delivery = Bus.Registry.delivery_classes reg in
  let index name = O.tags [ name ] in
  let rows =
    List.mapi
      (fun i (c : R.channels_item) ->
        let at = Printf.sprintf "/channels/%d" i in
        let named schema =
          if not (known schema) then
            refuse at (Printf.sprintf "names %s, which no component is" schema)
        in
        let type_, shape =
          match c with
          | Schema { schema; _ } ->
              named schema;
              ( O.type_ "component" ~args:[ index schema ],
                O.construct "Component" ~arg:(O.string schema) )
          | Envelope { schema; _ } ->
              named schema;
              ( O.type_ "envelope" ~args:[ index schema ],
                O.construct "Envelope" ~arg:(O.string schema) )
          | Stored_event { enriched; payload; _ } ->
              let envelope =
                Bus.Registry.stored_event_component
                  ~enriched:(Option.is_some enriched)
              in
              named envelope;
              named payload;
              ( O.type_ "recorded"
                  ~args:[ O.type_tuple [ index envelope; index payload ] ],
                O.construct "Recorded"
                  ~arg:
                    (O.record
                       [
                         ("envelope", O.string envelope);
                         ("payload", O.string payload);
                       ]) )
          | Void _ -> (O.type_ "void", O.construct "Void")
          | Empty _ -> (O.type_ "empty", O.construct "Empty")
        in
        {
          channel = Bus.Registry.name c;
          name = name_of (Bus.Registry.name c);
          type_;
          shape;
          emittable = Option.is_some (Bus.Registry.validate_of c);
        })
      reg.channels
  in
  let names = List.map (fun r -> r.name) rows in
  if List.length (List.sort_uniq compare names) <> List.length names then
    refuse "/channels" "names two channels one OCaml name";
  let row channel = List.find (fun r -> r.channel = channel) rows in
  let operations =
    List.mapi
      (fun i (o : R.operations_item) ->
        if not (row o.request).emittable then
          refuse
            (Printf.sprintf "/operations/%d/request" i)
            (Printf.sprintf "is %s, which cannot be emitted" o.request);
        ( o,
          O.type_ "operation"
            ~args:
              (List.map
                 (fun c -> (row c).type_)
                 [ o.request; o.result; o.failure ]) ))
      reg.operations
  in
  let bridged =
    List.concat_map
      (fun (o : R.operations_item) -> [ o.result; o.failure ])
      reg.operations
    @ reg.audience.everyone
  in
  if List.length (List.sort_uniq compare bridged) <> List.length bridged then
    refuse "/audience/everyone" "names a channel a full client hears already";
  let audience channel =
    if List.mem channel reg.audience.declared then Some "declared"
    else if List.mem channel reg.audience.scoped then Some "scoped"
    else if List.mem channel reg.audience.everyone then Some "everyone"
    else None
  in
  let effect_ channel =
    if List.mem channel reg.effect_.writes then Some "writes"
    else if List.mem channel reg.effect_.reads then Some "reads"
    else None
  in
  let banner source = Banner.ocaml ~from_:source __FILE__ in
  let registry_banner =
    banner (Bus.Registry.file ^ " and its OpenAPI components")
  in
  let a = O.type_var "a" in
  let channel_of_a = O.type_ "channel" ~args:[ a ] in
  let triple = [ "request"; "result"; "failure" ] in
  let operation_of_triple =
    O.type_ "operation" ~args:(List.map O.type_var triple)
  in
  let string = O.type_ "string" in
  let option t = O.type_ "option" ~args:[ O.type_ t ] in
  let abstract ?params name = O.type_declaration ?params name Abstract in
  let types =
    [
      abstract ~params:[ "schema" ] "component";
      abstract ~params:[ "schema" ] "envelope";
      abstract ~params:[ "schemas" ] "recorded";
      abstract "empty";
      abstract "void";
      O.type_declaration "delivery"
        (Variant
           (List.map O.constructor [ "Positioned"; "Correlated"; "Passing" ]));
      O.type_declaration "audience"
        (Variant (List.map O.constructor [ "Everyone"; "Scoped"; "Declared" ]));
      O.type_declaration "operation_effect"
        (Variant (List.map O.constructor [ "Reads"; "Writes" ]));
      O.type_declaration "payload"
        (Variant
           [
             O.constructor "Component" ~args:[ string ];
             O.constructor "Envelope" ~args:[ string ];
             O.record_constructor "Recorded"
               [ ("envelope", string); ("payload", string) ];
             O.constructor "Empty";
             O.constructor "Void";
           ]);
    ]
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
        O.val_ "payload" (of_channel (O.type_ "payload"));
        O.val_ "delivery" (of_channel (option "delivery"));
        O.val_ "emittable" (of_channel (O.type_ "bool"));
        O.val_ "audience" (of_channel (option "audience"));
        O.val_ "in_process" (of_channel (O.type_ "bool"));
        O.val_ "operation_effect" (of_operation (option "operation_effect"));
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
        O.val_ "stream_event" string;
      ]
    @ [
        O.val_ "channels" (O.type_ "list" ~args:[ O.type_ "packed_channel" ]);
        O.val_ "operations"
          (O.type_ "list" ~args:[ O.type_ "packed_operation" ]);
        O.val_ "bridged_channels"
          (O.type_ "list" ~args:[ O.type_ "packed_channel" ]);
      ]
  in
  let payload_of channel = O.field (O.ident channel) "payload" in
  let reference name = O.call "reference" [ O.ident name ] in
  let channel_shape =
    O.define "channel_shape" [ "channel" ]
      (O.open_in "Schema_shape"
         (O.match_ (payload_of "channel")
            [
              O.case
                (O.Pattern.construct "Component" ~arg:(O.Pattern.var "name"))
                (reference "name");
              O.case
                (O.Pattern.construct "Recorded"
                   ~arg:
                     (O.Pattern.record
                        [
                          ("envelope", O.Pattern.var "envelope");
                          ("payload", O.Pattern.var "payload");
                        ]))
                (O.record ~with_:(O.ident "any")
                   [
                     ( "all_of",
                       O.list
                         [
                           reference "envelope";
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
              O.case
                (O.Pattern.construct "Envelope" ~arg:(O.Pattern.var "name"))
                (labeled_call "object_"
                   [
                     ("required", O.list [ O.string "response" ]);
                     ( "members",
                       O.list
                         [ O.tuple [ O.string "response"; reference "name" ] ]
                     );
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
           (Record
              [
                ("name", string);
                ("payload", O.type_ "payload");
                ("delivery", option "delivery");
                ("emittable", O.type_ "bool");
                ("audience", option "audience");
                ("in_process", O.type_ "bool");
              ]);
         O.type_declaration "operation" ~params:triple
           (Record
              (List.map
                 (fun field ->
                   (field, O.type_ "channel" ~args:[ O.type_var field ]))
                 triple
              @ [
                  ("reply_names", O.type_ "list" ~args:[ string ]);
                  ("failure_names", O.type_ "list" ~args:[ string ]);
                  ("operation_effect", option "operation_effect");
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
        channel_shape;
        O.define "decode" [ "channel" ]
          (O.call "Schema_codec.decode"
             [ O.call "channel_shape" [ O.ident "channel" ] ]);
        O.define "decode_received" [ "channel" ]
          (O.let_in "shape"
             (O.match_ (payload_of "channel")
                [
                  O.case
                    (O.Pattern.construct "Recorded"
                       ~arg:
                         (O.Pattern.record ~open_:true
                            [ ("envelope", O.Pattern.var "envelope") ]))
                    (O.call "Schema_shape.reference" [ O.ident "envelope" ]);
                  O.case O.Pattern.any
                    (O.call "channel_shape" [ O.ident "channel" ]);
                ])
             (O.call "Schema_codec.decode_received"
                [ O.string bus.user_field; O.ident "shape" ]));
      ]
    @ List.map
        (fun f -> O.define f [ "value" ] (O.field (O.ident "value") f))
        [
          "name";
          "payload";
          "delivery";
          "emittable";
          "audience";
          "in_process";
          "operation_effect";
          "request";
          "result";
          "failure";
          "reply_names";
          "failure_names";
        ]
    @ [
        O.let_ "trace_field" (O.string reg.trace.field);
        O.let_ "stream_event" (O.string event);
      ]
  in
  let delivery_of channel =
    match Hashtbl.find_opt delivery channel with
    | None -> O.none
    | Some Bus.Registry.Positioned -> O.some (O.construct "Positioned")
    | Some Correlated -> O.some (O.construct "Correlated")
    | Some Passing -> O.some (O.construct "Passing")
  in
  let channels =
    List.map
      (fun r ->
        O.let_ r.name
          (O.record
             [
               ("name", O.string r.channel);
               ("payload", r.shape);
               ("delivery", delivery_of r.channel);
               ("emittable", O.bool r.emittable);
               ("audience", some (audience r.channel));
               ( "in_process",
                 O.bool (List.mem r.channel reg.in_process.channels) );
             ]))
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
               ("operation_effect", some (effect_ o.request));
             ]))
      operations
  in
  let packed constructor names =
    O.list (List.map (fun n -> O.construct constructor ~arg:(O.ident n)) names)
  in
  let registry_ml =
    List.map O.type_item types @ impl
    @ [
        O.module_ "Channels" channels;
        O.module_ "Operations" operation_values;
        O.let_ "channels"
          (packed "Channel" (List.map (fun r -> "Channels." ^ r.name) rows));
        O.let_ "operations"
          (packed "Operation"
             (List.map
                (fun ((o : R.operations_item), _) ->
                  "Operations." ^ name_of o.request)
                operations));
        O.let_ "bridged_channels"
          (packed "Channel"
             (List.map (fun c -> "Channels." ^ name_of c) bridged));
        O.let_ "channel_schemas"
          (O.list
             (List.map
                (fun (channel, schema) ->
                  O.tuple
                    [
                      O.string channel;
                      (match schema with
                      | Some schema -> O.some (O.string schema)
                      | None -> O.none);
                    ])
                (Bus.Registry.channel_schemas bus.registry)));
      ]
  in
  let registry_mli =
    List.map O.type_spec types @ api
    @ [
        O.module_spec "Channels"
          (List.map
             (fun r -> O.val_ r.name (O.type_ "channel" ~args:[ r.type_ ]))
             rows);
        O.module_spec "Operations"
          (List.map
             (fun ((o : R.operations_item), t) -> O.val_ (name_of o.request) t)
             operations);
        O.val_
          ~about:
            "Each channel, by its name, and the component schema the gateway \
             validates a payload emitted on it against: None where it \
             validates none."
          "channel_schemas"
          (O.type_ "list"
             ~args:
               [ O.type_tuple [ string; O.type_ "option" ~args:[ string ] ] ]);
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
