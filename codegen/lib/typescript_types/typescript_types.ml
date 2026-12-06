(* The TypeScript SDK's protocol types (typescript/core/src/types.ts): every
   component schema of the gateway's document as a member of
   [components['schemas']], and every record Protocol states in its tables
   ([Table_records]), with every other schema only they reach, as a member of
   [records], but a client type that is never JSON, which is a type of its
   own; every table the SDK carries as a value, with what only it reaches,
   as a member of [tables]; each written as the schema states it,
   each type of its own written in place an alias of the name [Typing] gives
   it, and each kind of id branded, so that a property of one kind is of no
   other. *)

module T = Typescript_syntax

let path = "typescript/core/src/types.ts"
let unknown = T.T_name "unknown"

(* A description as a doc comment: its paragraphs, each a run of words. *)
let about description =
  match description with
  | None -> []
  | Some d ->
      let paragraphs =
        List.filter_map
          (fun p ->
            match String.trim p with "" -> None | p -> Some (Text.Words p))
          (Text.split ~sub:"\n\n" d)
      in
      [ T.Doc_prose paragraphs ]

let key name = if T.identifier name then T.Ident name else T.Quoted name

(* [t] where it is an operand of [&] or of [[]], parenthesized when it is
   itself one of [|] or [&]. *)
let operand (t : T.type_) =
  match t with T_union _ | T_intersection _ -> T.T_paren t | _ -> t

let union ts =
  let flat = List.concat_map (function T.T_union ts -> ts | t -> [ t ]) ts in
  let null = T.T_name "null" in
  match
    List.filter (fun t -> t <> null) flat @ List.filter (( = ) null) flat
  with
  | [ only ] -> only
  | ts -> T_union ts

let intersection = function
  | [ only ] -> only
  | ts -> T.T_intersection (List.map operand ts)

let literal (l : Schema.literal) : T.type_ =
  match l with
  | String_literal v -> T_str v
  | Int_literal n -> T_int n
  | Bool_literal b -> T_bool b

(* What a type refers to by name, among [typing]'s declarations: each schema
   by the type [named] gives it, and each type written in place that [Typing]
   names by an alias of that name, [aliases] of each in the order they are
   met. *)
type names = {
  typing : Typing.t;
  named : string -> T.type_;
  aliases : (string, T.decl) Hashtbl.t;
  mutable met : string list;
}

let names ~typing named =
  { typing; named; aliases = Hashtbl.create 64; met = [] }

(* The aliases [names] has met, in the order it met them. *)
let aliases names =
  List.rev_map (fun name -> Hashtbl.find names.aliases name) names.met

(* Whether a type written in place is a type of its own: an object of
   members, an [allOf], a union, or an enumeration of several values. One
   value is its literal, and any other object its form. *)
let aliased (i : Typing.inline) =
  match (i.form, i.composition) with
  | _, Some _ | (Record _ | Union _ | Enum { values = _ :: _ :: _; _ }), None ->
      true
  | _ -> false

(* [name] of [parameters], each passed as itself. *)
let generic name (parameters : Typing.parameter list) : T.type_ =
  match parameters with
  | [] -> T_name name
  | ps ->
      T_generic
        (name, List.map (fun (p : Typing.parameter) -> T.T_name p.name) ps)

(* A type's TypeScript type, each schema it names and each type of its own in
   place by its name in [names], any other written in place as the schema
   states it: the SDK's own error an [Error], what the SDK's caches hold of
   whatever a fetch threw, a read-once stream a [ReadableStream] of bytes,
   and a source of bytes one the host holds or one the SDK opens
   ([source]). *)
