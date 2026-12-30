(* Generated from protocol/specs/src/archivist/derived.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type derived_file_sharded_by = Resource_id | Uri

let derived_file_sharded_by_value = function
  | (Resource_id : derived_file_sharded_by) -> "resourceId"
  | (Uri : derived_file_sharded_by) -> "uri"

let derived_file_sharded_by_json v = `String (derived_file_sharded_by_value v)

let derived_file_sharded_by_of_value = function
  | "resourceId" -> Some (Resource_id : derived_file_sharded_by)
  | "uri" -> Some (Uri : derived_file_sharded_by)
  | _ -> None

type derived_file = {
  what : string;
  path : string;
  sharded_by : derived_file_sharded_by option;
  schema : Yojson.Safe.t;
}

let derived_file_json (r : derived_file) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("what", (fun s -> `String s) r.what);
         Option.Some ("path", (fun s -> `String s) r.path);
         Option.map
           (fun v -> ("shardedBy", derived_file_sharded_by_json v))
           r.sharded_by;
         Option.Some ("schema", Fun.id r.schema);
       ])

let derived_file_of_json :
    Yojson.Safe.t -> (derived_file, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "what"; "path"; "shardedBy"; "schema" ] members in
      let* v_what = required string "what" members in
      let* v_path = required string "path" members in
      let* v_sharded_by =
        optional (enum derived_file_sharded_by_of_value) "shardedBy" members
      in
      let* v_schema = required any "schema" members in
      Ok
        ({
           what = v_what;
           path = v_path;
           sharded_by = v_sharded_by;
           schema = v_schema;
         }
          : derived_file)
  | _ -> malformed ""

type files = {
  view : derived_file;
  entity_types : derived_file;
  tag_schemas : derived_file;
  profiles : derived_file;
  storage_uri : derived_file;
}

let files_json (r : files) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("view", derived_file_json r.view);
         Option.Some ("entityTypes", derived_file_json r.entity_types);
         Option.Some ("tagSchemas", derived_file_json r.tag_schemas);
         Option.Some ("profiles", derived_file_json r.profiles);
         Option.Some ("storageUri", derived_file_json r.storage_uri);
       ])

let files_of_json : Yojson.Safe.t -> (files, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [ "view"; "entityTypes"; "tagSchemas"; "profiles"; "storageUri" ]
          members
      in
      let* v_view = required (record derived_file_of_json) "view" members in
      let* v_entity_types =
        required (record derived_file_of_json) "entityTypes" members
      in
      let* v_tag_schemas =
        required (record derived_file_of_json) "tagSchemas" members
      in
      let* v_profiles =
        required (record derived_file_of_json) "profiles" members
      in
      let* v_storage_uri =
        required (record derived_file_of_json) "storageUri" members
      in
      Ok
        ({
           view = v_view;
           entity_types = v_entity_types;
           tag_schemas = v_tag_schemas;
           profiles = v_profiles;
           storage_uri = v_storage_uri;
         }
          : files)
  | _ -> malformed ""

type path_hole = { name : string; what : string; schema : Yojson.Safe.t }

let path_hole_json (r : path_hole) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("what", (fun s -> `String s) r.what);
         Option.Some ("schema", Fun.id r.schema);
       ])

let path_hole_of_json : Yojson.Safe.t -> (path_hole, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "what"; "schema" ] members in
      let* v_name = required string "name" members in
      let* v_what = required string "what" members in
      let* v_schema = required any "schema" members in
      Ok ({ name = v_name; what = v_what; schema = v_schema } : path_hole)
  | _ -> malformed ""

type t = { comment : string; files : files; holes : path_hole list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some ("files", files_json r.files);
         Option.Some
           ("holes", (fun l -> `List (List.map path_hole_json l)) r.holes);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "files"; "holes" ] members in
      let* v_comment = required string "$comment" members in
      let* v_files = required (record files_of_json) "files" members in
      let* v_holes =
        required (list (record path_hole_of_json)) "holes" members
      in
      Ok ({ comment = v_comment; files = v_files; holes = v_holes } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "What the Archivist makes of the record, in its state directory \
        (ARCHIVIST.md \194\167 The views): it can make every file here again \
        from what is in the knowledge base's folder, and none of them is part \
        of a knowledge base. `files` is each kind, and `holes` says what fills \
        each part of a path that is in braces: `{shard}`, `{resourceId}` and \
        `{uriHash}`. Each file is JSON indented by two spaces. One of the \
        vocabulary's or the principals' that is absent reads as empty.";
     files =
       ({
          view =
            ({
               what =
                 "A resource's view: its descriptor and its annotations, as \
                  the events of its stream leave them.";
               path = "resources/{shard}/{resourceId}.json";
               sharded_by = Some (Resource_id : derived_file_sharded_by);
               schema =
                 `Assoc
                   [
                     ( "$ref",
                       `String "https://xynolog.org/protocol/ResourceView.json"
                     );
                   ];
             }
              : derived_file);
          entity_types =
            ({
               what = "Every entity type of the vocabulary.";
               path = "projections/entitytypes.json";
               sharded_by = None;
               schema =
                 `Assoc
                   [
                     ( "$ref",
                       `String
                         "https://xynolog.org/protocol/EntityTypesProjection.json"
                     );
                   ];
             }
              : derived_file);
          tag_schemas =
            ({
               what = "Every tag schema of the vocabulary.";
               path = "projections/tagschemas.json";
               sharded_by = None;
               schema =
                 `Assoc
                   [
                     ( "$ref",
                       `String
                         "https://xynolog.org/protocol/TagSchemasProjection.json"
                     );
                   ];
             }
              : derived_file);
          profiles =
            ({
               what = "What each principal is called, and since when.";
               path = "projections/profiles.json";
               sharded_by = None;
               schema =
                 `Assoc
                   [
                     ( "$ref",
                       `String
                         "https://xynolog.org/protocol/ProfilesProjection.json"
                     );
                   ];
             }
              : derived_file);
          storage_uri =
            ({
               what =
                 "An entry of the storage-uri index: which resource holds the \
                  file at a storage URI, as its display or as another of its \
                  representations.";
               path = "projections/storage-uri/{shard}/{uriHash}.json";
               sharded_by = Some (Uri : derived_file_sharded_by);
               schema =
                 `Assoc
                   [
                     ( "$ref",
                       `String
                         "https://xynolog.org/protocol/StorageUriEntry.json" );
                   ];
             }
              : derived_file);
        }
         : files);
     holes =
       [
         ({
            name = "shard";
            what =
              "The two-level shard, `<ab>/<cd>`, of the key the file is filed \
               by, as definitions/tables/archivist/shard_cases.ml states the \
               arithmetic.";
            schema =
              `Assoc
                [
                  ("type", `String "string");
                  ("pattern", `String "^[0-9a-f][0-9a-f]/[0-9a-f][0-9a-f]$");
                ];
          }
           : path_hole);
         ({
            name = "resourceId";
            what = "The resource's id.";
            schema =
              `Assoc
                [
                  ( "$ref",
                    `String "https://xynolog.org/protocol/ResourceId.json" );
                ];
          }
           : path_hole);
         ({
            name = "uriHash";
            what =
              "The SHA-256 of the UTF-8 bytes of the entry's `uri`, in \
               lowercase hex.";
            schema =
              `Assoc
                [
                  ("type", `String "string");
                  ("minLength", `Int 64);
                  ("maxLength", `Int 64);
                  ("pattern", `String "^[0-9a-f]+$");
                ];
          }
           : path_hole);
       ];
   }
    : t)
