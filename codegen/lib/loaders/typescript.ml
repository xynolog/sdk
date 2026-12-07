(* TypeScript's loader writer: @xynolog/core/protocol-data, which a test
   imports as protocolData and reads each item through as
   protocolData.<loader>, handed the printed tree's root. Registered here, and
   nowhere else, it makes coverage_census.exe refuse each hand-written read
   of the printed tree under typescript/, and hold the tests Case_coverage
   names for TypeScript to reading through it.

   A table is read into the type the SDK already has of it, where it has one
   (Catalog.typed): a carried table's [tables['X']], a rooted one's
   [components['schemas']['X']]. Any other's type is written here from the
   table's model, each of its declarations named for the table. The SDK reads
   a value into its type through Required's shapes (src/required.ts): a
   rooted table by the shape REQUIRED_SCHEMAS holds, any other by one written
   here from its model, so a file of the tree that does not read as its
   table's model throws at its loader. A schema, an OpenAPI document and a
   case of the conformance corpus are read as the JSON they are. *)

module M = Xynolog_protocol_model.Model
module T = Typescript_syntax

let module_ = "protocolData"
let path = "typescript/core/src/protocol-data.ts"

(* [annotations_builder_cases] as [annotationsBuilderCases]. *)
let camel name = String.uncapitalize_ascii (Text.pascal name)
let schema_loader = "schema"

let loader : Catalog.item -> string = function
  | Table table -> camel table.model.model_name
  | Schema _ -> schema_loader
  | Document document ->
      camel (Filename.remove_extension (Filename.basename document.bundle))
  | Suite suite -> suite.name ^ "Suite"

(* The type of the declaration [name] of [model]: the table's own [t] is
   [<Model>Table], each other [<Model><Name>]. *)
let type_name (model : M.model) = function
  | "t" -> Text.pascal model.model_name ^ "Table"
  | name -> Text.pascal model.model_name ^ Text.pascal name

(* The shape the declaration [name] of [model] is read by. *)
let shape_name model name = camel (type_name model name) ^ "Shape"
let json = "Json"
let key name = if T.identifier name then T.Ident name else T.Quoted name

let rec type_of model : M.ty -> T.type_ = function
  | String | Reference -> T_name "string"
  | Int | Float -> T_name "number"
  | Bool -> T_name "boolean"
  | Json | Json_schema -> T_name json
  | Constant (`String s) -> T_str s
  | Constant (`Int n) -> T_int n
  | Constant (`Float _) -> T_name "number"
  | Constant (`Bool b) -> T_bool b
  | Constant other ->
      invalid_arg ("a constant of no scalar: " ^ Yojson.Safe.to_string other)
  | List t -> T_array (element model t)
  | Map (String, v) -> T_index_signature (type_of model v)
  | Map (Named enum, v) ->
      T_generic
        ( "Partial",
          [
            T_generic
              ("Record", [ T_name (type_name model enum); type_of model v ]);
          ] )
  | Map _ -> invalid_arg "a map whose keys are no string and no enum"
  | Nullable t -> T_union [ type_of model t; T_name "null" ]
  | Named name -> T_name (type_name model name)

