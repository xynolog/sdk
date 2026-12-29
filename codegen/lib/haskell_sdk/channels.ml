(* The Haskell SDK's bus: a constructor of Channel for each of the registry's
   channels, typed by its scope and its payload's model, and of Operation for
   each operation, typed by what it asks, answers and fails with, and what
   its reply states beside its response; each failure's words and code, the
   code read as one of the bus request codes as errors/codes.json reads it;
   and the round trips the tests drive. Channel_facts writes what the registry
   says of each channel, which this module of Haskell's exports. A
   channel's payload is its schema's model, a stored event's the stored or
   enriched event response, an envelope's a model of the one response it
   holds, and an empty one's EmptyBusPayload. *)

module H = Haskell_syntax
module R = Tables.Bus_registry
module Registry = Bus.Registry

let ( let* ) = Result.bind

type channel = {
  record : Registry.channel;
  constructor : string;
  payload : string;  (** Its model's name. *)
}

type operation = { request : channel; result : channel; failure : channel }

type t = {
  channels : channel list;
  operations : operation list;
  bus : Registry.t;
  envelopes : (string * Schema.t) list;
}

let each f xs =
  Result.map List.rev
    (List.fold_left
       (fun found x ->
         let* found = found in
         let* y = f x in
         Ok (y :: found))
       (Ok []) xs)

(* A channel's constructor: its name in Pascal case. *)
let member = Text.pascal

let reference name =
  Schema.Schema
    {
      Schema.empty with
      ref_ = Some { Decode.target = name ^ ".json"; file = ""; pointer = "" };
    }

let envelope response =
  Schema.Schema
    {
      Schema.empty with
      type_ = Some [ Object ];
      properties = Some [ ("response", reference response) ];
      required = Some [ "response" ];
      additional_properties = Some (Boolean_schema false);
    }

let empty_payload =
  Schema.Schema
    {
      Schema.empty with
      type_ = Some [ Object ];
      max_properties = Some 0;
      additional_properties = Some (Boolean_schema false);
    }

let derive (bus : Registry.t) =
  let typed =
    List.map
      (fun (record : Registry.channel) ->
        let payload, extra =
          match Registry.carried record.shape with
          | Component component -> (component, [])
          | Response schema ->
              let name = schema ^ "BusEnvelope" in
              (name, [ (name, envelope schema) ])
          | Nothing -> ("EmptyBusPayload", [])
        in
        ({ record; constructor = member record.name; payload }, extra))
      bus.channels
  in
  let channels = List.map fst typed in
  let constructors = List.map (fun c -> c.constructor) channels in
  let* () =
    if
      List.compare_lengths
        (List.sort_uniq String.compare constructors)
        constructors
      = 0
    then Ok ()
    else Error "colliding Haskell channel names"
  in
  let find name = List.find (fun c -> c.record.name = name) channels in
  Ok
    {
      channels;
      operations =
        List.map
          (fun (o : R.operations_item) ->
            {
              request = find o.request;
              result = find o.result;
              failure = find o.failure;
            })
          bus.registry.operations;
      bus;
      envelopes =
        List.concat_map snd typed @ [ ("EmptyBusPayload", empty_payload) ];
    }

(* Each payload is a model. *)
let check t ~models =
  match List.find_opt (fun c -> not (List.mem c.payload models)) t.channels with
  | Some c -> Error ("unknown bus payload schema: " ^ c.payload)
  | None -> Ok ()

let t_name n = H.T_name n
let types n = H.T_name ("Types." ^ n)

let scope_of c =
  H.T_promoted
    (if Registry.resource_scoped c.record then "Scoped" else "Global")

let channel_type scope payload = H.T_apply ("Channel", [ scope; payload ])
let any_channel = channel_type (t_name "scope") (t_name "payload")

let operation_type =
  H.T_apply ("Operation", [ t_name "input"; t_name "output"; t_name "failure" ])

let constructor_of o = o.request.constructor ^ "Operation"

let dispatch name type_ channels body =
  H.Value
    {
      about = [];
      name;
      type_;
      clauses =
        List.map
          (fun c ->
            { H.patterns = [ Constructor (c.constructor, []) ]; body = body c })
          channels;
    }

let texts values = H.List (List.map (fun v -> H.Str v) values)
let extensions = [ "DataKinds"; "GADTs"; "KindSignatures"; "OverloadedStrings" ]

let channels_file ~banner t =
  let names channels = texts (List.map (fun c -> c.record.name) channels) in
  let set about name holds =
    H.value ~about name
      (T_list (t_name "Text"))
      (texts (Registry.names_of t.bus holds))
  in
  let first_limits, more_limits =
    let own (o : R.operations_item) =
      List.find (fun own -> own.request.record.name = o.request) t.operations
    in
    let first, rest = t.bus.limits in
    (own first, List.map own rest)
  in
  let body =
    [
      H.data "Scope" [ H.constructor "Global"; H.constructor "Scoped" ];
      Gadt
        {
          about = [];
          name = "ScopeArg";
          params = [ ("scope", Some "Scope") ];
          constructors =
            [
              ("NoScope", T_apply ("ScopeArg", [ T_promoted "Global" ]));
              ( "InScope",
                T_fun
                  ( types "ResourceId",
                    T_apply ("ScopeArg", [ T_promoted "Scoped" ]) ) );
            ];
          documented = [];
        };
      Gadt
        {
          about = [];
          name = "Channel";
          params = [ ("scope", Some "Scope"); ("payload", None) ];
          constructors =
            List.map
              (fun c ->
                (c.constructor, channel_type (scope_of c) (types c.payload)))
              t.channels;
          documented =
            List.filter_map
              (fun c ->
                match Channel_facts.about c.record with
                | [] -> None
                | about -> Some (c.constructor, about))
              t.channels;
        };
      dispatch "channelName"
        (T_fun (any_channel, t_name "Text"))
        t.channels
        (fun c -> Str c.record.name);
      H.value "channelNames" (T_list (t_name "Text")) (names t.channels);
      Reexport Channel_facts.module_name;
      set
        [
          "The global channels a full client subscribes to: the replies to its \
           requests, and what every client is told.";
        ]
        "globalChannels" Registry.bridged;
      set
        [ "The channels a subscriber hears by holding their resource's scope." ]
        "scopedChannels" Registry.resource_scoped;
      set
        [ "The types of the events of the record." ]
        "persistedEventTypes" Registry.persisted;
      dispatch "encodePayload"
        (T_fun (any_channel, T_fun (t_name "payload", t_name "Value")))
        t.channels
        (fun _ -> Name "toJSON");
      dispatch "decodePayload"
        (T_fun
           ( any_channel,
             T_fun
               ( t_name "Value",
                 T_apply ("Either", [ t_name "String"; t_name "payload" ]) ) ))
        t.channels
        (fun c ->
          Compose
            ( Apply (Name "parseEither", [ Name "parseJSON" ]),
              Apply
                ( Name "Required.channelValue",
                  [ Apply (Name "channelName", [ Name c.constructor ]) ] ) ));
      Gadt
        {
          about = [];
          name = "Operation";
          params = [ ("input", None); ("output", None); ("failure", None) ];
          constructors =
            List.map
              (fun o ->
                ( constructor_of o,
                  H.T_apply
                    ( "Operation",
                      [
                        types o.request.payload;
                        types o.result.payload;
                        types o.failure.payload;
                      ] ) ))
              t.operations;
          documented = [];
        };
      Gadt
        {
          about = [];
          name = "SomeOperation";
          params = [];
          constructors =
            [
              ("SomeOperation", T_fun (operation_type, t_name "SomeOperation"));
            ];
          documented = [];
        };
      H.value "allOperations"
        (T_list (t_name "SomeOperation"))
        (List
           (List.map
              (fun o ->
                H.Apply (Name "SomeOperation", [ Name (constructor_of o) ]))
              t.operations));
      H.value "limitsOperations"
        (T_list
           (T_apply
              ( "Operation",
                [
                  types first_limits.request.payload;
                  types first_limits.result.payload;
                  types first_limits.failure.payload;
                ] )))
        (List
           (List.map
              (fun o -> H.Name (constructor_of o))
              (first_limits :: more_limits)));
      Value
        {
          about = [];
          name = "operationChannels";
          type_ =
            T_fun
              ( operation_type,
                T_tuple
                  [
                    channel_type (T_promoted "Global") (t_name "input");
                    channel_type (T_promoted "Global") (t_name "output");
                    channel_type (T_promoted "Global") (t_name "failure");
                  ] );
          clauses =
            List.map
              (fun o ->
                {
                  H.patterns = [ Constructor (constructor_of o, []) ];
                  body =
                    Tuple
                      [
                        Name o.request.constructor;
                        Name o.result.constructor;
                        Name o.failure.constructor;
                      ];
                })
              t.operations;
        };
      Value
        {
          about =
            [
              "What an operation's reply states beside its response: each a \
               member of its request, which the gateway states again.";
            ];
          name = "operationReplyNames";
          type_ = T_fun (operation_type, T_list (t_name "Text"));
          clauses =
            List.map
              (fun o ->
                {
                  H.patterns = [ Constructor (constructor_of o, []) ];
                  body =
                    List
                      (List.map
                         (fun name -> H.Str name)
                         (List.assoc o.request.record.name t.bus.reply_names));
                })
              t.operations;
        };
      Value
        {
          about =
            [
              "What an operation's failure states again from its request \
               beside the error: each a member its request requires, which \
               answer takes from the request, or from the payload of a request \
               it refused.";
            ];
          name = "operationFailureNames";
          type_ = T_fun (operation_type, T_list (t_name "Text"));
          clauses =
            List.map
              (fun o ->
                {
                  H.patterns = [ Constructor (constructor_of o, []) ];
                  body =
                    List
                      (List.map
                         (fun name -> H.Str name)
                         (List.assoc o.request.record.name t.bus.failure_names));
                })
              t.operations;
        };
    ]
  in
  {
    H.banner;
    extensions;
    name = "Xynolog.Channels";
    imports =
      [
        H.import "Data.Aeson"
          ~items:[ Plain "Value"; Plain "toJSON"; Plain "parseJSON" ];
        H.import "Data.Aeson.Types" ~items:[ Plain "parseEither" ];
        H.import "Data.Text" ~items:[ Plain "Text" ];
        H.import Channel_facts.module_name;
        H.import "Xynolog.Internal.Required" ~qualified:"Required";
        H.import "Xynolog.Types" ~qualified:"Types";
      ];
    body;
  }

(* A channel's payload read and written again by the channel's name, for the
   tests to drive. *)
let round_trip_file ~banner t =
  {
    H.banner;
    extensions;
    name = "Xynolog.Internal.Generated.ChannelRoundTrip";
    imports =
      [
        H.import "Data.Aeson" ~items:[ Plain "Value" ];
        H.import "Data.Text" ~items:[ Plain "Text" ];
        H.import "Xynolog.Channels";
      ];
    body =
      [
        Value
          {
            about = [];
            name = "roundTripChannel";
            type_ =
              T_fun
                ( t_name "Text",
                  T_fun
                    ( t_name "Value",
                      T_apply ("Either", [ t_name "String"; t_name "Value" ]) )
                );
            clauses =
              [
                {
                  patterns = [ Var "name"; Var "value" ];
                  body =
                    Case
                      ( Name "name",
                        List.map
                          (fun c ->
                            ( H.Literal c.record.name,
                              H.Infix
                                ( Apply
                                    ( Name "encodePayload",
                                      [ Name c.constructor ] ),
                                  [
                                    ( "<$>",
                                      Apply
                                        ( Name "decodePayload",
                                          [ Name c.constructor; Name "value" ]
                                        ) );
                                  ] ) ))
                          t.channels
                        @ [
                            ( Otherwise,
                              Apply
                                ( Name "Left",
                                  [
                                    Str
                                      "unknown channel in round-trip dispatcher";
                                  ] ) );
                          ] );
                };
              ];
          };
      ];
  }

type reader = {
  operation : operation;
  accessor : string;  (** The failure's words. *)
  failure : string;  (** The failure's model. *)
  code_type : string;  (** The model of its [code]. *)
  codes : (string * string) list;
      (** Each code it states, and the bus request code it is read as. *)
}

(* Each operation's failure: a model that requires its words as a string
   [message] and may state its [code], one of codes.json's wire codes. *)
let readers t ~normalize ~definition ~typing (codes : Tables.Errors_codes.t) =
  let wires =
    List.filter_map
      (fun (c : Tables.Errors_codes.codes_item) ->
        Option.map
          (fun w ->
            ( Tables.Errors_codes.command_error_code_value w,
              Error_codes.Haskell.bus_constructor c.code ))
          c.wire)
      codes.bus_request.codes
  in
  each
    (fun (o : operation) ->
      let failure = o.failure.payload in
      let* schema = definition failure in
      let* s = normalize schema in
      let* code_type = Models.member_type typing failure "code" in
      let properties = Option.value s.Schema.properties ~default:[] in
      let required = Option.value s.required ~default:[] in
      let* () =
        if List.mem "code" required then
          Error
            "failure codes became required: update typed error classification"
        else
          match List.assoc_opt "message" properties with
          | Some (Schema.Schema { type_ = Some [ String ]; _ })
            when List.mem "message" required ->
              Ok ()
          | _ ->
              Error
                "operation failure does not require its words as a string \
                 `message`"
      in
      let* stated =
        match List.assoc_opt "code" properties with
        | Some (Schema.Schema { enum = Some values; _ }) ->
            each
              (function
                | Schema.String_literal v -> Ok v
                | _ -> Error "bus name is not a string")
              values
        | _ ->
            Error
              "operation failure states its code as one of no list: update \
               typed error classification"
      in
      let* mapped =
        each
          (fun v ->
            match List.assoc_opt v wires with
            | Some code -> Ok (v, code)
            | None ->
                Error
                  ("codes.json reads the failure code " ^ v
                 ^ " as no bus request code"))
          stated
      in
      Ok
        {
          operation = o;
          accessor = H.field failure "message";
          failure;
          code_type;
          codes = mapped;
        })
    t.operations

let failure_file ~banner ~unrecognized readers =
  let reader_of code_type = "from" ^ code_type in
  let operation_failure result =
    H.T_fun (operation_type, T_fun (t_name "failure", result))
  in
  let distinct =
    List.fold_left
      (fun kept r ->
        if List.exists (fun (t, c) -> t = r.code_type && c = r.codes) kept then
          kept
        else kept @ [ (r.code_type, r.codes) ])
      [] readers
  in
  {
    H.banner;
    extensions;
    name = "Xynolog.Internal.Generated.OperationFailure";
    imports =
      [
        H.import "Data.Text" ~items:[ Plain "Text" ];
        H.import "Xynolog.Channels";
        H.import "Xynolog.ErrorCodes"
          ~items:[ All Error_codes.Haskell.bus_type ];
        H.import "Xynolog.Types" ~qualified:"Types";
      ];
    body =
      Value
        {
          about = [];
          name = "message";
          type_ = operation_failure (t_name "Text");
          clauses =
            List.map
              (fun r ->
                {
                  H.patterns = [ Constructor (constructor_of r.operation, []) ];
                  body = Name ("Types." ^ r.accessor);
                })
              readers;
        }
      :: Value
           {
             about =
               [
                 "The bus request code of an operation's failure: the one its \
                  code is read as, and for no code the";
                 "unrecognized failure's.";
               ];
             name = "code";
             type_ = operation_failure (t_name Error_codes.Haskell.bus_type);
             clauses =
               List.map
                 (fun r ->
                   {
                     H.patterns =
                       [ Constructor (constructor_of r.operation, []) ];
                     body =
                       Compose
                         ( Name (reader_of r.code_type),
                           Name ("Types." ^ H.field r.failure "code") );
                   })
                 readers;
           }
      :: List.map
           (fun (code_type, codes) ->
             H.Private
               (H.Value
                  {
                    about = [];
                    name = reader_of code_type;
                    type_ =
                      T_fun
                        ( T_apply ("Maybe", [ types code_type ]),
                          t_name Error_codes.Haskell.bus_type );
                    clauses =
                      [
                        {
                          patterns = [ Var "value" ];
                          body =
                            Case
                              ( Name "value",
                                ( H.Constructor ("Nothing", []),
                                  H.Name unrecognized )
                                :: List.map
                                     (fun (wire, code) ->
                                       ( H.Constructor
                                           ( "Just",
                                             [
                                               Constructor
                                                 ( "Types."
                                                   ^ Models.constructor
                                                       code_type
                                                       (String_literal wire),
                                                   [] );
                                             ] ),
                                         H.Name code ))
                                     codes );
                        };
                      ];
                  }))
           distinct;
  }
