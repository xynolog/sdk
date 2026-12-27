(* The Go SDK's bus vocabulary, in go/bus:

   channels_gen.go    every channel, typed by its payload, and the field a
                      relayed frame's trace rides in
   operations_gen.go  every request, typed, with its two replies; and the
                      replies of each by name, with what each result states
                      beside its response
   facts_gen.go       the facts of every channel, by its name
   bridged_gen.go     the sets of channels: what a full client hears, and what
                      a resource's scope carries

   and, in go, channel_readers_gen_test.go: every channel's typed value, for
   the corpus walk (corpus_payloads_test.go) to read its payloads as.

   The payload types are the OpenAPI schemas', in go/api, and the typed values
   are of the kinds go/bus/typed.go declares. *)

module R = Tables.Bus_registry
module G = Go_syntax

let header =
  G.verbatim
    "Code generated from protocol/specs/src/bus/registry.json — DO NOT EDIT.\n\n\
     Regenerate: make generate (codegen/lib/bus/go.ml)"

(* [mark:delegate-timeout] is [MarkDelegateTimeout]. *)
let name channel =
  String.concat ""
    (List.map String.capitalize_ascii
       (String.split_on_char ':' channel
       |> List.concat_map (String.split_on_char '-')))

let api schema = G.Named ("api." ^ schema)

let type_of (carried : Registry.carried) =
  match carried with
  | Component schema -> api schema
  | Response schema -> G.Generic ("Response", [ api schema ])
  | Nothing -> G.Named "Empty"

let typed (bus : Registry.t) channel =
  type_of (Registry.carried (bus.channel channel).shape)

(* The kind of a channel's typed value (go/bus/typed.go): whether it is read
   for a resource, or of the record, or else whether anyone may emit it. A
   scoped channel is a stored event, and somebody may emit each of those
   ([unsendable]). *)
let kind (c : Registry.channel) =
  match c.shape with
  | Stored_event _ ->
      if Registry.resource_scoped c then "Scoped" else "Recorded"
  | Schema _ | Envelope _ | Void | Empty -> (
      match c.may_emit with Nobody -> "Of" | Anyone | Role _ -> "Emittable")

