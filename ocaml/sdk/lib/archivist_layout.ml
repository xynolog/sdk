(* Generated from protocol/specs/src/archivist/layout.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type knowledge_base_file_sharded_by =
  | Resource_id
  | Conversation_id
  | Principal_did

let knowledge_base_file_sharded_by_value = function
  | (Resource_id : knowledge_base_file_sharded_by) -> "resourceId"
  | (Conversation_id : knowledge_base_file_sharded_by) -> "conversationId"
  | (Principal_did : knowledge_base_file_sharded_by) -> "principalDid"

let knowledge_base_file_sharded_by_json v =
  `String (knowledge_base_file_sharded_by_value v)

let knowledge_base_file_sharded_by_of_value = function
  | "resourceId" -> Some (Resource_id : knowledge_base_file_sharded_by)
  | "conversationId" -> Some (Conversation_id : knowledge_base_file_sharded_by)
  | "principalDid" -> Some (Principal_did : knowledge_base_file_sharded_by)
  | _ -> None

type knowledge_base_file_encoding = Yaml | Json | Json_lines | Text | Bytes

let knowledge_base_file_encoding_value = function
  | (Yaml : knowledge_base_file_encoding) -> "yaml"
  | (Json : knowledge_base_file_encoding) -> "json"
  | (Json_lines : knowledge_base_file_encoding) -> "jsonLines"
  | (Text : knowledge_base_file_encoding) -> "text"
  | (Bytes : knowledge_base_file_encoding) -> "bytes"

let knowledge_base_file_encoding_json v =
  `String (knowledge_base_file_encoding_value v)

let knowledge_base_file_encoding_of_value = function
  | "yaml" -> Some (Yaml : knowledge_base_file_encoding)
  | "json" -> Some (Json : knowledge_base_file_encoding)
  | "jsonLines" -> Some (Json_lines : knowledge_base_file_encoding)
  | "text" -> Some (Text : knowledge_base_file_encoding)
  | "bytes" -> Some (Bytes : knowledge_base_file_encoding)
  | _ -> None

type knowledge_base_file_written_by = Archivist | Person

let knowledge_base_file_written_by_value = function
  | (Archivist : knowledge_base_file_written_by) -> "archivist"
  | (Person : knowledge_base_file_written_by) -> "person"

let knowledge_base_file_written_by_json v =
  `String (knowledge_base_file_written_by_value v)

let knowledge_base_file_written_by_of_value = function
  | "archivist" -> Some (Archivist : knowledge_base_file_written_by)
  | "person" -> Some (Person : knowledge_base_file_written_by)
  | _ -> None

type knowledge_base_file_change = Appended | Written_over | Never

let knowledge_base_file_change_value = function
  | (Appended : knowledge_base_file_change) -> "appended"
  | (Written_over : knowledge_base_file_change) -> "writtenOver"
  | (Never : knowledge_base_file_change) -> "never"

let knowledge_base_file_change_json v =
  `String (knowledge_base_file_change_value v)

let knowledge_base_file_change_of_value = function
  | "appended" -> Some (Appended : knowledge_base_file_change)
  | "writtenOver" -> Some (Written_over : knowledge_base_file_change)
  | "never" -> Some (Never : knowledge_base_file_change)
  | _ -> None

type knowledge_base_file = {
  what : string;
  path : string;
  sharded_by : knowledge_base_file_sharded_by option;
  encoding : knowledge_base_file_encoding;
  schema : Yojson.Safe.t option;
  written_by : knowledge_base_file_written_by;
  change : knowledge_base_file_change;
  required : bool;
}

let knowledge_base_file_json (r : knowledge_base_file) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("what", (fun s -> `String s) r.what);
         Option.Some ("path", (fun s -> `String s) r.path);
         Option.map
           (fun v -> ("shardedBy", knowledge_base_file_sharded_by_json v))
           r.sharded_by;
         Option.Some ("encoding", knowledge_base_file_encoding_json r.encoding);
         Option.map (fun v -> ("schema", Fun.id v)) r.schema;
         Option.Some
           ("writtenBy", knowledge_base_file_written_by_json r.written_by);
         Option.Some ("change", knowledge_base_file_change_json r.change);
         Option.Some ("required", (fun b -> `Bool b) r.required);
       ])

let knowledge_base_file_of_json :
    Yojson.Safe.t -> (knowledge_base_file, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [
            "what";
            "path";
            "shardedBy";
            "encoding";
            "schema";
            "writtenBy";
            "change";
            "required";
          ]
          members
      in
      let* v_what = required string "what" members in
      let* v_path = required string "path" members in
      let* v_sharded_by =
        optional
          (enum knowledge_base_file_sharded_by_of_value)
          "shardedBy" members
      in
      let* v_encoding =
        required (enum knowledge_base_file_encoding_of_value) "encoding" members
      in
      let* v_schema = optional any "schema" members in
      let* v_written_by =
        required
          (enum knowledge_base_file_written_by_of_value)
          "writtenBy" members
      in
      let* v_change =
        required (enum knowledge_base_file_change_of_value) "change" members
      in
      let* v_required = required bool "required" members in
      Ok
        ({
           what = v_what;
           path = v_path;
           sharded_by = v_sharded_by;
           encoding = v_encoding;
           schema = v_schema;
           written_by = v_written_by;
           change = v_change;
           required = v_required;
         }
          : knowledge_base_file)
  | _ -> malformed ""

type files = {
  project_file : knowledge_base_file;
  knowledge_base : knowledge_base_file;
  knowledge_index : knowledge_base_file;
  inference : knowledge_base_file;
  resource_events : knowledge_base_file;
  vocabulary_events : knowledge_base_file;
  principal_events : knowledge_base_file;
  conversation_events : knowledge_base_file;
  message : knowledge_base_file;
  given_text : knowledge_base_file;
  anchored_text : knowledge_base_file;
}

let files_json (r : files) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("projectFile", knowledge_base_file_json r.project_file);
         Option.Some ("knowledgeBase", knowledge_base_file_json r.knowledge_base);
         Option.Some
           ("knowledgeIndex", knowledge_base_file_json r.knowledge_index);
         Option.Some ("inference", knowledge_base_file_json r.inference);
         Option.Some
           ("resourceEvents", knowledge_base_file_json r.resource_events);
         Option.Some
           ("vocabularyEvents", knowledge_base_file_json r.vocabulary_events);
         Option.Some
           ("principalEvents", knowledge_base_file_json r.principal_events);
         Option.Some
           ("conversationEvents", knowledge_base_file_json r.conversation_events);
         Option.Some ("message", knowledge_base_file_json r.message);
         Option.Some ("givenText", knowledge_base_file_json r.given_text);
         Option.Some ("anchoredText", knowledge_base_file_json r.anchored_text);
       ])

let files_of_json : Yojson.Safe.t -> (files, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [
            "projectFile";
            "knowledgeBase";
            "knowledgeIndex";
            "inference";
            "resourceEvents";
            "vocabularyEvents";
            "principalEvents";
            "conversationEvents";
            "message";
            "givenText";
            "anchoredText";
          ]
          members
      in
      let* v_project_file =
        required (record knowledge_base_file_of_json) "projectFile" members
      in
      let* v_knowledge_base =
        required (record knowledge_base_file_of_json) "knowledgeBase" members
      in
      let* v_knowledge_index =
        required (record knowledge_base_file_of_json) "knowledgeIndex" members
      in
      let* v_inference =
        required (record knowledge_base_file_of_json) "inference" members
      in
      let* v_resource_events =
        required (record knowledge_base_file_of_json) "resourceEvents" members
      in
      let* v_vocabulary_events =
        required (record knowledge_base_file_of_json) "vocabularyEvents" members
      in
      let* v_principal_events =
        required (record knowledge_base_file_of_json) "principalEvents" members
      in
      let* v_conversation_events =
        required
          (record knowledge_base_file_of_json)
          "conversationEvents" members
      in
      let* v_message =
        required (record knowledge_base_file_of_json) "message" members
      in
      let* v_given_text =
        required (record knowledge_base_file_of_json) "givenText" members
      in
      let* v_anchored_text =
        required (record knowledge_base_file_of_json) "anchoredText" members
      in
      Ok
        ({
           project_file = v_project_file;
           knowledge_base = v_knowledge_base;
           knowledge_index = v_knowledge_index;
           inference = v_inference;
           resource_events = v_resource_events;
           vocabulary_events = v_vocabulary_events;
           principal_events = v_principal_events;
           conversation_events = v_conversation_events;
           message = v_message;
           given_text = v_given_text;
           anchored_text = v_anchored_text;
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

type resource = { name : string; directory : string }

let resource_json (r : resource) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("directory", (fun s -> `String s) r.directory);
       ])

