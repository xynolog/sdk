(* The C# SDK's group: its models (Models), the client types among them, and
   why no launcher was found (Types/DiscoveryAbsentReason.g.cs), the code
   each of the wire's own failure codes becomes (FailureCodes.g.cs), every failure
   vocabulary's codes (ErrorCodes.g.cs), the timing a client keeps
   (Timings.g.cs), the services' tables and the archivist's routes
   (ServiceTables.g.cs), the launcher's control API (ControlMethods.g.cs),
   and the tables
   the SDK reads as Protocol writes them, with what the sign-in store's
   contract states (ProtocolTables.g.cs). What is read as Protocol writes it
   is read from the pinned checkout, byte for byte. *)

module C = Csharp_syntax
module Models = Models
module Control = Control
module Services = Services
module Table_models = Table_models

let generated = "csharp/sdk/src/Xynolog/Generated/"
let types = generated ^ "Types"
let specs = "protocol/specs/src/"
let ( let* ) = Result.bind

let file ~from_ ?(nullable = false) ~namespace path decls =
  {
    Output.path;
    text =
      C.text
        {
          header = Banner.lines ~from_ __FILE__;
          nullable;
          usings = [];
          namespace;
          decls;
        };
  }

let static_class ?(modifiers = [ C.Internal; Static ]) name members =
  C.Type
    {
      attributes = [];
      modifiers;
      kind = Class;
      name;
      generics = [];
      params = None;
      base = None;
      body = Some (Packed, members);
    }

let constant type_ name value =
  C.Field
    {
      modifiers = [ Internal; Const ];
      type_ = T type_;
      name;
      value = Some value;
    }

