include Namespace_methods.Yield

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
let delegate follower ?stall_ms ~params ~on_report ~on_failure ~on_close () =
  let generation = Records.Generation_job_params.of_model params in
  let resource =
    match generation.context.focus with
    | Resource { resource; _ } -> resource.field_id
    | Annotation { source_resource; _ } -> source_resource.field_id
  in
  let stall_ms =
    match stall_ms with
    | Some stall_ms -> stall_ms
    | None -> stall_deadline_ms generation.max_tokens
  in
  let command =
    `Assoc
      [
        ("jobType", `String (Enums.Job_type.to_string Yield));
        ("params", Yojson.Safe.from_string (Models.encode params));
      ]
  in
  Delegation.start follower
    ~command:
      (Models.decode Models.job_create_command (Yojson.Safe.to_string command)
      |> Result.get_ok)
    ~resource:(Identifiers.Resource_id.of_string resource |> Result.get_ok)
    ~stall_ms ~completion:Models.yield_job_complete_command ~on_report
    ~on_failure ~on_close ()

let resource client request ~on_progress =
  Upload.make (fun () ->
      Client_core.content (fun () ->
          Http_wire.put (Client_core.http client) request ~on_progress))

let create_from_token client ~token ~name ~content ?archive_original () =
  let module B = Bus_registry in
  let request = Yojson.Safe.to_string (`Assoc [ ("token", `String token) ]) in
  match B.decode B.Channels.yield_clone_resource_requested request with
  | Error _ ->
      Error
        {
          Request_failure.code = `Transport Error_codes.Transport.Bad_request;
          message = "The clone token does not read as a clone request.";
          status = None;
          cause = None;
        }
  | Ok payload ->
      Result.bind (from_token client payload) (fun reply ->
          let open Yojson.Safe.Util in
          let descriptor =
            Yojson.Safe.from_string (B.encode reply)
            |> member "response" |> member "sourceResource"
          in
          let media =
            let representation =
              match member "representations" descriptor with
              | `List (first :: _) -> first
              | `Assoc _ as first -> first
              | _ -> `Null
            in
            match representation with
            | `Assoc _ -> (
                match member "mediaType" representation with
                | `String value ->
                    String.split_on_char ';' value
                    |> List.hd |> String.trim |> String.lowercase_ascii
                | _ -> "")
            | _ -> ""
          in
          let format = Media_types.clone_format media in
          let request : Records.Put_binary_request.t =
            {
              name;
              file = Byte_source.byte_source_of content;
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
              clone_token = Some token;
              archive_original;
            }
          in
          Upload.await (resource client request ~on_progress:ignore))
