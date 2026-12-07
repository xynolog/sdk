(* A table's model, as Protocol's compiler derives it (Model), as the Haskell
   types Xynolog.ProtocolData reads the table as, where the SDK has no type
   of the table's schema: a type per declaration, named for the table's model
   and then its own name, the table's own [t] its [Table] (retry_cases'
   rules_item is RetryCasesRulesItem, its t RetryCasesTable), each with the
   FromJSON and ToJSON the SDK's models have ([Models]).

   A record's field is named as the models name one, by its JSON member. A
   record holds each member its model holds a value of ([M.holds_value]): a
   constant it requires it holds the row to as it reads it, writes as it
   writes the row, and gives, as a text, an integer or a boolean, by a
   function named as a field is, from the record; and one it may leave out
   it holds as whether it is stated. It refuses a member its model does not
   state. An enumeration is
   the models' own. A variant is a constructor of each case, holding its
   payload, or none where the payload is a constant, read as the case whose
   signature, as its dispatch states it, admits the value, as a union of the
   models is. A string, integer, number and boolean are Text, Integer,
   Scientific and Bool; JSON is Value; a value that may be null is a Maybe;
   and a map is a KM.KeyMap, or a Map.Map by an enumeration's type where its
   keys are one's, as the models' maps are. *)

module M = Xynolog_protocol_model.Model
module H = Haskell_syntax

let ( let* ) = Result.bind

(* Each of [results], or the first refusal. *)
let all results =
  List.fold_right
    (fun result found ->
      let* found = found in
      let* x = result in
      Ok (x :: found))
    results (Ok [])

