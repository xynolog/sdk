(* Generated from protocol/specs/src/session/cache-cases.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

type kept_item = { key : string; value : Yojson.Safe.t }

let kept_item_json (r : kept_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type resource = {
  name : string;
  query : string;
  stored : Yojson.Safe.t option;
  stored_text : string option;
  kept : kept_item list;
}

let resource_json (r : resource) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.map (fun v -> ("stored", Fun.id v)) r.stored;
         Option.map
           (fun v -> ("storedText", (fun s -> `String s) v))
           r.stored_text;
         Option.Some
           ("kept", (fun l -> `List (List.map kept_item_json l)) r.kept);
       ])

type annotations_kept_item = { key : string; value : Yojson.Safe.t }

let annotations_kept_item_json (r : annotations_kept_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type annotations = {
  name : string;
  query : string;
  stored : Yojson.Safe.t option;
  stored_text : string option;
  kept : annotations_kept_item list;
}

let annotations_json (r : annotations) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.map (fun v -> ("stored", Fun.id v)) r.stored;
         Option.map
           (fun v -> ("storedText", (fun s -> `String s) v))
           r.stored_text;
         Option.Some
           ( "kept",
             (fun l -> `List (List.map annotations_kept_item_json l)) r.kept );
       ])

type annotation_kept_item = { key : string; value : Yojson.Safe.t }

let annotation_kept_item_json (r : annotation_kept_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type annotation = {
  name : string;
  query : string;
  stored : Yojson.Safe.t option;
  stored_text : string option;
  kept : annotation_kept_item list;
}

let annotation_json (r : annotation) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.map (fun v -> ("stored", Fun.id v)) r.stored;
         Option.map
           (fun v -> ("storedText", (fun s -> `String s) v))
           r.stored_text;
         Option.Some
           ( "kept",
             (fun l -> `List (List.map annotation_kept_item_json l)) r.kept );
       ])

type entity_types_kept_item = { key : string; value : string list }

let entity_types_kept_item_json (r : entity_types_kept_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some
           ("value", (fun l -> `List (List.map (fun s -> `String s) l)) r.value);
       ])

type entity_types = {
  name : string;
  query : string;
  stored : Yojson.Safe.t option;
  stored_text : string option;
  kept : entity_types_kept_item list;
}

let entity_types_json (r : entity_types) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.map (fun v -> ("stored", Fun.id v)) r.stored;
         Option.map
           (fun v -> ("storedText", (fun s -> `String s) v))
           r.stored_text;
         Option.Some
           ( "kept",
             (fun l -> `List (List.map entity_types_kept_item_json l)) r.kept );
       ])

type tag_schemas_kept_item = { key : string; value : Yojson.Safe.t list }

let tag_schemas_kept_item_json (r : tag_schemas_kept_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", (fun l -> `List (List.map Fun.id l)) r.value);
       ])

type tag_schemas = {
  name : string;
  query : string;
  stored : Yojson.Safe.t option;
  stored_text : string option;
  kept : tag_schemas_kept_item list;
}

let tag_schemas_json (r : tag_schemas) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.map (fun v -> ("stored", Fun.id v)) r.stored;
         Option.map
           (fun v -> ("storedText", (fun s -> `String s) v))
           r.stored_text;
         Option.Some
           ( "kept",
             (fun l -> `List (List.map tag_schemas_kept_item_json l)) r.kept );
       ])

type cases_item =
  | Resource of resource
  | Annotations of annotations
  | Annotation of annotation
  | Entity_types of entity_types
  | Tag_schemas of tag_schemas

let cases_item_json = function
  | (Resource v : cases_item) -> resource_json v
  | (Annotations v : cases_item) -> annotations_json v
  | (Annotation v : cases_item) -> annotation_json v
  | (Entity_types v : cases_item) -> entity_types_json v
  | (Tag_schemas v : cases_item) -> tag_schemas_json v

type held_item = { key : string; value : Yojson.Safe.t }

let held_item_json (r : held_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type entries_item = { key : string; value : Yojson.Safe.t }

let entries_item_json (r : entries_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type written = { version : int; entries : entries_item list }

let written_json (r : written) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("version", (fun n -> `Int n) r.version);
         Option.Some
           ("entries", (fun l -> `List (List.map entries_item_json l)) r.entries);
       ])

type writes_item_resource = {
  name : string;
  query : string;
  held : held_item list;
  written : written;
}

let writes_item_resource_json (r : writes_item_resource) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.Some
           ("held", (fun l -> `List (List.map held_item_json l)) r.held);
         Option.Some ("written", written_json r.written);
       ])

type writes_item_annotations_held_item = { key : string; value : Yojson.Safe.t }

let writes_item_annotations_held_item_json
    (r : writes_item_annotations_held_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type written_entries_item = { key : string; value : Yojson.Safe.t }

let written_entries_item_json (r : written_entries_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type writes_item_annotations_written = {
  version : int;
  entries : written_entries_item list;
}

let writes_item_annotations_written_json (r : writes_item_annotations_written) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("version", (fun n -> `Int n) r.version);
         Option.Some
           ( "entries",
             (fun l -> `List (List.map written_entries_item_json l)) r.entries
           );
       ])

type writes_item_annotations = {
  name : string;
  query : string;
  held : writes_item_annotations_held_item list;
  written : writes_item_annotations_written;
}

let writes_item_annotations_json (r : writes_item_annotations) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.Some
           ( "held",
             (fun l ->
               `List (List.map writes_item_annotations_held_item_json l))
               r.held );
         Option.Some ("written", writes_item_annotations_written_json r.written);
       ])

type writes_item_annotation_held_item = { key : string; value : Yojson.Safe.t }