(* A channel's typed value: what it carries, and its kind. *)
let value (c : Registry.channel) =
  let type_ = type_of (Registry.carried c.shape) in
  match c.shape with
  | Stored_event { payload; _ } -> G.Generic (kind c, [ type_; api payload ])
  | Schema _ | Envelope _ | Void | Empty -> G.Generic (kind c, [ type_ ])

let quoted channels = List.map (fun c -> G.item (G.Quoted c)) channels

(* The names of the channels that are an operation's request, whose Go value
   is the operation. *)
let requests (bus : Registry.t) =
  List.map (fun (o : R.operations_item) -> o.request) bus.registry.operations

(* Prose as gofmt lays a doc comment out: an empty line between its
   paragraphs, and a list's items set in. *)
let paragraphs said =
  let laid (paragraph : Text.paragraph) =
    let lines = Text.paragraphs ~lead:"" ~width:73 [ paragraph ] in
    match paragraph with
    | Words _ -> lines
    | Items _ -> List.map (fun l -> "  " ^ l) lines
  in
  List.concat
    (List.mapi (fun i p -> if i = 0 then laid p else "" :: laid p) said)
  |> List.map (fun l -> G.Line l)

(* What the registry says of a channel itself, after the name of the value
   that names it. *)
let about_channel (c : Registry.channel) =
  match List.concat (Registry.about c) with
  | [] -> []
  | Words first :: rest ->
      paragraphs (Words (name c.name ^ ": " ^ first) :: rest)
  | Items _ :: _ as said -> paragraphs (Words (name c.name ^ ":") :: said)

let channels (bus : Registry.t) =
  let reg = bus.registry in
  let requests = requests bus in
  G.text
    {
      header;
      package = "bus";
      imports = [ [ "github.com/xynolog/sdk/go/api" ] ];
      decls =
        [
          G.Vars
            {
              doc =
                G.verbatim
                  "Every channel that is no operation's request, typed by the \
                   payload it\n\
                   carries. An operation's request is the operation \
                   (operations_gen.go).";
              spacing = G.Packed;
              specs =
                List.filter_map
                  (fun (c : Registry.channel) ->
                    if List.mem c.name requests then None
                    else
                      Some
                        (G.spec ~doc:(about_channel c) (name c.name)
                           (G.inline ~of_:(value c) (quoted [ c.name ]))))
                  bus.channels;
            };
          G.Const
            (G.spec
               ~doc:(G.prose reg.trace.meaning)
               "TraceField" (G.Quoted reg.trace.field));
          G.Const
            (G.spec
               ~doc:(G.prose ("UserField: " ^ User_stamp.about))
               "UserField" (G.Quoted bus.user_field));
        ];
    }

let operations (bus : Registry.t) =
  let reg = bus.registry in
  let shape (o : R.operations_item) =
    G.Generic
      ("Operation", List.map (typed bus) [ o.request; o.result; o.failure ])
  in
  let first, rest = bus.limits in
  G.text
    {
      header;
      package = "bus";
      imports = [ [ "reflect" ]; [ "github.com/xynolog/sdk/go/api" ] ];
      decls =
        [
          G.Vars
            {
              doc =
                G.verbatim
                  "Every operation, named for its request channel and typed by \
                   what it sends\n\
                   and what each of its replies carries.";
              spacing = G.Packed;
              specs =
                List.map
                  (fun (o : R.operations_item) ->
                    G.spec
                      ~doc:(about_channel (bus.channel o.request))
                      (name o.request)
                      (G.inline ~of_:(shape o)
                         (quoted [ o.request; o.result; o.failure ])))
                  reg.operations;
            };
          G.Var
            (G.spec
               ~doc:
                 (G.verbatim
                    "LimitsOperations is the operations that report the limits \
                     of the models a\n\
                     service holds credentials for: one per such service, each \
                     named\n\
                     <flow>:limits-requested. A new key holder's joins by \
                     being registered.")
               "LimitsOperations"
               (G.lines
                  ~of_:(G.Slice (shape first))
                  (List.map
                     (fun (o : R.operations_item) ->
                       G.item (G.Name (name o.request)))
                     (first :: rest))));
          G.Var
            (G.spec
               ~doc:
                 (G.verbatim
                    (Printf.sprintf
                       "Operations is each operation's replies, by the name of \
                        its request\n\
                        channel: for a request named at run time. %d \
                        operations."
                       (List.length reg.operations)))
               "Operations"
               (G.lines
                  ~of_:(G.Map (G.Named "Channel", G.Named "Replies"))
                  (List.map
                     (fun (o : R.operations_item) ->
                       G.element ~key:(G.Quoted o.request)
                         (G.inline
                            ([
                               G.keyed "Result" (G.Quoted o.result);
                               G.keyed "Failure" (G.Quoted o.failure);
                               G.keyed "FailurePayload"
                                 (G.Call
                                    ( G.Instance
                                        ( G.Name "reflect.TypeFor",
                                          [ typed bus o.failure ] ),
                                      [] ));
                             ]
                            @ (match List.assoc o.request bus.reply_names with
                              | [] -> []
                              | names ->
                                  [
                                    G.keyed "ReplyNames"
                                      (G.inline
                                         ~of_:(G.Slice (G.Named "string"))
                                         (quoted names));
                                  ])
                            @
                            match List.assoc o.request bus.failure_names with
                            | [] -> []
                            | names ->
                                [
                                  G.keyed "FailureNames"
                                    (G.inline ~of_:(G.Slice (G.Named "string"))
                                       (quoted names));
                                ])))
                     reg.operations)));
        ];
    }

(* What Go says of each channel: every fact of its record. *)

(* A fact that is one of a few values, as a Go string type and its
   constants. *)
type 'value words = { type_ : string; axis : 'value Fact_words.axis }

let constant { type_; axis } value =
  type_ ^ Text.pascal (axis.in_words value).Fact_words.wire

let is_ name text = G.prose (name ^ ": " ^ text)

let words_type w =
  [
    G.Type
      {
        doc = is_ w.type_ w.axis.about;
        name = w.type_;
        params = [];
        def = Is (G.Named "string");
      };
    G.Consts
      {
        doc = [];
        spacing = Packed;
        specs =
          List.map
            (fun value ->
              let { Fact_words.wire; meaning } = w.axis.in_words value in
              let name = constant w value in
              G.spec ~doc:(is_ name meaning) ~type_:(G.Named w.type_) name
                (G.Quoted wire))
            w.axis.values;
      };
  ]

let stream_kind = { type_ = "RecordStreamKind"; axis = Fact_words.stream_kind }
let kind_words = { type_ = "ChannelKind"; axis = Fact_words.kind }
let audience = { type_ = "ChannelAudience"; axis = Fact_words.audience }
let effect_ = { type_ = "ChannelEffect"; axis = Fact_words.effect_ }
let delivery = { type_ = "ChannelDelivery"; axis = Fact_words.delivery }
let str = G.Named "string"
let bool = G.Named "bool"
let maybe type_ = G.Pointer type_

let struct_ ~doc name fields =
  G.Type
    {
      doc = is_ name doc;
      name;
      params = [];
      def =
        Struct
          {
            spacing = Packed;
            fields =
              List.map
                (fun (field, type_, doc) ->
                  {
                    G.doc = is_ field doc;
                    names = [ field ];
                    type_;
                    tag = None;
                  })
                fields;
          };
    }

(* A fact whose cases may carry a value: an interface no other package's type
   is of, by [mark], and a struct of it for each case. *)
let cases ~about ~mark name structs =
  G.Type
    {
      doc = is_ name (about ^ " Read it with a type switch.");
      name;
      params = [];
      def = Interface [ G.method_ mark [] ];
    }
  :: List.concat_map
       (fun (case, doc, fields) ->
         let case = name ^ case in
         [
           struct_ ~doc case fields;
           G.func ~receiver:("", G.Named case) mark G.Empty;
         ])
       structs

let may_emit_cases =
  let open Fact_words.Emitters in
  cases ~about ~mark:"mayEmit" "MayEmit"
    [
      ("Anyone", anyone, []);
      ("Role", role, [ ("Role", str, "the role, as a token names it.") ]);
      ("Nobody", nobody, []);
    ]

let shape_cases =
  let open Fact_words.Shape in
  let component = ("Component", str, "the component's name.") in
  cases
    ~about:(about ^ " Package api has its type under the same name.")
    ~mark:"channelShape" "ChannelShape"
    [
      ("Schema", schema, [ component ]);
      ("Envelope", envelope ^ " Its type is Response.", [ component ]);
      ( "StoredEvent",
        stored_event,
        let open Fact_words.Stored_event in
        [
          ("Payload", str, payload);
          ("Enriched", bool, enriched);
          ("Stream", G.Named "RecordStream", stream);
        ] );
      ("Void", void, []);
      ("Empty", empty, []);
    ]

(* The writer's half of the census that codegen/test/groups.ml holds the
   record to Protocol's registry by, as Rust's [Facts] is: each pattern names
   every field of what it reads, and a field or a case the record gains fails
   this file's build until Go prints it, or until it is bound to [_] with why
   Go does not. Go itself takes a literal that lacks a field. *)
module Facts = struct
  [@@@ocaml.warning "@8@9@27"]

  let made type_ fields =
    G.inline ~of_:(G.Named type_)
      (List.map (fun (field, value) -> G.keyed field value) fields)

  let flag value = G.Name (if value then "true" else "false")

  let option f = function
    | Some value -> G.call "new" [ f value ]
    | None -> G.Name "nil"

  let text value = G.Quoted value
  let word words value = G.Name (constant words value)

  let may_emit : May_emit.t -> G.expr = function
    | Anyone -> made "MayEmitAnyone" []
    | Role role -> made "MayEmitRole" [ ("Role", text role) ]
    | Nobody -> made "MayEmitNobody" []

  let shape : Registry.shape -> G.expr = function
    | Schema { component } ->
        made "ChannelShapeSchema" [ ("Component", text component) ]
    | Envelope { component } ->
        made "ChannelShapeEnvelope" [ ("Component", text component) ]
    | Stored_event { payload; enriched; stream = { kind; named_by } } ->
        made "ChannelShapeStoredEvent"
          [
            ("Payload", text payload);
            ("Enriched", flag enriched);
            ( "Stream",
              made "RecordStream"
                [
                  ("Kind", word stream_kind kind);
                  ("NamedBy", option text named_by);
                ] );
          ]
    | Void -> made "ChannelShapeVoid" []
    | Empty -> made "ChannelShapeEmpty" []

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
       (* What either says of the channel itself is on the channel's value. The
            rest is of a listing of the channels one to a line, and no Go file
            has one. *)
       } :
        Registry.channel) =
    G.element ~key:(G.Quoted name)
      (G.lines
         [
           G.keyed "Shape" (shape carries);
           G.keyed "Validate" (option text validate);
           G.keyed "Kind" (option (word kind_words) is);
           G.keyed "Audience" (option (word audience) hears);
           G.keyed "Effect" (option (word effect_) does);
           G.keyed "InProcess" (flag in_process);
           G.keyed "MayEmit" (may_emit emitter);
           G.keyed "Instrument" (flag instrument);
           G.keyed "Delivery" (option (word delivery) delivered);
           G.keyed "Stamps"
             (match stamps with
             | [] -> G.Name "nil"
             | _ -> G.inline ~of_:(G.Slice str) (quoted stamps));
         ])