let resource_of_json : Yojson.Safe.t -> (resource, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "directory" ] members in
      let* v_name = required string "name" members in
      let* v_directory = required string "directory" members in
      Ok ({ name = v_name; directory = v_directory } : resource)
  | _ -> malformed ""

type vocabulary = { name : string; directory : string }

let vocabulary_json (r : vocabulary) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("directory", (fun s -> `String s) r.directory);
       ])

let vocabulary_of_json : Yojson.Safe.t -> (vocabulary, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "directory" ] members in
      let* v_name = required string "name" members in
      let* v_directory = required string "directory" members in
      Ok ({ name = v_name; directory = v_directory } : vocabulary)
  | _ -> malformed ""

type principal = { name : string; directory : string }

let principal_json (r : principal) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("directory", (fun s -> `String s) r.directory);
       ])

let principal_of_json : Yojson.Safe.t -> (principal, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "directory" ] members in
      let* v_name = required string "name" members in
      let* v_directory = required string "directory" members in
      Ok ({ name = v_name; directory = v_directory } : principal)
  | _ -> malformed ""

type conversation = { name : string; directory : string }

let conversation_json (r : conversation) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("directory", (fun s -> `String s) r.directory);
       ])

let conversation_of_json :
    Yojson.Safe.t -> (conversation, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "directory" ] members in
      let* v_name = required string "name" members in
      let* v_directory = required string "directory" members in
      Ok ({ name = v_name; directory = v_directory } : conversation)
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

type t = {
  comment : string;
  folder : string;
  files : files;
  holes : path_hole list;
  stack_directory : string;
  streams : streams;
  event_file : event_file;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some ("folder", (fun s -> `String s) r.folder);
         Option.Some ("files", files_json r.files);
         Option.Some
           ("holes", (fun l -> `List (List.map path_hole_json l)) r.holes);
         Option.Some ("stackDirectory", (fun s -> `String s) r.stack_directory);
         Option.Some ("streams", streams_json r.streams);
         Option.Some ("eventFile", event_file_json r.event_file);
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
            "files";
            "holes";
            "stackDirectory";
            "streams";
            "eventFile";
          ]
          members
      in
      let* v_comment = required string "$comment" members in
      let* v_folder = required string "folder" members in
      let* v_files = required (record files_of_json) "files" members in
      let* v_holes =
        required (list (record path_hole_of_json)) "holes" members
      in
      let* v_stack_directory = required string "stackDirectory" members in
      let* v_streams = required (record streams_of_json) "streams" members in
      let* v_event_file =
        required (record event_file_of_json) "eventFile" members
      in
      Ok
        ({
           comment = v_comment;
           folder = v_folder;
           files = v_files;
           holes = v_holes;
           stack_directory = v_stack_directory;
           streams = v_streams;
           event_file = v_event_file;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "What a knowledge base's folder is called, and every kind of file in \
        it. `folder` is at the top of the working tree, and a directory that \
        holds it is a knowledge base's root. `files` is the whole list: a file \
        in the folder that is of no kind there is no part of a knowledge base, \
        and whoever reads the folder passes over it, but for an event file \
        where no stream is, which the Archivist refuses to start on \
        (ARCHIVIST.md \194\167 Boot and shutdown). `holes` says what fills \
        each part of a path that is in braces: `{shard}`, `{resourceId}`, \
        `{conversationId}`, `{didHash}`, `{contentChecksum}`, \
        `{inferenceName}` and `{eventFile}`. `streams` is each kind of stream: \
        its `name`, whose `{resourceId}` is the resource's id, whose \
        `{principalDid}` is the principal's DID, as it is spelled, and whose \
        `{conversationId}` is the conversation's id, and the `directory` its \
        event files are in. An event file is named as `eventFile` says, its \
        `{number}` counted from `first` in `digits` decimal digits. It holds \
        at most `maxEvents` events, and the next event opens the next file. \
        Beside a resource's event files are its anchored texts, and beside a \
        conversation's its messages: neither is ever named as an event file \
        is. What the Archivist makes of the record is in no knowledge base's \
        folder: definitions/tables/archivist/derived.ml lists it.";
     folder = ".xyno";
     files =
       ({
          project_file =
            ({
               what =
                 "The project file: the knowledge base's name, its identity, \
                  and whether its changes are staged in git. The Archivist \
                  starts on a folder that holds this alone.";
               path = ".xyno/config.yaml";
               sharded_by = None;
               encoding = (Yaml : knowledge_base_file_encoding);
               schema =
                 Some
                   (`Assoc
                      [
                        ( "$ref",
                          `String
                            "https://xynolog.org/protocol/ProjectConfig.json" );
                      ]);
               written_by = (Person : knowledge_base_file_written_by);
               change = (Written_over : knowledge_base_file_change);
               required = true;
             }
              : knowledge_base_file);
          knowledge_base =
            ({
               what =
                 "The stack's KnowledgeBase document. The launcher starts no \
                  stack without this one, the KnowledgeIndex and an Inference.";
               path = ".xyno/stack/knowledge-base.yaml";
               sharded_by = None;
               encoding = (Yaml : knowledge_base_file_encoding);
               schema =
                 Some
                   (`Assoc
                      [
                        ( "$ref",
                          `String
                            "https://xynolog.org/protocol/StackKnowledgeBase.json"
                        );
                      ]);
               written_by = (Person : knowledge_base_file_written_by);
               change = (Written_over : knowledge_base_file_change);
               required = false;
             }
              : knowledge_base_file);
          knowledge_index =
            ({
               what = "The stack's KnowledgeIndex document.";
               path = ".xyno/stack/index.yaml";
               sharded_by = None;
               encoding = (Yaml : knowledge_base_file_encoding);
               schema =
                 Some
                   (`Assoc
                      [
                        ( "$ref",
                          `String
                            "https://xynolog.org/protocol/KnowledgeIndex.json"
                        );
                      ]);
               written_by = (Person : knowledge_base_file_written_by);
               change = (Written_over : knowledge_base_file_change);
               required = false;
             }
              : knowledge_base_file);
          inference =
            ({
               what =
                 "An Inference document of the stack's. There may be several, \
                  each named by its `metadata.name`.";
               path = ".xyno/stack/inference/{inferenceName}.yaml";
               sharded_by = None;
               encoding = (Yaml : knowledge_base_file_encoding);
               schema =
                 Some
                   (`Assoc
                      [
                        ( "$ref",
                          `String "https://xynolog.org/protocol/Inference.json"
                        );
                      ]);
               written_by = (Person : knowledge_base_file_written_by);
               change = (Written_over : knowledge_base_file_change);
               required = false;
             }
              : knowledge_base_file);
          resource_events =
            ({
               what =
                 "The events of one resource: what was made, marked and done \
                  of it.";
               path = ".xyno/resources/{shard}/{resourceId}/{eventFile}";
               sharded_by = Some (Resource_id : knowledge_base_file_sharded_by);
               encoding = (Json_lines : knowledge_base_file_encoding);
               schema =
                 Some
                   (`Assoc
                      [
                        ( "$ref",
                          `String
                            "https://xynolog.org/protocol/StoredEventResponse.json"
                        );
                      ]);
               written_by = (Archivist : knowledge_base_file_written_by);
               change = (Appended : knowledge_base_file_change);
               required = false;
             }
              : knowledge_base_file);
          vocabulary_events =
            ({
               what =
                 "The events of the knowledge base's vocabulary: its entity \
                  types and its tag schemas.";
               path = ".xyno/vocabulary/{eventFile}";
               sharded_by = None;
               encoding = (Json_lines : knowledge_base_file_encoding);
               schema =
                 Some
                   (`Assoc
                      [
                        ( "$ref",
                          `String
                            "https://xynolog.org/protocol/StoredEventResponse.json"
                        );
                      ]);
               written_by = (Archivist : knowledge_base_file_written_by);
               change = (Appended : knowledge_base_file_change);
               required = false;
             }
              : knowledge_base_file);
          principal_events =
            ({
               what =
                 "The events of one principal, a person or an agent: what they \
                  are called. The events say whose they are.";
               path = ".xyno/principals/{shard}/{didHash}/{eventFile}";
               sharded_by =
                 Some (Principal_did : knowledge_base_file_sharded_by);
               encoding = (Json_lines : knowledge_base_file_encoding);
               schema =
                 Some
                   (`Assoc
                      [
                        ( "$ref",
                          `String
                            "https://xynolog.org/protocol/StoredEventResponse.json"
                        );
                      ]);
               written_by = (Archivist : knowledge_base_file_written_by);
               change = (Appended : knowledge_base_file_change);
               required = false;
             }
              : knowledge_base_file);
          conversation_events =
            ({
               what = "The events of one conversation: its turns and its runs.";
               path = ".xyno/conversations/{shard}/{conversationId}/{eventFile}";
               sharded_by =
                 Some (Conversation_id : knowledge_base_file_sharded_by);
               encoding = (Json_lines : knowledge_base_file_encoding);
               schema =
                 Some
                   (`Assoc
                      [
                        ( "$ref",
                          `String
                            "https://xynolog.org/protocol/StoredEventResponse.json"
                        );
                      ]);
               written_by = (Archivist : knowledge_base_file_written_by);
               change = (Appended : knowledge_base_file_change);
               required = false;
             }
              : knowledge_base_file);
          message =
            ({
               what =
                 "A message of a conversation, in the conversation's \
                  directory: its name is the id of the resource it is.";
               path =
                 ".xyno/conversations/{shard}/{conversationId}/{resourceId}";
               sharded_by =
                 Some (Conversation_id : knowledge_base_file_sharded_by);
               encoding = (Bytes : knowledge_base_file_encoding);
               schema = None;
               written_by = (Archivist : knowledge_base_file_written_by);
               change = (Never : knowledge_base_file_change);
               required = false;
             }
              : knowledge_base_file);
          given_text =
            ({
               what =
                 "A text given to a model: its instructions, byte for byte as \
                  they were sent, or its tool definitions, as canonical JSON. \
                  It is named by its own checksum.";
               path = ".xyno/conversations/given/{contentChecksum}";
               sharded_by = None;
               encoding = (Text : knowledge_base_file_encoding);
               schema = None;
               written_by = (Archivist : knowledge_base_file_written_by);
               change = (Never : knowledge_base_file_change);
               required = false;
             }
              : knowledge_base_file);
          anchored_text =
            ({
               what =
                 "The anchored text of one content of a resource, which has at \
                  most one: it is in the resource's directory, named by that \
                  content's checksum.";
               path =
                 ".xyno/resources/{shard}/{resourceId}/{contentChecksum}.json";
               sharded_by = Some (Resource_id : knowledge_base_file_sharded_by);
               encoding = (Json : knowledge_base_file_encoding);
               schema =
                 Some
                   (`Assoc
                      [
                        ( "$ref",
                          `String
                            "https://xynolog.org/protocol/PageAnchoredText.json"
                        );
                      ]);
               written_by = (Archivist : knowledge_base_file_written_by);
               change = (Written_over : knowledge_base_file_change);
               required = false;
             }
              : knowledge_base_file);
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
            name = "conversationId";
            what = "The conversation's id.";
            schema =
              `Assoc
                [
                  ( "$ref",
                    `String "https://xynolog.org/protocol/ConversationId.json"
                  );
                ];
          }
           : path_hole);
         ({
            name = "didHash";
            what =
              "The SHA-256 of the UTF-8 bytes of the principal's DID, in \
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
         ({
            name = "contentChecksum";
            what = "The SHA-256 of the content's bytes, in lowercase hex.";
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
         ({
            name = "inferenceName";
            what = "The document's `metadata.name`.";
            schema =
              `Assoc
                [
                  ( "$ref",
                    `String
                      "https://xynolog.org/protocol/Metadata.json#/properties/name"
                  );
                ];
          }
           : path_hole);
         ({
            name = "eventFile";
            what = "An event file's name, as `eventFile` says.";
            schema =
              `Assoc
                [
                  ("type", `String "string");
                  ( "pattern",
                    `String "^events-[0-9][0-9][0-9][0-9][0-9][0-9]\\.jsonl$" );
                ];
          }
           : path_hole);
       ];
     stack_directory = ".xyno/stack";
     streams =
       ({
          resource =
            ({
               name = "resources/{resourceId}";
               directory = ".xyno/resources/{shard}/{resourceId}";
             }
              : resource);
          vocabulary =
            ({ name = "vocabulary"; directory = ".xyno/vocabulary" }
              : vocabulary);
          principal =
            ({
               name = "principals/{principalDid}";
               directory = ".xyno/principals/{shard}/{didHash}";
             }
              : principal);
          conversation =
            ({
               name = "conversations/{conversationId}";
               directory = ".xyno/conversations/{shard}/{conversationId}";
             }
              : conversation);
        }
         : streams);
     event_file =
       ({
          name = "events-{number}.jsonl";
          digits = 6;
          first = 1;
          max_events = 10000;
        }
         : event_file);
   }
    : t)
