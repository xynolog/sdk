(* Generated from protocol/specs/src/archivist/layout.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type tree = Root | State_home | Anchored_text_dir

let tree_value = function
  | (Root : tree) -> "root"
  | (State_home : tree) -> "stateHome"
  | (Anchored_text_dir : tree) -> "anchoredTextDir"

let tree_json v = `String (tree_value v)

let tree_of_value = function
  | "root" -> Some (Root : tree)
  | "stateHome" -> Some (State_home : tree)
  | "anchoredTextDir" -> Some (Anchored_text_dir : tree)
  | _ -> None

type event_stream = { tree : tree; path : string }

let event_stream_json (r : event_stream) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
       ])

let event_stream_of_json :
    Yojson.Safe.t -> (event_stream, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      Ok ({ tree = v_tree; path = v_path } : event_stream)
  | _ -> malformed ""

type system_stream = { tree : tree; path : string }

let system_stream_json (r : system_stream) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
       ])

let system_stream_of_json :
    Yojson.Safe.t -> (system_stream, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      Ok ({ tree = v_tree; path = v_path } : system_stream)
  | _ -> malformed ""

type event_file = { name : string; digits : int; first : int; max_events : int }

let event_file_json (r : event_file) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("digits", (fun n -> `Int n) r.digits);
         Option.Some ("first", (fun n -> `Int n) r.first);
         Option.Some ("maxEvents", (fun n -> `Int n) r.max_events);
       ])

let event_file_of_json : Yojson.Safe.t -> (event_file, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "digits"; "first"; "maxEvents" ] members in
      let* v_name = required string "name" members in
      let* v_digits = required int "digits" members in
      let* v_first = required int "first" members in
      let* v_max_events = required int "maxEvents" members in
      Ok
        ({
           name = v_name;
           digits = v_digits;
           first = v_first;
           max_events = v_max_events;
         }
          : event_file)
  | _ -> malformed ""

type view = { tree : tree; path : string; schema : Yojson.Safe.t }

let view_json (r : view) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
         Option.Some ("schema", Fun.id r.schema);
       ])

let view_of_json : Yojson.Safe.t -> (view, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path"; "schema" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      let* v_schema = required any "schema" members in
      Ok ({ tree = v_tree; path = v_path; schema = v_schema } : view)
  | _ -> malformed ""

type files_item = { name : string; schema : Yojson.Safe.t }

let files_item_json (r : files_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("schema", Fun.id r.schema);
       ])

let files_item_of_json : Yojson.Safe.t -> (files_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "schema" ] members in
      let* v_name = required string "name" members in
      let* v_schema = required any "schema" members in
      Ok ({ name = v_name; schema = v_schema } : files_item)
  | _ -> malformed ""

type system_projections = {
  tree : tree;
  path : string;
  files : files_item list;
}