end

let facts (bus : Registry.t) =
  let module W = Fact_words.Channel in
  let one_of w = maybe (G.Named w.type_) in
  G.text
    {
      header;
      package = "bus";
      imports = [];
      decls =
        [
          struct_ ~doc:W.about "Facts"
            [
              ("Shape", G.Named "ChannelShape", W.shape);
              ("Validate", maybe str, W.validate);
              ("Kind", one_of kind_words, W.kind);
              ("Audience", one_of audience, W.audience);
              ("Effect", one_of effect_, W.effect_);
              ("InProcess", bool, W.in_process);
              ("MayEmit", G.Named "MayEmit", W.may_emit);
              ("Instrument", bool, W.instrument bus.registry);
              ("Delivery", one_of delivery, W.delivery);
              ("Stamps", G.Slice str, W.stamps bus.registry);
            ];
        ]
        @ shape_cases
        @ [
            (let open Fact_words.Stream in
             struct_ ~doc:about "RecordStream"
               [
                 ("Kind", G.Named stream_kind.type_, kind);
                 ("NamedBy", maybe str, named_by);
               ]);
          ]
        @ words_type stream_kind @ words_type kind_words @ words_type audience
        @ words_type effect_ @ words_type delivery @ may_emit_cases
        @ [
            G.Var
              (G.spec
                 ~doc:(is_ "ChannelFacts" "each channel's facts, by its name.")
                 "ChannelFacts"
                 (G.lines
                    ~of_:(G.Map (G.Named "Channel", G.Named "Facts"))
                    (List.map Facts.row bus.channels)));
          ];
    }

