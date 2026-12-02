(* The C# SDK's models, in Xynolog.Types, of Protocol's schemas as [Typing]
   reads them: a record of its properties per object, an enum per string
   enumeration, a closed record of a case per member per union (a generic
   union's case is its member, the others' hold it), each with
   the converter System.Text.Json reads and writes it with; a schema whose
   value is a text, a number, a boolean, bytes, a list or a map, and is
   JSON, is a record that holds that value, read and written as it, so a
   value of it is held to its own schema; a kind of id is
   Xynolog.Identifiers', and a code of several vocabularies is
   Xynolog.Errors' (csharp_sdk.ml). What a
   schema states in place is a model of its own, named as [Typing] names it.
   Every schema the models are made from, those made in place too, is what
   the SDK validates a value against (WireSchemas), read at the place
   [Typing] reads its shape. A model of a schema of no wire form
   ([Typing.has_wire_form]) is no model System.Text.Json reads or writes: it
   names no converter, and is no WireSchemas schema. The SDK's own error is
   System.Exception, and a read-once stream System.IO.Stream: C# exports no
   alias, so a schema of a stream is the stream. A schema of a source of
   bytes is a partial record of the function that opens them as a stream and
   their length, where it is known; the SDK writes its constructor from whole
   bytes.

   A schema that states an allOf is validated as what its validated parts
   merge to ([Normalize]). An object's properties are in order of name. One
   that is required is [required]; one that is required, not nullable and
   admits one string is that string, and is no property to set; and one
   that is optional is nullable. An object that admits properties it
   does not name keeps them (AdditionalProperties). A union's value is read
   as the one member whose signature ([Typing]) admits it ([Members]). Where C# reads otherwise
   than [Typing], [Deviations] names it. *)

module C = Csharp_syntax
module T = Typing

exception Refused of string

let refuse fmt = Printf.ksprintf (fun m -> raise (Refused m)) fmt
let types = "global::Xynolog.Types."
let json name = Csharp_converter.json name
let element = C.T (json "JsonElement")

(* The type of the code of several vocabularies [name], which the error
   codes declare beside its vocabularies. *)
let several_code name = C.T ("global::Xynolog.Errors." ^ name)

let generic name args =
  C.Generic ("global::System.Collections.Generic." ^ name, args)

(* [name] as C# takes it: [Value] before a name that is empty or would
   begin with a digit. *)
let identifier name =
  if name = "" || match name.[0] with '0' .. '9' -> true | _ -> false then
    "Value" ^ name
  else name

