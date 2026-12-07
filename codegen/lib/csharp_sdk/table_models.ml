(* A table's model, as Protocol's compiler derives it (Model), as the C# types
   the loader reads the table as, where Xynolog.Types has no type of the
   table's schema: a type of [namespace] per declaration, named for the
   table's model and then its own name, the table's own [t] its [Table]
   (Annotations_builder_cases' text_built is AnnotationsBuilderCasesTextBuilt,
   its t AnnotationsBuilderCasesTable). Each is read as the models of
   Xynolog.Types are read (Models): a record is a WireObject record of its
   members, each the property of its JSON member, a constant it requires a
   property of that value and one it may leave out one of whether it is
   stated; an enumeration is a WireEnum of its strings; and a variant a
   closed WireUnion of a case per constructor, each holding its payload as
   its Value, told apart by the signature the model's dispatch states. *)

module M = Xynolog_protocol_model.Model
module C = Csharp_syntax

let namespace = "Xynolog.Protocol"
let serialization = "global::Xynolog.Serialization."
let collections = "global::System.Collections.Generic."
let refuse fmt = Models.refuse fmt

(* The type [model]'s declaration [decl] is, by its name in [namespace]. *)
let name ~model decl =
  Text.pascal model ^ if decl = "t" then "Table" else Text.pascal decl

let qualified ~model decl = "global::" ^ namespace ^ "." ^ name ~model decl

let decl_name : M.decl -> string = function
  | Record (n, _) | Enum (n, _) | Variant (n, _) -> n

let constant_type : Yojson.Safe.t -> C.type_ = function
  | `String _ -> T "string"
  | `Bool _ -> T "bool"
  | `Int _ -> T "long"
  | other ->
      refuse "a constant of no string, boolean or integer: %s"
        (Yojson.Safe.to_string other)

let rec type_of ~model : M.ty -> C.type_ = function
  | String | Reference -> T "string"
  | Int -> T "long"
  | Float -> T "double"
  | Bool -> T "bool"
  | Json | Json_schema -> T "global::System.Text.Json.JsonElement"
  | Constant c -> constant_type c
  | List t -> Generic (collections ^ "IReadOnlyList", [ type_of ~model t ])
  | Map (((String | Named _) as k), v) ->
      Generic
        ( collections ^ "IReadOnlyDictionary",
          [ type_of ~model k; type_of ~model v ] )
  | Map _ -> refuse "%s: a map whose keys are no string and no enum" model
  | Nullable t -> nullable (type_of ~model t)
  | Named n -> T (qualified ~model n)

and nullable = function C.Nullable _ as t -> t | t -> C.Nullable t

let wire key : C.attribute =
  { name = serialization ^ "Wire"; args = [ Str key ] }

let read_as attribute : C.attribute =
  { name = serialization ^ attribute; args = [] }

let constant_value : Yojson.Safe.t -> C.expr = function
  | `String s -> Str s
  | `Bool b -> Bool b
  | `Int n -> Int n
  | other ->
      refuse "a constant of no string, boolean or integer: %s"
        (Yojson.Safe.to_string other)

let distinct what owner names =
  match
    List.filter
      (fun n -> List.length (List.filter (String.equal n) names) > 1)
      (List.sort_uniq String.compare names)
  with
  | [] -> ()
  | colliding ->
      refuse "%s has colliding C# %s names: %s" owner what
        (String.concat ", " colliding)

let record ~model owner (fields : M.field list) =
  let type_name = name ~model owner in
  let property (f : M.field) =
    let property_name = Models.field_name type_name f.key in
    match (f.ty, f.required) with
    | Constant c, true ->
        C.Expression_property
          {
            attributes = [ wire f.key ];
            modifiers = [ Public ];
            type_ = constant_type c;
            name = property_name;
            value = constant_value c;
          }
    | ty, required ->
        let type_ = type_of ~model ty in
        C.Property
          {
            attributes = [ wire f.key ];
            modifiers = (if required then [ Public; Required ] else [ Public ]);
            type_ = (if required then type_ else nullable type_);
            name = property_name;
            accessors = [ Get; Init ];
            value = None;
          }
  in
  distinct "property" type_name
    (List.map (fun (f : M.field) -> Models.field_name type_name f.key) fields);
  C.Type
    {
      attributes = [ read_as "WireObject" ];
      modifiers = [ Public; Sealed ];
      kind = Record;
      name = type_name;
      generics = [];
      params = None;
      base = None;
      body = Some (Packed, List.map property fields);
    }

let enum ~model owner cases =
  let type_name = name ~model owner in
  let constants = List.map (fun (_, v) -> Models.enum_constant v) cases in
  distinct "enumeration" type_name constants;
  C.Enum
    {
      attributes = [ read_as "WireEnum" ];
      modifiers = [ Public ];
      name = type_name;
      members =
        List.map
          (fun (_, v) ->
            ( None,
              [
                {
                  C.name =
                    "global::System.Text.Json.Serialization.JsonStringEnumMemberName";
                  args = [ Str v ];
                };
              ],
              Models.enum_constant v ))
          cases;
    }

(* A value of [kind], a JSON kind as Protocol's decoder names it, as a C#
   union's signature names it. *)
let kind = function
  | "String" -> "Text"
  | "Int" -> "Integer"
  | "Number" -> "Number"
  | "Bool" -> "Boolean"
  | "Array" -> "List"
  | "Object" -> "Object"
  | "Null" -> "Null"
  | other -> refuse "a value of no JSON kind C# reads: %s" other

let made type_ args =
  C.New
    {
      type_ = Option.map (fun t -> C.T (serialization ^ t)) type_;
      args = Some (List.map (fun a -> C.Arg a) args);
      init = None;
    }

let literal : Yojson.Safe.t -> C.expr = function
  | `String s -> made (Some "Literal.Text") [ Str s ]
  | `Bool b -> made (Some "Literal.Boolean") [ Bool b ]
  | `Int n -> made (Some "Literal.Integer") [ Int n ]
  | other ->
      refuse "a fixed value of no string, boolean or integer: %s"
        (Yojson.Safe.to_string other)

let words ws = C.Collection (List.map (fun w -> C.Str w) ws)

(* What tells a case's values from the other cases': the members an object
   requires, those it states and those it fixes, or the kinds of value it
   is, with the one value it is where its payload is a constant. *)
let signatures (c : M.case) =
  match c.dispatch with
  | Object { required; stated; fixed } ->
      [
        made None
          [
            C.Name (serialization ^ "Kind.Object");
            words required;
            words stated;
            C.Collection
              (List.map
                 (fun (property, v) ->
                   made None [ C.Str property; C.Collection [ literal v ] ])
                 fixed);
            C.Null;
          ];
      ]
  | Kind kinds ->
      let values =
        match c.payload with
        | Constant v -> C.Collection [ literal v ]
        | _ -> C.Null
      in
      List.map
        (fun k ->
          made None
            [
              C.Name (serialization ^ "Kind." ^ kind k);
              C.Collection [];
              C.Null;
              C.Collection [];
              values;
            ])
        kinds

(* A case's name: its constructor's, but [Value], what every case holds its
   payload as, is [ValueCase]. *)
let case_name (c : M.case) =
  match Models.identifier (Text.pascal c.name) with
  | "Value" -> "ValueCase"
  | name -> name

let variant ~model owner (cases : M.case list) =
  let type_name = name ~model owner in
  distinct "case" type_name ("Signatures" :: List.map case_name cases);
  C.Type
    {
      attributes =
        [
          {
            name = serialization ^ "WireUnion";
            args =
              List.map
                (fun c -> C.Typeof (C.T (type_name ^ "." ^ case_name c)))
                cases;
          };
        ];
      modifiers = [ Public; Closed ];
      kind = Record;
      name = type_name;
      generics = [];
      params = None;
      base = None;
      body =
        Some
          ( Packed,
            C.Field
              {
                modifiers = [ Internal; Static; Readonly ];
                type_ = C.Array (C.Array (C.T (serialization ^ "Signature")));
                name = "Signatures";
                value =
                  Some
                    (C.Collection
                       (List.map (fun c -> C.Collection (signatures c)) cases));
              }
            :: List.map
                 (fun (c : M.case) ->
                   C.Nested
                     (Type
                        {
                          attributes = [];
                          modifiers = [ Public; Sealed ];
                          kind = Record;
                          name = case_name c;
                          generics = [];
                          params =
                            Some
                              [
                                {
                                  by = `Value;
                                  type_ = type_of ~model c.payload;
                                  name = "Value";
                                };
                              ];
                          base = Some (T type_name);
                          body = None;
                        }))
                 cases );
    }

let declaration ~model : M.decl -> C.decl = function
  | Record (owner, fields) -> record ~model owner fields
  | Enum (owner, cases) -> enum ~model owner cases
  | Variant (owner, cases) -> variant ~model owner cases

(* [model]'s declarations, each a C# type, the table's own last; or why C#
   reads none of it so. *)
let declarations (model : M.model) =
  match
    let names =
      List.map (fun d -> name ~model:model.model_name (decl_name d)) model.decls
    in
    distinct "type" model.path names;
    List.map (declaration ~model:model.model_name) model.decls
  with
  | decls -> Ok decls
  | exception Models.Refused message -> Error message
  | exception Invalid_argument message -> Error message
