module B = Bus_registry
module R = Records

let stall_deadline_ms max_tokens =
  let tokens =
    match max_tokens with
    | Some tokens -> Float.max tokens 0.
    | None -> float Client_timing.generation_stall_assumed_tokens_count
  in
  max Client_timing.generation_stall_floor_ms
    (Float.to_int
       (Float.round
          (float Client_timing.generation_stall_per_token_ms *. tokens)))

(* The job's resource is the one its context's focus names, as the dispatcher
   derives it: the resource focused, or the one holding the annotation. *)
let delegate client ?stall_deadline_ms:stall
    (params : R.Generation_job_params.t) ~on_report ~on_failure ~on_close () =
  let resource =
    match params.context.focus with
    | Resource { resource; _ } -> resource.field_id
    | Annotation { source_resource; _ } -> source_resource.field_id
  in
  let command =
    R.Job_create_command.YieldJobCreateCommand
      { field_user_id = None; field_roles = None; job_type = Yield; params }
  in
  Delegation.start
    (Client_core.delegation client)
    ~command:(Delegation.command command)
    ~resource:(Identifiers.Resource_id.of_string resource |> Result.get_ok)
    ~stall_ms:
      (Option.value stall ~default:(stall_deadline_ms params.max_tokens))
    ~completion:Models.yield_job_complete_command
    ~on_report:
      (Delegation.reports R.Yield_job_complete_command.of_model on_report)
    ~on_failure ~on_close ()

let resource client request ~on_progress =
  Upload.make (fun () ->
      Result.map
        (fun resource_id -> { R.Create_resource_response.resource_id })
        (Client_core.content (fun () ->
             Http_wire.put (Client_core.http client) request ~on_progress)))

let clone_token client resource =
  Client_core.answer client B.Operations.yield_clone_token_requested
    (R.Yield_clone_token_request.to_json
       { resource_id = Identifiers.Resource_id.to_string resource })
    (Client_core.read_member "response"
       (Client_core.read Models.clone_resource_with_token_response
          R.Clone_resource_with_token_response.of_model))

let from_token client token =
  Client_core.answer client B.Operations.yield_clone_resource_requested
    (R.Yield_clone_resource_request.to_json { token })
    (Client_core.read_member "response"
       (Client_core.read Models.get_resource_by_token_response (fun model ->
            (R.Get_resource_by_token_response.of_model model).source_resource)))

(* The media type of the descriptor's first representation, bare and in lower
   case, or none. *)
let media_type (descriptor : R.Resource_descriptor.t) =
  match descriptor.representations with
  | R.Resource_descriptor_representations.Representation first
  | List (first :: _) ->
      String.split_on_char ';' first.media_type
      |> List.hd |> String.trim |> String.lowercase_ascii
  | List [] -> ""

let create_from_token client (options : R.Create_from_token_options.t) =
  Result.bind (from_token client options.token) (fun descriptor ->
      let format = Media_types.clone_format (media_type descriptor) in
      let name = options.name in
      Upload.await
        (resource client
           {
             name;
             file = Byte_source.byte_source_of options.content;
             format;
             storage_uri =
               "file://" ^ Media_types.storage_file_name ~name ~format;
             language = None;
             entity_types = None;
             source_annotation_id = None;
             source_resource_id = None;
             generation_prompt = None;
             generator = None;
             job_id = None;
             is_draft = None;
             clone_token = Some options.token;
             archive_original = options.archive_original;
           }
           ~on_progress:ignore))

let clone client = Client_core.send client B.Channels.yield_clone (`Assoc [])
