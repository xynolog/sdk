(* The Haskell SDK's models: a type, and its FromJSON and ToJSON, for every
   schema the SDK reads or writes, each in the module of its strongly
   connected component of references, so a module imports only those it
   needs and none imports back. What each schema and member is, is its
   declaration in [Typing], made of the SDK's definitions; a value of a
   schema the Required table holds is held to the table as it is read.

   Haskell's own choices are this writer's rules, and where they are not
   [Typing]'s they are [Deviations]. A type is named as [Typing] names it,
   a union's constructor as the union and its member's variant, a field as
   its record and its member, and an enumeration's constructor as the
   enumeration and its value. A string, integer, number and boolean are
   Text, Integer, Scientific and Bool. Words are a type of constructors, with
   a function that gives each its word, branches a type of one constructor
   each, a generic union its tag tells apart a constructor of each member's
   other members, an object, or a map whose schema states more than a map
   can carry,
   a record, and anything else a newtype of what it holds, so a value of it
   is held to its own schema; an identifier's newtype is opaque, made only
   by its module's mk. A member the object needn't state is a Maybe, and an
   object open to other members keeps them. A read-once stream is
   streaming's [Stream (Of ByteString) IO ()], and a schema of one an alias
   of it. A source of bytes is a record of its length, when it is known, and
   what opens it afresh, http-client's [GivesPopper ()]; one the host may
   hold is either those fields, [Produced], or a file's path, [Held], and
   its module has no field selectors, which would be partial
   ([Haskell_syntax.partial_selectors]). A type
   of no wire form ([Typing.has_wire_form]) has no FromJSON or ToJSON,
   derives nothing a stream has not, and is no schema the SDK holds a value
   to. *)

module H = Haskell_syntax
module T = Typing

let ( let* ) = Result.bind

module Names = Set.Make (String)
module Named = Map.Make (String)

let lower = String.uncapitalize_ascii

