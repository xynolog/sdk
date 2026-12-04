(* The Go SDK's bus vocabulary, in go/bus:

   channels_gen.go    every channel, typed by its payload, and the field a
                      relayed frame's trace rides in
   operations_gen.go  every request, typed, with its two replies; and the
                      replies of each by name, with what each result states
                      beside its response
   bridged_gen.go     the channels bridged to every client, and those a
                      resource's scope carries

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
  type_of (Registry.carried (bus.channel channel))

(* The kind of a channel's typed value (go/bus/typed.go): whether it is
   emitted, read for a resource, or of the record. A scoped channel is a
   stored event. *)
let kind (bus : Registry.t) (c : R.channels_item) =
  match c with
  | Stored_event _ ->
      if List.mem (Registry.name c) bus.registry.audience.scoped then "Scoped"
      else "Recorded"
  | _ -> if Option.is_some (Registry.validate_of c) then "Emittable" else "Of"

(* A channel's typed value: what it carries, and its kind. *)
let value (bus : Registry.t) (c : R.channels_item) =
  let type_ = type_of (Registry.carried c) in
  match c with
  | Stored_event { payload; _ } -> G.Generic (kind bus c, [ type_; api payload ])
  | _ -> G.Generic (kind bus c, [ type_ ])

let quoted channels = List.map (fun c -> G.item (G.Quoted c)) channels

let channels (bus : Registry.t) =
  let reg = bus.registry in
  let requests =
    List.map (fun (o : R.operations_item) -> o.request) reg.operations
  in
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
                  (fun (c : R.channels_item) ->
                    if List.mem (Registry.name c) requests then None
                    else
                      Some
                        (G.spec
                           (name (Registry.name c))
                           (G.inline ~of_:(value bus c)
                              (quoted [ Registry.name c ]))))
                  reg.channels;
            };
          G.Var
            (G.spec
               ~doc:
                 (G.verbatim
                    "ChannelSchemas is each channel, by its name, and the \
                     component schema the\n\
                     gateway validates a payload emitted on it against: nil \
                     where it validates\n\
                     none.")
               "ChannelSchemas"
               (G.lines
                  ~of_:(G.Map (G.Named "Channel", G.Pointer (G.Named "string")))
                  (List.map
                     (fun (channel, schema) ->
                       G.element ~key:(G.Quoted channel)
                         (match schema with
                         | Some schema ->
                             G.Call (G.Name "new", [ G.Quoted schema ])
                         | None -> G.Name "nil"))
                     (Registry.channel_schemas reg))));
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
                    G.spec (name o.request)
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

let bridged (bus : Registry.t) =
  let reg = bus.registry in
  let listed doc name channels =
    G.Var
      (G.spec ~doc:(G.verbatim doc) name
         (G.lines ~of_:(G.Slice (G.Named "Channel")) (quoted channels)))
  in
  G.text
    {
      header;
      package = "bus";
      imports = [];
      decls =
        [
          listed
            "BridgedBroadcasts: channels with no owning operation — job \
             lifecycle, KB\n\
             vocabulary changes, attention signals, SSE infrastructure. These \
             are what a\n\
             client subscribes to when it wants to watch a KB rather than \
             await a reply."
            "BridgedBroadcasts" reg.audience.everyone;
          listed
            "ResourceScopedChannels: the channels a resource's scope carries, \
             which a\n\
             client holding the scope names in that scope's entry of its \
             subscription.\n\
             Disjoint from BridgedChannels: a channel in both would reach a \
             client twice,\n\
             under two ids."
            "ResourceScopedChannels" reg.audience.scoped;
          listed
            "PersistedEventTypes: the channels of the events of the record, \
             each named\n\
             for the event it carries: every event the event log holds. A \
             follower of the\n\
             record receives each of them \
             (protocol/contract/TRANSPORT-CONTRACT.md § What\n\
             repairs a passing frame)."
            "PersistedEventTypes"
            (List.filter_map
               (fun (c : R.channels_item) ->
                 if Registry.is_recorded c then Some (Registry.name c) else None)
               reg.channels);
        ];
    }

(* Every channel's typed value, in the registry's order, each given to the
   reader of its kind that go/corpus_payloads_test.go declares: what the
   corpus walk reads a payload of the channel as. A request is its
   operation's Request. *)
let readers (bus : Registry.t) =
  let reg = bus.registry in
  let requests =
    List.map (fun (o : R.operations_item) -> o.request) reg.operations
  in
  let reader (c : R.channels_item) =
    let channel = Registry.name c in
    if List.mem channel requests then
      G.call "readEmittable" [ G.call ("bus." ^ name channel ^ ".Request") [] ]
    else G.call ("read" ^ kind bus c) [ G.Name ("bus." ^ name channel) ]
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
                  (List.map (fun c -> G.item (reader c)) reg.channels)));
        ];
    }

(* Two channels whose Go names are one would be one value. *)
let collisions (bus : Registry.t) =
  let seen = Hashtbl.create 256 in
  List.filter_map
    (fun (c : R.channels_item) ->
      let go = name (Registry.name c) in
      match Hashtbl.find_opt seen go with
      | Some other ->
          Some
            {
              Decode.file = Registry.file;
              pointer = "/channels";
              message =
                Printf.sprintf "%S and %S would both be the Go name %s" other
                  (Registry.name c) go;
            }
      | None ->
          Hashtbl.replace seen go (Registry.name c);
          None)
    bus.registry.channels

let files bus : (Output.file list, Decode.error list) result =
  match collisions bus with
  | _ :: _ as problems -> Error problems
  | [] ->
      let at name text = { Output.path = "go/bus/" ^ name; text } in
      Ok
        [
          at "channels_gen.go" (channels bus);
          at "operations_gen.go" (operations bus);
          at "bridged_gen.go" (bridged bus);
          { Output.path = "go/channel_readers_gen_test.go"; text = readers bus };
        ]