let sets (bus : Registry.t) =
  let listed name doc holds =
    G.Var
      (G.spec ~doc:(G.verbatim doc) name
         (G.lines ~of_:(G.Slice (G.Named "Channel"))
            (quoted (Registry.names_of bus holds))))
  in
  G.text
    {
      header;
      package = "bus";
      imports = [];
      decls =
        [
          listed "BridgedBroadcasts"
            "BridgedBroadcasts: channels with no owning operation — job \
             lifecycle, KB\n\
             vocabulary changes, attention signals, SSE infrastructure. These \
             are what a\n\
             client subscribes to when it wants to watch a KB rather than \
             await a reply."
            Registry.broadcast;
          listed "BridgedChannels"
            "BridgedChannels: everything a transport delivers on no resource's \
             scope — the\n\
             broadcasts, and every operation's result and failure."
            Registry.bridged;
          listed "ResourceScopedChannels"
            "ResourceScopedChannels: the channels a resource's scope carries, \
             which a\n\
             client holding the scope names in that scope's entry of its \
             subscription.\n\
             Disjoint from BridgedChannels: a channel in both would reach a \
             client twice,\n\
             under two ids."
            Registry.resource_scoped;
          listed "PersistedEventTypes"
            "PersistedEventTypes: the channels of the events of the record, \
             each named\n\
             for the event it carries: every event the event log holds. A \
             follower of the\n\
             record receives each of them \
             (protocol/contract/TRANSPORT-CONTRACT.md § What\n\
             repairs a passing frame)."
            Registry.persisted;
        ];
    }

