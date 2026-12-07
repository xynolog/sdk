(* The Go types of a table's model, for package protocoldata: each
   declaration of the model Protocol's compiler derives from the table's
   schema (Model), named after the table's own type, [owner]. A record is a
   struct whose fields are named and tagged by their JSON members, as package
   api's are ([Generate.structure]): a pointer where the record may leave the
   member out or it may be null, but JSON, which holds both itself. An
   enumeration is package api's ([Generate.enumeration]). A variant is a
   struct of a pointer per member, of which the one a value is is set, read
   by protocoltable.OneOf as Protocol's decoder reads a oneOf. A constant is
   held as the value it is. The types are only read, so none has a method
   that writes it. *)

module G = Go_syntax
module M = Xynolog_protocol_model.Model

let refuse = Definitions.refuse

(* The Go name of the declaration [name] of the model of the table whose own
   type is [owner]: [owner] itself for its own [t]. *)
let name ~owner decl = if decl = "t" then owner else owner ^ Text.pascal decl
let json = G.Named "json.RawMessage"

let constant owner (value : Yojson.Safe.t) =
  match value with
  | `String _ -> G.Named "string"
  | `Bool _ -> G.Named "bool"
  | `Int _ -> G.Named "int"
  | `Float _ -> G.Named "float64"
  | value ->
      refuse "%s: a constant %s, which Go holds as no value" owner
        (Yojson.Safe.to_string value)

(* The Go type of a value of [ty]; one that may be null is a pointer, but
   JSON, which holds null itself. *)
let rec type_of ~owner (ty : M.ty) =
  match ty with
  | M.String | Reference -> G.Named "string"
  | Int -> G.Named "int"
  | Float -> G.Named "float64"
  | Bool -> G.Named "bool"
  | Json | Json_schema -> json
  | Constant value -> constant owner value
  | List items -> G.Slice (type_of ~owner items)
  | Map (key, value) -> G.Map (type_of ~owner key, type_of ~owner value)
  | Nullable ((Json | Json_schema) as inner) -> type_of ~owner inner
  | Nullable inner -> G.Pointer (type_of ~owner inner)
  | Named decl -> G.Named (name ~owner decl)

(* The type a field holds a member of [ty] as: its own, where the record
   requires it or it is JSON or may be null; else a pointer to it. *)
let held ~owner (field : M.field) =
  match field.ty with
  | Json | Json_schema | Nullable _ -> type_of ~owner field.ty
  | ty when field.required -> type_of ~owner ty
  | ty -> G.Pointer (type_of ~owner ty)

let distinct what names =
  List.iteri
    (fun i n ->
      if List.mem n (List.filteri (fun j _ -> j < i) names) then
        refuse "%s: two are named %s in Go" what n)
    names

let record ~owner decl (fields : M.field list) =
  let go = name ~owner decl in
  let fields =
    List.map
      (fun (f : M.field) ->
        {
          G.doc = [];
          names = [ Text.pascal f.key ];
          type_ = held ~owner f;
          tag =
            Some
              (Printf.sprintf "json:%S"
                 (if f.required then f.key else f.key ^ ",omitempty"));
        })
      fields
  in
  distinct go (List.concat_map (fun (f : G.field) -> f.names) fields);
  [
    G.Type
      {
        params = [];
        doc =
          G.prose
            (if decl = "t" then
               go ^ " is the table, as its schema's model states it."
             else go ^ " is " ^ decl ^ " of " ^ owner ^ "'s model.");
        name = go;
        def = G.Struct { fields; spacing = Packed };
      };
  ]

let enumeration ~owner decl (cases : (string * string) list) =
  let go = name ~owner decl in
  Generate.enumeration go
    (Some (Typing.Text { binary = false; pattern = None }))
    (List.map (fun (_, value) -> Schema.String_literal value) cases)
    None
    (G.prose (go ^ " is " ^ decl ^ " of " ^ owner ^ "'s model."))

let words names =
  G.Literal
    {
      of_ = Some (G.Slice (G.Named "string"));
      elements = List.map (fun n -> G.element (G.Quoted n)) names;
      layout = G.Inline;
    }