(* [schema] without its comments, which say nothing a value is held to: a
   service table's schema says one beside a reference
   (WorkerAnswerFormats.json's [element]), where a writer reading it whole
   takes only a description. *)
let uncommented =
  Schema.cata
    ~boolean:(fun b -> Schema.Boolean_schema b)
    ~schema:(fun l -> Schema.Schema { l with comment = None })

let schema_of (spec : Spec.t) path =
  match List.assoc_opt path spec.schemas with
  | Some schema -> Ok schema
  | None ->
      Error
        [
          {
            Decode.file = path;
            pointer = "";
            message = "is not among the spec's schemas";
          };
        ]

(* The schemas the models are made from: every root ([Roots]), the gateway's
   components and the discovery document's among them, the sign-in store's
   entry, the client types it generates ([Definitions.client_types]), each service table's own schema
   ([Services]), and the records Protocol states in its tables ([Table_records]);
   each with the file, or the place in a file, it is read from. *)
let roots (spec : Spec.t) =
  let* records =
    Result.map_error
      (fun message -> [ { Decode.file = specs; pointer = ""; message } ])
      (Table_records.all spec)
  in
  (* A schema is modelled as a writer reads it whole ([Definitions.whole]),
     each place of several types the [anyOf] of each
     ([Normalize.several_types_throughout]): the union a model of it reads. *)
  let read name path schema =
    (name, path, Normalize.several_types_throughout schema)
  in
  let written = Definitions.whole spec in
  let whole name path =
    let* stated = schema_of spec path in
    Result.map_error
      (fun message -> [ { Decode.file = path; pointer = ""; message } ])
      (Result.map (read name path) (written stated))
  in
  let components =
    List.map
      (fun (name, reference) ->
        whole name (fst (Decode.resolve spec.Spec.ids reference)))
      (Roots.all spec)
  in
  let* roots =
    Spec.all
      (components
      @ [ whole "SignIn" Roots.sign_in_entry ]
      @ List.map
          (fun (name, path) ->
            let* stated = schema_of spec path in
            Result.map_error
              (fun message -> [ { Decode.file = path; pointer = ""; message } ])
              (Result.map (read name path) (written (uncommented stated))))
          (Services.schemas spec)
      @ List.map
          (fun name -> whole name (Roots.client_types ^ name ^ ".json"))
          (Definitions.client_types spec))
  in
  Ok (roots @ List.map (fun (key, name, schema) -> read name key schema) records)

let refused message =
  [ { Decode.file = "components/schemas"; pointer = ""; message } ]

let model_file (name, decls) =
  file ~nullable:true ~namespace:"Xynolog.Types"
    ~from_:"the schemas of protocol/specs/src the C# SDK models"
    (types ^ "/" ^ name ^ ".g.cs")
    decls

(* The tables the SDK reads as their schemas' types ([Roots.all] roots each
   one's schema), each named as its type is. The client tables
   ([Roots.client_tables]), whose schemas the models type as they type the
   services' tables, are read so too, in [client_tables], for a caller to
   read as the SDK does. *)
let typed_tables =
  [
    "client/refresh.json";
    "media-types/registry.json";
    "sdk-telemetry/telemetry.json";
    "session/oauth.json";
    "sign-in-store/owner-only.json";
  ]

(* The tables the SDK reads as Protocol writes them, by the constant it reads
   each as: those whose schemas [Roots.all] does not root. *)
let tables =
  [
    ("Registry", "bus/registry.json");
    ("Timing", "client/timing.json");
    ("Log", "bus/log-cases.json");
    ("ClientAssertion", "session/client-assertion-cases.json");
    ("Principals", "principals/cases.json");
    ("Encodings", "text/encoding-cases.json");
    ("Discovery", "discovery/DiscoveryDocument.json");
  ]

let protocol_tables (protocol : Protocol.t) =
  let spec = protocol.spec in
  let* names = Sign_in.Names.derive spec.tables.sign_in_store_names in
  let rooted path =
    List.mem path spec.table_files
    && List.exists
         (fun (_, r) -> r.Decode.file = Places.schema_of path)
         (Roots.all spec)
  in
  let* () =
    match
      List.filter (fun (_, path) -> rooted path) tables
      @ List.filter_map
          (fun path -> if rooted path then None else Some ("", path))
          typed_tables
    with
    | [] -> Ok ()
    | (_, path) :: _ ->
        Error
          [
            {
              Decode.file = path;
              pointer = "";
              message =
                "a table the C# SDK reads is read as its schema's type exactly \
                 when its schema is rooted";
            };
          ]
  in
  Ok
    (file ~namespace:"Xynolog.Protocol"
       ~from_:
         ("protocol/specs/src: "
         ^ String.concat ", "
             (typed_tables @ List.map snd tables @ [ Sign_in.Names.file ]))
       (generated ^ "ProtocolTables.g.cs")
       [
         static_class "ProtocolTables"
           (List.map
              (Services.table ~modifiers:[ Internal; Static ] protocol)
              typed_tables
           @ List.map
               (fun (name, path) ->
                 constant "string" name (Str (Protocol.text protocol path)))
               tables
           @ [
               constant "uint" "WindowsOffsetHigh"
                 (Uint_hex (Sign_in.Names.offset_high_hex names));
               constant "string" "StoreFileName" (Str names.document.value);
               constant "string" "StoreLockName" (Str names.lock.value);
             ]);
       ])

(* The clients' tables ([Roots.client_tables]), each read as its schema's
   type and named as that type is, public in [Xynolog.ClientTables]. *)
let client_tables protocol =
  file ~namespace:"Xynolog"
    ~from_:("protocol/specs/src: " ^ String.concat ", " Roots.client_tables)
    (generated ^ "ClientTables.g.cs")
    [
      static_class ~modifiers:[ Public; Static ] "ClientTables"
        (List.map
           (Services.table ~modifiers:[ Public; Static ] protocol)
           Roots.client_tables);
    ]

(* A code's constant: its part after its last dot, as an enum member is
   named. *)
let code_constant code = Models.enum_constant (Error_codes.Table.segment code)

(* The code a bus request fails under, by the code its failure states, in
   the order CommandError names them; one that states none is the
   unrecognized failure. *)
let failure_codes (t : Error_codes.Table.t) (models : Models.t) =
  let* code_type =
    match models.member_type "CommandError" "code" with
    | Some name -> Ok ("global::Xynolog.Types." ^ name)
    | None -> Error (refused "CommandError.code is made as no type of its own.")
  in
  let bus (c : Error_codes.Table.code) =
    C.Name
      ("global::Xynolog.Errors." ^ t.bus.go_name ^ "." ^ code_constant c.code)
  in
  (* Derive holds every code CommandError names to the one it becomes. *)
  let arms =
    List.map
      (fun code ->
        let failure : Error_codes.Table.code = List.assoc code t.wire in
        ( C.Value (Name (code_type ^ "." ^ Models.enum_constant code)),
          bus failure ))
      Error_codes.Table.wire_codes
  in
  Ok
    (file ~namespace:"Xynolog.Protocol"
       ~from_:("protocol/specs/src/" ^ Error_codes.Table.file)
       (generated ^ "FailureCodes.g.cs")
       [
         static_class "FailureCodes"
           [
             C.Method
               {
                 modifiers = [ Internal; Static ];
                 returns = T "string";
                 name = "Of";
                 params =
                   [
                     {
                       by = `Value;
                       type_ = Nullable (T code_type);
                       name = "code";
                     };
                   ];
                 body =
                   Arrow
                     (Switch
                        ( Name "code",
                          arms
                          @ [
                              (Value Null, bus t.unrecognized);
                              ( Discard,
                                Throw
                                  (New
                                     {
                                       type_ =
                                         Some
                                           (T
                                              "global::System.ArgumentOutOfRangeException");
                                       args =
                                         Some
                                           [
                                             Arg (Nameof "code");
                                             Arg (Name "code");
                                             Arg
                                               (Str "No code of CommandError.");
                                           ];
                                       init = None;
                                     }) );
                            ] ));
               };
           ];
       ])

(* What a control code is answered under, by each code: the JSON-RPC code of
   ControlRpcCode an answer carries it under, and whether it is retryable. *)
let control_answers (t : Error_codes.Table.t) =
  let answering ~docs ~returns name value =
    C.Documented
      ( docs,
        C.Method
          {
            modifiers = [ Public; Static ];
            returns = T returns;
            name;
            params = [ { by = `Value; type_ = T "string"; name = "code" } ];
            body =
              C.Arrow
                (C.Switch
                   ( C.Name "code",
                     List.map
                       (fun (a : Error_codes.Table.answered) ->
                         ( C.Value (Name (code_constant a.control_code.code)),
                           value a ))
                       t.answered
                     @ [
                         ( C.Discard,
                           C.Throw
                             (C.New
                                {
                                  type_ =
                                    Some
                                      (T
                                         "global::System.ArgumentOutOfRangeException");
                                  args =
                                    Some
                                      [
                                        C.Arg (C.Nameof "code");
                                        C.Arg (C.Name "code");
                                        C.Arg (C.Str "No control code.");
                                      ];
                                  init = None;
                                }) );
                       ] ));
          } )
  in
  [
    answering
      ~docs:
        "The JSON-RPC code of control/rpc-codes.json an answer carries the \
         control code under." ~returns:"int" "Rpc" (fun a ->
        C.Name ("ControlRpcCode." ^ Error_codes.Table.rpc_pascal a.rpc));
    answering
      ~docs:
        "Whether the same request can succeed sent again unchanged, once \
         something outside it changes: what ErrorData's retryable says of the \
         code." ~returns:"bool" "Retryable" (fun a -> C.Bool a.retryable);
  ]

(* A code of several vocabularies, [name]: a value of text, as an id is
   (Identifiers.Csharp), that is a code of one of [vocabularies]. Each of
   them makes one of its own codes one by [Of<Vocabulary>], and refuses any
   other; [Parse] and its converter read the code's text, of whichever. The
   vocabularies share no code. *)
let several_code (t : Error_codes.Table.t) (name, vocabularies) =
  let all = t.bus :: t.transport :: t.control :: t.others in
  let* vocabularies =
    Spec.all
      (List.map
         (fun member ->
           match
             List.find_opt
               (fun (v : Error_codes.Table.vocabulary) -> v.member = member)
               all
           with
           | Some v -> Ok v
           | None ->
               Error
                 (refused
                    (Printf.sprintf "%s names %s, which is no vocabulary" name
                       member)))
         vocabularies)
  in
  let constant (v : Error_codes.Table.vocabulary) (c : Error_codes.Table.code) =
    C.Value (Name (v.go_name ^ "." ^ code_constant c.code))
  in
  let made =
    C.New { type_ = None; args = Some [ Arg (Name "code") ]; init = None }
  in
  let of_ (v : Error_codes.Table.vocabulary) =
    C.Documented
      ( Printf.sprintf "A code of %s as a %s." v.go_name name,
        C.Method
          {
            modifiers = [ Public; Static ];
            returns = T name;
            name = "Of" ^ Naming.variant v.member;
            params = [ { by = `Value; type_ = T "string"; name = "code" } ];
            body =
              Arrow
                (Switch
                   ( Name "code",
                     List.map (fun c -> (constant v c, made)) v.codes
                     @ [
                         ( Discard,
                           Throw
                             (New
                                {
                                  type_ =
                                    Some
                                      (T
                                         "global::System.ArgumentOutOfRangeException");
                                  args =
                                    Some
                                      [
                                        Arg (Nameof "code");
                                        Arg (Name "code");
                                        Arg
                                          (Str ("No code of " ^ v.go_name ^ "."));
                                      ];
                                  init = None;
                                }) );
                       ] ));
          } )
  in
  let holds =
    C.Method
      {
        modifiers = [ Private; Static ];
        returns = T "bool";
        name = "Holds";
        params = [ { by = `Value; type_ = T "string"; name = "text" } ];
        body =
          Arrow
            (Switch
               ( Name "text",
                 List.concat_map
                   (fun (v : Error_codes.Table.vocabulary) ->
                     List.map (fun c -> (constant v c, C.Bool true)) v.codes)
                   vocabularies
                 @ [ (Discard, Bool false) ] ));
      }
  in
  Ok
    [
      Identifiers.Csharp.text_value ~name
        ~admits:
          (C.Binary
             ( Is_not_null (Name "text"),
               And,
               Call (Name "Holds", [], [ Arg (Name "text") ]) ))
        ~more:(List.map of_ vocabularies @ [ holds ])
        ();
      Identifiers.Csharp.converter name;
    ]

(* Each vocabulary's codes, by the name x-xynolog-codes names it by. *)
let code_vocabularies (t : Error_codes.Table.t) =
  let texts = Models.generic "IReadOnlyList" [ C.T "string" ] in
  static_class ~modifiers:[ C.Public; C.Static ] "CodeVocabularies"
    [
      C.Documented
        ( String.capitalize_ascii Error_codes.Table.codes_by_member_docs,
          C.Property
            {
              attributes = [];
              modifiers = [ Public; Static ];
              type_ =
                Models.generic "IReadOnlyDictionary" [ C.T "string"; texts ];
              name = "ByName";
              accessors = [ Get ];
              value =
                Some
                  (New
                     {
                       type_ =
                         Some
                           (Models.generic "Dictionary" [ C.T "string"; texts ]);
                       args = None;
                       init =
                         Some
                           (Keyed
                              (List.map
                                 (fun (member, codes) ->
                                   ( C.Str member,
                                     C.Collection
                                       (List.map (fun c -> C.Str c) codes) ))
                                 (Error_codes.Table.codes_by_member t)));
                     });
            } );
    ]

(* Each failure vocabulary of errors/codes.json, a class of its codes as
   constants, named as Go names its type; the transport's also says which
   code an HTTP status becomes; each vocabulary's codes by the name a
   schema's x-xynolog-codes names it by ([code_vocabularies]); and each code
   of several of them ([several_code]). *)
let error_codes (t : Error_codes.Table.t) (models : Models.t) =
  let* several = Spec.all (List.map (several_code t) models.several_codes) in
  let codes (v : Error_codes.Table.vocabulary) =
    List.map
      (fun (c : Error_codes.Table.code) ->
        C.Documented
          ( c.docs,
            C.Field
              {
                modifiers = [ Public; Const ];
                type_ = T "string";
                name = code_constant c.code;
                value = Some (Str c.code);
              } ))
      v.codes
  in
  let returns (c : Error_codes.Table.code) =
    C.Return (Name (code_constant c.code))
  in
  let status op n = C.Binary (C.Name "status", op, C.Int n) in
  let transport_of =
    C.Method
      {
        modifiers = [ Internal; Static ];
        returns = T "string";
        name = "Of";
        params = [ { by = `Value; type_ = T "int"; name = "status" } ];
        body =
          Block
            (List.map
               (fun (n, c) -> C.If (status C.Eq n, [ returns c ]))
               t.exact
            @ (match t.from with
              | Some (n, c) -> [ C.If (status C.Ge n, [ returns c ]) ]
              | None -> [])
            @ [ returns t.unclassified ]);
      }
  in
  let of_limit_refusal =
    C.Documented
      ( "The transport code a gateway's refusal of a limit is too, by its \
         status and its LimitRefusal code; none when it is no such refusal.",
        C.Method
          {
            modifiers = [ Internal; Static ];
            returns = Nullable (T "string");
            name = "OfLimitRefusal";
            params =
              [
                { by = `Value; type_ = T "int"; name = "status" };
                {
                  by = `Value;
                  type_ = T "global::Xynolog.Types.LimitRefusalCode";
                  name = "code";
                };
              ];
            body =
              Block
                (List.map
                   (fun (n, limit, c) ->
                     C.If
                       ( C.Binary
                           ( status C.Eq n,
                             C.And,
                             C.Binary
                               ( C.Name "code",
                                 C.Eq,
                                 C.Name
                                   ("global::Xynolog.Types.LimitRefusalCode."
                                  ^ Models.enum_constant limit) ) ),
                         [ returns c ] ))
                   t.limit_refusals
                @ [ C.Return C.Null ]);
          } )
  in
  let vocabulary ?(more = []) (v : Error_codes.Table.vocabulary) =
    static_class ~modifiers:[ C.Public; C.Static ] v.go_name (codes v @ more)
  in
  Result.ok
  @@ file ~nullable:true ~namespace:"Xynolog.Errors"
       ~from_:("protocol/specs/src/" ^ Error_codes.Table.file)
       (generated ^ "ErrorCodes.g.cs")
       ([
          vocabulary t.bus;
          vocabulary ~more:[ transport_of; of_limit_refusal ] t.transport;
        ]
       @ List.map (fun v -> vocabulary v) t.others
       @ [
           vocabulary ~more:(control_answers t) t.control;
           static_class ~modifiers:[ C.Public; C.Static ] "ControlRpcCode"
             (List.map
                (fun (r : Tables.Control_rpc_codes.codes_item) ->
                  C.Documented
                    ( r.docs,
                      C.Field
                        {
                          modifiers = [ Public; Const ];
                          type_ = T "int";
                          name = Error_codes.Table.rpc_pascal r;
                          value = Some (Int r.number);
                        } ))
                t.rpc_codes);
           code_vocabularies t;
         ]
       @ List.concat several)

(* The timing a client keeps (client/timing.json), a constant an entry no
   caller sets, named as the entry is; a budget is the model of
   client/RetryBudget.json. *)
let timing_name (e : Timing.Table.entry) = String.capitalize_ascii e.name

let timing_value (e : Timing.Table.entry) =
  match e.value with
  | Timing.Table.Duration n | Timing.Table.Count n -> C.Int n
  | Timing.Table.Budget { attempts; initial_delay_ms; max_delay_ms } ->
      New
        {
          type_ = None;
          args = Some [];
          init =
            Some
              (Members
                 (List.map
                    (fun (member, n) ->
                      (Models.field_name "RetryBudget" member, C.Int n))
                    [
                      ("attempts", attempts);
                      ("initialDelayMs", initial_delay_ms);
                      ("maxDelayMs", max_delay_ms);
                    ]));
        }

let timings (entries : Timing.Table.t) =
  let member (e : Timing.Table.entry) =
    let name = timing_name e in
    match e.value with
    | Timing.Table.Duration n | Timing.Table.Count n ->
        constant "int" name (C.Int n)
    | Timing.Table.Budget _ ->
        C.Property
          {
            attributes = [];
            modifiers = [ Internal; Static ];
            type_ = T (Models.types ^ "RetryBudget");
            name;
            accessors = [ Get ];
            value = Some (timing_value e);
          }
  in
  file ~namespace:"Xynolog.Protocol"
    ~from_:("protocol/specs/src/" ^ Timing.Table.file)
    (generated ^ "Timings.g.cs")
    [ static_class "Timings" (List.map member (Timing.Table.fixed entries)) ]

(* The records of what a caller may set of a client's timing, a property an
   entry, whose initial value is the table's value. *)
let timing_records (entries : Timing.Table.t) =
  let member (e : Timing.Table.entry) =
    let name = timing_name e in
    let type_ =
      match e.value with
      | Timing.Table.Duration _ | Timing.Table.Count _ -> "int"
      | Timing.Table.Budget _ -> Models.types ^ "RetryBudget"
    in
    C.Documented
      ( e.docs,
        C.Property
          {
            attributes = [];
            modifiers = [ Public ];
            type_ = T type_;
            name;
            accessors = [ Get; Init ];
            value = Some (timing_value e);
          } )
  in
  let record record =
    C.Type
      {
        attributes = [];
        modifiers = [ Public; Sealed ];
        kind = Record;
        name = Timing.Table.record_name record;
        generics = [];
        params = None;
        base = None;
        body =
          Some (Packed, List.map member (Timing.Table.members record entries));
      }
  in
  file ~namespace:"Xynolog"
    ~from_:("protocol/specs/src/" ^ Timing.Table.file)
    (generated ^ "TimingRecords.g.cs")
    (List.map record Timing.Table.records)

(* The models of every schema the C# SDK types. *)
let models (spec : Spec.t) =
  let* kinds = Identifiers.Table.derive spec in
  let* roots = roots spec in
  let* bus = Bus.Registry.of_spec spec in
  let made = Bus.Csharp.made bus.channels in
  let* models =
    Result.map_error refused
      (let bundle = Definitions.bundle spec in
       let sign_in = Definitions.sign_in spec in
       let made =
         List.map
           (fun (name, schema) ->
             (name, Normalize.several_types_throughout schema))
           made
       in
       match
         ( Typing.of_spec spec ~tables:(Roots.carried_tables spec),
           Typing.make
             {
               Definitions.names = bundle.definitions.names @ List.map fst made;
               schema =
                 (fun name ->
                   match List.assoc_opt name made with
                   | Some validated ->
                       bundle.view ~at:None (Normalize.shape_only validated)
                   | None -> bundle.definitions.schema name);
             }
             ~roots:(List.map fst made)
             ~identifiers:
               (List.map (fun (k : Identifiers.Table.kind) -> k.name) kinds)
             ~value_docs:(Definitions.value_docs spec),
           Typing.make
             (Definitions.alone ~ids:spec.ids ~name:"SignIn" sign_in)
             ~roots:[ "SignIn" ] ~identifiers:[] ~value_docs:[] )
       with
       | typing, payloads, signed_in ->
           Models.make ~ids:spec.ids
             ~typings:[ typing; signed_in; payloads ]
             ~roots ~made
       | exception Definitions.Refused message -> Error message)
  in
  Ok models

(* The properties of the record modelled of [name]: each one's name and
   type, as the model declares it, and what it is. *)
let properties (spec : Spec.t) name =
  match models spec with
  | Error errors ->
      Definitions.refuse "%s"
        (String.concat "; " (List.map Decode.error_to_string errors))
  | Ok models -> (
      let rec property = function
        | C.Property { name; type_; _ } -> Some (name, type_, None)
        | C.Documented (doc, member) ->
            Option.map (fun (n, t, _) -> (n, t, Some doc)) (property member)
        | _ -> None
      in
      match
        List.find_map
          (function
            | C.Type { name = n; body = Some (_, members); _ } when n = name ->
                Some (List.filter_map property members)
            | _ -> None)
          (Option.value ~default:[] (List.assoc_opt name models.models))
      with
      | Some properties -> properties
      | None -> Definitions.refuse "%s: the C# SDK models no record of it" name)

let files ~root:_ (protocol : Protocol.t) =
  let spec = protocol.spec in
  let* models = models spec in
  let* derivation = Required.derive spec in
  let* () =
    match Required.unheld ~file:types models.holders derivation.shapes with
    | [] -> Ok ()
    | refusals -> Error refusals
  in
  let* codes =
    Error_codes.Table.derive ~rpc_codes:spec.tables.control_rpc_codes
      spec.tables.errors_codes
  in
  let* failures = failure_codes codes models in
  let* error_codes = error_codes codes models in
  let* timing = Timing.Table.derive spec.tables.client_timing in
  let* tables = protocol_tables protocol in
  let* services = Services.file protocol in
  let* control = Control.file models spec in
  Ok
    (List.map model_file models.models
    @ [
        failures;
        error_codes;
        timings timing;
        timing_records timing;
        tables;
        client_tables protocol;
        services;
        control;
      ])
