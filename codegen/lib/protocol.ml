(* Protocol as every group reads it: the model definitions/ writes
   (Definitions.spec and Definitions.cases), which the generator's
   executables hand [of_model]. No group reads a file of Protocol's; what a
   file holds is the printer's text of the model.

   Protocol's check refuses the model before it is pinned (Spec.refusals),
   so the generator runs no rule of Protocol's again. It refuses only what
   its own files rely on ([Spec_shapes]). *)

type t = {
  spec : Spec.t;
      (** Each schema without the [$schema] and [$id] that identify its file
          ([Spec_shapes]). *)
  printed : (string * string) list;
      (** Each JSON file of specs/src, by its path there, and its text as the
          printer writes it, [$schema] and [$id] included. *)
  cases : Corpus.case list;  (** The conformance corpus's cases. *)
  models : Xynolog_protocol_model.Model.t;
      (** Each table's model, and the conformance harness's. *)
}

let refusal message = { Decode.file = "definitions"; pointer = ""; message }

let of_model (spec : Spec.t) (cases : Corpus.case list) =
  match
    ( Repository.spelled (Spec.files spec),
      Xynolog_protocol_model.Model.of_schemas ~tables:spec.table_files
        ~harness:Places.harness_models spec.schemas )
  with
  | Error errors, _ -> Error errors
  | Ok _, Error refusals -> Error (List.map refusal refusals)
  | Ok printed, Ok models ->
      Result.map
        (fun shaped -> { spec = shaped; printed; cases; models })
        (Spec_shapes.shaped spec)

(* The printer's text of [file], a path from specs/src. *)
let text t file =
  match List.assoc_opt file t.printed with
  | Some text -> text
  | None -> invalid_arg (file ^ " is no file the printer writes of Protocol")

(* The JSON [file], a path from specs/src, holds. *)
let json t file = Yojson.Safe.from_string (text t file)

(* Every JSON file of specs/src, by its path there, and what it holds. *)
let files t =
  List.map (fun (file, text) -> (file, Yojson.Safe.from_string text)) t.printed