(* Every channel's typed value, in the registry's order, each given to the
   reader of its kind that go/corpus_payloads_test.go declares: what the
   corpus walk reads a payload of the channel as. A request is its
   operation's Request. *)
let readers (bus : Registry.t) =
  let requests = requests bus in
  let reader (c : Registry.channel) =
    if List.mem c.name requests then
      G.call "readEmittable" [ G.call ("bus." ^ name c.name ^ ".Request") [] ]
    else G.call ("read" ^ kind c) [ G.Name ("bus." ^ name c.name) ]
  in
  G.text
    {
      header;
      package = "xynolog";
      imports = [ [ "github.com/xynolog/sdk/go/bus" ] ];
      decls =
        [
          G.Var
            (G.spec
               ~doc:
                 (G.verbatim
                    "channelReaders is every channel's typed value, each read \
                     as its kind reads\n\
                     what it carries.")
               "channelReaders"
               (G.lines ~of_:(G.Slice (G.Named "channelReader"))
                  (List.map (fun c -> G.item (reader c)) bus.channels)));
        ];
    }

(* Two channels whose Go names are one would be one value. *)
let collisions (bus : Registry.t) =
  let seen = Hashtbl.create 256 in
  List.filter_map
    (fun (c : Registry.channel) ->
      let go = name c.name in
      match Hashtbl.find_opt seen go with
      | Some other ->
          Some
            {
              Decode.file = Registry.file;
              pointer = "/channels";
              message =
                Printf.sprintf "%S and %S would both be the Go name %s" other
                  c.name go;
            }
      | None ->
          Hashtbl.replace seen go c.name;
          None)
    bus.channels

(* The value of a channel of the record is one Emit takes (go/bus/typed.go), so
   Go has none for an event of the record nobody may emit. *)
let unsendable (bus : Registry.t) =
  List.filter_map
    (fun (c : Registry.channel) ->
      if Registry.persisted c && c.may_emit = Nobody then
        Some
          {
            Decode.file = Registry.file;
            pointer = "/mayEmit/nobody";
            message =
              c.name
              ^ " carries an event of the record, whose Go value is one Emit \
                 takes";
          }
      else None)
    bus.channels

let files bus : (Output.file list, Decode.error list) result =
  match collisions bus @ unsendable bus with
  | _ :: _ as problems -> Error problems
  | [] ->
      let at name text = { Output.path = "go/bus/" ^ name; text } in
      Ok
        [
          at "channels_gen.go" (channels bus);
          at "operations_gen.go" (operations bus);
          at "facts_gen.go" (facts bus);
          at "bridged_gen.go" (sets bus);
          { Output.path = "go/channel_readers_gen_test.go"; text = readers bus };
        ]