let rec type_of ~(names : names) (ty : Typing.ty) : T.type_ =
  match ty with
  | Typing.Named name -> names.named name
  | Parameter p -> T_name p.name
  | Sdk_error -> T_name "Error"
  | Stream -> T_generic ("ReadableStream", [ T_name "Uint8Array" ])
  | Source { held } -> source ~names ~held
  | Null -> T_name "null"
  | Any -> unknown
  | Nothing -> T_name "never"
  | Nullable ty -> union [ type_of ~names ty; T_name "null" ]
  | Scalar (Text { binary = true; _ }) -> T_name "Uint8Array"
  | Scalar (Text _) -> T_name "string"
  | Scalar (Code vocabularies) ->
      union
        (List.map (fun v -> T.T_name (fst (Code_names.named v))) vocabularies)
  | Scalar (Integer _ | Number) -> T_name "number"
  | Scalar Boolean -> T_name "boolean"
  | List items -> T_array (operand (type_of ~names items))
  | Inline i when aliased i ->
      if not (Hashtbl.mem names.aliases i.name) then (
        names.met <- i.name :: names.met;
        Hashtbl.replace names.aliases i.name
          (T.type_alias i.name ~about:(about i.description)
             ~params:(type_params ~names i.parameters)
             (form_of ~names i.form i.composition)));
      generic i.name i.parameters
  | Inline i -> form_of ~names i.form i.composition

(* A source of bytes: produced, which the SDK opens, as a stream of the
   bytes, and reads; and, where its schema says the host may hold it, a
   [Blob] (a [File] among them) the host holds, which a browser's network
   stack sends itself, the one body [XMLHttpRequest] sends with its progress,
   uncopied. *)
and source ~names ~held : T.type_ =
  let produced : T.type_ =
    T_object
      ( Rows,
        [
          T.member (Ident "open")
            (T_function ([], type_of ~names Stream))
            ~about:
              [
                Doc
                  "Opens the bytes afresh, at the first byte: whoever calls it \
                   releases what it returns.";
              ];
          T.member (Ident "length") (T_name "number") ~optional:true
            ~about:
              [
                Doc
                  "How many bytes an opening reads: absent where that is not \
                   known.";
              ];
        ] )
  in
  if held then
    T_cases
      [
        T.case
          ~about:
            [
              Doc
                "Bytes the host holds. A browser's network stack reads them as \
                 it sends them; elsewhere the SDK reads them. Their length is \
                 their size.";
            ]
          (T_name "Blob");
        T.case
          ~about:
            [
              Doc
                "Bytes the SDK opens and reads, from the first byte, each time \
                 they are sent.";
            ]
          produced;
      ]
  else produced

(* Type parameters, each bounded by the type its schema says a value of it
   always is. *)
and type_params ~names (parameters : Typing.parameter list) =
  List.map
    (fun (p : Typing.parameter) ->
      { T.param = p.name; bound = Option.map names.named p.bound })
    parameters

(* A declaration's or an inline's type: an [allOf] as its parts and what it
   states beside them, each held to the values it states, as a union's tag
   is held to a value of its vocabulary; anything else as its form. *)
and form_of ~names (form : Typing.form)
    (composition : Typing.composition option) : T.type_ =
  match composition with
  | Some { parts; beside } ->
      let own =
        (match beside.members with
          | [] -> []
          | members -> [ object_of ~names members beside.rest ])
        @
        match beside.values with
        | None -> []
        | Some values -> [ union (List.map literal values) ]
      in
      intersection (List.map (type_of ~names) parts @ own)
  | None -> (
      match form with
      | Record { members; rest } -> object_of ~names members rest
      | Empty { rest; _ } -> object_of ~names [] rest
      | Map { key = Some key; value } ->
          let record =
            T.T_generic ("Record", [ type_of ~names key; type_of ~names value ])
          in
          (* A map holds members of some of an enumeration's values, not of
             each. *)
          if Typing.enumerated names.typing key then
            T_generic ("Partial", [ record ])
          else record
      | Map { key = None; value } -> object_of ~names [] (Of value)
      | Enum { values; docs = Some docs; _ } ->
          T_cases
            (List.map2
               (fun value docs ->
                 T.case ~about:[ Doc_prose [ Text.Words docs ] ] (literal value))
               values docs)
      | Enum { values; docs = None; _ } -> union (List.map literal values)
      | Alias ty -> type_of ~names ty
      | Union { branches; _ } ->
          union
            (List.map (fun (b : Typing.branch) -> type_of ~names b.ty) branches)
      | Identifier _ | Json -> unknown)