let system_projections_json (r : system_projections) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
         Option.Some
           ("files", (fun l -> `List (List.map files_item_json l)) r.files);
       ])

let system_projections_of_json :
    Yojson.Safe.t -> (system_projections, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path"; "files" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      let* v_files =
        required (list (record files_item_of_json)) "files" members
      in
      Ok
        ({ tree = v_tree; path = v_path; files = v_files } : system_projections)
  | _ -> malformed ""

type storage_uri_index = { tree : tree; path : string; schema : Yojson.Safe.t }

let storage_uri_index_json (r : storage_uri_index) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
         Option.Some ("schema", Fun.id r.schema);
       ])

let storage_uri_index_of_json :
    Yojson.Safe.t -> (storage_uri_index, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path"; "schema" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      let* v_schema = required any "schema" members in
      Ok
        ({ tree = v_tree; path = v_path; schema = v_schema }
          : storage_uri_index)
  | _ -> malformed ""

type anchored_text_entry = {
  tree : tree;
  path : string;
  schema : Yojson.Safe.t;
}

let anchored_text_entry_json (r : anchored_text_entry) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
         Option.Some ("schema", Fun.id r.schema);
       ])

let anchored_text_entry_of_json :
    Yojson.Safe.t -> (anchored_text_entry, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path"; "schema" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      let* v_schema = required any "schema" members in
      Ok
        ({ tree = v_tree; path = v_path; schema = v_schema }
          : anchored_text_entry)
  | _ -> malformed ""

type anchored_text_stamp = { tree : tree; path : string }

let anchored_text_stamp_json (r : anchored_text_stamp) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
       ])

let anchored_text_stamp_of_json :
    Yojson.Safe.t -> (anchored_text_stamp, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      Ok ({ tree = v_tree; path = v_path } : anchored_text_stamp)
  | _ -> malformed ""

type t = {
  comment : string;
  event_stream : event_stream;
  system_stream : system_stream;
  event_file : event_file;
  stored_event : Yojson.Safe.t;
  view : view;
  system_projections : system_projections;
  storage_uri_index : storage_uri_index;
  anchored_text_entry : anchored_text_entry;
  anchored_text_stamp : anchored_text_stamp;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some ("eventStream", event_stream_json r.event_stream);
         Option.Some ("systemStream", system_stream_json r.system_stream);
         Option.Some ("eventFile", event_file_json r.event_file);
         Option.Some ("storedEvent", Fun.id r.stored_event);
         Option.Some ("view", view_json r.view);
         Option.Some
           ("systemProjections", system_projections_json r.system_projections);
         Option.Some
           ("storageUriIndex", storage_uri_index_json r.storage_uri_index);
         Option.Some
           ("anchoredTextEntry", anchored_text_entry_json r.anchored_text_entry);
         Option.Some
           ("anchoredTextStamp", anchored_text_stamp_json r.anchored_text_stamp);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [
            "$comment";
            "eventStream";
            "systemStream";
            "eventFile";
            "storedEvent";
            "view";
            "systemProjections";
            "storageUriIndex";
            "anchoredTextEntry";
            "anchoredTextStamp";
          ]
          members
      in
      let* v_comment = required string "$comment" members in
      let* v_event_stream =
        required (record event_stream_of_json) "eventStream" members
      in
      let* v_system_stream =
        required (record system_stream_of_json) "systemStream" members
      in
      let* v_event_file =
        required (record event_file_of_json) "eventFile" members
      in
      let* v_stored_event = required any "storedEvent" members in
      let* v_view = required (record view_of_json) "view" members in
      let* v_system_projections =
        required (record system_projections_of_json) "systemProjections" members
      in
      let* v_storage_uri_index =
        required (record storage_uri_index_of_json) "storageUriIndex" members
      in
      let* v_anchored_text_entry =
        required
          (record anchored_text_entry_of_json)
          "anchoredTextEntry" members
      in
      let* v_anchored_text_stamp =
        required
          (record anchored_text_stamp_of_json)
          "anchoredTextStamp" members
      in
      Ok
        ({
           comment = v_comment;
           event_stream = v_event_stream;
           system_stream = v_system_stream;
           event_file = v_event_file;
           stored_event = v_stored_event;
           view = v_view;
           system_projections = v_system_projections;
           storage_uri_index = v_storage_uri_index;
           anchored_text_entry = v_anchored_text_entry;
           anchored_text_stamp = v_anchored_text_stamp;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "Where the Archivist keeps the record on disk (ARCHIVIST.md \194\167 \
        The record on disk), as far as a reader of its files needs it: each \
        file's tree, `root` (the working tree), `stateHome` (the state \
        directory) or `anchoredTextDir` (the anchored-text store), and its \
        path in that tree. A path's `{resourceId}` is the resource's id, \
        `{uriHash}` the SHA-256 of a storage-uri entry's `uri`, its UTF-8 \
        bytes, in lowercase hex, `{contentChecksum}` a content checksum, and \
        its `{shard}` the two-level shard, `<ab>/<cd>`, of the key the file is \
        filed by (the resource id, the entry's `uri`, or the checksum), as \
        definitions/tables/archivist/shard_cases.ml states the arithmetic. A \
        stream is a directory of event files, named by `eventFile`, numbered \
        from `first` in `digits` decimal digits, each holding at most \
        `maxEvents` events, the next event opening the next file; each line of \
        one is a stored event, compact JSON ended by a single newline, as \
        `storedEvent` names it. A resource's view is JSON indented by two \
        spaces, as `view.schema` names it, and so is each projection of what \
        the `__system__` stream adds up to, as its `schema` names it, and each \
        entry of the storage-uri index, as `storageUriIndex.schema` names it; \
        a projection file that is absent reads as empty. An anchored-text \
        entry is compact JSON, as `anchoredTextEntry.schema` names it. The \
        stamp its entries are taken under is the file `anchoredTextStamp`: the \
        stamp alone, as AnchoredTextStamp's `stamp` is, followed by a newline.";
     event_stream =
       ({ tree = (Root : tree); path = ".xynolog/events/{shard}/{resourceId}" }
         : event_stream);
     system_stream =
       ({ tree = (Root : tree); path = ".xynolog/events/__system__" }
         : system_stream);
     event_file =
       ({
          name = "events-{number}.jsonl";
          digits = 6;
          first = 1;
          max_events = 10000;
        }
         : event_file);
     stored_event =
       `Assoc
         [
           ( "$ref",
             `String "https://xynolog.org/protocol/StoredEventResponse.json" );
         ];
     view =
       ({
          tree = (State_home : tree);
          path = "resources/{shard}/{resourceId}.json";
          schema =
            `Assoc
              [
                ( "$ref",
                  `String "https://xynolog.org/protocol/ResourceView.json" );
              ];
        }
         : view);
     system_projections =
       ({
          tree = (State_home : tree);
          path = "projections/__system__";
          files =
            [
              ({
                 name = "entitytypes.json";
                 schema =
                   `Assoc
                     [
                       ( "$ref",
                         `String
                           "https://xynolog.org/protocol/EntityTypesProjection.json"
                       );
                     ];
               }
                : files_item);
              ({
                 name = "tagschemas.json";
                 schema =
                   `Assoc
                     [
                       ( "$ref",
                         `String
                           "https://xynolog.org/protocol/TagSchemasProjection.json"
                       );
                     ];
               }
                : files_item);
              ({
                 name = "profiles.json";
                 schema =
                   `Assoc
                     [
                       ( "$ref",
                         `String
                           "https://xynolog.org/protocol/ProfilesProjection.json"
                       );
                     ];
               }
                : files_item);
            ];
        }
         : system_projections);
     storage_uri_index =
       ({
          tree = (State_home : tree);
          path = "projections/storage-uri/{shard}/{uriHash}.json";
          schema =
            `Assoc
              [
                ( "$ref",
                  `String "https://xynolog.org/protocol/StorageUriEntry.json" );
              ];
        }
         : storage_uri_index);
     anchored_text_entry =
       ({
          tree = (Anchored_text_dir : tree);
          path = "{shard}/{contentChecksum}.json";
          schema =
            `Assoc
              [
                ( "$ref",
                  `String "https://xynolog.org/protocol/AnchoredTextEntry.json"
                );
              ];
        }
         : anchored_text_entry);
     anchored_text_stamp =
       ({ tree = (Anchored_text_dir : tree); path = "STAMP" }
         : anchored_text_stamp);
   }
    : t)
