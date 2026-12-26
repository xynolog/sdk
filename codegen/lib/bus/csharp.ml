(* The C# SDK's bus: each channel typed by its payload, the facts of each by its
   name, the channels a full client hears, those a resource's scope carries and
   those of the record, each channel's reading by name, each operation typed by its three channels and named with
   its failure's schema, the limits operations, and what each result states
   beside its response. A channel
   that carries no component carries one the registry makes: the empty
   payload, or a component's response in an envelope. *)

module C = Csharp_syntax
module R = Tables.Bus_registry

let path = "csharp/sdk/src/Xynolog/Generated/BusDescriptors.g.cs"
let empty = "EmptyBusPayload"
let envelope schema = schema ^ "BusEnvelope"

(* The type a frame on [c] carries. *)
let payload (c : Registry.channel) =
  match Registry.carried c.shape with
  | Component name -> name
  | Response schema -> envelope schema
  | Nothing -> empty

(* The payload types the registry makes, each as a JSON Schema, in the
   registry's order: the empty payload, then each envelope once. An
   envelope's reference is written as one beside the components. *)
let made (channels : Registry.channel list) =
  let enveloped =
    List.fold_left
      (fun found (c : Registry.channel) ->
        match c.shape with
        | Envelope { component } when not (List.mem component found) ->
            found @ [ component ]
        | Envelope _ | Schema _ | Stored_event _ | Void | Empty -> found)
      [] channels
  in
  (empty, Author.schema ~type_:[ Object ] ~max_properties:0 ())
  :: List.map
       (fun schema ->
         let name = envelope schema in
         ( name,
           Author.schema ~type_:[ Object ]
             ~properties:
               [
                 ( "response",
                   Author.schema
                     ~ref_:
                       {
                         Decode.target = schema ^ ".json";
                         file = "components/schemas/" ^ name ^ ".json";
                         pointer = "/properties/response/$ref";
                       }
                     () );
               ]
             ~required:[ "response" ]
             ~additional_properties:(Boolean_schema false) () ))
       enveloped

(* A channel's name as a member: each part between [:] and [-] capitalised,
   [beckon:focus] as [BeckonFocus]. *)
let member channel =
  String.concat ""
    (List.map String.capitalize_ascii
       (List.concat_map (String.split_on_char '-')
          (String.split_on_char ':' channel)))

let property ~modifiers type_ name value =
  C.Property
    {
      attributes = [];
      modifiers;
      type_;
      name;
      accessors = [ Get ];
      value = Some value;
    }

let readings_type =
  C.Generic
    ( "global::System.Collections.Generic.IReadOnlyDictionary",
      [
        C.T "string";
        C.Generic ("global::System.Func", [ C.T "Carried"; C.T "bool" ]);
      ] )

let readings (bus : Registry.t) =
  property ~modifiers:[ Internal; Static ] readings_type "Readings"
    (C.New
       {
         type_ =
           Some
             (C.Generic
                ( "global::System.Collections.Generic.Dictionary",
                  [
                    C.T "string";
                    C.Generic
                      ("global::System.Func", [ C.T "Carried"; C.T "bool" ]);
                  ] ));
         args = Some [ Arg (Name "global::System.StringComparer.Ordinal") ];
         init =
           Some
             (Keyed
                (List.map
                   (fun (c : Registry.channel) ->
                     let t = C.T (payload c) in
                     ( C.Str c.name,
                       C.Lambda
                         ( "carried",
                           C.Is
                             ( C.Call
                                 ( Name "Bus.Heard",
                                   [ t ],
                                   [
                                     Arg (Name (member c.name));
                                     Arg (Name "carried");
                                   ] ),
                               C.Member_type
                                 (C.Generic ("Heard", [ t ]), "Delivered") ) )
                     ))
                   bus.channels));
       })

(* What C# says of each channel: every fact of its record. *)

(* A fact that is one of a few values, as an enumeration. *)
type 'value words = { type_ : string; axis : 'value Fact_words.axis }

let words_type { type_; axis } =
  C.Described
    {
      summary = axis.about;
      params = [];
      decl =
        Enum
          {
            attributes = [];
            modifiers = [ Public ];
            name = type_;
            members =
              List.map
                (fun value ->
                  let { Fact_words.wire; meaning } = axis.in_words value in
                  (Some meaning, [], Text.pascal wire))
                axis.values;
          };
    }

let stream_kind = { type_ = "RecordStreamKind"; axis = Fact_words.stream_kind }
let kind = { type_ = "ChannelKind"; axis = Fact_words.kind }
let audience = { type_ = "ChannelAudience"; axis = Fact_words.audience }
let effect_ = { type_ = "ChannelEffect"; axis = Fact_words.effect_ }
let delivery = { type_ = "ChannelDelivery"; axis = Fact_words.delivery }
let text = C.T "string"

(* A record of values given by place, each a name, a type and what it is. *)
let given ?base ~doc name values =
  C.Described
    {
      summary = doc;
      params = List.map (fun (name, _, doc) -> (name, doc)) values;
      decl =
        Type
          {
            attributes = [];
            modifiers = [ Public; Sealed ];
            kind = Record;
            name;
            generics = [];
            params =
              (match values with
              | [] -> None
              | _ ->
                  Some
                    (List.map
                       (fun (name, type_, _) -> { C.by = `Value; type_; name })
                       values));
            base;
            body = None;
          };
    }

(* A fact whose cases may carry a value: a record closed to any other case,
   each case within it. *)
let cases ~about name cases =
  C.Described
    {
      summary = about;
      params = [];
      decl =
        Type
          {
            attributes = [];
            modifiers = [ Public; Closed ];
            kind = Record;
            name;
            generics = [];
            params = None;
            base = None;
            body =
              Some
                ( Packed,
                  List.map
                    (fun (case, doc, values) ->
                      C.Nested (given ~base:(C.T name) ~doc case values))
                    cases );
          };
    }

let may_emit_cases =
  let open Fact_words.Emitters in
  cases ~about "MayEmit"
    [
      ("Anyone", anyone, []);
      ("Role", role, [ ("Name", text, "The role, as a token names it.") ]);
      ("Nobody", nobody, []);
    ]

let shape_cases =
  let open Fact_words.Shape in
  let component = ("Component", text, "The component's name.") in
  cases
    ~about:(about ^ " Namespace Xynolog.Types has its type under the same name.")
    "ChannelShape"
    [
      ("Schema", schema, [ component ]);
      ("Envelope", envelope, [ component ]);
      ( "StoredEvent",
        stored_event,
        let open Fact_words.Stored_event in
        [
          ("Payload", text, payload);
          ("Enriched", C.T "bool", enriched);
          ("Stream", C.T "RecordStream", stream);
        ] );
      ("Void", void, []);
      ("Empty", empty, []);
    ]

let strings =
  C.Generic ("global::System.Collections.Generic.IReadOnlyList", [ text ])

let facts_type (bus : Registry.t) =
  let module W = Fact_words.Channel in
  let one_of words = C.Nullable (C.T words.type_) in
  C.Described
    {
      summary = W.about;
      params = [];
      decl =
        Type
          {
            attributes = [];
            modifiers = [ Public; Sealed ];
            kind = Record;
            name = "ChannelFacts";
            generics = [];
            params = None;
            base = None;
            body =
              Some
                ( Packed,
                  List.map
                    (fun (name, type_, doc) ->
                      C.Documented
                        ( doc,
                          Property
                            {
                              attributes = [];
                              modifiers = [ Public; Required ];
                              type_;
                              name;
                              accessors = [ Get; Init ];
                              value = None;
                            } ))
                    [
                      ("Shape", C.T "ChannelShape", W.shape);
                      ("Validate", C.Nullable text, W.validate);
                      ("Kind", one_of kind, W.kind);
                      ("Audience", one_of audience, W.audience);
                      ("Effect", one_of effect_, W.effect_);
                      ("InProcess", C.T "bool", W.in_process);
                      ("MayEmit", C.T "MayEmit", W.may_emit);
                      ("Instrument", C.T "bool", W.instrument bus.registry);
                      ("Delivery", one_of delivery, W.delivery);
                      ("Stamps", strings, W.stamps bus.registry);
                    ] );
          };
    }

let facts_types bus =
  [
    facts_type bus;
    shape_cases;
    given ~doc:Fact_words.Stream.about "RecordStream"
      [
        ("Kind", C.T stream_kind.type_, Fact_words.Stream.kind);
        ("NamedBy", C.Nullable text, Fact_words.Stream.named_by);
      ];
    words_type stream_kind;
    words_type kind;
    words_type audience;
    words_type effect_;
    words_type delivery;
    may_emit_cases;
  ]

(* The writer's half of the census that codegen/test/groups.ml holds the
   record to Protocol's registry by, as Rust's [Facts] is: each pattern names
   every field of what it reads, and a field or a case the record gains fails
   this file's build until C# prints it, or until it is bound to [_] with why
   C# does not. *)
module Facts = struct
  [@@@ocaml.warning "@8@9@27"]

  let made type_ values =
    C.New
      {
        type_ = Some type_;
        args = Some (List.map (fun value -> C.Arg value) values);
        init = None;
      }

  let case type_ name = made (C.Member_type (C.T type_, name))
  let option f = function Some value -> f value | None -> C.Null
  let string value = C.Str value

  let word { type_; axis } value : C.expr =
    Static (C.T type_, Text.pascal (axis.in_words value).Fact_words.wire)

  let may_emit : May_emit.t -> C.expr = function
    | Anyone -> case "MayEmit" "Anyone" []
    | Role role -> case "MayEmit" "Role" [ string role ]
    | Nobody -> case "MayEmit" "Nobody" []

  let shape : Registry.shape -> C.expr = function
    | Schema { component } -> case "ChannelShape" "Schema" [ string component ]
    | Envelope { component } ->
        case "ChannelShape" "Envelope" [ string component ]
    | Stored_event { payload; enriched; stream = { kind; named_by } } ->
        case "ChannelShape" "StoredEvent"
          [
            string payload;
            Bool enriched;
            made (C.T "RecordStream")
              [ word stream_kind kind; option string named_by ];
          ]
    | Void -> case "ChannelShape" "Void" []
    | Empty -> case "ChannelShape" "Empty" []

  (* A channel's name, by which the table gives its facts, and those facts. *)
  let row
      ({
         name;
         shape = carries;
         validate;
         kind = is;
         audience = hears;
         effect_ = does;
         in_process;
         may_emit = emitter;
         instrument;
         delivery = delivered;
         stamps;
         docs = _;
         schema_docs = _;
       (* What either says of the channel itself is on the channel's value.
            The rest is of a listing of the channels one to a line, and no C#
            file has one. *)
       } :
        Registry.channel) =
    ( string name,
      C.New
        {
          type_ = None;
          args = Some [];
          init =
            Some
              (Members
                 [
                   ("Shape", shape carries);
                   ("Validate", option string validate);
                   ("Kind", option (word kind) is);
                   ("Audience", option (word audience) hears);
                   ("Effect", option (word effect_) does);
                   ("InProcess", Bool in_process);
                   ("MayEmit", may_emit emitter);
                   ("Instrument", Bool instrument);
                   ("Delivery", option (word delivery) delivered);
                   ("Stamps", Collection (List.map string stamps));
                 ]);
        } )
end

let facts (bus : Registry.t) =
  let of_ = [ text; C.T "ChannelFacts" ] in
  C.Documented
    ( "Each channel's facts, by its name.",
      property ~modifiers:[ Public; Static ]
        (C.Generic
           ("global::System.Collections.Generic.IReadOnlyDictionary", of_))
        "ChannelFacts"
        (C.New
           {
             type_ =
               Some
                 (C.Generic
                    ("global::System.Collections.Generic.Dictionary", of_));
             args = Some [ Arg (Name "global::System.StringComparer.Ordinal") ];
             init = Some (Keyed (List.map Facts.row bus.channels));
           }) )

(* [member] after what the registry says of the channel [c] itself, where it
   says anything, as the one line a summary is. *)
let about c member =
  match
    List.concat_map
      (List.concat_map (function
        | Text.Words words -> [ words ]
        | Items items -> items))
      (Registry.about c)
  with
  | [] -> member
  | said -> C.Documented (String.concat " " said, member)

let channels (bus : Registry.t) =
  List.map
    (fun (c : Registry.channel) ->
      about c
      @@ property ~modifiers:[ Public; Static ]
           (C.Generic ("BusChannel", [ C.T (payload c) ]))
           (member c.name)
           (C.New
              {
                type_ = None;
                args =
                  Some
                    [
                      Arg (Str c.name); Arg (Bool (Registry.resource_scoped c));
                    ];
                init = None;
              }))
    bus.channels
  @ [ readings bus ]

let operation_type (bus : Registry.t) (o : R.operations_item) =
  C.Generic
    ( "BusOperation",
      List.map
        (fun ch -> C.T (payload (bus.channel ch)))
        [ o.request; o.result; o.failure ] )

let operations (bus : Registry.t) =
  let first, rest = bus.limits in
  List.map
    (fun (o : R.operations_item) ->
      property ~modifiers:[ Public; Static ] (operation_type bus o)
        (member o.request)
        (C.New
           {
             type_ = None;
             args =
               Some
                 (List.map
                    (fun ch -> C.Arg (Member (Name "BusChannels", member ch)))
                    [ o.request; o.result; o.failure ]);
             init = None;
           }))
    bus.registry.operations
  @ [
      property ~modifiers:[ Internal; Static ]
        (C.Generic
           ( "global::System.Collections.Generic.IReadOnlyList",
             [
               C.Tuple
                 (List.map
                    (fun name -> (C.T "string", name))
                    [ "Request"; "Result"; "Failure"; "FailureSchema" ]);
             ] ))
        "Replies"
        (C.Collection
           (List.map
              (fun (o : R.operations_item) ->
                C.New
                  {
                    type_ = None;
                    args =
                      Some
                        (List.map
                           (fun name -> C.Arg (Str name))
                           [
                             o.request;
                             o.result;
                             o.failure;
                             payload (bus.channel o.failure);
                           ]);
                    init = None;
                  })
              bus.registry.operations));
      property ~modifiers:[ Internal; Static ]
        (C.Generic
           ( "System.Collections.Generic.IReadOnlyList",
             [ operation_type bus first ] ))
        "Limits"
        (C.Collection
           (List.map
              (fun (o : R.operations_item) -> C.Name (member o.request))
              (first :: rest)));
      C.Method
        {
          modifiers = [ Internal; Static ];
          returns = C.Array (C.T "string");
          name = "ReplyFields";
          params = [ { by = `Value; type_ = C.T "string"; name = "operation" } ];
          body =
            Arrow
              (C.Switch
                 ( Name "operation",
                   List.filter_map
                     (fun (request, names) ->
                       if names = [] then None
                       else
                         Some
                           ( C.Value (C.Str request),
                             C.Collection (List.map (fun n -> C.Str n) names) ))
                     bus.reply_names
                   @ [ (Discard, C.Collection []) ] ));
        };
      C.Method
        {
          modifiers = [ Internal; Static ];
          returns = C.Array (C.T "string");
          name = "FailureFields";
          params = [ { by = `Value; type_ = C.T "string"; name = "operation" } ];
          body =
            Arrow
              (C.Switch
                 ( Name "operation",
                   List.filter_map
                     (fun (request, names) ->
                       if names = [] then None
                       else
                         Some
                           ( C.Value (C.Str request),
                             C.Collection (List.map (fun n -> C.Str n) names) ))
                     bus.failure_names
                   @ [ (Discard, C.Collection []) ] ));
        };
    ]

(* The channels a predicate holds of, by name. *)
let set (bus : Registry.t) name holds =
  property ~modifiers:[ Internal; Static ] strings name
    (C.Collection
       (List.map (fun channel -> C.Str channel) (Registry.names_of bus holds)))

let constant name value =
  C.Field
    {
      modifiers = [ Internal; Const ];
      type_ = text;
      name;
      value = Some (C.Str value);
    }

let static_class name members =
  C.Type
    {
      attributes = [];
      modifiers = [ Public; Static ];
      kind = Class;
      name;
      generics = [];
      params = None;
      base = None;
      body = Some (Packed, members);
    }

let file (bus : Registry.t) =
  {
    Output.path;
    text =
      C.text
        {
          header =
            Banner.lines ~from_:"protocol/specs/src/bus/registry.json" __FILE__;
          nullable = true;
          usings = [ "Xynolog.Types" ];
          namespace = "Xynolog";
          decls =
            [
              static_class "BusChannels"
                (constant "UserField" bus.user_field
                :: constant "TraceField" bus.registry.trace.field
                :: set bus "Bridged" Registry.bridged
                :: set bus "Scoped" Registry.resource_scoped
                :: set bus "Recorded" Registry.persisted
                :: facts bus :: channels bus);
              static_class "BusOperations" (operations bus);
            ]
            @ facts_types bus;
        };
  }
