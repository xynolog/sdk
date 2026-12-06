(* The pinned Protocol as every group reads it: the model definitions/
   writes, or what the generator refuses of it. *)
let protocol =
  Result.bind Definitions.spec (fun spec ->
      Xynolog_codegen.Protocol.of_model spec Definitions.cases)
