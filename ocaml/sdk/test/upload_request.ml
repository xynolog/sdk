(* The upload a JSON object asks for, with [file] its bytes: PutBinaryRequest
   has no JSON of its own, its file being a source. A member that is not what
   it should be raises Yojson's Type_error, naming it. *)

module J = Yojson.Safe.Util
module I = Xynolog.Identifiers

let decoded decode name value =
  match decode value with
  | Ok decoded -> decoded
  | Error _ -> raise (J.Type_error ("invalid " ^ name, value))

let identifier of_string = decoded (fun value -> of_string (J.to_string value))

let originated_from =
  decoded (fun value ->
      Xynolog.Models.decode Xynolog.Models.resource_origin
        (Yojson.Safe.to_string value))

let generator =
  decoded (fun value ->
      Xynolog.Models.decode Xynolog.Models.one_or_more_agents
        (Yojson.Safe.to_string value))

let of_json input ~file : Xynolog.Records.Put_binary_request.t =
  let required read name = read (J.member name input) in
  let optional read name = J.to_option read (J.member name input) in
  let checked read name = optional (read name) name in
  {
    name = required J.to_string "name";
    file;
    format = required J.to_string "format";
    storage_uri = required J.to_string "storageUri";
    language = optional J.to_string "language";
    entity_types =
      optional
        (fun types -> List.map J.to_string (J.to_list types))
        "entityTypes";
    source_annotation_id =
      checked (identifier I.Annotation_id.of_string) "sourceAnnotationId";
    source_resource_id =
      checked (identifier I.Resource_id.of_string) "sourceResourceId";
    generation_prompt = optional J.to_string "generationPrompt";
    originated_from = checked originated_from "originatedFrom";
    generator = checked generator "generator";
    job_id = checked (identifier I.Job_id.of_string) "jobId";
    is_draft = optional J.to_bool "isDraft";
    clone_token = optional J.to_string "cloneToken";
    archive_original = optional J.to_bool "archiveOriginal";
  }