(* The constant an enumeration's [value] is. *)
let enum_constant value = identifier (Naming.variant value)

(* The C# name of [owner]'s property [property]: no member is named as its
   type is. *)
let field_name owner property =
  let field = identifier (Text.pascal property) in
  if field = owner then field ^ "Value" else field

let layer what = function
  | Schema.Schema s -> s
  | Boolean_schema _ -> refuse "%s is not a schema object." what

(* What a validated schema states at a place its shape states, which the
   shape keeps of it ([Normalize.shape_only]). *)
let stated what = function
  | Some s -> s
  | None -> refuse "the schema validated states no %s" what

let property_of key v =
  stated key (Option.bind (layer key v).properties (List.assoc_opt key))

let items_of v = stated "items" (layer "items" v).items

let values_of v =
  match (layer "additionalProperties" v).additional_properties with
  | Some (Schema _ as values) -> values
  | Some (Boolean_schema _) | None ->
      refuse "the schema validated states no additionalProperties"

let keys_of v = stated "propertyNames" (layer "propertyNames" v).property_names

(* The [i]th member of the union [v] states. *)
let member_of i v =
  let l = layer "a union" v in
  stated "union member"
    (Option.bind
       (match (l.one_of, l.any_of) with
       | Some members, _ | None, Some members -> Some members
       | None, None -> None)
       (fun members -> List.nth_opt members i))

type state = {
  find : string -> T.declaration;
  typings : T.t;  (** Every typing the models are made of, as one. *)
  validated : (string, Schema.t) Hashtbl.t;
      (** Each model's schema, as the SDK validates a value against it. *)
  mutable order : string list;  (** The models' names, last first. *)
  read_from : (string, string) Hashtbl.t;
      (** A root's name, by the file, or the place in a file, it is read from.
      *)
  ids : Decode.ids;  (** Each schema's [$id]: what a reference names. *)
  written : (string, C.decl list) Hashtbl.t;
  holders : (string, unit) Hashtbl.t;
      (** The models of their own that hold a value of another type. *)
  inlined : (string, string) Hashtbl.t;  (** [owner.property] → model. *)
  wired : (string, bool) Hashtbl.t;
      (** Whether each model has a wire form ([Typing.has_wire_form]): a model
          made in place has none where the model it is made in has none. *)
  mutable within : bool;
      (** Whether the model being declared has a wire form. *)
}

let stream = C.T "global::System.IO.Stream"
let sdk_error = C.T "global::System.Exception"

(* Whether the model [name], of [ty], has a wire form; [in_place] where it is
   made within the model being declared. *)
let wire state ~in_place name ty =
  match Hashtbl.find_opt state.wired name with
  | Some wired -> wired
  | None ->
      let wired =
        ((not in_place) || state.within) && T.has_wire_form state.typings ty
      in
      Hashtbl.replace state.wired name wired;
      wired

(* [declare] with [wired] the wire form of what it declares within. *)
let within state wired declare =
  let holder = state.within in
  state.within <- wired;
  Fun.protect ~finally:(fun () -> state.within <- holder) declare

let define state name validated =
  if Hashtbl.mem state.validated name then
    refuse "%s is named twice among the schemas the models are made from" name;
  Hashtbl.replace state.validated name validated;
  state.order <- name :: state.order

let validated state name =
  match Hashtbl.find_opt state.validated name with
  | Some v -> v
  | None -> refuse "No component schema names %s." name

(* The schema a reference names: the root read from where it points. *)
let referenced state (r : Decode.reference) =
  match Hashtbl.find_opt state.read_from (Table_records.key state.ids r) with
  | Some name -> name
  | None -> refuse "%s names no schema the models are made from" r.target

(* The C# type of a schema of one plain value, text of no enumeration or a
   number or a boolean, which is no model of its own. *)
let rec plain state (form : T.form) =
  match form with
  | T.Alias (T.Named name)
    when Option.is_some (T.several_vocabularies (state.find name).form) ->
      Some (several_code name)
  | T.Alias (T.Named name) -> plain state (state.find name).form
  | T.Alias T.Stream -> Some stream
  | T.Alias (T.Scalar (T.Text { binary = true; _ })) ->
      Some (C.Array (T "byte"))
  | T.Alias (T.Scalar (T.Text _ | T.Code _)) | T.Identifier _ ->
      Some (C.T "string")
  | T.Alias (T.Scalar (T.Integer _)) -> Some (C.T "long")
  | T.Alias (T.Scalar T.Number) -> Some (C.T "double")
  | T.Alias (T.Scalar T.Boolean) -> Some (C.T "bool")
  | T.Union u when Deviations.text_union u -> Some (C.T "string")
  | _ -> None

(* A union's case: one that holds its member as its [Value], of this type,
   or one that is its member, this declaration. *)
type case = Held of C.type_ | Flat of C.decl

type field = {
  wire : string;
  name : string;
  type_ : C.type_;
  required : bool;
  nullable : bool;
  constant : C.expr option;
}

(* [name] of [parameters], each passed as itself. *)
let of_parameters name = function
  | [] -> C.T name
  | parameters ->
      C.Generic (name, List.map (fun (p : T.parameter) -> C.T p.name) parameters)

let type_params = List.map (fun (p : T.parameter) -> p.name)

(* [name] where a type refers to it, declared: never a generic one, which no
   schema refers to without its arguments. *)
let rec named state name =
  let type_ = declare_named state name in
  if (state.find name).parameters <> [] then
    refuse "%s is generic, and named with no type arguments." name;
  type_

and declare_named state name =
  let d = state.find name in
  let wired = wire state ~in_place:false name (T.Named name) in
  (* A schema whose value is a value of another type
     ([Typing.holds_another]) is a model of its own that holds it, so a value
     of it is held to its own schema. *)
  let holding held =
    if List.mem name (T.keys state.typings) then
      refuse "%s holds a value of another type, and keys a map" name;
    Hashtbl.replace state.holders name ();
    if not (Hashtbl.mem state.written name) then (
      Hashtbl.replace state.written name [];
      Hashtbl.replace state.written name (holder name (held ())));
    C.T (types ^ name)
  in
  match d.form with
  | T.Identifier _ -> C.T ("global::Xynolog.Identifiers." ^ name)
  | form when Option.is_some (T.several_vocabularies form) -> several_code name
  | form when T.holds_another state.typings name ->
      holding (fun () ->
          match form with
          | T.Alias (T.List (Some items)) ->
              generic "IReadOnlyList"
                [
                  type_of state name "Item"
                    (items, items_of (validated state name));
                ]
          | T.Map { key; value } ->
              map_of state name "" key value (validated state name)
          | form -> (
              match plain state form with
              | Some held -> held
              | None ->
                  refuse "%s holds a value of a type this writer does not write"
                    name))
  | form -> (
      match plain state form with
      | Some type_ -> type_
      | None ->
          if not (Hashtbl.mem state.written name) then (
            Hashtbl.replace state.written name [];
            Hashtbl.replace state.written name
              (within state wired (fun () ->
                   declare state name ~wired ~parameters:d.parameters form
                     d.composition (validated state name))));
          C.T (types ^ name))

(* A model that holds a value of [held], read and written as that value by
   the hand-written converter. *)
and holder name held =
  [
    C.Type
      {
        attributes =
          [ { name = "global::Xynolog.Serialization.WireValue"; args = [] } ];
        modifiers = [ C.Public; C.Sealed ];
        kind = C.Record;
        name;
        generics = [];
        params = Some [ { by = `Value; type_ = held; name = "Value" } ];
        base = None;
        body = None;
      };
  ]

(* A dictionary of [owner]'s [property], each of its keys a [key] (text,
   where it says none), of what [value] admits. *)
and map_of state owner property key value validated =
  generic "IReadOnlyDictionary"
    [
      (match key with
      | Some key ->
          type_of state owner (property ^ "Key") (key, keys_of validated)
      | None -> C.T "string");
      type_of state owner (property ^ "Value") (value, values_of validated);
    ]

(* A model of its own written in place, named as [Typing] names it. *)
and inline state owner property (i : T.inline) validated =
  if not (Hashtbl.mem state.written i.name) then (
    define state i.name validated;
    Hashtbl.replace state.written i.name [];
    let wired = wire state ~in_place:true i.name (T.Inline i) in
    Hashtbl.replace state.written i.name
      (within state wired (fun () ->
           declare state i.name ~wired ~parameters:i.parameters i.form
             i.composition validated)));
  Hashtbl.replace state.inlined (owner ^ "." ^ property) i.name;
  of_parameters (types ^ i.name) i.parameters

(* The type of a value of [owner]'s [property], of [ty], validated as
   [validated]. *)
and type_of state owner property ((ty : T.ty), validated) =
  match ty with
  | T.Nullable inner -> type_of state owner property (inner, validated)
  | T.Named name -> named state name
  | T.Parameter p -> C.T p.name
  | T.Sdk_error -> sdk_error
  | T.Stream -> stream
  | T.Source _ ->
      refuse "%s.%s: a source of bytes in place, which no schema names" owner
        property
  | T.Inline i -> in_place state owner property i validated
  | T.Scalar (T.Text { binary = true; _ }) -> C.Array (T "byte")
  | T.Scalar (T.Code (_ :: _ :: _ as vocabularies)) ->
      refuse
        "%s.%s: a code of several vocabularies (%s) in place, which no schema \
         names"
        owner property
        (String.concat ", " vocabularies)
  | T.Scalar (T.Text _ | T.Code _) -> T "string"
  | T.Scalar (T.Integer _) -> T "long"
  | T.Scalar T.Number -> T "double"
  | T.Scalar T.Boolean -> T "bool"
  | T.List (Some items) ->
      generic "IReadOnlyList"
        [ type_of state owner (property ^ "Item") (items, items_of validated) ]
  | T.Any -> element
  | T.List None | T.Null | T.Nothing ->
      refuse "%s.%s has an unsupported type shape." owner property

and in_place state owner property (i : T.inline) validated =
  let inline () = inline state owner property i validated in
  match (i.form, i.composition) with
  | T.Union u, None when Deviations.text_union u -> T "string"
  | _, Some _
  | (T.Record _ | T.Union _ | T.Enum { base = Some (T.Text _); _ }), None ->
      inline ()
  | T.Enum { base = Some (T.Integer _ | T.Boolean); _ }, None -> inline ()
  | T.Enum { base = Some T.Number; _ }, None -> T "double"
  | (T.Empty _ as form), None when T.holds_none form -> inline ()
  | T.Empty _, None -> element
  | T.Map { key; value }, None ->
      map_of state owner property key value validated
  | ( ( T.Enum { base = None | Some (T.Code _); _ }
      | T.Alias _ | T.Identifier _ | T.Json ),
      None ) ->
      refuse "%s.%s has an unsupported type shape." owner property

(* A model as the record, union or enumeration it is, named to the
   hand-written converter that reads and writes it where it is [wired],
   validated as [validated], or what its allOf's validated parts merge to. *)
and declare state name ~wired ~parameters (form : T.form) composition validated
    =
  let read_as attribute : C.attribute list =
    if wired then
      [ { name = "global::Xynolog.Serialization." ^ attribute; args = [] } ]
    else []
  in
  let validated =
    match composition with
    | Some _ -> Schema.Schema (merged state name validated)
    | None -> validated
  in
  match form with
  | T.Record { members; rest } ->
      object_ state name ~wired ~parameters ~attributes:(read_as "WireObject")
        members rest validated
  | T.Union u -> union state name ~wired ~parameters u validated
  | _ when parameters <> [] ->
      refuse "%s: a generic schema other than a record or a union." name
  | T.Enum
      {
        values = [ ((Schema.Int_literal _ | Schema.Bool_literal _) as v) ];
        docs;
        _;
      } ->
      if docs <> None then
        refuse "%s: a constant whose value a table says the meaning of." name;
      constant name v
  | T.Enum { values; docs; _ } ->
      enum name ~wired ~attributes:(read_as "WireEnum") ~docs values
  | T.Empty { rest; _ } ->
      object_ state name ~wired ~parameters:[]
        ~attributes:(read_as "WireObject") [] rest validated
  | T.Alias (T.Source { held }) -> source name ~held
  | T.Map _ | T.Alias _ | T.Identifier _ | T.Json ->
      refuse "%s is not an object schema." name

(* A source of bytes: produced, a record of the function that opens them
   afresh, as a stream, and their length where it is known; and, where its
   schema says the host may hold it, held, a file the SDK opens and reads
   as it opens produced bytes. Of both kinds it is a closed record of the
   two. It is partial, so the SDK adds its constructor from whole bytes. *)
and source name ~held =
  let produced ~modifiers ~name ~base =
    C.Type
      {
        attributes = [];
        modifiers;
        kind = Record;
        name;
        generics = [];
        params =
          Some
            [
              {
                by = `Value;
                type_ = C.Generic ("global::System.Func", [ stream ]);
                name = "Open";
              };
              { by = `Value; type_ = C.Nullable (T "long"); name = "Length" };
            ];
        base;
        body = None;
      }
  in
  if not held then
    [ produced ~modifiers:[ Public; Sealed; Partial ] ~name ~base:None ]
  else
    [
      C.Type
        {
          attributes = [];
          modifiers = [ Public; Closed; Partial ];
          kind = Record;
          name;
          generics = [];
          params = None;
          base = None;
          body =
            Some
              ( Packed,
                [
                  C.Documented
                    ( "Bytes the host holds, a file, which the SDK opens and \
                       reads, from the first byte, each time they are sent. \
                       Their length is the file's size as the upload begins.",
                      C.Nested
                        (Type
                           {
                             attributes = [];
                             modifiers = [ Public; Sealed ];
                             kind = Record;
                             name = "Held";
                             generics = [];
                             params =
                               Some
                                 [
                                   {
                                     by = `Value;
                                     type_ = C.T "global::System.IO.FileInfo";
                                     name = "File";
                                   };
                                 ];
                             base = Some (C.T name);
                             body = None;
                           }) );
                  C.Documented
                    ( "Bytes the SDK opens and reads, from the first byte, \
                       each time they are sent: Open opens them afresh, and \
                       whoever calls it disposes what it returns; Length is \
                       how many bytes an opening reads, null where that is not \
                       known.",
                      C.Nested
                        (produced ~modifiers:[ Public; Sealed ] ~name:"Produced"
                           ~base:(Some (C.T name))) );
                ] );
        };
    ]