let writes_item_annotation_held_item_json (r : writes_item_annotation_held_item)
    =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type writes_item_annotation_written_entries_item = {
  key : string;
  value : Yojson.Safe.t;
}

let writes_item_annotation_written_entries_item_json
    (r : writes_item_annotation_written_entries_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type writes_item_annotation_written = {
  version : int;
  entries : writes_item_annotation_written_entries_item list;
}

let writes_item_annotation_written_json (r : writes_item_annotation_written) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("version", (fun n -> `Int n) r.version);
         Option.Some
           ( "entries",
             (fun l ->
               `List
                 (List.map writes_item_annotation_written_entries_item_json l))
               r.entries );
       ])

type writes_item_annotation = {
  name : string;
  query : string;
  held : writes_item_annotation_held_item list;
  written : writes_item_annotation_written;
}

let writes_item_annotation_json (r : writes_item_annotation) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.Some
           ( "held",
             (fun l -> `List (List.map writes_item_annotation_held_item_json l))
               r.held );
         Option.Some ("written", writes_item_annotation_written_json r.written);
       ])

type writes_item_entity_types_held_item = { key : string; value : string list }

let writes_item_entity_types_held_item_json
    (r : writes_item_entity_types_held_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some
           ("value", (fun l -> `List (List.map (fun s -> `String s) l)) r.value);
       ])

type writes_item_entity_types_written_entries_item = {
  key : string;
  value : string list;
}

let writes_item_entity_types_written_entries_item_json
    (r : writes_item_entity_types_written_entries_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some
           ("value", (fun l -> `List (List.map (fun s -> `String s) l)) r.value);
       ])

type writes_item_entity_types_written = {
  version : int;
  entries : writes_item_entity_types_written_entries_item list;
}

let writes_item_entity_types_written_json (r : writes_item_entity_types_written)
    =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("version", (fun n -> `Int n) r.version);
         Option.Some
           ( "entries",
             (fun l ->
               `List
                 (List.map writes_item_entity_types_written_entries_item_json l))
               r.entries );
       ])

type writes_item_entity_types = {
  name : string;
  query : string;
  held : writes_item_entity_types_held_item list;
  written : writes_item_entity_types_written;
}

let writes_item_entity_types_json (r : writes_item_entity_types) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.Some
           ( "held",
             (fun l ->
               `List (List.map writes_item_entity_types_held_item_json l))
               r.held );
         Option.Some ("written", writes_item_entity_types_written_json r.written);
       ])

type writes_item_tag_schemas_held_item = {
  key : string;
  value : Yojson.Safe.t list;
}

let writes_item_tag_schemas_held_item_json
    (r : writes_item_tag_schemas_held_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", (fun l -> `List (List.map Fun.id l)) r.value);
       ])

type writes_item_tag_schemas_written_entries_item = {
  key : string;
  value : Yojson.Safe.t list;
}

let writes_item_tag_schemas_written_entries_item_json
    (r : writes_item_tag_schemas_written_entries_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", (fun l -> `List (List.map Fun.id l)) r.value);
       ])

type writes_item_tag_schemas_written = {
  version : int;
  entries : writes_item_tag_schemas_written_entries_item list;
}

let writes_item_tag_schemas_written_json (r : writes_item_tag_schemas_written) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("version", (fun n -> `Int n) r.version);
         Option.Some
           ( "entries",
             (fun l ->
               `List
                 (List.map writes_item_tag_schemas_written_entries_item_json l))
               r.entries );
       ])

type writes_item_tag_schemas = {
  name : string;
  query : string;
  held : writes_item_tag_schemas_held_item list;
  written : writes_item_tag_schemas_written;
}

let writes_item_tag_schemas_json (r : writes_item_tag_schemas) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.Some
           ( "held",
             (fun l ->
               `List (List.map writes_item_tag_schemas_held_item_json l))
               r.held );
         Option.Some ("written", writes_item_tag_schemas_written_json r.written);
       ])

type writes_item =
  | Resource of writes_item_resource
  | Annotations of writes_item_annotations
  | Annotation of writes_item_annotation
  | Entity_types of writes_item_entity_types
  | Tag_schemas of writes_item_tag_schemas

let writes_item_json = function
  | (Resource v : writes_item) -> writes_item_resource_json v
  | (Annotations v : writes_item) -> writes_item_annotations_json v
  | (Annotation v : writes_item) -> writes_item_annotation_json v
  | (Entity_types v : writes_item) -> writes_item_entity_types_json v
  | (Tag_schemas v : writes_item) -> writes_item_tag_schemas_json v

type refused_writes_item_resource_held_item = {
  key : string;
  value : Yojson.Safe.t;
}

let refused_writes_item_resource_held_item_json
    (r : refused_writes_item_resource_held_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type refused_writes_item_resource_written_entries_item = {
  key : string;
  value : Yojson.Safe.t;
}

let refused_writes_item_resource_written_entries_item_json
    (r : refused_writes_item_resource_written_entries_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type refused_writes_item_resource_written = {
  version : int;
  entries : refused_writes_item_resource_written_entries_item list;
}

let refused_writes_item_resource_written_json
    (r : refused_writes_item_resource_written) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("version", (fun n -> `Int n) r.version);
         Option.Some
           ( "entries",
             (fun l ->
               `List
                 (List.map
                    refused_writes_item_resource_written_entries_item_json l))
               r.entries );
       ])

type refused_writes_item_resource = {
  name : string;
  query : string;
  held : refused_writes_item_resource_held_item list;
  written : refused_writes_item_resource_written;
}

let refused_writes_item_resource_json (r : refused_writes_item_resource) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.Some
           ( "held",
             (fun l ->
               `List (List.map refused_writes_item_resource_held_item_json l))
               r.held );
         Option.Some
           ("written", refused_writes_item_resource_written_json r.written);
       ])