(* What protocoltable.OneOf reads [case] as, [field] the variant's field it
   is read into: an object, by the members it requires, states and fixes; a
   value of another kind, one member for each kind it is, and, of a member
   that is one value, that value. *)
let members (case : M.case) field =
  let into = G.keyed "Into" (G.Unary (G.Address, G.Name ("v." ^ field))) in
  let member elements = G.element (G.inline elements) in
  match case.dispatch with
  | Object { required; stated; fixed } ->
      [
        member
          ([ G.keyed "Kind" (G.Name "protocoltable.Object") ]
          @ (if required = [] then []
             else [ G.keyed "Required" (words required) ])
          @ (if stated = [] then [] else [ G.keyed "Stated" (words stated) ])
          @ (if fixed = [] then []
             else
               [
                 G.keyed "Fixed"
                   (G.Literal
                      {
                        of_ = Some (G.Map (G.Named "string", G.Named "string"));
                        elements =
                          List.map
                            (fun (k, v) ->
                              G.element ~key:(G.Quoted k)
                                (G.Quoted (Yojson.Safe.to_string v)))
                            fixed;
                        layout = G.Inline;
                      });
               ])
          @ [ into ]);
      ]
  | Kind kinds ->
      List.map
        (fun kind ->
          member
            ([ G.keyed "Kind" (G.Name ("protocoltable." ^ kind)) ]
            @ (match case.payload with
              | Constant value ->
                  [
                    G.keyed "Constant" (G.Quoted (Yojson.Safe.to_string value));
                  ]
              | _ -> [])
            @ [ into ]))
        kinds

let variant ~owner decl (cases : M.case list) =
  let go = name ~owner decl in
  let fields =
    List.map
      (fun (c : M.case) -> (Text.pascal c.name, type_of ~owner c.payload, c))
      cases
  in
  distinct go (List.map (fun (f, _, _) -> f) fields);
  [
    G.Type
      {
        params = [];
        doc =
          G.prose
            (go ^ " is " ^ decl ^ " of " ^ owner
           ^ "'s model: one of its members, the field of the one it is set.");
        name = go;
        def =
          G.Struct
            {
              fields =
                List.map
                  (fun (f, t, _) ->
                    {
                      G.doc = [];
                      names = [ f ];
                      type_ = G.Pointer t;
                      tag = None;
                    })
                  fields;
              spacing = Packed;
            };
      };
    G.func
      ~doc:(G.prose "UnmarshalJSON reads v as the one of its members raw is.")
      ~receiver:("v", G.Pointer (G.Named go))
      ~params:[ ("raw", G.Slice (G.Named "byte")) ]
      ~results:(G.Unnamed [ G.Named "error" ]) "UnmarshalJSON"
      (G.Block
         [
           G.Return
             [
               G.call "protocoltable.OneOf"
                 [
                   G.Name "raw";
                   G.lines ~of_:(G.Slice (G.Named "protocoltable.Member"))
                     (List.concat_map (fun (f, _, c) -> members c f) fields);
                 ];
             ];
         ]);
  ]

(* The declarations of [model], each a type named after [owner]. *)
let decls ~owner (model : M.model) =
  List.concat_map
    (function
      | M.Record (decl, fields) -> record ~owner decl fields
      | Enum (decl, cases) -> enumeration ~owner decl cases
      | Variant (decl, cases) -> variant ~owner decl cases)
    model.decls

(* Whether a type of [model] holds JSON as it is. *)
let holds_json (model : M.model) =
  let rec has = function
    | M.Json | Json_schema -> true
    | List t | Nullable t -> has t
    | Map (k, v) -> has k || has v
    | String | Int | Float | Bool | Reference | Constant _ | Named _ -> false
  in
  List.exists
    (function
      | M.Record (_, fields) ->
          List.exists (fun (f : M.field) -> has f.ty) fields
      | Enum _ -> false
      | Variant (_, cases) ->
          List.exists (fun (c : M.case) -> has c.payload) cases)
    model.decls

(* Whether [model] declares a variant, which protocoltable reads. *)
let has_variant (model : M.model) =
  List.exists
    (function M.Variant _ -> true | Record _ | Enum _ -> false)
    model.decls