(* An enumeration's constructor for [value]: the enumeration's name and the
   value's ([Naming.variant]). *)
let constructor enumeration : Schema.literal -> string = function
  | String_literal text -> enumeration ^ Naming.variant text
  | Int_literal n -> enumeration ^ Naming.variant (string_of_int n)
  | Bool_literal b -> enumeration ^ if b then "True" else "False"

(* A number as Haskell's Scientific shows it: a whole number below ten
   million with ".0" after it, and a larger one, up to 2^53, by its first
   digit, ".", its other digits but the zeros that end them (or "0"), "e"
   and its exponent. *)
let scientific n =
  if Float.is_integer n && Float.abs n < 1e7 then Printf.sprintf "%.0f.0" n
  else if Float.is_integer n && Float.abs n <= 9007199254740992. then (
    let digits = Printf.sprintf "%.0f" (Float.abs n) in
    let last = ref (String.length digits - 1) in
    while !last > 0 && digits.[!last] = '0' do
      decr last
    done;
    let rest = String.sub digits 1 !last in
    Printf.sprintf "%s%c.%se%d"
      (if n < 0. then "-" else "")
      digits.[0]
      (if rest = "" then "0" else rest)
      (String.length digits - 1))
  else invalid_arg (Printf.sprintf "Models: no rule shows the number %g" n)

let literal_value : Schema.literal -> H.expr = function
  | String_literal text -> Apply (Name "String", [ Str text ])
  | Int_literal n ->
      Apply
        ( Name "Number",
          [ Apply (Name "read", [ Str (scientific (Float.of_int n)) ]) ] )
  | Bool_literal b ->
      Apply (Name "Bool", [ Name (if b then "True" else "False") ])

type declaration = { owner : string; decls : H.decl list }

(* A union member's signature, and the schema of the Required table a text
   it admits is of where it states a pattern: the member's own. No SDK reads
   a pattern but as the table states it. *)
type signed = { signature : T.signature; shape : string option }

type state = {
  mutable definitions : Schema.t Named.t;
  mutable declarations : declaration option Named.t;
      (** [None] while the declaration is being made. *)
  mutable owner : string;
  mutable dependencies : Names.t Named.t;
  ids : Decode.ids;  (** Each schema's [$id]: what a reference names. *)
  sources : (string * Schema.t) list;
      (** Every schema file of Protocol, which a reference to a place within one
          names. *)
  identifiers : Names.t;
  keys : Names.t;  (** The types a map's members are named by. *)
  held : Names.t;
      (** The schemas the Required table holds a value to, by their names. *)
  mutable holders : Names.t;
      (** The newtypes that hold a value of another type
          ([Typing.holds_another]). *)
  mutable enumerations : (string * Schema.literal list) list;
      (** Every enumeration declared, and its values. *)
  mutable union_members : Names.t;
      (** The types written in place as a union's members. *)
  mutable unions : (string * (string * signed list) list) list;
      (** Every union declared, and each member's variant and signatures. *)
  typing : T.t;
}

let find state name =
  match Named.find_opt name state.definitions with
  | Some s -> Ok s
  | None -> Error ("unknown schema reference: " ^ name)

(* The schema a reference to a place within a file names: the place in the
   definition of its file, or in the file itself where no definition is
   named as it is; any other schema as it is. *)
let rec placed state = function
  | Schema.Schema { ref_ = Some r; _ } as s when r.pointer <> "" -> (
      let file, pointer = Decode.resolve state.ids r in
      let whole =
        match find state (Definitions.stem file) with
        | Ok whole -> Some whole
        | Error _ ->
            Option.map Normalize.shape_only (List.assoc_opt file state.sources)
      in
      match Option.bind whole (fun whole -> Pointer.schema whole pointer) with
      | Some place -> placed state place
      | None -> s)
  | s -> s

let normalize state schema =
  Normalize.normalize state.ids
    ~find:(fun r -> find state (Definitions.referenced r))
    (placed state schema)

let checked name = H.Apply (Name "checked", [ Str name ])

let stream =
  H.T_apply
    ( "Stream",
      [ T_apply ("Of", [ T_name "ByteString" ]); T_name "IO"; T_tuple [] ] )

(* [decls] of a type of no wire form: no instance, and no derived class but
   Functor, which asks nothing of what its members hold, and Show where
   [shown], where every member can be shown. *)
let unwired ~shown =
  let kept = List.filter (fun c -> c = "Functor" || (shown && c = "Show")) in
  List.filter_map (function
    | H.Instance _ -> None
    | H.Data d -> Some (H.Data { d with deriving = kept d.deriving })
    | H.Record r -> Some (H.Record { r with deriving = kept r.deriving })
    | H.Newtype n -> Some (H.Newtype { n with deriving = kept n.deriving })
    | decl -> Some decl)

(* [name] of its type variables [params]. *)
let applied name = function
  | [] -> H.T_name name
  | params -> H.T_apply (name, List.map (fun p -> H.T_name p) params)

(* A FromJSON of [name] that reads with [body]: a value of a schema the
   Required table holds, [held], held to it first, as Codec's [checked]
   holds it; any other's, as every SDK reads it, only decoded. *)
let instance_from ~held ?(params = []) name body =
  H.instance
    ~context:(List.map (fun p -> ("FromJSON", p)) params)
    "FromJSON" (applied name params)
    [
      H.method_ "parseJSON"
        (if Names.mem name held then Dollar (checked name, body) else body);
    ]

let to_json ?(params = []) clauses name =
  H.instance
    ~context:(List.map (fun p -> ("ToJSON", p)) params)
    "ToJSON" (applied name params)
    (List.map (fun c -> ("toJSON", c)) clauses)

(* A record's member of type [t] under [key]: the type the record holds it
   as, how its parser reads it from the object it names [row], and how its
   encoder writes [held], its value. A member that may be absent is a Maybe,
   and one that is required its own type, or a Maybe if it may be null. *)
let member ~row ~key ~held ~nullable ~mandatory t =
  if mandatory then
    ( (if nullable then H.T_apply ("Maybe", [ t ]) else t),
      H.Infix (Name row, [ (".:", Str key) ]),
      H.List [ Tuple [ Str key; Apply (Name "toJSON", [ held ]) ] ] )
  else
    ( H.T_apply ("Maybe", [ t ]),
      H.Apply (Name "optional", [ Name row; Str key ]),
      H.Apply (Name "optionalPair", [ Str key; held ]) )

(* That the module of what is being declared refers to [component]'s. *)
let depend state component =
  state.dependencies <-
    Named.update state.owner
      (fun found ->
        Some (Names.add component (Option.value found ~default:Names.empty)))
      state.dependencies

(* The function that gives each value of the enumeration [name] its word. *)
let words_of name = lower name ^ "Text"

(* The words of an enumeration of [values] that is one of words, and so has
   [words_of]. *)
let words values =
  let words =
    List.filter_map
      (fun (v : Schema.literal) ->
        match v with
        | String_literal text -> Some text
        | Int_literal _ | Bool_literal _ -> None)
      values
  in
  if List.length words = List.length values then Some words else None

(* An enumeration, each constructor with what it means where a table says
   ([docs]), ordered and read and written as a map's keys where it is a map's
   [key]. *)
let enumeration ~held name values ~docs ~key =
  let members =
    List.map
      (fun (v : Schema.literal) -> (constructor name v, literal_value v))
      values
  in
  let constructors = List.map fst members in
  if
    List.length (List.sort_uniq String.compare constructors)
    <> List.length constructors
  then Error "enum name collision"
  else if key && words values = None then
    Error (name ^ ": a map's keys, and not words")
  else
    let chain =
      List.fold_right
        (fun (constructor, value) rest ->
          H.If
            ( Infix (Name "value", [ ("==", value) ]),
              Apply (Name "pure", [ Name constructor ]),
              rest ))
        members
        (H.Apply (Name "fail", [ Str "unknown enumeration member" ]))
    in
    let text =
      match words values with
      | None -> []
      | Some words ->
          [
            H.Value
              {
                about = [];
                name = words_of name;
                type_ = T_fun (T_name name, T_name "Text");
                clauses =
                  List.map2
                    (fun constructor word ->
                      {
                        H.patterns = [ Constructor (constructor, []) ];
                        body = Str word;
                      })
                    constructors words;
              };
          ]
    in
    let keyed =
      if key then
        [
          H.instance "FromJSONKey" (T_name name)
            [
              H.method_ "fromJSONKey"
                (Apply
                   ( Name "FromJSONKeyTextParser",
                     [ Compose (Name "parseJSON", Name "String") ] ));
            ];
          H.instance "ToJSONKey" (T_name name)
            [
              H.method_ "toJSONKey"
                (Apply (Name "toJSONKeyText", [ Name (words_of name) ]));
            ];
        ]
      else []
    in
    Ok
      ([
         H.data name
           ~deriving:(if key then [ "Eq"; "Ord"; "Show" ] else [ "Eq"; "Show" ])
           (List.mapi
              (fun i c ->
                H.constructor c
                  ~about:
                    (Option.fold ~none:[]
                       ~some:(fun docs -> [ List.nth docs i ])
                       docs))
              constructors);
         instance_from ~held name (Lambda ("value", chain));
         to_json
           (List.map
              (fun (constructor, value) ->
                { H.patterns = [ Constructor (constructor, []) ]; body = value })
              members)
           name;
       ]
      @ text @ keyed)

(* A value's kind, as [Xynolog.Internal.Codec.Kind] names it. *)
let kind : T.kind -> string = function
  | Text_kind -> "TextKind"
  | Integer_kind -> "IntegerKind"
  | Number_kind -> "NumberKind"
  | Boolean_kind -> "BooleanKind"
  | List_kind -> "ListKind"
  | Object_kind -> "ObjectKind"
  | Null_kind -> "NullKind"
  | Any_kind -> "AnyKind"

(* The signatures of [union]'s member [b], each [signed]; a pattern of a
   member that is no schema the table holds, [held], is refused. *)
let signed held union (b : T.branch) =
  List.fold_right
    (fun (s : T.signature) found ->
      let* found = found in
      match (s.pattern, b.ty) with
      | None, _ -> Ok ({ signature = s; shape = None } :: found)
      | Some _, Named name when Names.mem name held ->
          Ok ({ signature = s; shape = Some name } :: found)
      | Some pattern, _ ->
          Error
            (Printf.sprintf
               "%s: its member %s states the pattern %s, of no schema the \
                Required table holds"
               union b.variant pattern))
    b.signature (Ok [])

(* What a union's member admits, as [Xynolog.Internal.Codec.Signature] holds
   it. *)
let signature { signature = s; shape } =
  let keys names = H.List (List.map (fun n -> H.Str n) names) in
  let values vs = H.List (List.map literal_value vs) in
  let maybe f = function
    | None -> H.Name "Nothing"
    | Some v -> H.Apply (Name "Just", [ f v ])
  in
  H.Construct
    ( "Signature",
      [
        ("signatureKind", Name (kind s.kind));
        ("signatureRequired", keys s.required);
        ("signatureAllowed", maybe keys s.allowed);
        ( "signatureFixed",
          List
            (List.map
               (fun (name, vs) -> H.Tuple [ Str name; values vs ])
               s.fixed) );
        ("signatureShape", maybe (fun n -> H.Str n) shape);
        ("signatureValues", maybe values s.values);
      ] )

(* A union's type, a constructor of each member's type, read as the member
   whose signatures admit the value. *)
let union_decls ~held name members =
  let member (constructor, _, signatures) =
    H.Tuple
      [
        List (List.map signature signatures);
        Infix
          ( Name constructor,
            [ ("<$>", Apply (Name "parseJSON", [ Name "value" ])) ] );
      ]
  in
  Ok
    [
      H.data name ~deriving:[ "Eq"; "Show" ]
        (List.map (fun (c, t, _) -> H.constructor c ~fields:[ t ]) members);
      instance_from ~held name
        (Lambda
           ( "value",
             Apply
               ( Name "readMember",
                 [ Str name; List (List.map member members); Name "value" ] ) ));
      to_json
        (List.map
           (fun (c, _, _) ->
             {
               H.patterns = [ Constructor (c, [ Var "value" ]) ];
               body = Apply (Name "toJSON", [ Name "value" ]);
             })
           members)
        name;
    ]

(* A newtype of [value_type]: an identifier's opaque, made only by its
   module's mk, and a map's [key] ordered, and read and written as the map's
   keys. Its
   instances read and write the value with [read] and [write]: aeson's own,
   or Codec's base64 of bytes, which aeson has no JSON of. *)
let newtype_decls ~held name ~constructor ~read ~write value_type opaque ~key =
  let accessor = lower name ^ "Value" in
  let maker = "mk" ^ name in
  let newtype =
    H.Newtype
      {
        about = [];
        name;
        constructor;
        field = (if opaque then None else Some accessor);
        type_ = value_type;
        opaque;
        deriving =
          (if opaque || key then [ "Eq"; "Ord"; "Show" ] else [ "Eq"; "Show" ]);
      }
  in
  let instances =
    [
      instance_from ~held name
        (Lambda
           ( "value",
             Infix
               ( Name constructor,
                 [ ("<$>", Apply (Name read, [ Name "value" ])) ] ) ));
      to_json
        [
          {
            H.patterns = [ Constructor (constructor, [ Var "value" ]) ];
            body = Apply (Name write, [ Name "value" ]);
          };
        ]
        name;
    ]
  in
  let keyed =
    if key then
      [
        H.instance "FromJSONKey" (T_name name)
          [
            H.method_ "fromJSONKey"
              (Apply
                 ( Name "FromJSONKeyTextParser",
                   [ Compose (Name "parseJSON", Name "String") ] ));
          ];
        H.instance "ToJSONKey" (T_name name)
          [
            H.method_ "toJSONKey"
              (Apply (Name "toJSONKeyText", [ Name accessor ]));
          ];
      ]
    else []
  in
  if opaque then
    Ok
      ((newtype :: instances) @ keyed
      @ [
          Value
            {
              about = [];
              name = accessor;
              type_ = T_fun (T_name name, value_type);
              clauses =
                [
                  {
                    patterns = [ Constructor (constructor, [ Var "value" ]) ];
                    body = Name "value";
                  };
                ];
            };
          Value
            {
              about = [];
              name = maker;
              type_ =
                T_fun
                  ( value_type,
                    T_apply ("Either", [ T_name "String"; T_name name ]) );
              clauses =
                [
                  {
                    patterns = [ Var "value" ];
                    body =
                      Apply
                        ( Name "parseEither",
                          [
                            Name "parseJSON";
                            Apply (Name "toJSON", [ Name "value" ]);
                          ] );
                  };
                ];
            };
        ])
  else Ok (newtype :: instances)

(* A record of [members], each its field, type, parser and encoder, and the
   members of an open object beside them. *)
let object_decls ~held name ~params ~constructor ~open_ ~names ~extra_type
    members =
  let extras = lower name ^ "AdditionalProperties" in
  let without held = H.Apply (Name "withoutFields", [ names; held ]) in
  let fields =
    List.map (fun (f, t, _, _) -> (f, t)) members
    @
    if open_ then [ (extras, H.T_apply ("KM.KeyMap", [ extra_type ])) ] else []
  in
  let parsers =
    List.map (fun (_, _, p, _) -> p) members
    @
    if open_ then
      [
        H.Apply (Name "traverse", [ Name "parseJSON"; without (Name "fields") ]);
      ]
    else []
  in
  let declaration =
    match fields with
    | [] -> H.data name ~deriving:[ "Eq"; "Show" ] [ H.constructor constructor ]
    | fields ->
        H.record name ~params ~constructor ~deriving:[ "Eq"; "Show" ] fields
  in
  let reader =
    match parsers with
    | [] -> H.Lambda ("_", Apply (Name "pure", [ Name constructor ]))
    | first :: rest ->
        Lambda
          ( "fields",
            Infix
              ( Name constructor,
                ("<$>", first) :: List.map (fun p -> ("<*>", p)) rest ) )
  in
  let known =
    H.Apply
      ( Name "KM.fromList",
        [
          Apply
            (Name "concat", [ List (List.map (fun (_, _, _, e) -> e) members) ]);
        ] )
  in
  let encoded =
    if open_ then
      H.Infix
        ( known,
          [
            ( "<>",
              Apply
                ( Name "fmap",
                  [
                    Name "toJSON";
                    without (Apply (Name extras, [ Name "value" ]));
                  ] ) );
          ] )
    else known
  in
  let argument =
    if members = [] && not open_ then H.Otherwise else Var "value"
  in
  Ok
    [
      declaration;
      instance_from ~held ~params name
        (Apply (Name "withObject", [ Str name; reader ]));
      to_json ~params
        [
          {
            H.patterns = [ argument ];
            body = Apply (Name "Object", [ encoded ]);
          };
        ]
        name;
    ]

let scalar_of : T.scalar -> H.type_ = function
  | Text { binary = true; _ } -> T_name "ByteString"
  | Text _ -> T_name "Text"
  | Code [ vocabulary ] -> T_name (Error_codes.Haskell.type_of vocabulary)
  | Code vocabularies ->
      invalid_arg
        (Printf.sprintf
           "Models: a code of several vocabularies (%s) in place, which no \
            schema names; this writer writes only a named one"
           (String.concat ", " vocabularies))
  | Integer _ -> T_name "Integer"
  | Number -> T_name "Scientific"
  | Boolean -> T_name "Bool"

(* The code of several [vocabularies] the schema [name] states: a
   constructor of each vocabulary's code, which converts one to it, and read
   and written as the code's text, as each vocabulary's own type is
   ([Error_codes.Haskell]). No two vocabularies share a code. *)
let several_codes ~held name vocabularies =
  let module E = Error_codes.Haskell in
  let constructor member = name ^ E.words member in
  let text = lower name and parse = "parse" ^ name in
  [
    H.data name ~deriving:[ "Eq"; "Ord"; "Show" ]
      (List.map
         (fun member ->
           H.constructor (constructor member)
             ~fields:[ T_name (E.type_of member) ])
         vocabularies);
    Value
      {
        about = [];
        name = text;
        type_ = T_fun (T_name name, T_name "Text");
        clauses =
          List.map
            (fun member ->
              {
                H.patterns =
                  [ Constructor (constructor member, [ Var "code" ]) ];
                body = Apply (Name (E.text_of member), [ Name "code" ]);
              })
            vocabularies;
      };
    Value
      {
        about = [];
        name = parse;
        type_ = T_fun (T_name "Text", T_apply ("Maybe", [ T_name name ]));
        clauses =
          [
            {
              patterns = [ Var "value" ];
              body =
                Apply
                  ( Name "asum",
                    [
                      List
                        (List.map
                           (fun member ->
                             H.Infix
                               ( Name (constructor member),
                                 [
                                   ( "<$>",
                                     Apply
                                       ( Name (E.parse_of member),
                                         [ Name "value" ] ) );
                                 ] ))
                           vocabularies);
                    ] );
            };
          ];
      };
    instance_from ~held name
      (Apply
         ( Name "withText",
           [
             Str name;
             Lambda
               ( "value",
                 Apply
                   ( Name "maybe",
                     [
                       Apply (Name "fail", [ Str "unknown error code" ]);
                       Name "pure";
                       Apply (Name parse, [ Name "value" ]);
                     ] ) );
           ] ));
    to_json
      [
        {
          H.patterns = [ Var "value" ];
          body = Apply (Name "String", [ Apply (Name text, [ Name "value" ]) ]);
        };
      ]
      name;
  ]

(* The schema [original] states in place at [part]: its property [key], its
   items, or its union's members, after its [allOf] merges. *)
let property state name original key =
  let* s = normalize state original in
  match Option.bind s.properties (List.assoc_opt key) with
  | Some p -> Ok p
  | None -> Error (name ^ " has no property " ^ key)

let items state name original =
  let* s = normalize state original in
  match s.items with
  | Some item -> Ok item
  | None -> Error (name ^ ": array schema has no items")

let union_parts state name original =
  let* s = normalize state original in
  match (s.one_of, s.any_of) with
  | Some parts, _ | None, Some parts -> Ok parts
  | None, None -> Error (name ^ ": a union of no members")

(* The schema beside null of [original], or [original]. *)
let beside_null name original =
  let* fields = Normalize.layer original in
  let* beside =
    Result.map_error
      (fun message -> name ^ ": " ^ message)
      (Null_form.without_null Fun.id fields)
  in
  Ok (Schema.Schema (Option.value beside ~default:fields))

(* Whether [original] states no keyword but [keywords]: no constraint the
   type it is held as cannot carry. *)
let holds_only state original keywords =
  let* s = normalize state original in
  match Schema.runtime (Schema.Schema s) with
  | `Assoc stated ->
      Ok (List.for_all (fun (k, _) -> List.mem k keywords) stated)
  | _ -> Ok false

(* The keywords a map's type carries: its kind, its members' values and, of a
   named key, their names. How many members it has no type carries, as none
   carries how many items a list has: the required table holds a value to
   both. *)
let map_keywords key =
  [ "type"; "additionalProperties"; "minProperties"; "maxProperties" ]
  @ match key with Some _ -> [ "propertyNames" ] | None -> []

(* The type [ty] is in Haskell, [original] the schema it is read from, at
   [at]. *)
let rec type_of state at original (ty : T.ty) : (H.type_, string) result =
  let* raw = Normalize.layer original in
  match (raw.ref_, raw.all_of, ty) with
  (* Deviations.haskell_one_all_of *)
  | None, Some [ Schema.Schema { ref_ = Some r; _ } ], _ ->
      let target = Definitions.referenced r in
      depend state target;
      Ok (H.T_name target)
  | None, Some [ (Schema.Schema l as part) ], _
    when not (T.refuses_only (Schema.keywords l)) ->
      type_of state at part ty
  | _, _, Inline { form = Enum { base = Some s; _ }; _ } ->
      let* merged = normalize state original in
      if Deviations.haskell_enumeration merged then stated state at original ty
      else Ok (scalar_of s)
  | _ -> stated state at original ty

and stated state at original (ty : T.ty) =
  match ty with
  | Named target when (state.typing.find target).parameters <> [] ->
      Error (at ^ " names the generic " ^ target ^ " with no type arguments")
  | Named target ->
      depend state target;
      Ok (H.T_name target)
  | Parameter { name; bound = None } -> Ok (H.T_name (lower name))
  | Parameter { bound = Some bound; _ } ->
      Error
        (at ^ " holds a type parameter bounded by " ^ bound
       ^ ", which Haskell does not bound")
  | Scalar (Text { binary = true; _ }) ->
      Error
        (at
       ^ ": bytes stated in place, which aeson has no JSON of; a named schema \
          of bytes is a newtype that reads and writes them as base64")
  | Scalar s -> Ok (scalar_of s)
  | List item ->
      let* item_schema = items state at original in
      Result.map (fun t -> H.T_list t) (type_of state at item_schema item)
  | Any -> Ok (H.T_name "Value")
  | Inline ({ form = Map { key; value }; _ } as i) ->
      let* only = holds_only state original (map_keywords key) in
      if only then map_of state i.name original key value
      else inline state original i
  | Inline i -> inline state original i
  | Null | Nothing | Nullable _ -> Error (at ^ ": unsupported type shape")
  | Stream -> Ok stream
  | Source _ ->
      Error (at ^ ": a source of bytes stated in place, which no schema names")
  | Sdk_error ->
      Error
        (at
       ^ " holds the SDK's own error, which only a generic union its tag tells \
          apart holds")

(* The map [original] states, its members named by [key] and each of
   [value]: a [Map] by a named key's type, else a [KM.KeyMap]. *)
and map_of state at original key value =
  let* s = normalize state original in
  let additional =
    match s.additional_properties with
    | Some (Schema _ as typed) -> typed
    | _ -> Schema.Boolean_schema true
  in
  let* held = type_of state at additional value in
  match (key, s.property_names) with
  | None, _ -> Ok (H.T_apply ("KM.KeyMap", [ held ]))
  | Some key, Some names ->
      let* key = type_of state at names key in
      Ok (H.T_apply ("Map.Map", [ key; held ]))
  | Some _, None -> Error (at ^ ": a map's keys, of no propertyNames")

(* The type written in place as [i], declared once, by [Typing]'s name. *)
and inline state schema (i : T.inline) =
  let* () =
    match Named.find_opt i.name state.declarations with
    | Some (Some { owner; _ }) ->
        if owner <> state.owner then depend state owner;
        Ok ()
    | Some None -> Ok ()
    | None when Named.mem i.name state.definitions ->
        Error ("two schemas written in place would both be " ^ i.name)
    | None ->
        state.definitions <- Named.add i.name schema state.definitions;
        declare state i.name schema ~parameters:i.parameters i.form
  in
  Ok
    (applied i.name
       (List.map (fun (p : T.parameter) -> lower p.name) i.parameters))

(* [component] declared as its own module's, before a schema that inherits
   its properties refers to the types written in place for them. *)
and declare_parent state component =
  let holder = state.owner in
  let* schema = find state component in
  state.owner <- component;
  let declared =
    let d = state.typing.find component in
    declare state component schema ~parameters:d.parameters d.form
  in
  state.owner <- holder;
  declared

and declare state name original ~parameters (form : T.form) =
  if Named.mem name state.declarations then Ok ()
  else (
    state.declarations <- Named.add name None state.declarations;
    let owner = state.owner in
    let* decls =
      match form with
      | Record { members; rest } ->
          object_ state name original members rest
            ~params:
              (List.map (fun (p : T.parameter) -> lower p.name) parameters)
            ~open_:
              (match rest with
              | Open | Of _ -> true
              | Closed | Unstated -> false)
      | Union ({ tag = Some tag; _ } as u) when parameters <> [] ->
          tagged state name original u tag
            ~params:
              (List.map (fun (p : T.parameter) -> lower p.name) parameters)
      | _ when parameters <> [] ->
          Error
            (name
           ^ ": a generic schema other than a record of members or a union its \
              tag tells apart")
      | Alias (Nullable _) ->
          Error
            (name ^ ": nullable named schemas need an explicit representation")
      | Enum { values; docs; _ }
        when Result.fold ~ok:Deviations.haskell_enumeration
               ~error:(fun _ -> false)
               (normalize state original) ->
          state.enumerations <- (name, values) :: state.enumerations;
          enumeration ~held:state.held name values ~docs
            ~key:(Names.mem name state.keys)
      | Union u -> union state name original u
      (* Deviations: an object that names no member and says nothing of
         others holds whatever members it is given. *)
      | Empty { rest; _ } ->
          object_ state name original [] rest ~params:[] ~open_:(rest <> Closed)
      | form when Option.is_some (T.several_vocabularies form) ->
          Ok
            (several_codes ~held:state.held name
               (Option.get (T.several_vocabularies form)))
      | Map { key; value } when T.holds_another state.typing name ->
          let* only = holds_only state original (map_keywords key) in
          if only then
            let* held = map_of state name original key value in
            holding state name held
          else object_ state name original [] (Of value) ~params:[] ~open_:true
      | Map _ -> Error (name ^ ": a map that holds no value of another type")
      | Enum { docs = Some _; _ } ->
          Error (name ^ ": a newtype, whose values a table says the meaning of")
      | Enum { base; _ } -> (
          match base with
          | Some s -> newtype state name (scalar_of s)
          | None -> newtype state name (H.T_name "Value"))
      | Identifier _ -> newtype state name (H.T_name "Text")
      | Json -> newtype state name (H.T_name "Value")
      | Alias (Scalar (Text { binary = true; _ } as bytes))
        when T.holds_another state.typing name ->
          state.holders <- Names.add name state.holders;
          newtype_decls ~held:state.held name
            ~constructor:(constructed state name) ~read:"base64Bytes"
            ~write:"base64Value" (scalar_of bytes)
            (Names.mem name state.identifiers)
            ~key:(Names.mem name state.keys)
      | Alias (Source { held }) ->
          let produced =
            [
              (H.field name "length", H.T_apply ("Maybe", [ T_name "Int64" ]));
              (H.field name "open", T_apply ("GivesPopper", [ T_tuple [] ]));
            ]
          in
          if held then
            Ok
              [
                H.data name
                  [
                    H.constructor "Held"
                      ~about:
                        [
                          "Bytes the host holds, as a file: the SDK opens and \
                           reads it, from the first byte, each time it is \
                           sent. Their length is the file's size as the upload \
                           begins.";
                        ]
                      ~fields:[ T_name "FilePath" ];
                    H.named_constructor "Produced"
                      ~about:
                        [
                          "Bytes the SDK opens and reads, from the first byte, \
                           each time they are sent.";
                        ]
                      produced;
                  ];
              ]
          else
            Ok [ H.record ~constructor:(constructed state name) name produced ]
      | Alias Stream -> Ok [ H.alias name stream ]
      | Alias ty when T.holds_another state.typing name ->
          let* value_type = type_of state name original ty in
          holding state name value_type
      | Alias _ ->
          Error
            (name
           ^ ": a value of another type that is never JSON, which Typing gives \
              no type of its own")
    in
    let decls =
      if wired state name then decls
      else
        unwired
          ~shown:
            (not
               (T.holds_bytes_to_read state.typing
                  (T.Named (defining state name))))
          decls
    in
    let decls =
      decls
      @ held_as state name
          ~params:(List.map (fun (p : T.parameter) -> lower p.name) parameters)
    in
    state.declarations <-
      Named.add name (Some { owner; decls }) state.declarations;
    Ok ())

(* The type of a schema the Required table holds a value to is Held as that
   schema. *)
and held_as state name ~params =
  if not (Names.mem name state.held) then []
  else
    [
      H.instance "Held" (applied name params)
        [
          ( "heldAs",
            {
              H.patterns = [ H.Otherwise ];
              body = H.Apply (Name "Component", [ Str name ]);
            } );
        ];
    ]

and union state name original (u : T.union) =
  let* parts = union_parts state name original in
  let* () =
    if List.length parts = List.length u.branches then Ok ()
    else Error (name ^ ": its members are not Typing's")
  in
  let* members =
    Result.map List.rev
      (List.fold_left2
         (fun found part (b : T.branch) ->
           let* found = found in
           (match b.ty with
           | Inline i ->
               state.union_members <- Names.add i.name state.union_members
           | _ -> ());
           let* t = type_of state name part b.ty in
           let* signatures = signed state.held name b in
           Ok ((name ^ b.variant, t, signatures) :: found))
         (Ok []) parts u.branches)
  in
  state.unions <-
    ( name,
      List.map2
        (fun (b : T.branch) (_, _, signatures) -> (b.variant, signatures))
        u.branches members )
    :: state.unions;
  union_decls ~held:state.held name members

(* A generic union its [tag] tells apart, each member an object in place: a
   constructor of each, the union's name and the member's variant, holding
   the member's other members in their order, one the object needn't state a
   Maybe. A member that is a type parameter is its type variable, unbounded
   ([Deviations]), and one that is the SDK's own error a SomeException. It
   is read as the member whose signatures admit the value, and written as
   its tag's value and its members. It derives Eq but where it holds the
   SDK's error, which has none, and Functor over its one type variable. *)
and tagged state name original (u : T.union) (tag : T.tag) ~params =
  let* parts = union_parts state name original in
  let* () =
    if List.length parts = List.length u.branches then Ok ()
    else Error (name ^ ": its members are not Typing's")
  in
  let value i = Printf.sprintf "value%d" i in
  let* rows =
    Result.map List.rev
      (List.fold_left
         (fun found ((part, (b : T.branch)), values) ->
           let* found = found in
           let at = name ^ "." ^ b.variant in
           let* word =
             match values with
             | [ word ] -> Ok word
             | _ ->
                 Error (at ^ " states other than one value of " ^ tag.property)
           in
           let* members =
             match b.ty with
             | Inline { form = Record { members; rest = Closed }; _ } ->
                 Ok
                   (List.filter
                      (fun (m : T.member) -> m.wire <> tag.property)
                      members)
             | _ ->
                 Error
                   (at ^ ": a member of a tagged union that is no closed object")
           in
           let* fields =
             Result.map List.rev
               (List.fold_left
                  (fun held (i, (m : T.member)) ->
                    let* held = held in
                    let at = at ^ "." ^ m.wire in
                    let nullable, ty =
                      match m.ty with
                      | Nullable ty -> (true, ty)
                      | ty -> (false, ty)
                    in
                    let* t =
                      match ty with
                      | Parameter { name; _ } -> Ok (H.T_name (lower name))
                      | Sdk_error -> Ok (H.T_name "SomeException")
                      | ty ->
                          let* stated = property state at part m.wire in
                          let* beside = beside_null at stated in
                          type_of state at beside ty
                    in
                    Ok
                      (( m.ty = Sdk_error,
                         member ~row:"fields" ~key:m.wire
                           ~held:(H.Name (value i))
                           ~nullable ~mandatory:m.required t )
                      :: held))
                  (Ok [])
                  (List.mapi (fun i m -> (i, m)) members))
           in
           let* signatures = signed state.held name b in
           Ok ((name ^ b.variant, word, fields, signatures) :: found))
         (Ok [])
         (List.combine (List.combine parts u.branches) tag.values))
  in
  let holds_error =
    List.exists
      (fun (_, _, fields, _) -> List.exists (fun (error, _) -> error) fields)
      rows
  in
  let reader (constructor, _, fields, signatures) =
    let parsers = List.map (fun (_, (_, parser, _)) -> parser) fields in
    H.Tuple
      [
        List (List.map signature signatures);
        (match parsers with
        | [] -> Apply (Name "pure", [ Name constructor ])
        | first :: rest ->
            Apply
              ( Name "withObject",
                [
                  Str name;
                  Lambda
                    ( "fields",
                      Infix
                        ( Name constructor,
                          ("<$>", first) :: List.map (fun p -> ("<*>", p)) rest
                        ) );
                  Name "value";
                ] ));
      ]
  in
  let writer (constructor, word, fields, _) =
    {
      H.patterns =
        [
          Constructor
            (constructor, List.mapi (fun i _ -> H.Var (value i)) fields);
        ];
      body =
        Apply
          ( Name "Object",
            [
              Apply
                ( Name "KM.fromList",
                  [
                    Apply
                      ( Name "concat",
                        [
                          List
                            (List
                               [
                                 Tuple
                                   [
                                     Str tag.property;
                                     Apply (Name "String", [ Str word ]);
                                   ];
                               ]
                            :: List.map
                                 (fun (_, (_, _, encoder)) -> encoder)
                                 fields);
                        ] );
                  ] );
            ] );
    }
  in
  if wired state name then
    state.unions <-
      ( name,
        List.map2
          (fun (b : T.branch) (_, _, _, signatures) -> (b.variant, signatures))
          u.branches rows )
      :: state.unions;
  Ok
    [
      H.data name ~params
        ~deriving:
          ((if holds_error then [] else [ "Eq" ])
          @ [ "Show" ]
          @ match params with [ _ ] -> [ "Functor" ] | _ -> [])
        (List.map
           (fun (constructor, _, fields, _) ->
             H.constructor constructor
               ~fields:(List.map (fun (_, (t, _, _)) -> t) fields))
           rows);
      instance_from ~held:state.held ~params name
        (Lambda
           ( "value",
             Apply
               ( Name "readMember",
                 [ Str name; List (List.map reader rows); Name "value" ] ) ));
      to_json ~params (List.map writer rows) name;
    ]

(* Whether [name], or the schema it is written in place within, has a wire
   form. *)
and wired state name =
  T.has_wire_form state.typing (T.Named (defining state name))

(* [name], where it is defined, or else the schema it is written in place
   within. *)
and defining state name =
  if state.typing.defined name then name else state.owner

(* [name] is a newtype that holds a value of another type
   ([Typing.holds_another]): the Required table is to hold a value to it. *)
and holding state name value_type =
  state.holders <- Names.add name state.holders;
  newtype state name value_type

(* What constructs the record or newtype [name]:
   [Deviations.haskell_union_member]. *)
and constructed state name =
  if Names.mem name state.union_members then "Mk" ^ name else name

and newtype state name value_type =
  newtype_decls ~held:state.held name ~constructor:(constructed state name)
    ~read:"parseJSON" ~write:"toJSON" value_type
    (Names.mem name state.identifiers)
    ~key:(Names.mem name state.keys)

and object_ state name original (members : T.member list) (rest : T.rest)
    ~params ~open_ =
  let names = H.List (List.map (fun (m : T.member) -> H.Str m.wire) members) in
  let* fields =
    Result.map List.rev
      (List.fold_left
         (fun found (m : T.member) ->
           let* found = found in
           let key = m.wire in
           let accessor = H.field name key in
           let nullable, ty =
             match m.ty with Nullable ty -> (true, ty) | ty -> (false, ty)
           in
           (* A member a named schema states is its; one stated in place, the
              record's. *)
           let owner =
             if m.owner <> name && state.typing.defined m.owner then m.owner
             else name
           in
           let* () =
             if owner = name then Ok () else declare_parent state owner
           in
           let* stated = property state name original key in
           let* beside = beside_null (name ^ "." ^ key) stated in
           let* t = type_of state (name ^ "." ^ key) beside ty in
           let held = H.Apply (Name accessor, [ Name "value" ]) in
           let typ, parser, encoder =
             member ~row:"fields" ~key ~held ~nullable ~mandatory:m.required t
           in
           Ok ((accessor, typ, parser, encoder) :: found))
         (Ok []) members)
  in
  let* extra_type =
    match rest with
    | Of value ->
        let* s = normalize state original in
        let additional =
          match s.additional_properties with
          | Some (Schema _ as typed) -> typed
          | _ -> Schema.Boolean_schema true
        in
        type_of state name additional value
    | Closed | Unstated | Open -> Ok (H.T_name "Value")
  in
  object_decls ~held:state.held name ~params
    ~constructor:(constructed state name) ~open_ ~names ~extra_type fields

(* The type [typing] writes in place for member [key] of record [record]. *)
let member_type (typing : T.t) record key =
  match (typing.find record).form with
  | Record { members; _ } -> (
      match List.find_opt (fun (m : T.member) -> m.wire = key) members with
      | Some { ty = Inline i | Nullable (Inline i); _ } -> Ok i.name
      | _ -> Error (record ^ "." ^ key ^ " is no type written in place"))
  | _ -> Error (record ^ " is no record")

(* Tarjan's strongly connected components of [names] by [edges], each sorted
   by name. *)
let components names edges =
  let index = Hashtbl.create 64
  and low = Hashtbl.create 64
  and on_stack = Hashtbl.create 64 in
  let stack = ref [] and counter = ref 0 and found = ref [] in
  let rec visit v =
    Hashtbl.replace index v !counter;
    Hashtbl.replace low v !counter;
    incr counter;
    stack := v :: !stack;
    Hashtbl.replace on_stack v ();
    Names.iter
      (fun w ->
        if Names.mem w names then
          if not (Hashtbl.mem index w) then (
            visit w;
            Hashtbl.replace low v
              (min (Hashtbl.find low v) (Hashtbl.find low w)))
          else if Hashtbl.mem on_stack w then
            Hashtbl.replace low v
              (min (Hashtbl.find low v) (Hashtbl.find index w)))
      (edges v);
    if Hashtbl.find low v = Hashtbl.find index v then
      let rec pop acc =
        match !stack with
        | w :: rest ->
            stack := rest;
            Hashtbl.remove on_stack w;
            if w = v then w :: acc else pop (w :: acc)
        | [] -> acc
      in
      found := List.sort String.compare (pop []) :: !found
  in
  Names.iter (fun v -> if not (Hashtbl.mem index v) then visit v) names;
  !found

type t = {
  modules : H.module_ list;  (** One a component, by its module's name. *)
  module_names : string list;  (** In order of name. *)
  definitions : (string * Schema.t) list;
      (** Every schema a type was made for, those stated in place among them, by
          name. *)
  typing : T.t;
  enumerations : (string * Schema.literal list) list;
      (** Every enumeration declared, and its values, by name. *)
  unions : (string * (string * signed list) list) list;
      (** Every union declared, and each member's variant and signatures, by
          name. *)
  holders : string list;
      (** The wired types declared of their own to hold a value of another, but
          the kinds of id, by name. *)
}

let prefix = "Xynolog.Internal.Generated.Models."

let aeson_names =
  [
    (`Type, "FromJSON", H.All "FromJSON");
    (`Value, "parseJSON", All "FromJSON");
    (`Type, "ToJSON", All "ToJSON");
    (`Value, "toJSON", All "ToJSON");
    (`Type, "Value", All "Value");
    (`Value, "String", All "Value");
    (`Value, "Number", All "Value");
    (`Value, "Bool", All "Value");
    (`Value, "Object", All "Value");
    (`Value, "withObject", Plain "withObject");
    (`Value, "withText", Plain "withText");
    (`Value, ".:", Op ".:");
    (`Type, "FromJSONKey", All "FromJSONKey");
    (`Value, "FromJSONKeyTextParser", All "FromJSONKeyFunction");
    (`Type, "ToJSONKey", All "ToJSONKey");
  ]

(* The imports of a model module: those of the fixed modules it uses, then
   those of the components it refers to. *)
let imports body dependencies =
  let used = H.uses body in
  let value name = List.mem name used.values
  and type_ name = List.mem name used.types in
  let aeson =
    List.fold_left
      (fun kept (namespace, name, item) ->
        let uses =
          match namespace with `Type -> type_ name | `Value -> value name
        in
        if uses && not (List.mem item kept) then kept @ [ item ] else kept)
      [] aeson_names
  in
  let when_ condition import = if condition then [ import ] else [] in
  when_ (aeson <> []) (H.import "Data.Aeson" ~items:aeson)
  @ (match List.filter value [ "parseEither"; "toJSONKeyText" ] with
    | [] -> []
    | used ->
        [
          H.import "Data.Aeson.Types"
            ~items:(List.map (fun n -> H.Plain n) used);
        ])
  @ when_
      (List.exists
         (fun n -> String.starts_with ~prefix:"KM." n)
         (used.types @ used.values))
      (H.import "Data.Aeson.KeyMap" ~qualified:"KM")
  @ when_ (type_ "Map.Map") (H.import "Data.Map.Strict" ~qualified:"Map")
  @ when_ (type_ "Scientific")
      (H.import "Data.Scientific" ~items:[ Plain "Scientific" ])
  @ when_ (type_ "ByteString")
      (H.import "Data.ByteString" ~items:[ Plain "ByteString" ])
  @ when_ (type_ "Stream")
      (H.import "Streaming" ~items:[ Plain "Of"; Plain "Stream" ])
  @ when_ (type_ "Int64") (H.import "Data.Int" ~items:[ Plain "Int64" ])
  @ when_ (type_ "GivesPopper")
      (H.import "Network.HTTP.Client" ~items:[ Plain "GivesPopper" ])
  @ when_ (type_ "Text") (H.import "Data.Text" ~items:[ Plain "Text" ])
  @ when_ (type_ "SomeException")
      (H.import "Control.Exception" ~items:[ Plain "SomeException" ])
  @ when_
      (List.exists value
         [
           "base64Bytes";
           "base64Value";
           "checked";
           "optional";
           "optionalPair";
           "readMember";
           "withoutFields";
         ])
      (H.import "Xynolog.Internal.Codec")
  @ when_ (value "asum") (H.import "Data.Foldable" ~items:[ Plain "asum" ])
  @ when_ (type_ "Held")
      (H.import "Xynolog.Internal.Held" ~items:[ All "Held"; All "HeldAs" ])
  @ (match
       List.concat_map
         (fun (member, _) ->
           let module E = Error_codes.Haskell in
           List.filter_map Fun.id
             [
               (if type_ (E.type_of member) then Some (H.All (E.type_of member))
                else None);
               (if value (E.text_of member) then
                  Some (H.Plain (E.text_of member))
                else None);
               (if value (E.parse_of member) then
                  Some (H.Plain (E.parse_of member))
                else None);
             ])
         Code_names.names
     with
    | [] -> []
    | items -> [ H.import "Xynolog.ErrorCodes" ~items ])
  @ List.map (fun m -> H.import m) dependencies

(* What [Typing] makes of [definitions]: each schema under its name's file
   and under every key a reference to it resolves to, a reference naming the
   schema of its file's base name ([Definitions.referenced]), and each place
   within a file of [sources] that is [referred]
   ([Schema_names.referred_places]) named once, where its file states it. *)
let typing ~ids ~sources ~referred ~identifiers ~value_docs definitions =
  let by_name = Hashtbl.create 512 in
  List.iter
    (fun (name, s) -> Hashtbl.replace by_name name (Normalize.shape_only s))
    definitions;
  let stem key = Filename.remove_extension (Filename.basename key) in
  let schemas = Hashtbl.create 1024 in
  let keep key =
    match Hashtbl.find_opt by_name (stem key) with
    | Some s -> Hashtbl.replace schemas key s
    | None -> ()
  in
  List.iter
    (fun (name, s) ->
      keep (name ^ ".json");
      List.iter
        (fun r ->
          keep (Table_records.key ids r);
          let file = fst (Decode.resolve ids r) in
          keep file;
          if not (Hashtbl.mem schemas file) then
            Option.iter
              (fun s -> Hashtbl.replace schemas file (Normalize.shape_only s))
              (List.assoc_opt file sources))
        (Schema.cata
           ~boolean:(fun _ -> [])
           ~schema:(fun l ->
             Option.to_list l.ref_ @ List.concat (Schema.children l))
           s))
    definitions;
  let named key =
    if Hashtbl.mem by_name (stem key) then Some (stem key) else None
  in
  let view = T.D.view ~ids ~named ~schemas ~referred in
  match
    T.make
      {
        names = List.map fst definitions;
        schema =
          (fun name ->
            view ~at:(Some (name ^ ".json")) (Hashtbl.find by_name name));
      }
      ~roots:(List.map fst definitions) ~identifiers ~value_docs
  with
  | typing -> Ok typing
  | exception T.D.Refused message -> Error message

(* Each constructor [decl] declares, beside the type it constructs. *)
let rec constructors : H.decl -> (string * string) list = function
  | Data { name; constructors; _ } ->
      List.map (fun (c : H.constructor) -> (c.constructor, name)) constructors
  | Record { name; constructor; _ } | Newtype { name; constructor; _ } ->
      [ (constructor, name) ]
  | Gadt { name; constructors; _ } ->
      List.map (fun (constructor, _) -> (constructor, name)) constructors
  | Private decl -> constructors decl
  | Reexport _ | Alias _ | Value _ | Values _ | Class _ | Instance _ -> []

(* Refuses a constructor two of [decls]' types declare: Xynolog.Types
   exports every module's, and a union's constructor, the union and its
   member's variant, can spell another type's. Typing tells types apart by
   name, not their constructors. *)
let distinct_constructors decls =
  let by_constructor = Hashtbl.create 1024 in
  List.fold_left
    (fun ok (constructor, type_) ->
      let* () = ok in
      match Hashtbl.find_opt by_constructor constructor with
      | Some other ->
          Error
            (Printf.sprintf "%s: the constructor of both %s and %s" constructor
               other type_)
      | None ->
          Hashtbl.add by_constructor constructor type_;
          Ok ())
    (Ok ())
    (List.concat_map constructors decls)

let generate ~banner ~ids ~sources ~referred ~identifiers ~value_docs ~held
    definitions =
  let* typing =
    typing ~ids ~sources ~referred ~identifiers ~value_docs definitions
  in
  let state =
    {
      definitions = Named.of_list definitions;
      declarations = Named.empty;
      owner = "";
      dependencies = Named.empty;
      ids;
      sources;
      identifiers = Names.of_list identifiers;
      keys = Names.of_list (T.keys typing);
      held = Names.of_list held;
      holders = Names.empty;
      enumerations = [];
      union_members = Names.empty;
      unions = [];
      typing;
    }
  in
  let* () =
    List.fold_left
      (fun ok (name, schema) ->
        let* () = ok in
        state.owner <- name;
        let d = typing.find name in
        declare state name schema ~parameters:d.parameters d.form)
      (Ok ())
      (Named.bindings state.definitions)
  in
  let roots = Names.of_list (List.map fst definitions) in
  let edges name =
    Option.value (Named.find_opt name state.dependencies) ~default:Names.empty
  in
  let groups = components roots edges in
  let module_of = Hashtbl.create 64 in
  List.iter
    (fun group ->
      let m = prefix ^ List.hd group in
      List.iter (fun root -> Hashtbl.replace module_of root m) group)
    groups;
  let declared =
    List.filter_map (fun (_, d) -> d) (Named.bindings state.declarations)
  in
  let* () =
    distinct_constructors
      (List.concat_map (fun (d : declaration) -> d.decls) declared)
  in
  let modules =
    List.map
      (fun group ->
        let name = prefix ^ List.hd group in
        let owned =
          List.filter (fun (d : declaration) -> List.mem d.owner group) declared
        in
        let dependencies =
          Names.elements
            (Names.of_list
               (List.filter_map
                  (fun dependency ->
                    match Hashtbl.find_opt module_of dependency with
                    | Some m when m <> name -> Some m
                    | _ -> None)
                  (List.concat_map
                     (fun root -> Names.elements (edges root))
                     group)))
        in
        let body = List.concat_map (fun (d : declaration) -> d.decls) owned in
        {
          H.banner;
          (* Ormolu puts an extension that turns one off after those that
             turn one on. *)
          extensions =
            ([ "OverloadedStrings" ]
            @
            if List.exists H.partial_selectors body then [ "NoFieldSelectors" ]
            else []);
          name;
          imports = imports body dependencies;
          body;
        })
      groups
  in
  Ok
    {
      modules;
      module_names =
        List.sort String.compare (List.map (fun m -> m.H.name) modules);
      definitions =
        List.filter
          (fun (name, _) -> wired state name)
          (Named.bindings state.definitions);
      typing;
      enumerations =
        List.sort (fun (a, _) (b, _) -> String.compare a b) state.enumerations;
      unions = List.sort (fun (a, _) (b, _) -> String.compare a b) state.unions;
      holders = Names.elements state.holders;
    }