type refused_writes_item_annotations_held_item = {
  key : string;
  value : Yojson.Safe.t;
}

let refused_writes_item_annotations_held_item_json
    (r : refused_writes_item_annotations_held_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type refused_writes_item_annotations_written_entries_item = {
  key : string;
  value : Yojson.Safe.t;
}

let refused_writes_item_annotations_written_entries_item_json
    (r : refused_writes_item_annotations_written_entries_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type refused_writes_item_annotations_written = {
  version : int;
  entries : refused_writes_item_annotations_written_entries_item list;
}

let refused_writes_item_annotations_written_json
    (r : refused_writes_item_annotations_written) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("version", (fun n -> `Int n) r.version);
         Option.Some
           ( "entries",
             (fun l ->
               `List
                 (List.map
                    refused_writes_item_annotations_written_entries_item_json l))
               r.entries );
       ])

type refused_writes_item_annotations = {
  name : string;
  query : string;
  held : refused_writes_item_annotations_held_item list;
  written : refused_writes_item_annotations_written;
}

let refused_writes_item_annotations_json (r : refused_writes_item_annotations) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.Some
           ( "held",
             (fun l ->
               `List (List.map refused_writes_item_annotations_held_item_json l))
               r.held );
         Option.Some
           ("written", refused_writes_item_annotations_written_json r.written);
       ])

type refused_writes_item_annotation_held_item = {
  key : string;
  value : Yojson.Safe.t;
}

let refused_writes_item_annotation_held_item_json
    (r : refused_writes_item_annotation_held_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type refused_writes_item_annotation_written_entries_item = {
  key : string;
  value : Yojson.Safe.t;
}

let refused_writes_item_annotation_written_entries_item_json
    (r : refused_writes_item_annotation_written_entries_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", Fun.id r.value);
       ])

type refused_writes_item_annotation_written = {
  version : int;
  entries : refused_writes_item_annotation_written_entries_item list;
}

let refused_writes_item_annotation_written_json
    (r : refused_writes_item_annotation_written) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("version", (fun n -> `Int n) r.version);
         Option.Some
           ( "entries",
             (fun l ->
               `List
                 (List.map
                    refused_writes_item_annotation_written_entries_item_json l))
               r.entries );
       ])

type refused_writes_item_annotation = {
  name : string;
  query : string;
  held : refused_writes_item_annotation_held_item list;
  written : refused_writes_item_annotation_written;
}

let refused_writes_item_annotation_json (r : refused_writes_item_annotation) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.Some
           ( "held",
             (fun l ->
               `List (List.map refused_writes_item_annotation_held_item_json l))
               r.held );
         Option.Some
           ("written", refused_writes_item_annotation_written_json r.written);
       ])

type refused_writes_item_entity_types_held_item = {
  key : string;
  value : string list;
}

let refused_writes_item_entity_types_held_item_json
    (r : refused_writes_item_entity_types_held_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some
           ("value", (fun l -> `List (List.map (fun s -> `String s) l)) r.value);
       ])

type refused_writes_item_entity_types_written_entries_item = {
  key : string;
  value : string list;
}

let refused_writes_item_entity_types_written_entries_item_json
    (r : refused_writes_item_entity_types_written_entries_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some
           ("value", (fun l -> `List (List.map (fun s -> `String s) l)) r.value);
       ])

type refused_writes_item_entity_types_written = {
  version : int;
  entries : refused_writes_item_entity_types_written_entries_item list;
}

let refused_writes_item_entity_types_written_json
    (r : refused_writes_item_entity_types_written) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("version", (fun n -> `Int n) r.version);
         Option.Some
           ( "entries",
             (fun l ->
               `List
                 (List.map
                    refused_writes_item_entity_types_written_entries_item_json l))
               r.entries );
       ])

type refused_writes_item_entity_types = {
  name : string;
  query : string;
  held : refused_writes_item_entity_types_held_item list;
  written : refused_writes_item_entity_types_written;
}

let refused_writes_item_entity_types_json (r : refused_writes_item_entity_types)
    =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.Some
           ( "held",
             (fun l ->
               `List
                 (List.map refused_writes_item_entity_types_held_item_json l))
               r.held );
         Option.Some
           ("written", refused_writes_item_entity_types_written_json r.written);
       ])

type refused_writes_item_tag_schemas_held_item = {
  key : string;
  value : Yojson.Safe.t list;
}

let refused_writes_item_tag_schemas_held_item_json
    (r : refused_writes_item_tag_schemas_held_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", (fun l -> `List (List.map Fun.id l)) r.value);
       ])

type refused_writes_item_tag_schemas_written_entries_item = {
  key : string;
  value : Yojson.Safe.t list;
}

