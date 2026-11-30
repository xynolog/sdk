(* Generated from session/stored.json and client/refresh.json. Do not edit.
   Regenerate: make generate (codegen/lib/stored/stored.ml) *)

type ('key, 'value) t = {
  name : string;
  key : 'key Storage_persister.key;
  value : 'value Storage_persister.value;
}

type kept = Kept : ('key, 'value) t -> kept

let all =
  [
    Kept
      {
        name = "resource";
        key = Storage_persister.Resource_id;
        value = Storage_persister.model Models.resource_descriptor;
      };
    Kept
      {
        name = "annotations";
        key = Storage_persister.Resource_id;
        value = Storage_persister.model Models.get_annotations_response;
      };
    Kept
      {
        name = "annotation";
        key = Storage_persister.Annotation_id;
        value = Storage_persister.model Models.annotation;
      };
    Kept
      {
        name = "entityTypes";
        key = Storage_persister.Whole;
        value = Storage_persister.list Storage_persister.string;
      };
    Kept
      {
        name = "tagSchemas";
        key = Storage_persister.Whole;
        value =
          Storage_persister.list (Storage_persister.model Models.tag_schema);
      };
  ]
