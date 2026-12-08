(* The Kotlin types of a table's model, for package xynolog.protocoldata:
   each declaration of the model Protocol's compiler derives from the
   table's schema (Model), named after the table, [owner]: its own [t] is
   [<owner>Table], each other declaration [<owner><Decl>]. The types are
   only read from the printed tree, and written back as they were read.

   A record is a data class, a property per member, named and renamed as
   xynolog.types' are ([Names.property_name]), and read strictly: a member
   the model does not state is refused. One the record requires is stated,
   as null or a value where it may be null; one it may leave out is null
   where it is not stated. A member that is JSON and may be left out keeps
   a stated null apart from one left out ([stated_json]). A constant is held
   as the value it is, checked as it is read.

   An enumeration is an enum class of the values it is, each as the wire
   spells it. A variant is a sealed interface, a class within it for each
   of its cases holding the case's payload as [value], read as the one case
   that admits the value, as Protocol's decoder reads a oneOf: an object by
   the members it requires, states and fixes, a value of another kind by its
   kind ([Signature], the SDK's SignatureUnionSerializer). *)

module K = Kotlin_syntax
module M = Xynolog_protocol_model.Model

let refuse = Names.refuse
let package = "xynolog.protocoldata"

(* The serializer of a member that is JSON and may be left out, which reads
   a stated null as JSON's null. *)
let stated_json = "StatedJsonSerializer"
let generated = K.annotation "Generated"
let serializable = K.annotation "Serializable"
let public_val = K.Bound { visibility = K.Public; mutable_ = false }
let t name = K.Type name

let serializable_with target =
  K.annotation
    ~args:[ K.arg ~label:"with" (K.Class_literal target) ]
    "Serializable"

(* The name of [owner]'s declaration [decl]: its own [t] is the table's. *)
let name ~owner decl =
  if decl = "t" then owner ^ "Table" else owner ^ Names.pascal decl

(* [name], of [home], as a type within a variant whose cases are named
   [cases]: qualified where a case, declared within the variant, is named as
   it is. *)
let within ~cases home name =
  if List.mem name cases then home ^ "." ^ name else name

let constant_type ~cases what (value : Yojson.Safe.t) =
  match value with
  | `String _ -> t (within ~cases "kotlin" "String")
  | `Int _ -> t (within ~cases "kotlin" "Long")
  | `Bool _ -> t (within ~cases "kotlin" "Boolean")
  | value ->
      refuse "%s: a constant %s, which Kotlin holds as no value" what
        (Yojson.Safe.to_string value)

let literal what (value : Yojson.Safe.t) : K.expr =
  match value with
  | `String s -> Str s
  | `Int n -> Long n
  | `Bool b -> Bool b
  | value ->
      refuse "%s: a constant %s, which Kotlin holds as no value" what
        (Yojson.Safe.to_string value)

(* The Kotlin type of a value of [ty], within a variant whose cases are
   named [cases]: JSON holds a null itself. *)
let rec type_of ~owner ~cases what (ty : M.ty) =
  let of_ = type_of ~owner ~cases what in
  match ty with
  | String | Reference -> t (within ~cases "kotlin" "String")
  | Int -> t (within ~cases "kotlin" "Long")
  | Float -> t (within ~cases "xynolog.types" "WireNumber")
  | Bool -> t (within ~cases "kotlin" "Boolean")
  | Json | Json_schema ->
      t (within ~cases "kotlinx.serialization.json" "JsonElement")
  | Constant value -> constant_type ~cases what value
  | List items ->
      K.Generic (within ~cases "kotlin.collections" "List", [ of_ items ])
  | Map (key, value) ->
      K.Generic
        (within ~cases "kotlin.collections" "Map", [ of_ key; of_ value ])
  | Nullable ((Json | Json_schema) as inner) -> of_ inner
  | Nullable inner -> K.Nullable (of_ inner)
  | Named decl -> t (within ~cases package (name ~owner decl))

(* The serializer of a value of [ty], within a variant whose cases are named
   [cases], named, so a number within another value is read and written as a
   number is. *)
let rec serializer_of ~owner ~cases what (ty : M.ty) =
  let of_ = serializer_of ~owner ~cases what in
  let serializer home name =
    K.call (K.Member (K.Name (within ~cases home name), "serializer")) []
  in
  match ty with
  | String | Reference | Constant (`String _) -> serializer "kotlin" "String"
  | Int | Constant (`Int _) -> serializer "kotlin" "Long"
  | Bool | Constant (`Bool _) -> serializer "kotlin" "Boolean"
  | Float -> K.Name (within ~cases "xynolog.types" "WireNumberSerializer")
  | Json | Json_schema -> serializer "kotlinx.serialization.json" "JsonElement"
  | Constant value ->
      refuse "%s: a constant %s, which Kotlin holds as no value" what
        (Yojson.Safe.to_string value)
  | List items ->
      K.call
        (K.Name
           (within ~cases "kotlinx.serialization.builtins" "ListSerializer"))
        [ of_ items ]
  | Map (key, value) ->
      K.call
        (K.Name (within ~cases "kotlinx.serialization.builtins" "MapSerializer"))
        [ of_ key; of_ value ]
  | Nullable ((Json | Json_schema) as inner) -> of_ inner
  | Nullable inner -> K.Member (of_ inner, "nullable")
  | Named decl -> serializer package (name ~owner decl)

let doc text = K.Doc text

(* The check a constant member's value is read under, where the record holds
   one. *)
let constant_check ~owner (f : M.field) value =
  let property = Names.property_name f.key in
  let is_it = K.Binary (K.Name property, K.Eq, literal owner value) in
  K.Do
    (K.call
       ~lambda:
         (K.Lambda
            ( [],
              K.Str
                (Printf.sprintf "%s states %s as %s" owner f.key
                   (Yojson.Safe.to_string value)) ))
       (K.Name "require")
       [
         (if f.required then is_it
          else K.Binary (K.Binary (K.Name property, K.Eq, K.Null), K.Or, is_it));
       ])

let record ~owner decl (fields : M.field list) =
  let kotlin = name ~owner decl in
  let about =
    doc
      (if decl = "t" then "The table, as its schema's model states it."
       else Printf.sprintf "`%s` of the model of %s." decl owner)
  in
  let property (f : M.field) =
    let what = kotlin ^ "." ^ f.key in
    let type_ = type_of ~owner ~cases:[] what f.ty in
    let property = Names.property_name f.key in
    let renamed =
      if property = f.key then []
      else [ K.annotation ~args:[ K.arg (K.Str f.key) ] "SerialName" ]
    in
    match (f.required, f.ty) with
    | true, _ -> K.param ~annotations:renamed ~binding:public_val property type_
    | false, (Json | Json_schema | Nullable (Json | Json_schema)) ->
        K.param
          ~annotations:(renamed @ [ serializable_with stated_json ])
          ~binding:public_val ~default:K.Null property (K.Nullable type_)
    | false, Nullable _ ->
        refuse "%s: a member that may be left out and may be null" what
    | false, _ ->
        K.param ~annotations:renamed ~binding:public_val ~default:K.Null
          property (K.Nullable type_)
  in
  let params = List.map property fields in
  let names = List.map (fun (p : K.param) -> p.name) params in
  List.iteri
    (fun i n ->
      if List.mem n (List.filteri (fun j _ -> j < i) names) then
        refuse "%s: two properties are named %s in Kotlin" kotlin n)
    names;
  let checks =
    List.filter_map
      (fun (f : M.field) ->
        match f.ty with
        | Constant value -> Some (constant_check ~owner:kotlin f value)
        | _ -> None)
      fields
  in
  match params with
  | [] ->
      [
        K.class_ ~about
          ~annotations:[ generated; serializable ]
          ~visibility:K.Public K.Data_object kotlin;
      ]
  | params ->
      [
        K.class_ ~about
          ~annotations:[ generated; serializable ]
          ~visibility:K.Public ~constructor:(K.constructor params)
          ~members:(if checks = [] then [] else [ K.Init checks ])
          K.Data_class kotlin;
      ]

let enumeration ~owner decl (cases : (string * string) list) =
  let kotlin = name ~owner decl in
  let entries =
    List.map
      (fun (_, value) ->
        let variant = Names.variant_of value in
        K.entry
          ~annotations:
            (if variant = value then []
             else [ K.annotation ~args:[ K.arg (K.Str value) ] "SerialName" ])
          ~args:[ K.Str value ] variant)
      cases
  in
  let names = List.map (fun (e : K.entry) -> e.entry) entries in
  List.iteri
    (fun i n ->
      if List.mem n (List.filteri (fun j _ -> j < i) names) then
        refuse "%s: two values are both the constant %s" kotlin n)
    names;
  [
    K.class_
      ~about:(doc (Printf.sprintf "`%s` of the model of %s." decl owner))
      ~annotations:[ generated; serializable ]
      ~visibility:K.Public
      ~constructor:
        (K.constructor
           [
             K.param
               ~about:(doc "The value as the wire spells it.")
               ~binding:public_val "value" (t "String");
           ])
      ~entries K.Enum_class kotlin;
  ]

(* The kind of JSON value a case of another kind than an object is, as the
   SDK's [Kind] names it. *)
let kind what = function
  | "String" -> "TEXT"
  | "Int" -> "INTEGER"
  | "Number" -> "NUMBER"
  | "Bool" -> "BOOLEAN"
  | "Array" -> "LIST"
  | "Null" -> "NULL"
  | "Object" -> "OBJECT"
  | other ->
      refuse "%s: a case of the kind %s, which Kotlin does not know" what other

let list = function
  | [] -> K.call (K.Name "emptyList") []
  | items -> K.call (K.Name "listOf") items

let words ws = list (List.map (fun w -> K.Str w) ws)

let signature_literal what (value : Yojson.Safe.t) =
  match value with
  | `String s -> K.call (K.Name "Literal.Text") [ K.Str s ]
  | `Int n -> K.call (K.Name "Literal.Integer") [ K.Int n ]
  | `Bool b -> K.call (K.Name "Literal.Boolean") [ K.Bool b ]
  | value ->
      refuse "%s: a fixed value %s, which a signature does not state" what
        (Yojson.Safe.to_string value)

let signature ~kind ~required ~allowed ~fixed ~values =
  K.named_call ~layout:K.Lines (K.Name "Signature")
    [
      ("kind", K.Name ("Kind." ^ kind));
      ("required", required);
      ("allowed", allowed);
      ("fixed", fixed);
      ("values", values);
    ]

(* What [case] admits, as SignatureUnionSerializer reads it. *)
let signatures what (case : M.case) =
  match case.dispatch with
  | Object { required; stated; fixed } ->
      [
        signature ~kind:"OBJECT" ~required:(words required)
          ~allowed:(words stated)
          ~fixed:
            (list
               (List.map
                  (fun (member, value) ->
                    K.Binary
                      (K.Str member, K.To, list [ signature_literal what value ]))
                  fixed))
          ~values:K.Null;
      ]
  | Kind kinds ->
      let values =
        match case.payload with
        | Constant value -> list [ signature_literal what value ]
        | _ -> K.Null
      in
      List.map
        (fun k ->
          signature ~kind:(kind what k) ~required:(list []) ~allowed:K.Null
            ~fixed:(list []) ~values)
        kinds

let variant ~owner decl (cases : M.case list) =
  let kotlin = name ~owner decl in
  let what = kotlin in
  let named = List.map (fun (c : M.case) -> Names.pascal c.name) cases in
  let case (c : M.case) =
    let case_name = Names.pascal c.name in
    if case_name = kotlin then
      refuse "%s: a case is named as the variant it is of" kotlin;
    let payload =
      type_of ~owner ~cases:named (kotlin ^ "." ^ case_name) c.payload
    in
    let qualified = kotlin ^ "." ^ case_name in
    K.class_
      ~about:
        (doc (Printf.sprintf "The case %s: its payload, as `value`." c.name))
      ~annotations:[ serializable_with (qualified ^ ".Serializer") ]
      ~visibility:K.Public
      ~constructor:
        (K.constructor ~layout:K.Inline
           [ K.param ~binding:public_val "value" payload ])
      ~supers:[ K.super (t kotlin) ]
      ~members:
        [
          K.class_ ~visibility:K.Internal
            ~supers:
              [
                K.super
                  ~args:
                    [
                      K.arg (K.Class_literal qualified);
                      K.arg (serializer_of ~owner ~cases:named what c.payload);
                      K.arg
                        (K.Lambda ([], K.call (K.Name qualified) [ K.Name "it" ]));
                      K.arg (K.Reference (qualified, "value"));
                    ]
                  (K.Generic ("WrapperSerializer", [ t qualified; payload ]));
              ]
            K.Object "Serializer";
        ]
      K.Data_class case_name
  in
  List.iteri
    (fun i n ->
      if List.mem n (List.filteri (fun j _ -> j < i) named) then
        refuse "%s: two cases are named %s in Kotlin" kotlin n;
      if n = "Serializer" then
        refuse "%s: a case is named Serializer, as each case's serializer is"
          kotlin)
    named;
  let serializer = kotlin ^ "Serializer" in
  [
    K.class_
      ~about:
        (doc
           (Printf.sprintf
              "`%s` of the model of %s: one of its cases, the one the value is."
              decl owner))
      ~annotations:[ generated; serializable_with serializer ]
      ~visibility:K.Public ~members:(List.map case cases) K.Sealed_interface
      kotlin;
    K.class_ ~visibility:K.Internal
      ~supers:
        [
          K.super ~layout:K.Lines
            ~args:
              [
                K.arg (K.Class_literal kotlin);
                K.arg ~label:"members"
                  (K.call ~layout:K.Lines (K.Name "listOf")
                     (List.map
                        (fun c ->
                          K.call ~layout:K.Lines (K.Name "listOf")
                            (signatures what c))
                        cases));
                K.arg ~label:"variants"
                  (K.Lambda
                     ( [],
                       K.call ~layout:K.Lines (K.Name "listOf")
                         (List.map
                            (fun n ->
                              K.call
                                (K.Name (kotlin ^ "." ^ n ^ ".serializer"))
                                [])
                            named) ));
              ]
            (K.Generic ("SignatureUnionSerializer", [ t kotlin ]));
        ]
      K.Object serializer;
  ]

(* The declarations of [model], each a type named after [owner]. *)
let decls ~owner (model : M.model) =
  List.concat_map
    (function
      | M.Record (decl, fields) -> record ~owner decl fields
      | Enum (decl, cases) -> enumeration ~owner decl cases
      | Variant (decl, cases) -> variant ~owner decl cases)
    model.decls

(* The name of [owner]'s own type, its table's. *)
let table ~owner = name ~owner "t"

(* [xynolog.types.Foo] as [Foo]. *)
let after_package name =
  match String.rindex_opt name '.' with
  | None -> name
  | Some i -> String.sub name (i + 1) (String.length name - i - 1)

(* The names [decls] declare at the top of their package. *)
let declared decls =
  List.filter_map
    (function K.Class_decl { name; _ } -> Some name | _ -> None)
    decls

(* [names], each declared once in the package. *)
let distinct names =
  List.iteri
    (fun i n ->
      if List.mem n (List.filteri (fun j _ -> j < i) names) then
        refuse "%s declares %s twice" package n)
    names
