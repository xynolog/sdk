(* A table's model as OCaml: the types Protocol's compiler derives (Model),
   named as its own [Tables] names them, and for each declaration what
   writes a value of it as the JSON its table holds ([<name>_json], and an
   enum's [<name>_value], the string a constructor is) and what reads one
   from that JSON ([<name>_of_json], through ocaml/sdk/lib/table_codec.ml,
   and an enum's [<name>_of_value]). A JSON value is Yojson's. Every named
   value is written with its type, so no label or constructor two types
   share is ambiguous. The OCaml SDK carries each table of
   [Roots.carried_tables] as a module of these and [table], its value
   ([Table_value]); its tests' loader, Protocol_data, declares every other
   table's types so ([Loaders.Ocaml]). *)

module M = Xynolog_protocol_model.Model
module O = Ocaml_syntax
open Ast_helper

let rec type_of : M.ty -> Parsetree.core_type = function
  | String | Reference -> O.type_ "string"
  | Int -> O.type_ "int"
  | Float -> O.type_ "float"
  | Bool -> O.type_ "bool"
  | Json | Json_schema -> O.type_ "Yojson.Safe.t"
  | Constant (`String _) -> O.type_ "string"
  | Constant (`Int _) -> O.type_ "int"
  | Constant (`Float _) -> O.type_ "float"
  | Constant (`Bool _) -> O.type_ "bool"
  | Constant json ->
      invalid_arg ("a constant of no scalar: " ^ Yojson.Safe.to_string json)
  | List t -> O.type_ "list" ~args:[ type_of t ]
  | Map (k, v) -> O.type_ "list" ~args:[ O.type_tuple [ type_of k; type_of v ] ]
  | Nullable t -> O.type_ "option" ~args:[ type_of t ]
  | Named name -> O.type_ name

let field_type (f : M.field) =
  if f.required then type_of f.ty else O.type_ "option" ~args:[ type_of f.ty ]

let declaration : M.decl -> Parsetree.structure_item = function
  | Record (name, []) ->
      O.type_item
        (O.type_declaration name O.Abstract ~manifest:(O.type_ "unit"))
  | Record (name, fields) ->
      O.type_item
        (O.type_declaration name
           (O.Record
              (List.map (fun (f : M.field) -> (f.label, field_type f)) fields)))
  | Enum (name, cases) ->
      O.type_item
        (O.type_declaration name
           (O.Variant (List.map (fun (c, _) -> O.constructor c) cases)))
  | Variant (name, cases) ->
      O.type_item
        (O.type_declaration name
           (O.Variant
              (List.map
                 (fun (c : M.case) ->
                   match c.payload with
                   | Constant _ -> O.constructor c.name
                   | payload -> O.constructor c.name ~args:[ type_of payload ])
                 cases)))

let float f =
  let shortest = Printf.sprintf "%.15g" f in
  let text =
    if float_of_string shortest = f then shortest else Printf.sprintf "%.17g" f
  in
  let text =
    if String.exists (fun c -> c = '.' || c = 'e' || c = 'n' || c = 'i') text
    then text
    else text ^ "."
  in
  Exp.constant (Const.float text)

let rec json : Yojson.Safe.t -> Parsetree.expression = function
  | `Null -> O.variant "Null"
  | `Bool b -> O.variant "Bool" ~arg:(O.bool b)
  | `Int n -> O.variant "Int" ~arg:(O.int n)
  | `Intlit s -> O.variant "Intlit" ~arg:(O.string s)
  | `Float f -> O.variant "Float" ~arg:(float f)
  | `String s -> O.variant "String" ~arg:(O.string s)
  | `List items -> O.variant "List" ~arg:(O.list (List.map json items))
  | `Assoc members ->
      O.variant "Assoc"
        ~arg:
          (O.list
             (List.map (fun (k, v) -> O.tuple [ O.string k; json v ]) members))

let typed name value = Exp.constraint_ value (O.type_ name)

let rec value : Table_value.value -> Parsetree.expression = function
  | String s -> O.string s
  | Int n -> O.int n
  | Float f -> float f
  | Bool b -> O.bool b
  | Json j -> json j
  | List items -> O.list (List.map value items)
  | Map pairs ->
      O.list (List.map (fun (k, v) -> O.tuple [ value k; value v ]) pairs)
  | Null -> O.none
  | Present v -> O.some (value v)
  | Record (name, []) -> typed name O.unit
  | Record (name, fields) ->
      typed name
        (O.record
           (List.map
              (fun ((f : M.field), v) ->
                ( f.label,
                  match (f.required, v) with
                  | true, Some v -> value v
                  | false, Some v -> O.some (value v)
                  | false, None -> O.none
                  | true, None -> invalid_arg (name ^ " lacks " ^ f.key) ))
              fields))
  | Enum (name, c, _) -> typed name (O.construct c)
  | Case (name, c, None) -> typed name (O.construct c.name)
  | Case (name, c, Some payload) ->
      typed name (O.construct c.name ~arg:(value payload))

(* A value as the JSON it is written as in the table, for a call on the SDK
   that takes JSON: [<name>_json] of each declaration, and [<name>_value],
   the string an enum's constructor is. *)
let json_name name = name ^ "_json"
let var = O.ident

let rec to_json : M.ty -> Parsetree.expression = function
  | String | Reference ->
      O.fun_ [ O.Pattern.var "s" ] (O.variant "String" ~arg:(var "s"))
  | Int -> O.fun_ [ O.Pattern.var "n" ] (O.variant "Int" ~arg:(var "n"))
  | Float -> O.fun_ [ O.Pattern.var "f" ] (O.variant "Float" ~arg:(var "f"))
  | Bool -> O.fun_ [ O.Pattern.var "b" ] (O.variant "Bool" ~arg:(var "b"))
  | Json | Json_schema -> var "Fun.id"
  | Constant c -> to_json (constant_type c)
  | List t ->
      O.fun_
        [ O.Pattern.var "l" ]
        (O.variant "List" ~arg:(O.call "List.map" [ to_json t; var "l" ]))
  | Map (k, v) ->
      O.fun_
        [ O.Pattern.var "l" ]
        (O.variant "Assoc"
           ~arg:
             (O.call "List.map"
                [
                  O.fun_
                    [ O.Pattern.tuple [ O.Pattern.var "k"; O.Pattern.var "v" ] ]
                    (O.tuple [ key k; O.apply (to_json v) [ var "v" ] ]);
                  var "l";
                ]))
  | Nullable t ->
      O.function_
        [
          (* Option's own, which a table's constructor named None or Some
             does not hide. *)
          O.case (O.Pattern.construct "Option.None") (O.variant "Null");
          O.case
            (O.Pattern.construct "Option.Some" ~arg:(O.Pattern.var "v"))
            (O.apply (to_json t) [ var "v" ]);
        ]
  | Named name -> var (json_name name)

and constant_type : Yojson.Safe.t -> M.ty = function
  | `String _ -> String
  | `Int _ -> Int
  | `Float _ -> Float
  | `Bool _ -> Bool
  | json ->
      invalid_arg ("a constant of no scalar: " ^ Yojson.Safe.to_string json)

(* A map's key [k], as the member's name it is. *)
and key : M.ty -> Parsetree.expression = function
  | String -> var "k"
  | Named enum -> O.call (enum ^ "_value") [ var "k" ]
  | _ -> invalid_arg "a map whose keys are no string and no enum"

let serializer : M.decl -> Parsetree.structure_item list = function
  | Record (name, []) ->
      [
        O.let_ (json_name name)
          (O.fun_
             [ O.Pattern.constraint_ O.Pattern.unit (O.type_ name) ]
             (O.variant "Assoc" ~arg:(O.list [])));
      ]
  | Record (name, fields) ->
      let member (f : M.field) =
        let at = O.field (var "r") f.label in
        if f.required then
          O.construct "Option.Some"
            ~arg:(O.tuple [ O.string f.key; O.apply (to_json f.ty) [ at ] ])
        else
          O.call "Option.map"
            [
              O.fun_
                [ O.Pattern.var "v" ]
                (O.tuple [ O.string f.key; O.apply (to_json f.ty) [ var "v" ] ]);
              at;
            ]
      in
      [
        O.let_ (json_name name)
          (O.fun_
             [ O.Pattern.constraint_ (O.Pattern.var "r") (O.type_ name) ]
             (O.variant "Assoc"
                ~arg:
                  (O.call "List.filter_map"
                     [ var "Fun.id"; O.list (List.map member fields) ])));
      ]
  | Enum (name, cases) ->
      [
        O.let_ (name ^ "_value")
          (O.function_
             (List.map
                (fun (c, v) ->
                  O.case
                    (O.Pattern.constraint_ (O.Pattern.construct c)
                       (O.type_ name))
                    (O.string v))
                cases));
        O.let_ (json_name name)
          (O.fun_
             [ O.Pattern.var "v" ]
             (O.variant "String" ~arg:(O.call (name ^ "_value") [ var "v" ])));
      ]
  | Variant (name, cases) ->
      [
        O.let_ (json_name name)
          (O.function_
             (List.map
                (fun (c : M.case) ->
                  match c.payload with
                  | Constant k ->
                      O.case
                        (O.Pattern.constraint_
                           (O.Pattern.construct c.name)
                           (O.type_ name))
                        (json k)
                  | payload ->
                      O.case
                        (O.Pattern.constraint_
                           (O.Pattern.construct c.name ~arg:(O.Pattern.var "v"))
                           (O.type_ name))
                        (O.apply (to_json payload) [ var "v" ]))
                cases));
      ]

(* What reads a value from the JSON its table holds: [<name>_of_json] of a
   record or a variant, and [<name>_of_value], the constructor an enum's
   string is. Each reads through Table_codec, as Records' own [of_json]
   does, so a fault names the member it is at. A record is refused a member
   its model does not declare, as [Table_value] refuses one. A variant is read as
   Protocol's compiler reads one ([Decode.one_of]): an object as the case
   whose required and fixed members it has, and, of several, the one that
   states each member it has; any other value as the case of its kind. *)
let of_json_name name = name ^ "_of_json"
let of_value_name name = name ^ "_of_value"

let is_enum decls name =
  List.exists
    (function M.Enum (n, _) -> n = name | M.Record _ | M.Variant _ -> false)
    decls

(* [ty]'s reader, of a member and its JSON, with Table_codec open. *)
let rec reader decls : M.ty -> Parsetree.expression = function
  | String | Reference -> var "string"
  | Int -> var "int"
  | Float -> var "float"
  | Bool -> var "bool"
  | Json | Json_schema -> var "any"
  | Constant c -> O.call "constant" [ json c; reader decls (constant_type c) ]
  | List t -> O.call "list" [ reader decls t ]
  | Map (String, v) -> O.call "assoc" [ reader decls v ]
  | Map (Named k, v) when is_enum decls k ->
      O.call "enum_assoc" [ var (of_value_name k); reader decls v ]
  | Map _ -> invalid_arg "a map whose keys are no string and no enum"
  | Nullable t -> O.call "nullable" [ reader decls t ]
  | Named n when is_enum decls n -> O.call "enum" [ var (of_value_name n) ]
  | Named n -> O.call "record" [ var (of_json_name n) ]

(* Stdlib's result by its path, which a declaration named [result] hides. *)
let read_type name =
  O.arrow (O.type_ "Yojson.Safe.t")
    (O.type_ "Stdlib.result" ~args:[ O.type_ name; O.type_ "Fault.t" ])

let with_codec body = O.open_in "Table_codec" body
let strings values = O.list (List.map O.string values)

(* [payload]'s value as the case [c] of [name]. *)
let as_case decls name (c : M.case) =
  let read = O.apply (reader decls c.payload) [ O.string ""; var "json" ] in
  O.fun_
    [ O.Pattern.var "json" ]
    (match c.payload with
    | Constant _ ->
        O.call "Result.map"
          [ O.fun_ [ O.Pattern.any ] (typed name (O.construct c.name)); read ]
    | _ ->
        O.call "Result.map"
          [
            O.fun_
              [ O.Pattern.var "v" ]
              (typed name (O.construct c.name ~arg:(var "v")));
            read;
          ])

let decoder decls : M.decl -> Parsetree.structure_item list = function
  | Record (name, fields) ->
      let present =
        List.fold_right
          (fun (f : M.field) body ->
            O.let_star
              (O.Pattern.var ("v_" ^ f.label))
              (O.call
                 (if f.required then "required" else "optional")
                 [ reader decls f.ty; O.string f.key; var "members" ])
              body)
          fields
          (O.construct "Ok"
             ~arg:
               (match fields with
               | [] -> typed name O.unit
               | fields ->
                   typed name
                     (O.record
                        (List.map
                           (fun (f : M.field) ->
                             (f.label, var ("v_" ^ f.label)))
                           fields))))
      in
      let stated =
        O.let_star O.Pattern.unit
          (O.call "only"
             [
               strings (List.map (fun (f : M.field) -> f.key) fields);
               var "members";
             ])
          present
      in
      [
        O.let_ (of_json_name name) ~type_:(read_type name)
          (with_codec
             (O.function_
                [
                  O.case
                    (O.Pattern.variant "Assoc" ~arg:(O.Pattern.var "members"))
                    stated;
                  O.case O.Pattern.any (O.call "malformed" [ O.string "" ]);
                ]));
      ]
  | Enum (name, cases) ->
      [
        O.let_ (of_value_name name)
          (O.function_
             (List.map
                (fun (c, v) ->
                  O.case (O.Pattern.string v)
                    (O.some (typed name (O.construct c))))
                cases
             @ [ O.case O.Pattern.any O.none ]));
      ]
  | Variant (name, cases) ->
      let case (c : M.case) =
        match c.dispatch with
        | Object { required; stated; fixed } ->
            O.construct "Members"
              ~arg:
                (O.record
                   [
                     ("required", strings required);
                     ("stated", strings stated);
                     ( "fixed",
                       O.list
                         (List.map
                            (fun (k, v) -> O.tuple [ O.string k; json v ])
                            fixed) );
                     ("read", as_case decls name c);
                   ])
        | Kind kinds ->
            O.construct "Kinds"
              ~arg:(O.tuple [ strings kinds; as_case decls name c ])
      in
      [
        O.let_ (of_json_name name) ~type_:(read_type name)
          (with_codec
             (O.apply (var "one_of")
                [ O.list (List.map case cases); O.string "" ]));
      ]

(* Each value [decls] declare, by its name, in their order. *)
let values decls =
  List.concat_map
    (function
      | M.Record (name, _) | M.Variant (name, _) ->
          [ json_name name; of_json_name name ]
      | M.Enum (name, _) ->
          [ name ^ "_value"; json_name name; of_value_name name ])
    decls

(* [model]'s declarations, each with what writes and what reads it; or,
   where two of the values they declare share a name, the refusal. *)
let items (model : M.model) =
  let declared = values model.decls in
  match
    List.sort_uniq String.compare
      (List.filter
         (fun name -> List.length (List.filter (( = ) name) declared) > 1)
         declared)
  with
  | [] ->
      Ok
        (List.concat_map
           (fun d -> (declaration d :: serializer d) @ decoder model.decls d)
           model.decls)
  | twice ->
      Error
        {
          Decode.file = model.path;
          pointer = "";
          message =
            "its model's declarations name the values "
            ^ String.concat ", " twice ^ " twice";
        }

(* The module of [model], whose value is [rows], at [path]. *)
let file ~path (model : M.model) rows =
  Result.map
    (fun items ->
      O.implementation ~path
        ~banner:
          (Banner.ocaml ~from_:("protocol/specs/src/" ^ model.path) __FILE__)
        (items @ [ O.let_ "table" ~type_:(O.type_ "t") (value rows) ]))
    (items model)
