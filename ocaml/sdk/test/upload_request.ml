(* The uploads a JSON object asks for: PutBinaryRequest,
   PutRepresentationRequest, PutAnchoredTextRequest, PutMessageRequest and
   PutGivenTextRequest have no JSON of their own, their files being sources. A member that is not what it
   should be raises Yojson's Type_error, naming it. *)

module J = Yojson.Safe.Util
module I = Xynolog.Identifiers

let decoded decode name value =
  match decode value with
  | Ok decoded -> decoded
  | Error _ -> raise (J.Type_error ("invalid " ^ name, value))

let identifier of_string = decoded (fun value -> of_string (J.to_string value))

let model descriptor =
  decoded (fun value ->
      Xynolog.Models.decode descriptor (Yojson.Safe.to_string value))

let originated_from = model Xynolog.Models.resource_origin

let instrument name value =
  List.map (model Xynolog.Models.instrument name) (J.to_list value)

let attempt = decoded Xynolog.Records.Job_attempt.of_json

let rel =
  decoded (fun value ->
      Option.to_result ~none:()
        (Xynolog.Enums.Added_representation_role.of_string (J.to_string value)))

let made_as =
  decoded (fun value ->
      Option.to_result ~none:()
        (Xynolog.Enums.Given_text_kind.of_string (J.to_string value)))

(* A message, with [file] its bytes. *)
let message_of_json input ~file : Xynolog.Records.Put_message_request.t =
  let optional read name = J.to_option (read name) (J.member name input) in
  {
    name = J.to_string (J.member "name" input);
    file;
    format = J.to_string (J.member "format" input);
    prior_turn_id = optional (identifier I.Turn_id.of_string) "priorTurnId";
    run_id = optional (identifier I.Run_id.of_string) "runId";
    instrument = optional instrument "instrument";
  }

(* A text a model is given, with [file] its bytes. *)
let given_text_of_json input ~file : Xynolog.Records.Put_given_text_request.t =
  { made_as = made_as "madeAs" (J.member "madeAs" input); file }

(* A file added to a resource, with [file] its bytes. *)
let representation_of_json input ~file :
    Xynolog.Records.Put_representation_request.t =
  {
    file;
    format = J.to_string (J.member "format" input);
    rel = rel "rel" (J.member "rel" input);
    storage_uri = J.to_string (J.member "storageUri" input);
    language = J.to_option J.to_string (J.member "language" input);
    instrument =
      J.to_option (instrument "instrument") (J.member "instrument" input);
  }

(* An anchored text, with [file] its bytes. *)
let anchored_text_of_json input ~file :
    Xynolog.Records.Put_anchored_text_request.t =
  let optional read name = J.to_option (read name) (J.member name input) in
  let text name = J.to_option J.to_string (J.member name input) in
  {
    file;
    content_checksum = J.to_string (J.member "contentChecksum" input);
    replaces = text "replaces";
    job_id = optional (identifier I.Job_id.of_string) "jobId";
    attempt = optional attempt "attempt";
    language = text "language";
    instrument = optional instrument "instrument";
  }

(* A resource, with [file] its bytes, and [further] the bytes of each of its
   [representations]. *)
let of_json input ~file ~further : Xynolog.Records.Put_binary_request.t =
  let required read name = read (J.member name input) in
  let optional read name = J.to_option read (J.member name input) in
  let checked read name = optional (read name) name in
  {
    name = required J.to_string "name";
    file;
    format = required J.to_string "format";
    storage_uri = required J.to_string "storageUri";
    language = optional J.to_string "language";
    representations =
      optional
        (fun added ->
          List.map
            (fun added -> representation_of_json added ~file:(further added))
            (J.to_list added))
        "representations";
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
    instrument = checked instrument "instrument";
    job_id = checked (identifier I.Job_id.of_string) "jobId";
    attempt = checked attempt "attempt";
    is_draft = optional J.to_bool "isDraft";
    clone_token = optional J.to_string "cloneToken";
    archive_original = optional J.to_bool "archiveOriginal";
  }