let refused_writes_item_tag_schemas_written_entries_item_json
    (r : refused_writes_item_tag_schemas_written_entries_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some ("value", (fun l -> `List (List.map Fun.id l)) r.value);
       ])

type refused_writes_item_tag_schemas_written = {
  version : int;
  entries : refused_writes_item_tag_schemas_written_entries_item list;
}

let refused_writes_item_tag_schemas_written_json
    (r : refused_writes_item_tag_schemas_written) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("version", (fun n -> `Int n) r.version);
         Option.Some
           ( "entries",
             (fun l ->
               `List
                 (List.map
                    refused_writes_item_tag_schemas_written_entries_item_json l))
               r.entries );
       ])

type refused_writes_item_tag_schemas = {
  name : string;
  query : string;
  held : refused_writes_item_tag_schemas_held_item list;
  written : refused_writes_item_tag_schemas_written;
}

let refused_writes_item_tag_schemas_json (r : refused_writes_item_tag_schemas) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("query", (fun s -> `String s) r.query);
         Option.Some
           ( "held",
             (fun l ->
               `List (List.map refused_writes_item_tag_schemas_held_item_json l))
               r.held );
         Option.Some
           ("written", refused_writes_item_tag_schemas_written_json r.written);
       ])

type refused_writes_item =
  | Resource of refused_writes_item_resource
  | Annotations of refused_writes_item_annotations
  | Annotation of refused_writes_item_annotation
  | Entity_types of refused_writes_item_entity_types
  | Tag_schemas of refused_writes_item_tag_schemas

let refused_writes_item_json = function
  | (Resource v : refused_writes_item) -> refused_writes_item_resource_json v
  | (Annotations v : refused_writes_item) ->
      refused_writes_item_annotations_json v
  | (Annotation v : refused_writes_item) ->
      refused_writes_item_annotation_json v
  | (Entity_types v : refused_writes_item) ->
      refused_writes_item_entity_types_json v
  | (Tag_schemas v : refused_writes_item) ->
      refused_writes_item_tag_schemas_json v

type places_item = {
  name : string;
  stored : Yojson.Safe.t option;
  stored_text : string option;
  kept : (string * string) list;
}

let places_item_json (r : places_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.map (fun v -> ("stored", Fun.id v)) r.stored;
         Option.map
           (fun v -> ("storedText", (fun s -> `String s) v))
           r.stored_text;
         Option.Some
           ( "kept",
             (fun l ->
               `Assoc (List.map (fun (k, v) -> (k, (fun s -> `String s) v)) l))
               r.kept );
       ])

type t = {
  comment : string;
  cases : cases_item list;
  writes : writes_item list;
  refused_writes : refused_writes_item list;
  places : places_item list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("cases", (fun l -> `List (List.map cases_item_json l)) r.cases);
         Option.Some
           ("writes", (fun l -> `List (List.map writes_item_json l)) r.writes);
         Option.Some
           ( "refusedWrites",
             (fun l -> `List (List.map refused_writes_item_json l))
               r.refused_writes );
         Option.Some
           ("places", (fun l -> `List (List.map places_item_json l)) r.places);
       ])