(* [name]'s validated [schema] with its allOf merged ([Normalize]). *)
and merged state name schema =
  match
    Normalize.normalize state.ids
      ~find:(fun r -> Ok (validated state (referenced state r)))
      schema
  with
  | Ok s -> s
  | Error message -> refuse "%s: %s" name message

(* A schema of one integer or boolean: a record of one [Value], read and
   written as that value. *)
and constant name (value : Schema.literal) =
  let literal : C.expr =
    match value with
    | Schema.Int_literal i -> Int i
    | Schema.Bool_literal b -> Bool b
    | Schema.String_literal _ ->
        refuse "%s: a constant of text is an enumeration." name
  in
  [
    C.Type
      {
        attributes =
          [
            {
              name = "global::Xynolog.Serialization.WireConstant";
              args = [ literal ];
            };
          ];
        modifiers = [ Public; Sealed ];
        kind = Record;
        name;
        generics = [];
        params = None;
        base = None;
        body =
          Some
            ( Packed,
              [
                C.Field
                  {
                    modifiers = [ Public; Static; Readonly ];
                    type_ = T name;
                    name = "Value";
                    value =
                      Some (New { type_ = None; args = Some []; init = None });
                  };
              ] );
      };
  ]

and enum name ~wired ~attributes ~docs values =
  let members =
    List.map
      (function
        | Schema.String_literal v -> v
        | Int_literal _ | Bool_literal _ ->
            refuse "%s: an enumeration contains a non-string." name)
      values
  in
  let constants = List.map enum_constant members in
  if
    List.length (List.sort_uniq String.compare constants) <> List.length members
  then refuse "%s has colliding C# enumeration names." name;
  [
    C.Enum
      {
        attributes;
        modifiers = [ Public ];
        name;
        members =
          List.mapi
            (fun i member ->
              ( Option.map (fun docs -> List.nth docs i) docs,
                (if wired then
                   [
                     {
                       C.name = json "Serialization.JsonStringEnumMemberName";
                       args = [ Str member ];
                     };
                   ]
                 else []),
                enum_constant member ))
            members;
      };
  ]

and object_ state name ~wired ~parameters ~attributes (members : T.member list)
    (rest : T.rest) validated =
  (* An object whose other members are anything keeps them as JSON; one whose
     other members are of a schema keeps them as that schema's type. *)
  let rest =
    match rest with
    | T.Open -> Some (C.T "string", element)
    | T.Of value ->
        Some
          (C.T "string", type_of state name "Value" (value, values_of validated))
    | T.Closed | T.Unstated -> None
  in
  (* A property another schema states is that schema's, and so are the
     models made in place of it: that schema is modelled first, from what
     Protocol writes of it. *)
  List.iter
    (fun (m : T.member) -> if m.owner <> name then ignore (named state m.owner))
    members;
  let fields =
    List.map
      (fun (m : T.member) ->
        let field = field_name name m.wire in
        let nullable = match m.ty with T.Nullable _ -> true | _ -> false in
        let type_ =
          type_of state m.owner field (m.ty, property_of m.wire validated)
        in
        (* A member of one value, required and not null, is that value. *)
        let constant =
          match (m.fixed, type_) with
          | Some fixed, C.T held when m.required && not nullable ->
              Some
                (C.Member
                   ( Name held,
                     match fixed with
                     | Schema.String_literal c -> enum_constant c
                     | Schema.Int_literal _ | Schema.Bool_literal _ -> "Value"
                   ))
          | Some _, _ when m.required && not nullable ->
              refuse "%s.%s: a constant of no declared type" name m.wire
          | _ -> None
        in
        {
          wire = m.wire;
          name = field;
          type_;
          required = m.required;
          nullable;
          constant;
        })
      members
  in
  let names = List.map (fun f -> f.name) fields in
  if
    List.length (List.sort_uniq String.compare names) <> List.length names
    || (Option.is_some rest && List.mem "AdditionalProperties" names)
  then refuse "%s has colliding C# property names." name;
  let wire_name f : C.attribute list =
    if wired then
      [ { name = "global::Xynolog.Serialization.Wire"; args = [ Str f.wire ] } ]
    else []
  in
  let members =
    List.concat_map
      (fun f ->
        match f.constant with
        | Some value ->
            [
              C.Expression_property
                {
                  attributes = wire_name f;
                  modifiers = [ Public ];
                  type_ = f.type_;
                  name = f.name;
                  value;
                };
            ]
        | None ->
            [
              C.Property
                {
                  attributes = wire_name f;
                  modifiers =
                    (if f.required then [ Public; Required ] else [ Public ]);
                  type_ =
                    (if (not f.required) || f.nullable then Nullable f.type_
                     else f.type_);
                  name = f.name;
                  accessors = [ Get; Init ];
                  value = None;
                };
            ])
      fields
    @
    match rest with
    | Some (key, value) ->
        [
          C.Property
            {
              attributes =
                [
                  { name = "global::Xynolog.Serialization.WireRest"; args = [] };
                ];
              modifiers = [ Public ];
              type_ = generic "IReadOnlyDictionary" [ key; value ];
              name = "AdditionalProperties";
              accessors = [ Get; Init ];
              value =
                Some
                  (New
                     {
                       type_ = Some (generic "Dictionary" [ key; value ]);
                       args = Some [];
                       init = None;
                     });
            };
        ]
    | None -> []
  in
  [
    C.Type
      {
        attributes;
        modifiers = [ Public; Sealed ];
        kind = Record;
        name;
        generics = type_params parameters;
        params = None;
        base = None;
        body = Some (Packed, members);
      };
  ]

(* A union: a case per member, named by its variant ([Typing]), and, where
   it is [wired], the signatures its converter reads a value by. A case holds
   its member as its [Value], but a generic union's case is its member, an
   object written in place, with its fields on the case, as each SDK whose
   cases are of their own states a generic union's. A generic union's
   converter is named its cases unbound. *)
and union state name ~wired ~parameters (u : T.union) validated =
  (match T.apart_by_pattern_only u with
  | Some (a, b) ->
      refuse
        "%s: its members %s and %s are told apart only by a pattern, which the \
         C# SDK does not read"
        name a b
  | None -> ());
  let cases =
    List.mapi
      (fun i (b : T.branch) ->
        let case = identifier (Text.pascal b.variant) in
        let validated = member_of i validated in
        ( case,
          match parameters with
          | [] -> Held (type_of state name b.variant (b.ty, validated))
          | _ -> Flat (flattened state name ~parameters case b validated) ))
      u.branches
  in
  let names = List.map fst cases in
  let case_type case =
    match parameters with
    | [] -> C.T (name ^ "." ^ case)
    | ps -> C.Member_type (C.Unbound (name, List.length ps), case)
  in
  let attribute : C.attribute =
    {
      name = "global::Xynolog.Serialization.WireUnion";
      args = List.map (fun case -> C.Typeof (case_type case)) names;
    }
  in
  let serialization = "global::Xynolog.Serialization." in
  let words ws = C.Collection (List.map (fun w -> C.Str w) ws) in
  let made type_ args =
    C.New
      {
        type_ = Option.map (fun t -> C.T (serialization ^ t)) type_;
        args = Some (List.map (fun a -> C.Arg a) args);
        init = None;
      }
  in
  let literal (l : Schema.literal) =
    match l with
    | Schema.String_literal s -> made (Some "Literal.Text") [ C.Str s ]
    | Schema.Int_literal n -> made (Some "Literal.Integer") [ C.Int n ]
    | Schema.Bool_literal b -> made (Some "Literal.Boolean") [ C.Bool b ]
  in
  let literals ls = C.Collection (List.map literal ls) in
  let stated f = function Some v -> f v | None -> C.Null in
  let signature (s : T.signature) =
    let kind =
      match s.kind with
      | T.Text_kind -> "Text"
      | T.Integer_kind -> "Integer"
      | T.Number_kind -> "Number"
      | T.Boolean_kind -> "Boolean"
      | T.List_kind -> "List"
      | T.Object_kind -> "Object"
      | T.Null_kind -> "Null"
      | T.Any_kind -> "Any"
    in
    made None
      [
        C.Name (serialization ^ "Kind." ^ kind);
        words s.required;
        stated words s.allowed;
        C.Collection
          (List.map (fun (p, vs) -> made None [ C.Str p; literals vs ]) s.fixed);
        stated literals s.values;
      ]
  in
  let members =
    C.Field
      {
        modifiers = [ Internal; Static; Readonly ];
        type_ = C.Array (C.Array (C.T (serialization ^ "Signature")));
        name = "Members";
        value =
          Some
            (C.Collection
               (List.map
                  (fun (b : T.branch) ->
                    C.Collection (List.map signature b.signature))
                  u.branches));
      }
  in
  [
    C.Type
      {
        attributes = (if wired then [ attribute ] else []);
        modifiers = [ Public; Closed ];
        kind = Record;
        name;
        generics = type_params parameters;
        params = None;
        base = None;
        body =
          Some
            ( Packed,
              (if wired then [ members ] else [])
              @ List.map
                  (function
                    | case, Held t ->
                        C.Nested
                          (Type
                             {
                               attributes = [];
                               modifiers = [ Public; Sealed ];
                               kind = Record;
                               name = case;
                               generics = [];
                               params =
                                 Some
                                   [
                                     { by = `Value; type_ = t; name = "Value" };
                                   ];
                               base = Some (of_parameters name parameters);
                               body = None;
                             })
                    | _, Flat decl -> C.Nested decl)
                  cases );
      };
  ]

(* The case [case] of the generic union [union]: its member [b], an object
   written in place, declared as the case. Its schema is validated by the
   name [Typing] gives the member, which is the union's and the case's, as
   the converter names a case's schema. *)
and flattened state union ~parameters case (b : T.branch) validated =
  match b.ty with
  | T.Inline ({ form = T.Record { members; rest }; composition = None; _ } as i)
    -> (
      if i.name <> union ^ case then
        refuse "%s: its member %s is named %s, not %s%s" union b.variant i.name
          union case;
      define state i.name validated;
      let wired = wire state ~in_place:true i.name (T.Inline i) in
      let attributes : C.attribute list =
        if wired then
          [ { name = "global::Xynolog.Serialization.WireObject"; args = [] } ]
        else []
      in
      match
        within state wired (fun () ->
            object_ state i.name ~wired ~parameters:[] ~attributes members rest
              validated)
      with
      | [ C.Type t ] ->
          C.Type
            { t with name = case; base = Some (of_parameters union parameters) }
      | _ -> refuse "%s: its member %s is no one record" union b.variant)
  | _ ->
      refuse
        "%s: its member %s is no object written in place, which each member of \
         a generic union is"
        union b.variant

type t = {
  models : (string * C.decl list) list;  (** By name. *)
  schemas : (string * Schema.t) list;
      (** Every schema the models are made from, as the SDK validates a value
          against it, in the order each was named. *)
  member_type : string -> string -> string option;
      (** The model of its own a member of a model is made as. *)
  held : (string * string) option -> T.ty -> C.type_;
      (** The type of a value of a type where it is stated: [owner]'s member
          [part], or alone. One the models declare no type of is refused. *)
  several_codes : (string * string list) list;
      (** Each code of several vocabularies among the schemas the models are
          made from, with its vocabularies, by name. *)
  holders : string list;
      (** The models of their own that hold a value of another type, by name. *)
}

(* The models of [typings]' schemas: [roots] are the schemas the models are
   made from, in order, each validated, and each what a [$ref] to where it
   is read from names; [made] are the bus's payload types beside them. *)
let make ~ids ~(typings : T.t list) ~roots ~made =
  let find name =
    match List.find_opt (fun (t : T.t) -> List.mem name t.names) typings with
    | Some t -> t.find name
    | None -> refuse "No component schema names %s." name
  in
  let state =
    {
      find;
      typings =
        {
          (List.hd typings) with
          names = List.concat_map (fun (t : T.t) -> t.names) typings;
          find;
        };
      validated = Hashtbl.create 1024;
      order = [];
      read_from = Hashtbl.create 1024;
      ids;
      written = Hashtbl.create 1024;
      holders = Hashtbl.create 16;
      inlined = Hashtbl.create 256;
      within = true;
      wired = Hashtbl.create 1024;
    }
  in
  try
    List.iter
      (fun (name, path, validated) ->
        Hashtbl.replace state.read_from path name;
        define state name validated)
      roots;
    List.iter (fun (name, validated) -> define state name validated) made;
    List.iter
      (fun name -> ignore (declare_named state name))
      (List.sort String.compare (List.rev state.order));
    Ok
      {
        models =
          Hashtbl.fold
            (fun name decls acc -> (name, decls) :: acc)
            state.written []
          |> List.sort (fun (a, _) (b, _) -> String.compare a b);
        schemas =
          List.rev
            (List.filter_map
               (fun name ->
                 if Hashtbl.find_opt state.wired name = Some false then None
                 else Some (name, validated state name))
               state.order);
        member_type =
          (fun owner property ->
            Hashtbl.find_opt state.inlined
              (owner ^ "." ^ field_name owner property));
        held =
          (fun at ty ->
            let declared = Hashtbl.length state.written in
            let type_ =
              try
                match at with
                | Some (owner, part) ->
                    type_of state owner part
                      (ty, property_of part (validated state owner))
                | None -> type_of state "" "" (ty, Schema.Schema Schema.empty)
              with Refused message -> Definitions.refuse "%s" message
            in
            if Hashtbl.length state.written <> declared then
              Definitions.refuse
                "a value of a type the C# models declare none of: %s"
                (C.type_text type_);
            type_);
        several_codes =
          List.filter_map
            (fun name ->
              Option.map
                (fun vocabularies -> (name, vocabularies))
                (T.several_vocabularies (state.find name).form))
            (List.sort String.compare
               (List.map (fun (name, _, _) -> name) roots));
        holders =
          List.sort String.compare
            (Hashtbl.fold (fun name () acc -> name :: acc) state.holders []);
      }
  with
  | Refused message -> Error message
  | Definitions.Refused message -> Error message
