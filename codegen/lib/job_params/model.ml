(* The schema a claimed job's params are read as, by its job type
   (WORKER-CONTRACT R3): for each branch of JobCreateCommand's discriminator,
   its job type and the schema its [params] names. Every word of JobType has
   a branch, and no other word does. *)

let ( let* ) = Result.bind
let file = "components/schemas/JobCreateCommand.json"
let job_type_file = "components/schemas/JobType.json"

type t = { job_type : string; schema : string }

let refusal file pointer message = { Decode.file; pointer; message }

let layer (spec : Spec.t) file =
  match List.assoc_opt file spec.schemas with
  | Some (Schema.Schema s) -> Ok s
  | _ -> Error [ refusal file "" "is no schema" ]

let branch (spec : Spec.t) (job_type, target) =
  let pointer = "/discriminator/mapping/" ^ job_type in
  let branch_file, _ =
    Decode.resolve spec.ids { Decode.target; file; pointer }
  in
  let* branch = layer spec branch_file in
  match
    Option.bind branch.properties (fun properties ->
        List.assoc_opt "params" properties)
  with
  | Some (Schema.Schema { ref_ = Some reference; _ }) ->
      let params_file, _ = Decode.resolve spec.ids reference in
      Ok
        {
          job_type;
          schema = Filename.remove_extension (Filename.basename params_file);
        }
  | _ ->
      Error
        [ refusal branch_file "/properties/params" "names no schema by $ref" ]

let derive (spec : Spec.t) =
  let* command = layer spec file in
  let* mapping =
    match command.discriminator with
    | Some { property_name = "jobType"; mapping = Some mapping } -> Ok mapping
    | _ ->
        Error [ refusal file "/discriminator" "maps no branch by its jobType" ]
  in
  let* job_type = layer spec job_type_file in
  let words =
    List.filter_map
      (function Schema.String_literal word -> Some word | _ -> None)
      (Option.value job_type.enum ~default:[])
  in
  let* () =
    if List.sort compare words = List.sort compare (List.map fst mapping) then
      Ok ()
    else
      Error
        [
          refusal file "/discriminator/mapping"
            "maps other job types than JobType's words";
        ]
  in
  let found, refused =
    List.fold_left
      (fun (found, refused) m ->
        match branch spec m with
        | Ok b -> (b :: found, refused)
        | Error e -> (found, refused @ e))
      ([], []) mapping
  in
  match refused with [] -> Ok (List.rev found) | e -> Error e
