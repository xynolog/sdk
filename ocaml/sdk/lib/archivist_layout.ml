(* Generated from protocol/specs/src/archivist/layout.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type stack = {
  directory : string;
  knowledge_base : string;
  knowledge_index : string;
  inference : string;
}

let stack_json (r : stack) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("directory", (fun s -> `String s) r.directory);
         Option.Some ("knowledgeBase", (fun s -> `String s) r.knowledge_base);
         Option.Some ("knowledgeIndex", (fun s -> `String s) r.knowledge_index);
         Option.Some ("inference", (fun s -> `String s) r.inference);
       ])

let stack_of_json : Yojson.Safe.t -> (stack, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [ "directory"; "knowledgeBase"; "knowledgeIndex"; "inference" ]
          members
      in
      let* v_directory = required string "directory" members in
      let* v_knowledge_base = required string "knowledgeBase" members in
      let* v_knowledge_index = required string "knowledgeIndex" members in
      let* v_inference = required string "inference" members in
      Ok
        ({
           directory = v_directory;
           knowledge_base = v_knowledge_base;
           knowledge_index = v_knowledge_index;
           inference = v_inference;
         }
          : stack)
  | _ -> malformed ""

type tree = Root | State_home

let tree_value = function
  | (Root : tree) -> "root"
  | (State_home : tree) -> "stateHome"

let tree_json v = `String (tree_value v)

let tree_of_value = function
  | "root" -> Some (Root : tree)
  | "stateHome" -> Some (State_home : tree)
  | _ -> None

type resource = { name : string; tree : tree; path : string }

let resource_json (r : resource) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
       ])

let resource_of_json : Yojson.Safe.t -> (resource, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "tree"; "path" ] members in
      let* v_name = required string "name" members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      Ok ({ name = v_name; tree = v_tree; path = v_path } : resource)
  | _ -> malformed ""

type vocabulary = { name : string; tree : tree; path : string }

let vocabulary_json (r : vocabulary) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
       ])

let vocabulary_of_json : Yojson.Safe.t -> (vocabulary, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "tree"; "path" ] members in
      let* v_name = required string "name" members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      Ok ({ name = v_name; tree = v_tree; path = v_path } : vocabulary)
  | _ -> malformed ""

type principal = { name : string; tree : tree; path : string }

let principal_json (r : principal) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
       ])

let principal_of_json : Yojson.Safe.t -> (principal, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "tree"; "path" ] members in
      let* v_name = required string "name" members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      Ok ({ name = v_name; tree = v_tree; path = v_path } : principal)
  | _ -> malformed ""

type conversation = { name : string; tree : tree; path : string }

let conversation_json (r : conversation) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
       ])

let conversation_of_json :
    Yojson.Safe.t -> (conversation, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "tree"; "path" ] members in
      let* v_name = required string "name" members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      Ok ({ name = v_name; tree = v_tree; path = v_path } : conversation)
  | _ -> malformed ""

type streams = {
  resource : resource;
  vocabulary : vocabulary;
  principal : principal;
  conversation : conversation;
}

let streams_json (r : streams) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("resource", resource_json r.resource);
         Option.Some ("vocabulary", vocabulary_json r.vocabulary);
         Option.Some ("principal", principal_json r.principal);
         Option.Some ("conversation", conversation_json r.conversation);
       ])

let streams_of_json : Yojson.Safe.t -> (streams, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only [ "resource"; "vocabulary"; "principal"; "conversation" ] members
      in
      let* v_resource = required (record resource_of_json) "resource" members in
      let* v_vocabulary =
        required (record vocabulary_of_json) "vocabulary" members
      in
      let* v_principal =
        required (record principal_of_json) "principal" members
      in
      let* v_conversation =
        required (record conversation_of_json) "conversation" members
      in
      Ok
        ({
           resource = v_resource;
           vocabulary = v_vocabulary;
           principal = v_principal;
           conversation = v_conversation;
         }
          : streams)
  | _ -> malformed ""

type message = { tree : tree; path : string }

let message_json (r : message) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
       ])

let message_of_json : Yojson.Safe.t -> (message, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      Ok ({ tree = v_tree; path = v_path } : message)
  | _ -> malformed ""

type given_text = { tree : tree; path : string }

let given_text_json (r : given_text) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
       ])

let given_text_of_json : Yojson.Safe.t -> (given_text, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      Ok ({ tree = v_tree; path = v_path } : given_text)
  | _ -> malformed ""

type anchored_text = { tree : tree; path : string }

let anchored_text_json (r : anchored_text) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
       ])

let anchored_text_of_json :
    Yojson.Safe.t -> (anchored_text, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      Ok ({ tree = v_tree; path = v_path } : anchored_text)
  | _ -> malformed ""

type chosen_files = {
  message : message;
  given_text : given_text;
  anchored_text : anchored_text;
}

let chosen_files_json (r : chosen_files) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("message", message_json r.message);
         Option.Some ("givenText", given_text_json r.given_text);
         Option.Some ("anchoredText", anchored_text_json r.anchored_text);
       ])

let chosen_files_of_json :
    Yojson.Safe.t -> (chosen_files, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "message"; "givenText"; "anchoredText" ] members in
      let* v_message = required (record message_of_json) "message" members in
      let* v_given_text =
        required (record given_text_of_json) "givenText" members
      in
      let* v_anchored_text =
        required (record anchored_text_of_json) "anchoredText" members
      in
      Ok
        ({
           message = v_message;
           given_text = v_given_text;
           anchored_text = v_anchored_text;
         }
          : chosen_files)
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

type projections = { tree : tree; path : string; files : files_item list }

let projections_json (r : projections) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("tree", tree_json r.tree);
         Option.Some ("path", (fun s -> `String s) r.path);
         Option.Some
           ("files", (fun l -> `List (List.map files_item_json l)) r.files);
       ])

let projections_of_json : Yojson.Safe.t -> (projections, Fault.t) Stdlib.result
    =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "tree"; "path"; "files" ] members in
      let* v_tree = required (enum tree_of_value) "tree" members in
      let* v_path = required string "path" members in
      let* v_files =
        required (list (record files_item_of_json)) "files" members
      in
      Ok ({ tree = v_tree; path = v_path; files = v_files } : projections)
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

type t = {
  comment : string;
  folder : string;
  project_file : string;
  stack : stack;
  streams : streams;
  chosen_files : chosen_files;
  event_file : event_file;
  stored_event : Yojson.Safe.t;
  view : view;
  projections : projections;
  storage_uri_index : storage_uri_index;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some ("folder", (fun s -> `String s) r.folder);
         Option.Some ("projectFile", (fun s -> `String s) r.project_file);
         Option.Some ("stack", stack_json r.stack);
         Option.Some ("streams", streams_json r.streams);
         Option.Some ("chosenFiles", chosen_files_json r.chosen_files);
         Option.Some ("eventFile", event_file_json r.event_file);
         Option.Some ("storedEvent", Fun.id r.stored_event);
         Option.Some ("view", view_json r.view);
         Option.Some ("projections", projections_json r.projections);
         Option.Some
           ("storageUriIndex", storage_uri_index_json r.storage_uri_index);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [
            "$comment";
            "folder";
            "projectFile";
            "stack";
            "streams";
            "chosenFiles";
            "eventFile";
            "storedEvent";
            "view";
            "projections";
            "storageUriIndex";
          ]
          members
      in
      let* v_comment = required string "$comment" members in
      let* v_folder = required string "folder" members in
      let* v_project_file = required string "projectFile" members in
      let* v_stack = required (record stack_of_json) "stack" members in
      let* v_streams = required (record streams_of_json) "streams" members in
      let* v_chosen_files =
        required (record chosen_files_of_json) "chosenFiles" members
      in
      let* v_event_file =
        required (record event_file_of_json) "eventFile" members
      in
      let* v_stored_event = required any "storedEvent" members in
      let* v_view = required (record view_of_json) "view" members in
      let* v_projections =
        required (record projections_of_json) "projections" members
      in
      let* v_storage_uri_index =
        required (record storage_uri_index_of_json) "storageUriIndex" members
      in
      Ok
        ({
           comment = v_comment;
           folder = v_folder;
           project_file = v_project_file;
           stack = v_stack;
           streams = v_streams;
           chosen_files = v_chosen_files;
           event_file = v_event_file;
           stored_event = v_stored_event;
           view = v_view;
           projections = v_projections;
           storage_uri_index = v_storage_uri_index;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "What a knowledge base's folder is called, where each thing in it is, \
        and where the Archivist keeps the record on disk (ARCHIVIST.md \
        \194\167 The record on disk), as far as a reader of its files needs \
        it. `folder` is the folder's name: it is at the top of the working \
        tree, and a directory that holds it is a knowledge base's root. \
        `projectFile` and `stack` are in the working tree too: the project \
        file, which definitions/schemas/kb_identity/project_config.ml holds, \
        and the stack's `directory` with its documents \
        (definitions/schemas/stack/README.md), which the launcher reads and \
        the Archivist does not. An `inference` document's `{inferenceName}` is \
        its `metadata.name`. The rest is the record's: each file's tree, \
        `root` (the working tree) or `stateHome` (the state directory), and \
        its path in that tree. A path's `{resourceId}` is the resource's id, \
        `{conversationId}` the conversation's, `{didHash}` the SHA-256 of a \
        principal's DID, and `{uriHash}` of a storage-uri entry's `uri`, each \
        of its UTF-8 bytes and in lowercase hex, and its `{shard}` the \
        two-level shard, `<ab>/<cd>`, of the key the file is filed by (the \
        resource id, the conversation's, the DID, or the entry's `uri`), as \
        definitions/tables/archivist/shard_cases.ml states the arithmetic. \
        `streams` is each kind of stream: its `name`, whose `{resourceId}` is \
        the resource's id, whose `{principalDid}` is the principal's DID, as \
        it is spelled, and whose `{conversationId}` is the conversation's id, \
        and its directory, at `path`. A stream is the event files of its \
        directory, named by `eventFile`, numbered from `first` in `digits` \
        decimal digits, each holding at most `maxEvents` events, the next \
        event opening the next file; each line of one is a stored event, \
        compact JSON ended by a single newline, as `storedEvent` names it. \
        `chosenFiles` is where the file of a resource is when the Archivist \
        chooses its place: a `message`'s, in its conversation's directory, a \
        `givenText`'s, which is not sharded, and an `anchoredText`'s, in the \
        directory of the resource it is of and named by the content it was \
        read from, whose checksum is its `{contentChecksum}`. A given text's \
        is its own. Beside its events a conversation's directory holds its \
        messages' files, and a resource's its anchored texts; no other \
        stream's holds anything else. A resource's view is JSON indented by \
        two spaces, as `view.schema` names it, and so is each of \
        `projections`, what the vocabulary's stream and the principals' add up \
        to, as its `schema` names it, and each entry of the storage-uri index, \
        as `storageUriIndex.schema` names it; a projection file that is absent \
        reads as empty.";
     folder = ".xyno";
     project_file = ".xyno/config.yaml";
     stack =
       ({
          directory = ".xyno/stack";
          knowledge_base = ".xyno/stack/knowledge-base.yaml";
          knowledge_index = ".xyno/stack/index.yaml";
          inference = ".xyno/stack/inference/{inferenceName}.yaml";
        }
         : stack);
     streams =
       ({
          resource =
            ({
               name = "resources/{resourceId}";
               tree = (Root : tree);
               path = ".xyno/resources/{shard}/{resourceId}";
             }
              : resource);
          vocabulary =
            ({
               name = "vocabulary";
               tree = (Root : tree);
               path = ".xyno/vocabulary";
             }
              : vocabulary);
          principal =
            ({
               name = "principals/{principalDid}";
               tree = (Root : tree);
               path = ".xyno/principals/{shard}/{didHash}";
             }
              : principal);
          conversation =
            ({
               name = "conversations/{conversationId}";
               tree = (Root : tree);
               path = ".xyno/conversations/{shard}/{conversationId}";
             }
              : conversation);
        }
         : streams);
     chosen_files =
       ({
          message =
            ({
               tree = (Root : tree);
               path =
                 ".xyno/conversations/{shard}/{conversationId}/{resourceId}";
             }
              : message);
          given_text =
            ({
               tree = (Root : tree);
               path = ".xyno/conversations/given/{contentChecksum}";
             }
              : given_text);
          anchored_text =
            ({
               tree = (Root : tree);
               path =
                 ".xyno/resources/{shard}/{resourceId}/{contentChecksum}.json";
             }
              : anchored_text);
        }
         : chosen_files);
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
     projections =
       ({
          tree = (State_home : tree);
          path = "projections";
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
         : projections);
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
   }
    : t)
