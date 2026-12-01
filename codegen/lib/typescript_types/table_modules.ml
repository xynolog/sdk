(* The tables of Protocol @xynolog/core carries as values, each its JSON as
   it is, typed as its own schema's member of types.ts's [tables] ([Places.schema_of]):
   the tables the services keep to (Roots.service_tables), in
   typescript/core/src/service-tables.ts with SERVICE_TABLES holding each by
   its file, and the retry rules (typescript/core/src/retry-sets.ts), whose
   sets RETRY_RULES asks. With them, each schema the Librarian sends a model
   as it is (librarian/elements/, typescript/core/src/librarian-elements.ts),
   and the Archivist's routes (typescript/core/src/archivist-http.ts). *)

module T = Typescript_syntax

let service_path = "typescript/core/src/service-tables.ts"
let retry_table = "retry/rules.json"
let retry_path = "typescript/core/src/retry-sets.ts"
let elements = "librarian/elements"
let elements_path = "typescript/core/src/librarian-elements.ts"
let archivist_path = "typescript/core/src/archivist-http.ts"
let refusal file message = { Decode.file; pointer = ""; message }

(* [service-environment/variables.json] is [SERVICE_ENVIRONMENT_VARIABLES]. *)
let constant table =
  String.map
    (function
      | ('a' .. 'z' | 'A' .. 'Z' | '0' .. '9') as c -> Char.uppercase_ascii c
      | _ -> '_')
    (Filename.remove_extension table)

let table_type table =
  T.T_index (T_name "tables", T_str (Definitions.stem (Places.schema_of table)))

let banner authority = Banner.typescript_lines ~authority __FILE__

let parsed specs file =
  match Decode.parse_file ~root:specs file with
  | Ok json -> Ok json
  | Error e -> Error [ e ]

(* The constructor of the type [name] that holds a value of another
   (typescript/core/src/held-kinds.ts). *)
let held_constructor = Identifiers.Go.lower

let key name = if T.identifier name then T.Ident name else T.Quoted name

(* [json], a value of [ty]: one of a type that holds a value of another
   ([Typing.holds_another]) made by that type's constructor, each of
   [made], and one that holds none as JSON writes it. *)
let rec typed (typing : Typing.t) made file (ty : Typing.ty) json : T.expr =
  let held = function
    | Typing.Named name -> Typing.holds_another typing name
    | _ -> false
  in
  if not (Typing.holds typing held ty) then T.Json_rows json
  else
    match (ty, json) with
    | Typing.Named name, _ when Typing.holds_another typing name ->
        if not (List.mem name !made) then made := name :: !made;
        T.Call (Name (held_constructor name), [ T.Json json ])
    | Typing.Named name, _ ->
        typed_form typing made file (typing.find name).form json
    | Typing.Inline i, _ -> typed_form typing made file i.form json
    | Typing.Nullable _, `Null -> T.Null
    | Typing.Nullable ty, _ -> typed typing made file ty json
    | Typing.List (Some item), `List items ->
        T.array (List.map (typed typing made file item) items)
    | _ ->
        Definitions.refuse
          "%s holds a type that holds a value of another where this writer \
           does not write one"
          file

and typed_form typing made file (form : Typing.form) json =
  let entries member_type fields =
    T.rows
      (List.map
         (fun (name, json) ->
           T.entry (key name) (typed typing made file (member_type name) json))
         fields)
  in
  match (form, json) with
  | Typing.Record { members; rest }, `Assoc fields ->
      entries
        (fun name ->
          match
            List.find_opt (fun (m : Typing.member) -> m.wire = name) members
          with
          | Some m -> m.ty
          | None -> ( match rest with Of ty -> ty | _ -> Typing.Any))
        fields
  | Typing.Map { value; _ }, `Assoc fields -> entries (fun _ -> value) fields
  | Typing.Alias ty, _ -> typed typing made file ty json
  | _ ->
      Definitions.refuse
        "%s holds a type that holds a value of another where this writer \
         does not write one"
        file

let value typing made specs table =
  Result.map
    (fun json ->
      let schema = Definitions.stem (Places.schema_of table) in
      T.const (constant table) ~annotation:(table_type table)
        ~about:
          [
            Doc
              (Printf.sprintf "protocol/specs/src/%s, as `%s` types it." table
                 schema);
          ]
        (typed typing made table (Typing.Named schema) json))
    (parsed specs table)

(* The import of each constructor of [made], if any. *)
let import_made made =
  match List.sort String.compare !made with
  | [] -> []
  | names -> [ T.import (List.map held_constructor names) "./held-kinds" ]

let all results =
  let found, refused =
    List.partition_map (function Ok x -> Left x | Error e -> Right e) results
  in
  if refused = [] then Ok found else Error (List.concat refused)

let import_tables = T.import ~type_only:true [ "tables" ] "./types"

let service_file typing specs spec =
  let service = Roots.service_tables spec in
  let made = ref [] in
  Result.map
    (fun values ->
      {
        Output.path = service_path;
        text =
          T.text
            {
              banner = banner [ "the services' tables of protocol/specs/src" ];
              body =
                (import_tables :: import_made made)
                @ values
                @ [
                    T.const "SERVICE_TABLES" ~as_const:true
                      ~about:
                        [
                          Doc
                            "Every table, by its file under protocol/specs/src.";
                        ]
                      (T.rows
                         (List.map
                            (fun table ->
                              T.entry (Quoted table) (Name (constant table)))
                            service));
                  ];
            };
      })
    (all (List.map (value typing made specs) service))

let retry_file typing specs =
  let made = ref [] in
  Result.map
    (fun v ->
      {
        Output.path = retry_path;
        text =
          T.text
            {
              banner = banner [ "protocol/specs/src/" ^ retry_table ];
              body = (import_tables :: import_made made) @ [ v ];
            };
      })
    (value typing made specs retry_table)

(* [LibrarianPromptScore.json] is [LIBRARIAN_PROMPT_SCORE_SCHEMA]. *)
let element_constant file =
  String.uppercase_ascii (Text.snake (Definitions.stem file)) ^ "_SCHEMA"

let elements_file specs =
  let names =
    Sys.readdir (Filename.concat specs elements)
    |> Array.to_list
    |> List.filter (fun n -> Filename.check_suffix n ".json")
    |> List.sort compare
  in
  Result.map
    (fun consts ->
      {
        Output.path = elements_path;
        text =
          T.text
            {
              banner = banner [ "protocol/specs/src/" ^ elements ];
              body = consts;
            };
      })
    (all
       (List.map
          (fun name ->
            let file = elements ^ "/" ^ name in
            Result.map
              (fun json ->
                T.const (element_constant file) ~as_const:true
                  ~about:
                    [
                      Doc
                        (Printf.sprintf
                           "protocol/specs/src/%s: the JSON Schema of an \
                            element the Librarian asks a model for, as it is \
                            sent."
                           file);
                    ]
                  (Json_rows json))
              (parsed specs file))
          names))

(* Each operation of the Archivist's document, by its operationId: its
   method and its path, a [{name}] for each parameter. *)
let archivist_file (spec : Spec.t) =
  let operations =
    match Archivist_routes.all spec with
    | found -> Ok found
    | exception Definitions.Refused message ->
        Error [ refusal "archivist/openapi.json" message ]
  in
  Result.map
    (fun found ->
      {
        Output.path = archivist_path;
        text =
          T.text
            {
              banner =
                banner
                  [ "protocol/specs/src/archivist/openapi.json and its paths" ];
              body =
                [
                  T.const
                    ~about:
                      [
                        Doc
                          "Each operation of the Archivist, by its \
                           operationId: its method, and its path (a `{name}` \
                           for each parameter, which the caller fills).";
                      ]
                    ~as_const:true "archivistRoutes"
                    (T.rows
                       (List.map
                          (fun { Archivist_routes.method_; path; operation } ->
                            T.entry (Ident operation.operation_id)
                              (Object
                                 {
                                   layout = Inline;
                                   entries =
                                     [
                                       T.entry (Ident "method") (Str method_);
                                       T.entry (Ident "path") (Str path);
                                     ];
                                 }))
                          found));
                ];
            };
      })
    operations

let files ~root (spec : Spec.t) =
  let specs = Filename.concat root "protocol/specs/src" in
  let typing = Typing.of_spec spec ~tables:(Roots.carried_tables spec) in
  all
    [
      service_file typing specs spec;
      retry_file typing specs;
      elements_file specs;
      archivist_file spec;
    ]