(* An array's element, in parentheses where it is a union. *)
and element model t =
  match type_of model t with T_union _ as u -> T_paren u | t -> t

let declaration model : M.decl -> T.decl = function
  | Record (name, []) ->
      T.type_alias (type_name model name)
        (T_generic ("Record", [ T_name "string"; T_name "never" ]))
  | Record (name, fields) ->
      T.type_alias (type_name model name)
        (T_object
           ( Rows,
             List.map
               (fun (f : M.field) ->
                 T.member ~optional:(not f.required) (key f.key)
                   (type_of model f.ty))
               fields ))
  | Enum (name, cases) ->
      T.type_alias (type_name model name)
        (T_cases (List.map (fun (_, v) -> T.case (T_str v)) cases))
  | Variant (name, cases) ->
      T.type_alias (type_name model name)
        (T_cases
           (List.map
              (fun (c : M.case) -> T.case (type_of model c.payload))
              cases))

let decl_name : M.decl -> string = function
  | Record (n, _) | Enum (n, _) | Variant (n, _) -> n

(* A shape, as src/required.ts's [Shape] states its members. *)
let shape entries = T.Object { layout = Inline; entries }
let kinds names = T.entry (Ident "kinds") (T.strings names)

let constant : Yojson.Safe.t -> T.expr = function
  | `String s -> Str s
  | `Int n -> Int n
  | `Bool b -> Bool b
  | other ->
      invalid_arg
        ("a constant Required's enum does not hold: "
        ^ Yojson.Safe.to_string other)

(* What a value of [ty] must be. *)
let rec shape_of model : M.ty -> T.expr = function
  | String | Reference -> shape [ kinds [ "string" ] ]
  | Int -> shape [ kinds [ "integer" ] ]
  | Float -> shape [ kinds [ "number" ] ]
  | Bool -> shape [ kinds [ "boolean" ] ]
  | Json -> shape []
  | Json_schema -> shape [ kinds [ "object"; "boolean" ] ]
  | Constant c -> shape [ T.entry (Ident "enum") (T.array [ constant c ]) ]
  | List t ->
      shape [ kinds [ "array" ]; T.entry (Ident "items") (shape_of model t) ]
  | Map (String, v) ->
      shape [ kinds [ "object" ]; T.entry (Ident "values") (shape_of model v) ]
  | Map ((Named _ as k), v) ->
      shape
        [
          kinds [ "object" ];
          T.entry (Ident "names") (shape_of model k);
          T.entry (Ident "values") (shape_of model v);
        ]
  | Map _ -> invalid_arg "a map whose keys are no string and no enum"
  | Nullable t ->
      shape
        [
          T.entry (Ident "oneOf")
            (T.array [ shape_of model t; shape [ kinds [ "null" ] ] ]);
        ]
  | Named name -> Name (shape_name model name)

let decl_shape model : M.decl -> T.expr = function
  | Record (_, fields) ->
      let keys = List.map (fun (f : M.field) -> f.key) fields in
      shape
        ([ kinds [ "object" ] ]
        @ (match
             List.filter_map
               (fun (f : M.field) -> if f.required then Some f.key else None)
               fields
           with
          | [] -> []
          | required -> [ T.entry (Ident "required") (T.strings required) ])
        @ (match fields with
          | [] -> []
          | fields ->
              [
                T.entry (Ident "members")
                  (T.Object
                     {
                       layout = Rows;
                       entries =
                         List.map
                           (fun (f : M.field) ->
                             T.entry (key f.key) (shape_of model f.ty))
                           fields;
                     });
              ])
        @ [ T.entry (Ident "closed") (T.strings keys) ])
  | Enum (_, cases) ->
      shape
        [
          kinds [ "string" ];
          T.entry (Ident "enum") (T.strings (List.map snd cases));
        ]
  | Variant (_, cases) ->
      shape
        [
          T.entry (Ident "oneOf")
            (T.array
               (List.map (fun (c : M.case) -> shape_of model c.payload) cases));
        ]

(* The declarations [ty] names. *)
let rec named : M.ty -> string list = function
  | Named name -> [ name ]
  | List t | Nullable t -> named t
  | Map (k, v) -> named k @ named v
  | String | Reference | Int | Float | Bool | Json | Json_schema | Constant _ ->
      []

let names_of : M.decl -> string list = function
  | Record (_, fields) ->
      List.concat_map (fun (f : M.field) -> named f.ty) fields
  | Enum _ -> []
  | Variant (_, cases) ->
      List.concat_map (fun (c : M.case) -> named c.payload) cases

(* [model]'s declarations its own [t] reaches, in its order: each a shape
   reads by. *)
let reached (model : M.model) =
  let find name = List.find (fun d -> decl_name d = name) model.decls in
  let rec reach seen = function
    | [] -> seen
    | name :: rest when List.mem name seen -> reach seen rest
    | name :: rest -> reach (name :: seen) (names_of (find name) @ rest)
  in
  let seen = reach [] [ "t" ] in
  List.filter (fun d -> List.mem (decl_name d) seen) model.decls

let about_table (table : Catalog.table) =
  [ T.Doc ("protocol/" ^ table.path ^ ", read as its table's model.") ]

let root = { T.name = "root"; type_ = T_name "string" }

(* [table]'s type, and the shape it is read by. *)
let table_type (table : Catalog.table) : T.type_ * T.expr =
  match table.typed with
  | Carried name ->
      (T_index (T_name "tables", T_str name), Name (shape_name table.model "t"))
  | Rooted name ->
      ( T_index (T_index (T_name "components", T_str "schemas"), T_str name),
        shape [ T.entry (Ident "ref") (Str name) ] )
  | From_model ->
      (T_name (type_name table.model "t"), Name (shape_name table.model "t"))

let table_declarations (table : Catalog.table) =
  let types =
    match table.typed with
    | From_model -> List.map (declaration table.model) table.model.decls
    | Carried _ | Rooted _ -> []
  and shapes =
    match table.typed with
    | From_model | Carried _ ->
        List.map
          (fun d ->
            T.const ~export:false
              (shape_name table.model (decl_name d))
              ~annotation:(T_name "Shape") (decl_shape table.model d))
          (reached table.model)
    | Rooted _ -> []
  in
  let type_, shape_ = table_type table in
  types @ shapes
  @ [
      T.Function
        {
          about = about_table table;
          export = true;
          name = loader (Table table);
          params = [ root ];
          returns = type_;
          body =
            [
              Return
                (Call
                   ( Instantiate (Name "printed", [ type_ ]),
                     [ Name "root"; Str table.path; shape_ ] ));
            ];
        };
    ]

let schema_section (schemas : Catalog.schema list) =
  [
    T.const "SCHEMAS" ~as_const:true
      ~about:[ T.Doc "Every schema of the printed tree, by its $id." ]
      (T.strings (List.map (fun (s : Catalog.schema) -> s.id) schemas));
    T.type_alias "SchemaId"
      (T_index (T_paren (T_typeof "SCHEMAS"), T_name "number"));
    T.const ~export:false "schemaFiles"
      ~annotation:
        (T_mapped
           {
             layout = Inline;
             readonly = true;
             key = "id";
             in_ = T_name "SchemaId";
             value = T_name "string";
           })
      (T.rows
         (List.map
            (fun (s : Catalog.schema) -> T.entry (Quoted s.id) (Str s.path))
            schemas));
    T.Function
      {
        about =
          [ T.Doc "Whether [id] is the $id of a schema of the printed tree." ];
        export = true;
        name = "isSchemaId";
        params = [ { name = "id"; type_ = T_name "string" } ];
        returns = T_predicate ("id", T_name "SchemaId");
        body =
          [
            Return
              (Call
                 ( Member (Name "Object", "hasOwn"),
                   [ Name "schemaFiles"; Name "id" ] ));
          ];
      };
    T.Function
      {
        about = [ T.Doc "The schema whose $id is [id], as the JSON it is." ];
        export = true;
        name = schema_loader;
        params = [ root; { name = "id"; type_ = T_name "SchemaId" } ];
        returns = T_name json;
        body =
          [
            Return
              (Call
                 ( Name "printedJson",
                   [ Name "root"; Index (Name "schemaFiles", Name "id") ] ));
          ];
      };
  ]

let document_section (document : Catalog.document) =
  T.Function
    {
      about =
        [
          T.Doc
            ("protocol/" ^ document.path
           ^ ", bundled as one document, as the JSON it is.");
        ];
      export = true;
      name = loader (Document document);
      params = [ root ];
      returns = T_name json;
      body =
        [
          Return
            (Call (Name "printedJson", [ Name "root"; Str document.bundle ]));
        ];
    }

let suite_section (suite : Catalog.suite) =
  let list = Text.upper_snake suite.name ^ "_SUITE"
  and case_type = Text.pascal suite.name ^ "SuiteCase"
  and files = camel suite.name ^ "SuiteFiles" in
  [
    T.const list ~as_const:true
      ~about:
        [
          T.Doc
            ("Every case of the conformance corpus's " ^ suite.name
           ^ " suite, by its name.");
        ]
      (T.strings (List.map (fun (c : Catalog.case) -> c.name) suite.cases));
    T.type_alias case_type (T_index (T_paren (T_typeof list), T_name "number"));
    T.const ~export:false files
      ~annotation:
        (T_mapped
           {
             layout = Inline;
             readonly = true;
             key = "name";
             in_ = T_name case_type;
             value = T_name "string";
           })
      (T.rows
         (List.map
            (fun (c : Catalog.case) -> T.entry (Quoted c.name) (Str c.path))
            suite.cases));
    T.Function
      {
        about =
          [
            T.Doc
              ("Every case of the " ^ suite.name
             ^ " suite, in its order, each by its name, as the JSON it is.");
          ];
        export = true;
        name = loader (Suite suite);
        params = [ root ];
        returns = T_array (T_generic ("SuiteCase", [ T_name case_type ]));
        body =
          [
            Return
              (Call (Name "printedSuite", [ Name "root"; Name list; Name files ]));
          ];
      };
  ]

(* Each top-level name the module declares that two of its items could
   share. *)
let declared (catalog : Catalog.t) =
  List.concat_map
    (fun (table : Catalog.table) ->
      loader (Table table)
      ::
      (match table.typed with
      | From_model ->
          List.map
            (fun d -> type_name table.model (decl_name d))
            table.model.decls
      | Carried _ | Rooted _ -> [])
      @
      match table.typed with
      | From_model | Carried _ ->
          List.map
            (fun d -> shape_name table.model (decl_name d))
            (reached table.model)
      | Rooted _ -> [])
    catalog.tables
  @ List.map (fun d -> loader (Document d)) catalog.documents
  @ List.concat_map
      (fun (s : Catalog.suite) ->
        [
          loader (Suite s);
          Text.upper_snake s.name ^ "_SUITE";
          Text.pascal s.name ^ "SuiteCase";
          camel s.name ^ "SuiteFiles";
        ])
      catalog.suites
  @ [
      json;
      "SuiteCase";
      "printed";
      "printedJson";
      "printedSuite";
      "Shape";
      "components";
      "tables";
      "TABLES";
      "SCHEMAS";
      "SchemaId";
      "schemaFiles";
      "isSchemaId";
      schema_loader;
    ]

let twice names =
  List.sort compare names
  |> List.fold_left
       (fun (previous, found) name ->
         ( Some name,
           if previous = Some name && not (List.mem name found) then
             name :: found
           else found ))
       (None, [])
  |> snd |> List.rev

let text (catalog : Catalog.t) =
  T.text
    {
      banner =
        Banner.lines
          ~from_:
            "the model of each table of protocol/specs/src, its schemas, its \
             OpenAPI documents and its conformance corpus (Loaders.Catalog)"
          __FILE__;
      body =
        [
          T.Adjacent
            [
              T.import
                [ "printed"; "printedJson"; "printedSuite" ]
                "./printed-tree";
              T.import ~type_only:true [ json; "SuiteCase" ] "./printed-tree";
              T.import ~type_only:true [ "Shape" ] "./required";
              T.import ~type_only:true [ "components"; "tables" ] "./types";
            ];
          T.Export
            {
              type_only = true;
              names = [ json; "SuiteCase" ];
              from = "./printed-tree";
            };
        ]
        @ List.concat_map table_declarations catalog.tables
        @ [
            T.const "TABLES"
              ~about:[ T.Doc "Every table's loader, by its name." ]
              (T.rows
                 (List.map
                    (fun (table : Catalog.table) ->
                      let name = loader (Table table) in
                      T.entry (Ident name) (Name name))
                    catalog.tables));
          ]
        @ schema_section catalog.schemas
        @ List.map document_section catalog.documents
        @ List.concat_map suite_section catalog.suites;
    }

let files (catalog : Catalog.t) =
  match twice (declared catalog) with
  | [] -> Ok [ { Output.path; text = text catalog } ]
  | names ->
      Error
        (List.map
           (fun name ->
             {
               Decode.file = path;
               pointer = "";
               message = name ^ " names two of the loader module's declarations";
             })
           names)

let writer : Writer.t option =
  Some { files; reference = (fun item -> module_ ^ "." ^ loader item) }
