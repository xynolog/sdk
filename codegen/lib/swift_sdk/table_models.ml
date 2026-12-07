(* The Swift types of a table's model, for enum ProtocolData: each
   declaration of the model Protocol's compiler derives from the table's
   schema (Model), named after the table's model, [owner]: its own [t] is
   [<Owner>Table], each other [<Owner><Decl>]. A record is a struct that reads
   each member by its JSON name (Coding.swift), refuses a member it does not
   name, holds a member the record may leave out as optional, and checks a
   constant it requires rather than holding it. An enumeration is the
   models' ([Models.enumeration]). A variant is an enum of a case per
   member, read as the one member UnionSignature finds, as Protocol's decoder
   reads a oneOf: an object by the members it requires, states and fixes, a
   value of another kind by its kind. Each is Codable, so a test can hand a
   value to the SDK as the SDK's own type through its JSON, and Hashable, so
   it compares. *)

module S = Swift_syntax
module M = Xynolog_protocol_model.Model

let refuse = Definitions.refuse

(* The Swift name of the declaration [decl] of [owner]'s model. *)
let name ~owner decl =
  Text.pascal owner ^ if decl = "t" then "Table" else Text.pascal decl

let in_data n = "ProtocolData." ^ n
let json_value = Models.json_value

(* The Swift type of a value of [ty], [what] where it is held; one that may
   be null is optional, but JSON, which holds null itself. *)
let rec type_of ~owner what (ty : M.ty) =
  match ty with
  | M.String | Reference -> S.Named "String"
  | Int -> S.Named "Int"
  | Float -> S.Named "Double"
  | Bool -> S.Named "Bool"
  | Json | Json_schema -> json_value
  | Constant value ->
      refuse "%s: the constant %s, held where Swift holds no constant" what
        (Yojson.Safe.to_string value)
  | List items -> S.Array_of (type_of ~owner what items)
  | Map (key, value) ->
      S.Dictionary_of (type_of ~owner what key, type_of ~owner what value)
  | Nullable (Json | Json_schema) -> json_value
  | Nullable (Nullable _) -> refuse "%s: null that may be null" what
  | Nullable inner -> S.Optional (type_of ~owner what inner)
  | Named decl -> S.Named (name ~owner decl)

(* A constant's value as a Swift literal. *)
let literal what (value : Yojson.Safe.t) =
  match value with
  | `String text -> S.String text
  | `Int i -> S.Int i
  | `Bool b -> S.Bool b
  | value ->
      refuse "%s: the constant %s, which Swift states no literal of" what
        (Yojson.Safe.to_string value)

(* The same constant as UnionSignature states one. *)
let signature_literal what (value : Yojson.Safe.t) =
  match value with
  | `String text -> Models.call (S.Implicit_member "text") [ S.String text ]
  | `Int i -> Models.call (S.Implicit_member "integer") [ S.Int i ]
  | `Bool b -> Models.call (S.Implicit_member "boolean") [ S.Bool b ]
  | value ->
      refuse "%s: the value %s, which UnionSignature states no literal of" what
        (Yojson.Safe.to_string value)

let distinct what names =
  List.iteri
    (fun i n ->
      if List.mem n (List.filteri (fun j _ -> j < i) names) then
        refuse "%s: two are named %s in Swift" what n)
    names

let name_ = Models.name
let member = Models.member
let self_ = Models.self_
let call = Models.call
let arg = Models.arg
let labelled = Models.labelled
let try_ = Models.try_
let assign = Models.assign
let declare = Models.decl
let unlabelled value = { S.label = None; value }

let container keyed =
  labelled
    (member (name_ keyed) "container")
    [ arg "keyedBy" (Models.type_self (S.Named "WireKey")) ]

(* How a record holds [field]: a constant it requires it checks and holds
   not ([M.holds_value]); one it may leave out it holds as whether it is
   stated; any other member as its type, optional where the record may leave
   it out. *)
type held =
  | Checked of Yojson.Safe.t
  | Stated of Yojson.Safe.t
  | Value of { type_ : S.type_; required : bool }

let held ~owner what (field : M.field) =
  match field.ty with
  | Constant value when not (M.holds_value field) -> Checked value
  | Constant value -> Stated value
  | Nullable (Json | Json_schema) when not field.required ->
      Value { type_ = S.Optional json_value; required = false }
  | Nullable _ when not field.required ->
      refuse
        "%s: %s may be left out and may be null, which one optional in Swift \
         does not tell apart"
        what field.key
  | ty when field.required ->
      Value
        { type_ = type_of ~owner (what ^ "." ^ field.key) ty; required = true }
  | ty ->
      Value
        {
          type_ = S.Optional (type_of ~owner (what ^ "." ^ field.key) ty);
          required = false;
        }

let record ~owner decl (fields : M.field list) =
  let n = name ~owner decl in
  let fields =
    List.map
      (fun (f : M.field) ->
        (f.key, Models.member_name f.key, held ~owner n f, f))
      fields
  in
  distinct n (List.map (fun (_, m, _, _) -> m) fields);
  let property m type_ =
    declare [ "public" ]
      (S.Property { var = false; name = m; type_ = Some type_; value = None })
  in
  let stored =
    List.filter_map
      (fun (_, m, held, _) ->
        match held with
        | Checked _ -> None
        | Stated _ -> Some (property m (S.Named "Bool"))
        | Value { type_; _ } -> Some (property m type_))
      fields
  in
  let keys =
    S.Array (S.Inline, List.map (fun (key, _, _, _) -> S.String key) fields)
  in
  let c = name_ "c" in
  let on_c f args = S.Expr (try_ (labelled (member c f) args)) in
  let decoding =
    S.Let
      {
        var = false;
        name = "c";
        type_ = None;
        value = try_ (container "decoder");
      }
    :: on_c "refuseUnknown" [ unlabelled keys; arg "in" (S.String (in_data n)) ]
    :: List.map
         (fun (key, m, held, _) ->
           match held with
           | Checked value ->
               on_c "fixed"
                 [ unlabelled (S.String key); unlabelled (literal n value) ]
           | Stated value ->
               assign (self_ m)
                 (try_
                    (call (member c "statesFixed")
                       [ S.String key; literal n value ]))
           | Value { required; _ } ->
               assign (self_ m)
                 (try_
                    (call
                       (member c (if required then "value" else "ifPresent"))
                       [ S.String key ])))
         fields
  in
  let encoding =
    (if fields = [] then assign S.Discard (container "encoder")
     else
       S.Let
         { var = true; name = "c"; type_ = None; value = container "encoder" })
    :: List.map
         (fun (key, m, held, _) ->
           let as_ = arg "as" (S.String key) in
           match held with
           | Checked value ->
               on_c "encode" [ unlabelled (literal n value); as_ ]
           | Stated value ->
               S.If
                 {
                   conditions = [ S.Is (self_ m) ];
                   body =
                     Models.inline_block
                       [ on_c "encode" [ unlabelled (literal n value); as_ ] ];
                   else_ = None;
                 }
           | Value { required = true; _ } ->
               on_c "encode" [ unlabelled (self_ m); as_ ]
           | Value { required = false; _ } ->
               on_c "encodeIfPresent" [ unlabelled (self_ m); as_ ])
         fields
  in
  [
    declare
      ~doc:
        [
          (if decl = "t" then
             "The table, as its schema's model `" ^ owner ^ "` states it."
           else "`" ^ decl ^ "` of the model `" ^ owner ^ "`.");
        ]
      [ "public" ]
      (S.Struct
         {
           name = n;
           generics = [];
           inherits = Models.schema_value;
           layout = S.Lines;
           members =
             stored
             @ [
                 Models.decoding_init decoding;
                 Models.encoding_func S.Lines encoding;
               ];
         });
  ]

(* The kinds of value UnionSignature tells apart, by the names Protocol's
   decoder gives them ([M.dispatch]'s [Kind]). *)
let kind what = function
  | "String" -> "text"
  | "Int" -> "integer"
  | "Number" -> "number"
  | "Bool" -> "boolean"
  | "Array" -> "list"
  | "Object" -> "object"
  | "Null" -> "null"
  | other ->
      refuse "%s: a value of the kind %s, which Swift does not name" what other

(* What each member of a variant admits, as UnionSignature reads it: an
   object, the members it requires, those it states, which are all it may
   carry, and those it fixes; a value of another kind, that kind, and, of a
   member that is one value, that value. *)
let signatures what (cases : M.case list) =
  let words ws = S.Array (S.Inline, List.map (fun w -> S.String w) ws) in
  let signature ~kind ~required ~allowed ~fixed ~values =
    labelled (name_ "UnionSignature")
      [
        arg "kind" (S.Implicit_member kind);
        arg "required" (words required);
        arg "allowed" allowed;
        arg "fixed" (S.Array (S.Inline, fixed));
        arg "values" values;
      ]
  in
  S.Array
    ( S.Lines,
      List.map
        (fun (c : M.case) ->
          match c.dispatch with
          | Object { required; stated; fixed } ->
              S.Array
                ( S.Lines,
                  [
                    signature ~kind:"object" ~required ~allowed:(words stated)
                      ~fixed:
                        (List.map
                           (fun (property, value) ->
                             labelled (S.Implicit_member "init")
                               [
                                 arg "property" (S.String property);
                                 arg "values"
                                   (S.Array
                                      ( S.Inline,
                                        [ signature_literal what value ] ));
                               ])
                           fixed)
                      ~values:S.Nil;
                  ] )
          | Kind kinds ->
              S.Array
                ( S.Lines,
                  List.map
                    (fun k ->
                      let values =
                        match c.payload with
                        | Constant `Null -> S.Nil
                        | Constant value ->
                            S.Array (S.Inline, [ signature_literal what value ])
                        | _ -> S.Nil
                      in
                      signature ~kind:(kind what k) ~required:[] ~allowed:S.Nil
                        ~fixed:[] ~values)
                    kinds ))
        cases )

(* A variant's case: its constructor's name in lowerCamelCase. *)
let case_label (c : M.case) =
  Models.member_name (String.uncapitalize_ascii c.name)

let variant ~owner decl (cases : M.case list) =
  let n = name ~owner decl in
  if cases = [] then refuse "%s: a variant of no case" n;
  let variants =
    List.map
      (fun (c : M.case) ->
        ( case_label c,
          match c.payload with
          | Constant value -> `Constant value
          | payload -> `Holds (type_of ~owner (n ^ "." ^ c.name) payload) ))
      cases
  in
  distinct n (List.map fst variants);
  let members =
    declare [ "static" ]
      (S.Property
         {
           var = false;
           name = "members";
           type_ = Some (S.Array_of (S.Array_of (S.Named "UnionSignature")));
           value = Some (signatures n cases);
         })
  in
  let read (label, held) =
    S.Tuple
      [
        S.String label;
        (match held with
        | `Constant _ ->
            S.Closure
              {
                params = [ "_" ];
                layout = S.Inline;
                body = [ S.Expr (member (name_ "Self") label) ];
              }
        | `Holds type_ ->
            S.Closure
              {
                params = [ "decoder" ];
                layout = S.Inline;
                body =
                  [
                    S.Expr
                      (try_
                         (call
                            (member (name_ "Self") label)
                            [
                              labelled (S.Type_value type_)
                                [ arg "from" (name_ "decoder") ];
                            ]));
                  ];
              });
      ]
  in
  let decoding =
    [
      assign (name_ "self")
        (try_
           (labelled
              (member (name_ "UnionSignature") "decode")
              [
                arg "from" (name_ "decoder");
                arg "union" (S.String (in_data n));
                arg "members" (member (name_ "Self") "members");
                arg "variants" (S.Array (S.Lines, List.map read variants));
              ]));
    ]
  in
  let single = name_ "c" in
  let encoding =
    S.Switch
      {
        subject = name_ "self";
        layout = S.Lines;
        cases =
          List.map
            (fun (label, held) ->
              match held with
              | `Holds _ ->
                  {
                    S.patterns =
                      [ call (S.Implicit_member label) [ S.Bind "value" ] ];
                    body =
                      [
                        S.Expr
                          (try_
                             (labelled
                                (member (name_ "value") "encode")
                                [ arg "to" (name_ "encoder") ]));
                      ];
                  }
              | `Constant value ->
                  {
                    S.patterns = [ S.Implicit_member label ];
                    body =
                      [
                        S.Let
                          {
                            var = true;
                            name = "c";
                            type_ = None;
                            value =
                              call
                                (member (name_ "encoder") "singleValueContainer")
                                [];
                          };
                        S.Expr
                          (try_
                             (match value with
                             | `Null -> call (member single "encodeNil") []
                             | value ->
                                 call (member single "encode")
                                   [ literal n value ]));
                      ];
                  })
            variants;
      }
  in
  [
    declare
      ~doc:
        [
          "`" ^ decl ^ "` of the model `" ^ owner
          ^ "`: one of its members, read as the one UnionSignature finds.";
        ]
      [ "public"; "indirect" ]
      (S.Enum
         {
           name = n;
           generics = [];
           inherits = Models.schema_value;
           layout = S.Lines;
           members =
             List.map
               (fun (label, held) ->
                 declare []
                   (S.Case
                      {
                        name = label;
                        value =
                          (match held with
                          | `Constant _ -> S.Bare
                          | `Holds type_ -> S.Associated [ (None, type_) ]);
                      }))
               variants
             @ [
                 members;
                 Models.decoding_init decoding;
                 Models.encoding_func S.Lines [ encoding ];
               ];
         });
  ]

(* The enumerations of [model] that key a map, which Swift reads from a JSON
   object only where they are CodingKeyRepresentable. *)
let keys (model : M.model) =
  let rec of_ty = function
    | M.Map (Named key, value) -> key :: of_ty value
    | Map (_, value) | List value | Nullable value -> of_ty value
    | String | Int | Float | Bool | Json | Json_schema | Reference | Constant _
    | Named _ ->
        []
  in
  List.concat_map
    (function
      | M.Record (_, fields) ->
          List.concat_map (fun (f : M.field) -> of_ty f.ty) fields
      | Variant (_, cases) ->
          List.concat_map (fun (c : M.case) -> of_ty c.payload) cases
      | Enum _ -> [])
    model.decls

let enumeration ~owner ~keys decl (cases : (string * string) list) =
  [
    {
      (Models.enumeration ~modifiers:[ "public" ] (name ~owner decl)
         (List.map (fun (_, value) -> Schema.String_literal value) cases)
         None ~text:true ~key:(List.mem decl keys))
      with
      S.doc = [ "`" ^ decl ^ "` of the model `" ^ owner ^ "`." ];
    };
  ]

(* The declarations of [model], each a type named after its model. *)
let decls (model : M.model) =
  let owner = model.model_name in
  let keys = keys model in
  List.concat_map
    (function
      | M.Record (decl, fields) -> record ~owner decl fields
      | Enum (decl, cases) -> enumeration ~owner ~keys decl cases
      | Variant (decl, cases) -> variant ~owner decl cases)
    model.decls

(* The name of each type [decls] declares. *)
let declared decls =
  List.filter_map
    (fun (d : S.decl) ->
      match d.body with
      | S.Struct { name; _ } | Enum { name; _ } -> Some name
      | _ -> None)
    decls