(* An object's members, and what it holds beside them: an open object holds
   any member, and one whose [additionalProperties] is a schema holds members
   of it. An object that states neither holds no member beside its own
   ([Deviations], TypeScript's unstated object). *)
and object_of ~names (members : Typing.member list) (rest : Typing.rest) :
    T.type_ =
  let members =
    List.map
      (fun (m : Typing.member) ->
        T.member (key m.wire) (type_of ~names m.ty) ~about:(about m.description)
          ~optional:(not m.required))
      members
  in
  let beside =
    match rest with
    | Unstated | Closed -> []
    | Open -> [ T.T_index_signature unknown ]
    | Of ty -> [ T.T_index_signature (type_of ~names ty) ]
  in
  match (members, beside) with
  | [], [] -> T_generic ("Record", [ T_name "string"; T_name "never" ])
  | [], [ signature ] -> signature
  | members, beside -> intersection (T_object (Rows, members) :: beside)

(* A type of its own: [held], branded [name]. *)
let branded name held =
  T.T_intersection
    [
      operand held;
      T_object
        (Inline, [ T.member ~readonly:true (Ident "__brand") (T_str name) ]);
    ]

(* A declaration's type: a kind of id branded text, one that holds a value
   of another type ([Typing.holds_another]) that value branded, any other
   as its form. *)
let declared ~typing ~names (d : Typing.declaration) =
  match d.form with
  | Identifier _ -> branded d.name (T_name "string")
  | form when Typing.holds_another typing d.name ->
      branded d.name (form_of ~names form d.composition)
  | form -> form_of ~names form d.composition

(* [records[name]]: the type of a record Protocol states in a table, or of a
   schema only such records reach. *)
let record name = T.T_index (T_name "records", T_str name)

(* [tables[name]]: the type of a table the SDK carries as a value, or of a
   schema only such tables reach. *)
let table name = T.T_index (T_name "tables", T_str name)
let held_kinds_path = "typescript/core/src/held-kinds.ts"

(* The types that hold a value of another ([Typing.holds_another]), each as
   types.ts names it ([named]) and the one constructor, of the type's own
   name, that makes it of the value it holds, unchecked, as every SDK makes
   one: a value is held to its schema where it is read. What they share is the SDK's own
   (typescript/core/src/held-kind.ts). *)
let held_kinds_text ~typing named =
  let names = names ~typing named in
  let kind name =
    let d = typing.find name in
    let held = form_of ~names d.form d.composition in
    [
      T.type_alias name ~about:(about d.description) (named name);
      T.const name
        ~about:
          [
            Doc
              (Printf.sprintf
                 "`value` held as the type `%s`, unchecked: a value is held to \
                  its schema where it is read."
                 name);
          ]
        (Call (Instantiate (Name "heldKind", [ T_name name; held ]), []));
    ]
  in
  let held =
    List.filter
      (Typing.holds_another typing)
      (List.sort String.compare typing.names)
  in
  let body = List.concat_map kind held in
  if names.met <> [] then
    Definitions.refuse
      "a type that holds a value of another holds one written in place (%s)"
      (String.concat ", " names.met);
  let written = T.text { banner = []; body } in
  let read root =
    let needle = root ^ "[" in
    let n = String.length needle and w = String.length written in
    let rec at i =
      i + n <= w && (String.sub written i n = needle || at (i + 1))
    in
    at 0
  in
  T.text
    {
      banner =
        Banner.lines
          ~from_:
            "the schemas of protocol/specs/src that hold a value of another \
             schema"
          __FILE__;
      body =
        T.Adjacent
          [
            T.import ~type_only:true
              (List.filter read [ "components"; "records"; "tables" ])
              "./types";
            T.import [ "heldKind" ] "./held-kind";
          ]
        :: body;
    }

(* What types.ts declares, by where it declares it: the component schemas;
   the records and what only they reach, the generic among them apart; the
   types that are never JSON; and the schemas of the tables the SDK carries
   as values ([Roots.carried_tables]), each table's schema a record named as
   its file is ([Places.schema_of]). *)
type declarations = {
  typing : Typing.t;
  components : string list;
  stated_records : string list;
  records : string list;
  generics : string list;
  unwritten : string list;
  table_names : string list;
}

let declarations (spec : Spec.t) =
  let tables = Roots.carried_tables spec in
  let typing = Typing.of_spec spec ~tables in
  let components = typing.gateway in
  let records =
    List.filter
      (fun name -> not (List.mem name components))
      (Typing.reached typing.find
         (List.map (fun (_, name, _) -> name) (Definitions.records spec)
         @ Definitions.client_types spec))
  in
  let table_names =
    List.filter
      (fun name -> not (List.mem name components || List.mem name records))
      (Typing.reached typing.find
         (List.map
            (fun table -> Definitions.stem (Places.schema_of table))
            tables))
  in
  (* A type that is never JSON is no record: the required table holds each
     record's rules, and such a type has none. It is a type of its own. *)
  let unwritten, stated_records =
    List.partition
      (fun name -> not (Typing.has_wire_form typing (Named name)))
      records
  in
  let generic name = (typing.find name).parameters <> [] in
  let generics, records = List.partition generic stated_records in
  {
    typing;
    components;
    stated_records;
    records;
    generics;
    unwritten;
    table_names;
  }

(* How types.ts and every module that imports it name a schema: a record by
   [records], a type that is never JSON by its own name, a table's schema by
   [tables], and any other as a component. *)
let naming { typing; records; generics; unwritten; table_names; _ } =
  let generic name = (typing.find name).parameters <> [] in
  let named name =
    if List.mem name generics || (List.mem name unwritten && generic name) then
      Definitions.refuse "%s is generic, and named with no type arguments" name
    else if List.mem name records then record name
    else if List.mem name unwritten then T.T_name name
    else if List.mem name table_names then table name
    else T.schema name
  in
  names ~typing named

(* types.ts as written, with the names it met writing it: every alias of a
   type written in place that it declares is among them. *)
let written (spec : Spec.t) =
  let ({
         typing;
         components;
         stated_records;
         records;
         generics;
         unwritten;
         table_names;
         _;
       } as declarations) =
    declarations spec
  in
  let names = naming declarations in
  let named = names.named in
  let declare name =
    let d = typing.find name in
    T.type_alias name ~about:(about d.description)
      ~params:(type_params ~names d.parameters)
      (declared ~typing ~names d)
  in
  let declarations = List.map declare (generics @ unwritten) in
  let schema name =
    let d = typing.find name in
    T.member (key name) (declared ~typing ~names d) ~about:(about d.description)
  in
  (* A generic record is held as a value of any type where its parameters
     stand, each at its bound where it has one, so its name is among the
     records'. *)
  let record_member name =
    let d = typing.find name in
    match d.parameters with
    | [] -> schema name
    | parameters ->
        T.member (key name)
          (T_generic
             ( name,
               List.map
                 (fun (p : Typing.parameter) ->
                   Option.fold ~none:unknown ~some:named p.bound)
                 parameters ))
          ~about:(about d.description)
  in
  (* Each component schema and each record that takes no type arguments by
     its name, but one that holds a value of another, which held-kinds.ts
     names beside its constructor. *)
  let by_name named_as names =
    List.filter_map
      (fun name ->
        if Typing.holds_another typing name then None
        else
          Some
            (T.type_alias name
               ~about:(about (typing.find name).description)
               (named_as name)))
      names
  in
  let named_schemas = by_name T.schema components @ by_name record records in
  let interfaces =
    [
      T.Interface
        {
          about = [];
          export = true;
          name = "components";
          members =
            [
              T.member (Ident "schemas")
                (T_object (Rows, List.map schema components));
            ];
        };
      T.Interface
        {
          about =
            [
              Doc_prose
                [
                  Text.Words
                    "The records Protocol states in its tables and the client \
                     types that are JSON, which no wire message carries, and \
                     what only they reach.";
                ];
            ];
          export = true;
          name = "records";
          members = List.map record_member stated_records;
        };
      T.Interface
        {
          about =
            [
              Doc_prose
                [
                  Text.Words
                    "The tables the SDK carries as values, and what only they \
                     reach.";
                ];
            ];
          export = true;
          name = "tables";
          members = List.map schema table_names;
        };
    ]
  in
  ( names,
    {
      T.banner =
        Banner.lines
          ~from_:
            "the component schemas of protocol/specs/src/openapi.json, the \
             records Protocol states in its tables \
             (codegen/lib/table_records.ml), the client types it names, of \
             protocol/specs/src/client/types, the schemas of the tables it \
             carries as values \
             (codegen/lib/typescript_types/table_modules.ml), and \
             protocol/specs/src/identifiers/kinds.json, for the brands"
          __FILE__;
      body =
        (match Typing.codes typing with
          | [] -> []
          | vocabularies ->
              [
                T.import ~type_only:true
                  (List.map (fun v -> fst (Code_names.named v)) vocabularies)
                  "./error-codes";
              ])
        @ interfaces @ named_schemas @ declarations @ aliases names;
    } )

let text spec = T.text (snd (written spec))

(* held-kinds.ts, each type that holds a value of another named as types.ts
   names it. *)
let held_kinds spec =
  let declarations = declarations spec in
  held_kinds_text ~typing:declarations.typing (naming declarations).named

(* The launcher's control API as the TypeScript SDK reads it
   (typescript/core/src/control-methods.ts, from
   protocol/specs/src/control/methods.json): its version, each method with the
   names of its params' and its result's schemas, whether it runs alone and
   the notifications it sends, and each notification with who sends it and
   its params' schema, each with the [$id] of every schema it is read against;
   and the [$id] of the schema a failed request's error data is read against.
   Each schema a component of types.ts. *)
module C = Tables.Control_methods

let control_path = "typescript/core/src/control-methods.ts"

let control_text (spec : Spec.t) =
  let typing = Typing.of_spec spec ~tables:[] in
  let t = spec.tables.control_methods in
  let component id =
    let name = Filename.remove_extension (Filename.basename id) in
    if not (List.mem name typing.gateway) then
      Definitions.refuse
        "control/methods.json names %s, which is no component schema" id;
    name
  in
  let named id = T.Str (component id) in
  let api_version =
    match (typing.find (component t.api_version)).form with
    | Enum { values = [ Schema.String_literal v ]; _ } -> v
    | _ ->
        Definitions.refuse
          "control/methods.json: its apiVersion states no const"
  in
  let inline entries = T.Object { layout = Inline; entries } in
  let schema_name =
    T.T_keyof (T.T_index (T_name "components", T_str "schemas"))
  in
  let indexed table key member =
    T.T_index
      ( T_index (T_name "components", T_str "schemas"),
        T_index (T_index (T_paren (T_typeof table), T_name key), T_str member)
      )
  in
  let over table key =
    [ { T.param = key; bound = Some (T.T_keyof (T_typeof table)) } ]
  in
  let params_schema =
    T.member
      ~about:
        [
          Doc
            "The `$id` of the schema its params are read against: a key of \
             `CONTROL_SCHEMAS`.";
        ]
      ~readonly:true (Ident "paramsSchema") (T_name "string")
  in
  T.text
    {
      banner =
        Banner.lines ~from_:"protocol/specs/src/control/methods.json" __FILE__;
      body =
        [
          T.import ~type_only:true [ "components" ] "./types";
          T.const "CONTROL_API_VERSION" ~as_const:true
            ~about:[ Doc "The version of the control API these tables state." ]
            (T.Str api_version);
          T.const "CONTROL_NOTIFICATIONS" ~as_const:true
            ~about:
              [
                Doc
                  "Each notification of the control API: who sends it, and the \
                   schema of its params and the `$id` it is read against.";
              ]
            ~satisfies:
              (T_index_signature
                 (T_object
                    ( Rows,
                      [
                        T.member ~readonly:true (Ident "from")
                          (T.schema "ControlSender");
                        T.member ~readonly:true (Ident "params") schema_name;
                        params_schema;
                      ] )))
            (T.rows
               (List.map
                  (fun (n : C.notifications_item) ->
                    T.entry
                      ~about:[ Doc_prose [ Text.Words n.docs ] ]
                      (Quoted n.name)
                      (inline
                         [
                           T.entry (Ident "from")
                             (T.Str (C.control_sender_value n.from));
                           T.entry (Ident "params") (named n.params);
                           T.entry (Ident "paramsSchema") (T.Str n.params);
                         ]))
                  t.notifications));
          T.type_alias "ControlNotification"
            ~about:[ Doc "A notification of the control API, by its name." ]
            (T_keyof (T_typeof "CONTROL_NOTIFICATIONS"));
          T.const "CONTROL_METHODS" ~as_const:true
            ~about:
              [
                Doc
                  "Each method of the control API: the schemas of its params \
                   and its result and the `$id` each is read against, whether \
                   it runs alone, and the notifications it sends while it \
                   runs.";
              ]
            ~satisfies:
              (T_index_signature
                 (T_object
                    ( Rows,
                      [
                        T.member ~readonly:true (Ident "params") schema_name;
                        T.member ~readonly:true (Ident "result") schema_name;
                        params_schema;
                        T.member
                          ~about:
                            [
                              Doc
                                "The `$id` of the schema its result is read \
                                 against.";
                            ]
                          ~readonly:true (Ident "resultSchema")
                          (T_name "string");
                        T.member ~readonly:true (Ident "exclusive")
                          (T_name "boolean");
                        T.member ~readonly:true (Ident "sends")
                          (T_readonly (T_array (T_name "ControlNotification")));
                      ] )))
            (T.rows
               (List.map
                  (fun (m : C.methods_item) ->
                    T.entry
                      ~about:[ Doc_prose [ Text.Words m.docs ] ]
                      (Quoted m.name)
                      (inline
                         [
                           T.entry (Ident "params") (named m.params);
                           T.entry (Ident "result") (named m.result);
                           T.entry (Ident "paramsSchema") (T.Str m.params);
                           T.entry (Ident "resultSchema") (T.Str m.result);
                           T.entry (Ident "exclusive") (T.Bool m.exclusive);
                           T.entry (Ident "sends") (T.strings m.sends);
                         ]))
                  t.methods));
          T.type_alias "ControlMethod"
            ~about:[ Doc "A method of the control API, by its name." ]
            (T_keyof (T_typeof "CONTROL_METHODS"));
          T.type_alias "ControlParams"
            ~params:(over "CONTROL_METHODS" "M")
            ~about:[ Doc "What a method of the control API is asked with." ]
            (indexed "CONTROL_METHODS" "M" "params");
          T.type_alias "ControlResult"
            ~params:(over "CONTROL_METHODS" "M")
            ~about:[ Doc "What a method of the control API answers." ]
            (indexed "CONTROL_METHODS" "M" "result");
          T.type_alias "ControlNotificationParams"
            ~params:(over "CONTROL_NOTIFICATIONS" "N")
            ~about:[ Doc "What a notification of the control API carries." ]
            (indexed "CONTROL_NOTIFICATIONS" "N" "params");
          T.const "CONTROL_ERROR_DATA_SCHEMA" ~as_const:true
            ~about:
              [
                Doc
                  "The `$id` of the schema a failed request's error data is \
                   read against.";
              ]
            (T.Str t.error_data);
        ];
    }

let files ~root:_ (protocol : Protocol.t) =
  let spec = protocol.spec in
  match (text spec, held_kinds spec, control_text spec) with
  | text, held_kinds, control ->
      Result.map
        (fun tables ->
          { Output.path; text }
          :: { Output.path = held_kinds_path; text = held_kinds }
          :: { Output.path = control_path; text = control }
          :: tables)
        (Table_modules.files protocol)
  | exception Definitions.Refused message ->
      Error [ { Decode.file = "openapi.json"; pointer = ""; message } ]