let table : t =
  ({
     comment =
       "What a client keeps of its queries and of its stream in a \
        SessionStorage, and what it keeps of what another client wrote there: \
        the queries definitions/tables/client/refresh.ml marks `persisted`, \
        and definitions/tables/session/stored.ml's `wholeKey`, `cacheDocument` \
        and `lastEventIds`, case by case. Every SDK runs every case through \
        its own persister for the case's query, under the key \
        definitions/tables/session/stored.ml gives it for a knowledge base and \
        a person of the runner's choosing (`cacheKeyPrefix`, the knowledge \
        base's id, `.`, the person's key, `.`, the query's name; \
        `lastEventIdKeyPrefix`, the knowledge base's id, `.` and the person's \
        key), and fails on a difference. `cases` are loads: `stored` is kept \
        under the query's key as its JSON text, or `storedText` as it is; \
        `kept` is every entry the load keeps, each its `key` as the document \
        writes it and its `value`, compared as a map, as the entries' order is \
        no part of the rule. `writes`: `held` is what the query's cache holds \
        once its answers came, each entry its `key` and its `value`; `written` \
        is the document the save writes, its `version` and its `entries`, each \
        entry stated by its `key` and its `value` and compared as a map, and \
        each entry the save writes ends with its stamp, an integer of at least \
        0 (which one is the clock's, no part of the rule). `refusedWrites` are \
        writes as `writes` are, over a storage that refuses the first write of \
        the query's document: the cache still owes its save after it, and \
        disposal's flush, which the storage takes, writes `written`. `places` \
        are loads of `lastEventIds`: `stored` or `storedText` as for `cases`, \
        and `kept` the places the load keeps. Every value is a wire value its \
        query's `value` in definitions/tables/client/refresh.ml holds, except \
        where a case's name says it is not the query's.";
     cases =
       [
         (Resource
            ({
               name = "a resource's document";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "res-2";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-2");
                                      ("name", `String "Two");
                                      ("representations", `List []);
                                    ];
                                  `Int 2000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({
                      key = "res-1";
                      value =
                        `Assoc
                          [
                            ("@context", `String "https://schema.org/");
                            ("@id", `String "res-1");
                            ("name", `String "One");
                            ("representations", `List []);
                          ];
                    }
                     : kept_item);
                   ({
                      key = "res-2";
                      value =
                        `Assoc
                          [
                            ("@context", `String "https://schema.org/");
                            ("@id", `String "res-2");
                            ("name", `String "Two");
                            ("representations", `List []);
                          ];
                    }
                     : kept_item);
                 ];
             }
              : resource)
           : cases_item);
         (Annotations
            ({
               name = "an annotations document";
               query = "annotations";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ( "annotations",
                                        `List
                                          [
                                            `Assoc
                                              [
                                                ( "@context",
                                                  `String
                                                    "http://www.w3.org/ns/anno.jsonld"
                                                );
                                                ("type", `String "Annotation");
                                                ("id", `String "ann-1");
                                                ( "motivation",
                                                  `String "highlighting" );
                                                ( "target",
                                                  `Assoc
                                                    [
                                                      ("source", `String "res-1");
                                                    ] );
                                                ( "created",
                                                  `String
                                                    "2026-01-01T00:00:00.000Z"
                                                );
                                              ];
                                          ] );
                                      ("total", `Int 1);
                                    ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({
                      key = "res-1";
                      value =
                        `Assoc
                          [
                            ( "annotations",
                              `List
                                [
                                  `Assoc
                                    [
                                      ( "@context",
                                        `String
                                          "http://www.w3.org/ns/anno.jsonld" );
                                      ("type", `String "Annotation");
                                      ("id", `String "ann-1");
                                      ("motivation", `String "highlighting");
                                      ( "target",
                                        `Assoc [ ("source", `String "res-1") ]
                                      );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                    ];
                                ] );
                            ("total", `Int 1);
                          ];
                    }
                     : annotations_kept_item);
                 ];
             }
              : annotations)
           : cases_item);
         (Annotation
            ({
               name = "an annotation's document";
               query = "annotation";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "ann-1";
                                  `Assoc
                                    [
                                      ( "@context",
                                        `String
                                          "http://www.w3.org/ns/anno.jsonld" );
                                      ("type", `String "Annotation");
                                      ("id", `String "ann-1");
                                      ("motivation", `String "highlighting");
                                      ( "target",
                                        `Assoc [ ("source", `String "res-1") ]
                                      );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                    ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "ann-2";
                                  `Assoc
                                    [
                                      ( "@context",
                                        `String
                                          "http://www.w3.org/ns/anno.jsonld" );
                                      ("type", `String "Annotation");
                                      ("id", `String "ann-2");
                                      ("motivation", `String "highlighting");
                                      ( "target",
                                        `Assoc [ ("source", `String "res-1") ]
                                      );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                    ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({
                      key = "ann-1";
                      value =
                        `Assoc
                          [
                            ( "@context",
                              `String "http://www.w3.org/ns/anno.jsonld" );
                            ("type", `String "Annotation");
                            ("id", `String "ann-1");
                            ("motivation", `String "highlighting");
                            ("target", `Assoc [ ("source", `String "res-1") ]);
                            ("created", `String "2026-01-01T00:00:00.000Z");
                          ];
                    }
                     : annotation_kept_item);
                   ({
                      key = "ann-2";
                      value =
                        `Assoc
                          [
                            ( "@context",
                              `String "http://www.w3.org/ns/anno.jsonld" );
                            ("type", `String "Annotation");
                            ("id", `String "ann-2");
                            ("motivation", `String "highlighting");
                            ("target", `Assoc [ ("source", `String "res-1") ]);
                            ("created", `String "2026-01-01T00:00:00.000Z");
                          ];
                    }
                     : annotation_kept_item);
                 ];
             }
              : annotation)
           : cases_item);
         (Entity_types
            ({
               name = "the entity types' document";
               query = "entityTypes";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "_";
                                  `List [ `String "Person"; `String "Place" ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({ key = "_"; value = [ "Person"; "Place" ] }
                     : entity_types_kept_item);
                 ];
             }
              : entity_types)
           : cases_item);
         (Tag_schemas
            ({
               name = "the tag schemas' document";
               query = "tagSchemas";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "_";
                                  `List
                                    [
                                      `Assoc
                                        [
                                          ("id", `String "kinds");
                                          ("name", `String "Kinds");
                                          ( "description",
                                            `String
                                              "What kind of claim a passage \
                                               makes." );
                                          ("domain", `String "general");
                                          ( "tags",
                                            `List
                                              [
                                                `Assoc
                                                  [
                                                    ("name", `String "Claim");
                                                    ( "description",
                                                      `String
                                                        "A statement put \
                                                         forward as true." );
                                                    ( "examples",
                                                      `List
                                                        [
                                                          `String
                                                            "The bridge opened \
                                                             in spring.";
                                                        ] );
                                                  ];
                                              ] );
                                        ];
                                    ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({
                      key = "_";
                      value =
                        [
                          `Assoc
                            [
                              ("id", `String "kinds");
                              ("name", `String "Kinds");
                              ( "description",
                                `String "What kind of claim a passage makes." );
                              ("domain", `String "general");
                              ( "tags",
                                `List
                                  [
                                    `Assoc
                                      [
                                        ("name", `String "Claim");
                                        ( "description",
                                          `String
                                            "A statement put forward as true."
                                        );
                                        ( "examples",
                                          `List
                                            [
                                              `String
                                                "The bridge opened in spring.";
                                            ] );
                                      ];
                                  ] );
                            ];
                        ];
                    }
                     : tag_schemas_kept_item);
                 ];
             }
              : tag_schemas)
           : cases_item);
         (Resource
            ({
               name = "an empty document";
               query = "resource";
               stored =
                 Some (`Assoc [ ("version", `Int 1); ("entries", `List []) ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a member the document does not state is no part of it";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ("writtenAt", `Int 1000);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({
                      key = "res-1";
                      value =
                        `Assoc
                          [
                            ("@context", `String "https://schema.org/");
                            ("@id", `String "res-1");
                            ("name", `String "One");
                            ("representations", `List []);
                          ];
                    }
                     : kept_item);
                 ];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "text that is no JSON";
               query = "resource";
               stored = None;
               stored_text = Some "{\"version\":1,\"entries\":[";
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a document that is no object";
               query = "resource";
               stored =
                 Some
                   (`List
                      [
                        `List
                          [
                            `String "res-1";
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "res-1");
                                ("name", `String "One");
                                ("representations", `List []);
                              ];
                            `Int 1000;
                          ];
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a document of another version";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 2);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a document with no version";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a version that is text";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `String "1");
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "entries that are no list";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `Assoc
                            [
                              ( "res-1",
                                `Assoc
                                  [
                                    ("@context", `String "https://schema.org/");
                                    ("@id", `String "res-1");
                                    ("name", `String "One");
                                    ("representations", `List []);
                                  ] );
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "an entry that is no list drops the document";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                              `Assoc
                                [
                                  ("key", `String "res-2");
                                  ( "value",
                                    `Assoc
                                      [
                                        ( "@context",
                                          `String "https://schema.org/" );
                                        ("@id", `String "res-2");
                                        ("name", `String "Two");
                                        ("representations", `List []);
                                      ] );
                                  ("at", `Int 2000);
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "an entry of two items drops the document";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "res-2";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-2");
                                      ("name", `String "Two");
                                      ("representations", `List []);
                                    ];
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "an entry of four items drops the document";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "res-2";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-2");
                                      ("name", `String "Two");
                                      ("representations", `List []);
                                    ];
                                  `Int 2000;
                                  `Int 3000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a stamp that is text drops the document";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "res-2";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-2");
                                      ("name", `String "Two");
                                      ("representations", `List []);
                                    ];
                                  `String "2000";
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a negative stamp drops the document";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "res-2";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-2");
                                      ("name", `String "Two");
                                      ("representations", `List []);
                                    ];
                                  `Int (-1);
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a stamp that is no whole number drops the document";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "res-2";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-2");
                                      ("name", `String "Two");
                                      ("representations", `List []);
                                    ];
                                  `Float 2000.5;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a value that is not the query's is skipped";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `Assoc [ ("name", `String "One") ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "res-2";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-2");
                                      ("name", `String "Two");
                                      ("representations", `List []);
                                    ];
                                  `Int 2000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({
                      key = "res-2";
                      value =
                        `Assoc
                          [
                            ("@context", `String "https://schema.org/");
                            ("@id", `String "res-2");
                            ("name", `String "Two");
                            ("representations", `List []);
                          ];
                    }
                     : kept_item);
                 ];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a null value is skipped";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List [ `String "res-1"; `Null; `Int 1000 ];
                              `List
                                [
                                  `String "res-2";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-2");
                                      ("name", `String "Two");
                                      ("representations", `List []);
                                    ];
                                  `Int 2000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({
                      key = "res-2";
                      value =
                        `Assoc
                          [
                            ("@context", `String "https://schema.org/");
                            ("@id", `String "res-2");
                            ("name", `String "Two");
                            ("representations", `List []);
                          ];
                    }
                     : kept_item);
                 ];
             }
              : resource)
           : cases_item);
         (Resource
            ({
               name = "a key that is no resource's id is skipped";
               query = "resource";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "not an id!";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-1");
                                      ("name", `String "One");
                                      ("representations", `List []);
                                    ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "res-2";
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "res-2");
                                      ("name", `String "Two");
                                      ("representations", `List []);
                                    ];
                                  `Int 2000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({
                      key = "res-2";
                      value =
                        `Assoc
                          [
                            ("@context", `String "https://schema.org/");
                            ("@id", `String "res-2");
                            ("name", `String "Two");
                            ("representations", `List []);
                          ];
                    }
                     : kept_item);
                 ];
             }
              : resource)
           : cases_item);
         (Annotation
            ({
               name = "a key that is no annotation's id is skipped";
               query = "annotation";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `Assoc
                                    [
                                      ("resource", `String "res-1");
                                      ("annotation", `String "ann-1");
                                    ];
                                  `Assoc
                                    [
                                      ( "@context",
                                        `String
                                          "http://www.w3.org/ns/anno.jsonld" );
                                      ("type", `String "Annotation");
                                      ("id", `String "ann-1");
                                      ("motivation", `String "highlighting");
                                      ( "target",
                                        `Assoc [ ("source", `String "res-1") ]
                                      );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                    ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "ann-2";
                                  `Assoc
                                    [
                                      ( "@context",
                                        `String
                                          "http://www.w3.org/ns/anno.jsonld" );
                                      ("type", `String "Annotation");
                                      ("id", `String "ann-2");
                                      ("motivation", `String "highlighting");
                                      ( "target",
                                        `Assoc [ ("source", `String "res-1") ]
                                      );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                    ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({
                      key = "ann-2";
                      value =
                        `Assoc
                          [
                            ( "@context",
                              `String "http://www.w3.org/ns/anno.jsonld" );
                            ("type", `String "Annotation");
                            ("id", `String "ann-2");
                            ("motivation", `String "highlighting");
                            ("target", `Assoc [ ("source", `String "res-1") ]);
                            ("created", `String "2026-01-01T00:00:00.000Z");
                          ];
                    }
                     : annotation_kept_item);
                 ];
             }
              : annotation)
           : cases_item);
         (Annotations
            ({
               name = "the annotation list alone is not what annotations keeps";
               query = "annotations";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "res-1";
                                  `List
                                    [
                                      `Assoc
                                        [
                                          ( "@context",
                                            `String
                                              "http://www.w3.org/ns/anno.jsonld"
                                          );
                                          ("type", `String "Annotation");
                                          ("id", `String "ann-1");
                                          ("motivation", `String "highlighting");
                                          ( "target",
                                            `Assoc
                                              [ ("source", `String "res-1") ] );
                                          ( "created",
                                            `String "2026-01-01T00:00:00.000Z"
                                          );
                                        ];
                                    ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : annotations)
           : cases_item);
         (Entity_types
            ({
               name =
                 "a query per nothing keeps its entry under the whole key alone";
               query = "entityTypes";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `Assoc [];
                                  `List [ `String "Person"; `String "Place" ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : entity_types)
           : cases_item);
         (Entity_types
            ({
               name =
                 "an entry of a query per nothing under another text is skipped";
               query = "entityTypes";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "_";
                                  `List [ `String "Person"; `String "Place" ];
                                  `Int 1000;
                                ];
                              `List
                                [
                                  `String "x";
                                  `List [ `String "Place" ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept =
                 [
                   ({ key = "_"; value = [ "Person"; "Place" ] }
                     : entity_types_kept_item);
                 ];
             }
              : entity_types)
           : cases_item);
         (Entity_types
            ({
               name =
                 "a number is its value: a version written 1.0 and a stamp \
                  written 1e3";
               query = "entityTypes";
               stored = None;
               stored_text =
                 Some
                   "{\"version\":1.0,\"entries\":[[\"_\",[\"Person\",\"Place\"],1e3]]}";
               kept =
                 [
                   ({ key = "_"; value = [ "Person"; "Place" ] }
                     : entity_types_kept_item);
                 ];
             }
              : entity_types)
           : cases_item);
         (Resource
            ({
               name = "a stamp written with a zero fraction is a whole number";
               query = "resource";
               stored = None;
               stored_text =
                 Some
                   "{\"version\": 1, \"entries\": [[\"res-1\", {\"@context\": \
                    \"https://schema.org/\", \"@id\": \"res-1\", \"name\": \
                    \"One\", \"representations\": []}, 1000.0]]}";
               kept =
                 [
                   ({
                      key = "res-1";
                      value =
                        `Assoc
                          [
                            ("@context", `String "https://schema.org/");
                            ("@id", `String "res-1");
                            ("name", `String "One");
                            ("representations", `List []);
                          ];
                    }
                     : kept_item);
                 ];
             }
              : resource)
           : cases_item);
         (Tag_schemas
            ({
               name = "tag schemas that are not the query's are skipped";
               query = "tagSchemas";
               stored =
                 Some
                   (`Assoc
                      [
                        ("version", `Int 1);
                        ( "entries",
                          `List
                            [
                              `List
                                [
                                  `String "_";
                                  `List [ `Assoc [ ("id", `String "kinds") ] ];
                                  `Int 1000;
                                ];
                            ] );
                      ]);
               stored_text = None;
               kept = [];
             }
              : tag_schemas)
           : cases_item);
       ];
     writes =
       [
         (Resource
            ({
               name = "a resource";
               query = "resource";
               held =
                 [
                   ({
                      key = "res-1";
                      value =
                        `Assoc
                          [
                            ("@context", `String "https://schema.org/");
                            ("@id", `String "res-1");
                            ("name", `String "One");
                            ("representations", `List []);
                          ];
                    }
                     : held_item);
                   ({
                      key = "res-2";
                      value =
                        `Assoc
                          [
                            ("@context", `String "https://schema.org/");
                            ("@id", `String "res-2");
                            ("name", `String "Two");
                            ("representations", `List []);
                          ];
                    }
                     : held_item);
                 ];
               written =
                 ({
                    version = 1;
                    entries =
                      [
                        ({
                           key = "res-1";
                           value =
                             `Assoc
                               [
                                 ("@context", `String "https://schema.org/");
                                 ("@id", `String "res-1");
                                 ("name", `String "One");
                                 ("representations", `List []);
                               ];
                         }
                          : entries_item);
                        ({
                           key = "res-2";
                           value =
                             `Assoc
                               [
                                 ("@context", `String "https://schema.org/");
                                 ("@id", `String "res-2");
                                 ("name", `String "Two");
                                 ("representations", `List []);
                               ];
                         }
                          : entries_item);
                      ];
                  }
                   : written);
             }
              : writes_item_resource)
           : writes_item);
         (Annotations
            ({
               name = "a resource's annotations";
               query = "annotations";
               held =
                 [
                   ({
                      key = "res-1";
                      value =
                        `Assoc
                          [
                            ( "annotations",
                              `List
                                [
                                  `Assoc
                                    [
                                      ( "@context",
                                        `String
                                          "http://www.w3.org/ns/anno.jsonld" );
                                      ("type", `String "Annotation");
                                      ("id", `String "ann-1");
                                      ("motivation", `String "highlighting");
                                      ( "target",
                                        `Assoc [ ("source", `String "res-1") ]
                                      );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                    ];
                                ] );
                            ("total", `Int 1);
                          ];
                    }
                     : writes_item_annotations_held_item);
                 ];
               written =
                 ({
                    version = 1;
                    entries =
                      [
                        ({
                           key = "res-1";
                           value =
                             `Assoc
                               [
                                 ( "annotations",
                                   `List
                                     [
                                       `Assoc
                                         [
                                           ( "@context",
                                             `String
                                               "http://www.w3.org/ns/anno.jsonld"
                                           );
                                           ("type", `String "Annotation");
                                           ("id", `String "ann-1");
                                           ("motivation", `String "highlighting");
                                           ( "target",
                                             `Assoc
                                               [ ("source", `String "res-1") ]
                                           );
                                           ( "created",
                                             `String "2026-01-01T00:00:00.000Z"
                                           );
                                         ];
                                     ] );
                                 ("total", `Int 1);
                               ];
                         }
                          : written_entries_item);
                      ];
                  }
                   : writes_item_annotations_written);
             }
              : writes_item_annotations)
           : writes_item);
         (Annotation
            ({
               name = "an annotation";
               query = "annotation";
               held =
                 [
                   ({
                      key = "ann-1";
                      value =
                        `Assoc
                          [
                            ( "@context",
                              `String "http://www.w3.org/ns/anno.jsonld" );
                            ("type", `String "Annotation");
                            ("id", `String "ann-1");
                            ("motivation", `String "highlighting");
                            ("target", `Assoc [ ("source", `String "res-1") ]);
                            ("created", `String "2026-01-01T00:00:00.000Z");
                          ];
                    }
                     : writes_item_annotation_held_item);
                 ];
               written =
                 ({
                    version = 1;
                    entries =
                      [
                        ({
                           key = "ann-1";
                           value =
                             `Assoc
                               [
                                 ( "@context",
                                   `String "http://www.w3.org/ns/anno.jsonld" );
                                 ("type", `String "Annotation");
                                 ("id", `String "ann-1");
                                 ("motivation", `String "highlighting");
                                 ( "target",
                                   `Assoc [ ("source", `String "res-1") ] );
                                 ("created", `String "2026-01-01T00:00:00.000Z");
                               ];
                         }
                          : writes_item_annotation_written_entries_item);
                      ];
                  }
                   : writes_item_annotation_written);
             }
              : writes_item_annotation)
           : writes_item);
         (Entity_types
            ({
               name = "the entity types";
               query = "entityTypes";
               held =
                 [
                   ({ key = "_"; value = [ "Person"; "Place" ] }
                     : writes_item_entity_types_held_item);
                 ];
               written =
                 ({
                    version = 1;
                    entries =
                      [
                        ({ key = "_"; value = [ "Person"; "Place" ] }
                          : writes_item_entity_types_written_entries_item);
                      ];
                  }
                   : writes_item_entity_types_written);
             }
              : writes_item_entity_types)
           : writes_item);
         (Tag_schemas
            ({
               name = "the tag schemas";
               query = "tagSchemas";
               held =
                 [
                   ({
                      key = "_";
                      value =
                        [
                          `Assoc
                            [
                              ("id", `String "kinds");
                              ("name", `String "Kinds");
                              ( "description",
                                `String "What kind of claim a passage makes." );
                              ("domain", `String "general");
                              ( "tags",
                                `List
                                  [
                                    `Assoc
                                      [
                                        ("name", `String "Claim");
                                        ( "description",
                                          `String
                                            "A statement put forward as true."
                                        );
                                        ( "examples",
                                          `List
                                            [
                                              `String
                                                "The bridge opened in spring.";
                                            ] );
                                      ];
                                  ] );
                            ];
                        ];
                    }
                     : writes_item_tag_schemas_held_item);
                 ];
               written =
                 ({
                    version = 1;
                    entries =
                      [
                        ({
                           key = "_";
                           value =
                             [
                               `Assoc
                                 [
                                   ("id", `String "kinds");
                                   ("name", `String "Kinds");
                                   ( "description",
                                     `String
                                       "What kind of claim a passage makes." );
                                   ("domain", `String "general");
                                   ( "tags",
                                     `List
                                       [
                                         `Assoc
                                           [
                                             ("name", `String "Claim");
                                             ( "description",
                                               `String
                                                 "A statement put forward as \
                                                  true." );
                                             ( "examples",
                                               `List
                                                 [
                                                   `String
                                                     "The bridge opened in \
                                                      spring.";
                                                 ] );
                                           ];
                                       ] );
                                 ];
                             ];
                         }
                          : writes_item_tag_schemas_written_entries_item);
                      ];
                  }
                   : writes_item_tag_schemas_written);
             }
              : writes_item_tag_schemas)
           : writes_item);
       ];
     refused_writes =
       [
         (Entity_types
            ({
               name = "the entity types, whose first write the storage refuses";
               query = "entityTypes";
               held =
                 [
                   ({ key = "_"; value = [ "Person"; "Place" ] }
                     : refused_writes_item_entity_types_held_item);
                 ];
               written =
                 ({
                    version = 1;
                    entries =
                      [
                        ({ key = "_"; value = [ "Person"; "Place" ] }
                          : refused_writes_item_entity_types_written_entries_item);
                      ];
                  }
                   : refused_writes_item_entity_types_written);
             }
              : refused_writes_item_entity_types)
           : refused_writes_item);
         (Resource
            ({
               name = "a resource, whose first write the storage refuses";
               query = "resource";
               held =
                 [
                   ({
                      key = "res-1";
                      value =
                        `Assoc
                          [
                            ("@context", `String "https://schema.org/");
                            ("@id", `String "res-1");
                            ("name", `String "One");
                            ("representations", `List []);
                          ];
                    }
                     : refused_writes_item_resource_held_item);
                 ];
               written =
                 ({
                    version = 1;
                    entries =
                      [
                        ({
                           key = "res-1";
                           value =
                             `Assoc
                               [
                                 ("@context", `String "https://schema.org/");
                                 ("@id", `String "res-1");
                                 ("name", `String "One");
                                 ("representations", `List []);
                               ];
                         }
                          : refused_writes_item_resource_written_entries_item);
                      ];
                  }
                   : refused_writes_item_resource_written);
             }
              : refused_writes_item_resource)
           : refused_writes_item);
       ];
     places =
       [
         ({
            name = "places";
            stored =
              Some
                (`Assoc
                   [
                     ("res-1", `String "p-res-1-47");
                     ("res-2", `String "p-res-2-3");
                   ]);
            stored_text = None;
            kept = [ ("res-1", "p-res-1-47"); ("res-2", "p-res-2-3") ];
          }
           : places_item);
         ({
            name = "a place that is no persisted event's id is skipped";
            stored =
              Some
                (`Assoc
                   [
                     ("res-1", `String "e-res-1-47");
                     ("res-2", `String "p-res-2-3");
                   ]);
            stored_text = None;
            kept = [ ("res-2", "p-res-2-3") ];
          }
           : places_item);
         ({
            name = "a place that is no text is skipped";
            stored =
              Some
                (`Assoc [ ("res-1", `Int 47); ("res-2", `String "p-res-2-3") ]);
            stored_text = None;
            kept = [ ("res-2", "p-res-2-3") ];
          }
           : places_item);
         ({
            name = "a scope that is no resource's id is skipped";
            stored =
              Some
                (`Assoc
                   [
                     ("not an id!", `String "p-x-1");
                     ("res-2", `String "p-res-2-3");
                   ]);
            stored_text = None;
            kept = [ ("res-2", "p-res-2-3") ];
          }
           : places_item);
         ({
            name = "places that are no object are none";
            stored = Some (`List [ `String "res-1"; `String "p-res-1-47" ]);
            stored_text = None;
            kept = [];
          }
           : places_item);
         ({
            name = "text that is no JSON is no places";
            stored = None;
            stored_text = Some "{\"res-1\":";
            kept = [];
          }
           : places_item);
       ];
   }
    : t)