(* The type [model]'s declaration [decl] is. *)
let name ~model decl =
  Text.pascal model ^ if decl = "t" then "Table" else Text.pascal decl

let literal ~model : Yojson.Safe.t -> (Schema.literal, string) result = function
  | `String s -> Ok (Schema.String_literal s)
  | `Int n -> Ok (Int_literal n)
  | `Bool b -> Ok (Bool_literal b)
  | v ->
      Error
        (model ^ ": a constant of no string, integer or boolean, "
       ^ Yojson.Safe.to_string v)

let value ~model v = Result.map Models.literal_value (literal ~model v)

(* A constant, as the Haskell value of its type it is. *)
let haskell_value : Schema.literal -> H.type_ * H.expr = function
  | String_literal s -> (T_name "Text", Str s)
  | Int_literal n -> (T_name "Integer", Int n)
  | Bool_literal b -> (T_name "Bool", Name (if b then "True" else "False"))

let rec type_of ~model : M.ty -> (H.type_, string) result = function
  | String | Reference -> Ok (H.T_name "Text")
  | Int -> Ok (T_name "Integer")
  | Float -> Ok (T_name "Scientific")
  | Bool -> Ok (T_name "Bool")
  | Json | Json_schema -> Ok (T_name "Value")
  | Constant v ->
      Error
        (model ^ ": the constant " ^ Yojson.Safe.to_string v
       ^ " in place, which no member or case holds")
  | List t -> Result.map (fun t -> H.T_list t) (type_of ~model t)
  | Map (String, v) ->
      Result.map (fun v -> H.T_apply ("KM.KeyMap", [ v ])) (type_of ~model v)
  | Map (Named key, v) ->
      Result.map
        (fun v -> H.T_apply ("Map.Map", [ T_name (name ~model key); v ]))
        (type_of ~model v)
  | Map _ -> Error (model ^ ": a map whose keys are no string and no enum's")
  | Nullable t ->
      Result.map (fun t -> H.T_apply ("Maybe", [ t ])) (type_of ~model t)
  | Named decl -> Ok (T_name (name ~model decl))

(* What a record makes of one of its members: a field it holds, of a type,
   with how its reader reads it and its writer writes it; or a constant it
   holds the row to, with how its writer writes it. *)
type member =
  | Held of string * H.type_ * H.expr * H.expr
  | Checked of H.expr * H.expr * H.decl

(* The constructor of the variant [decl]'s case [c]. *)
let case_constructor ~model decl (c : M.case) =
  name ~model decl ^ Text.pascal c.name

(* What constructs the record [type_name]: its name, or Mk and its name where
   it is written in place as a variant's case, whose constructor has its
   name, as the models construct a union's member written in place. *)
let constructed ~cases type_name =
  if List.mem type_name cases then "Mk" ^ type_name else type_name

let record ~model ~cases decl (fields : M.field list) =
  let type_name = name ~model decl in
  let constructor = constructed ~cases type_name in
  let field (f : M.field) = H.field type_name f.key in
  let held (f : M.field) = H.Apply (Name (field f), [ Name "value" ]) in
  let* members =
    all
      (List.map
         (fun (f : M.field) ->
           match (f.ty, f.required) with
           | Constant c, true ->
               let* l = literal ~model c in
               let v = Models.literal_value l in
               let t, given = haskell_value l in
               Ok
                 (Checked
                    ( H.Apply (Name "constant", [ Name "fields"; Str f.key; v ]),
                      H.List [ Tuple [ Str f.key; v ] ],
                      H.Value
                        {
                          about = [];
                          name = field f;
                          type_ = T_fun (T_name type_name, t);
                          clauses =
                            [ { patterns = [ Otherwise ]; body = given } ];
                        } ))
           | Constant c, false ->
               let* v = value ~model c in
               Ok
                 (Held
                    ( field f,
                      H.T_name "Bool",
                      H.Apply
                        (Name "statedConstant", [ Name "fields"; Str f.key; v ]),
                      H.If (held f, List [ Tuple [ Str f.key; v ] ], List []) ))
           | Nullable inner, true ->
               let* t = type_of ~model inner in
               let t, read, write =
                 Models.member ~row:"fields" ~key:f.key ~held:(held f)
                   ~nullable:true ~mandatory:true t
               in
               Ok (Held (field f, t, read, write))
           | ty, mandatory ->
               let* t = type_of ~model ty in
               let t, read, write =
                 Models.member ~row:"fields" ~key:f.key ~held:(held f)
                   ~nullable:false ~mandatory t
               in
               Ok (Held (field f, t, read, write)))
         fields)
  in
  let held_fields =
    List.filter_map
      (function Held (f, t, read, _) -> Some (f, t, read) | Checked _ -> None)
      members
  in
  let checks =
    List.filter_map
      (function Checked (check, _, _) -> Some check | Held _ -> None)
      members
    @ [
        H.Apply
          ( Name "onlyMembers",
            [
              List (List.map (fun (f : M.field) -> H.Str f.key) fields);
              Name "fields";
            ] );
      ]
  in
  let after = List.map (fun check -> ("<*", check)) checks in
  let reader =
    match held_fields with
    | [] -> H.Infix (Apply (Name "pure", [ Name constructor ]), after)
    | (_, _, first) :: rest ->
        H.Infix
          ( Name constructor,
            (("<$>", first) :: List.map (fun (_, _, read) -> ("<*>", read)) rest)
            @ after )
  in
  let written =
    List.map
      (function Held (_, _, _, write) | Checked (_, write, _) -> write)
      members
  in
  Ok
    ([
       (match held_fields with
       | [] ->
           H.data type_name ~deriving:[ "Eq"; "Show" ]
             [ H.constructor constructor ]
       | held ->
           H.record type_name ~constructor ~deriving:[ "Eq"; "Show" ]
             (List.map (fun (f, t, _) -> (f, t)) held));
       Models.instance_from ~held:Models.Names.empty type_name
         (Apply (Name "withObject", [ Str type_name; Lambda ("fields", reader) ]));
       Models.to_json
         [
           {
             H.patterns =
               [ (if held_fields = [] then H.Otherwise else Var "value") ];
             body =
               Apply
                 ( Name "Object",
                   [
                     Apply
                       ( Name "KM.fromList",
                         [ Apply (Name "concat", [ List written ]) ] );
                   ] );
           };
         ]
         type_name;
     ]
    @ List.filter_map
        (function Checked (_, _, given) -> Some given | Held _ -> None)
        members)

let enumeration ~model ~keys decl cases =
  Models.enumeration ~held:Models.Names.empty (name ~model decl)
    (List.map (fun (_, v) -> Schema.String_literal v) cases)
    ~docs:None ~key:(List.mem decl keys)

(* A kind of JSON value, as Protocol's decoder names it, as a union's
   signature holds it. *)
let kind ~model : string -> (Typing.kind, string) result = function
  | "String" -> Ok Text_kind
  | "Int" -> Ok Integer_kind
  | "Number" -> Ok Number_kind
  | "Bool" -> Ok Boolean_kind
  | "Array" -> Ok List_kind
  | "Object" -> Ok Object_kind
  | "Null" -> Ok Null_kind
  | other -> Error (model ^ ": a value of no JSON kind Haskell reads, " ^ other)

(* What tells a case's values from the other cases': the members an object
   requires, those it states and those it fixes, or the kinds of value it
   is, with the one value it is where its payload is a constant. *)
let signatures ~model (c : M.case) : (Models.signed list, string) result =
  let signed signature = { Models.signature; shape = None } in
  match c.dispatch with
  | Object { required; stated; fixed } ->
      let* fixed =
        all
          (List.map
             (fun (member, v) ->
               Result.map (fun l -> (member, [ l ])) (literal ~model v))
             fixed)
      in
      Ok
        [
          signed
            {
              Typing.kind = Object_kind;
              required;
              allowed = Some stated;
              fixed;
              pattern = None;
              values = None;
            };
        ]
  | Kind kinds ->
      let* values =
        match c.payload with
        | Constant v -> Result.map (fun l -> Some [ l ]) (literal ~model v)
        | _ -> Ok None
      in
      all
        (List.map
           (fun k ->
             Result.map
               (fun kind ->
                 signed
                   {
                     Typing.kind;
                     required = [];
                     allowed = None;
                     fixed = [];
                     pattern = None;
                     values;
                   })
               (kind ~model k))
           kinds)

let variant ~model decl (cases : M.case list) =
  let type_name = name ~model decl in
  let* members =
    all
      (List.map
         (fun (c : M.case) ->
           let constructor = case_constructor ~model decl c in
           let* signed = signatures ~model c in
           match c.payload with
           | Constant v ->
               let* v = value ~model v in
               Ok
                 ( H.constructor constructor,
                   signed,
                   H.Apply (Name "pure", [ Name constructor ]),
                   { H.patterns = [ Constructor (constructor, []) ]; body = v }
                 )
           | payload ->
               let* t = type_of ~model payload in
               Ok
                 ( H.constructor constructor ~fields:[ t ],
                   signed,
                   H.Infix
                     ( Name constructor,
                       [ ("<$>", Apply (Name "parseJSON", [ Name "value" ])) ]
                     ),
                   {
                     H.patterns = [ Constructor (constructor, [ Var "value" ]) ];
                     body = Apply (Name "toJSON", [ Name "value" ]);
                   } ))
         cases)
  in
  Ok
    [
      H.data type_name ~deriving:[ "Eq"; "Show" ]
        (List.map (fun (c, _, _, _) -> c) members);
      Models.instance_from ~held:Models.Names.empty type_name
        (Lambda
           ( "value",
             Apply
               ( Name "readMember",
                 [
                   Str type_name;
                   List
                     (List.map
                        (fun (_, signed, read, _) ->
                          H.Tuple
                            [ List (List.map Models.signature signed); read ])
                        members);
                   Name "value";
                 ] ) ));
      Models.to_json
        (List.map (fun (_, _, _, written) -> written) members)
        type_name;
    ]

(* The declarations a map of [model] is keyed by. *)
let keys (model : M.model) =
  let rec of_ty = function
    | M.Map (Named key, v) -> key :: of_ty v
    | Map (_, v) | List v | Nullable v -> of_ty v
    | String | Int | Float | Bool | Json | Json_schema | Reference | Constant _
    | Named _ ->
        []
  in
  List.concat_map
    (function
      | M.Record (_, fields) ->
          List.concat_map (fun (f : M.field) -> of_ty f.ty) fields
      | Enum _ -> []
      | Variant (_, cases) ->
          List.concat_map (fun (c : M.case) -> of_ty c.payload) cases)
    model.decls

(* The Haskell declarations of [model]'s types, each named after the
   model. *)
let decls (model : M.model) =
  let keys = keys model in
  let* () =
    match
      List.find_opt
        (fun key ->
          not
            (List.exists
               (function
                 | M.Enum (n, _) -> n = key | Record _ | Variant _ -> false)
               model.decls))
        keys
    with
    | Some key ->
        Error
          (model.model_name ^ ": a map keyed by " ^ key ^ ", which is no enum")
    | None -> Ok ()
  in
  let model_name = model.model_name in
  let cases =
    List.concat_map
      (function
        | M.Variant (decl, cases) ->
            List.map (case_constructor ~model:model_name decl) cases
        | Record _ | Enum _ -> [])
      model.decls
  in
  Result.map List.concat
    (all
       (List.map
          (function
            | M.Record (decl, fields) ->
                record ~model:model_name ~cases decl fields
            | Enum (decl, cases) ->
                enumeration ~model:model_name ~keys decl cases
            | Variant (decl, cases) -> variant ~model:model_name decl cases)
          model.decls))
