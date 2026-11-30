(* The job params group: the schema a claimed job's params are read as, by
   its job type, from JobCreateCommand (Model), for the TypeScript SDK, whose
   types hold no value a worker could read it from. *)

module Model = Model
module Typescript = Typescript

let files ~root:_ (spec : Spec.t) =
  Result.map (fun schemas -> [ Typescript.file schemas ]) (Model.derive spec)
