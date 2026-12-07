(* The typed loaders: in each SDK's package, a module that reads Protocol's
   printed tree, given the tree's root, into the SDK's own types, for every
   item the catalog lists. Each language's writer is in a file of its own
   here, which registers it; this group writes the registered writers'
   modules, and none while none is. *)

module Catalog = Catalog
module Writer = Writer
module Printed_reads = Printed_reads

let writer : Coverage_sdk.t -> Writer.t option = function
  | Typescript -> Typescript.writer
  | Python -> Python.writer
  | Rust -> Rust.writer
  | Go -> Go.writer
  | Csharp -> Csharp.writer
  | Haskell -> Haskell.writer
  | Kotlin -> Kotlin.writer
  | Ocaml -> Ocaml.writer
  | Swift -> Swift.writer

(* Each SDK whose writer is registered, with it. *)
let registered =
  List.filter_map
    (fun sdk -> Option.map (fun writer -> (sdk, writer)) (writer sdk))
    Coverage_sdk.all

let files ~root:_ protocol =
  let catalog = Catalog.of_protocol protocol in
  let written, refused =
    List.partition_map
      (fun (_, (writer : Writer.t)) ->
        match writer.files catalog with
        | Ok files -> Left files
        | Error errors -> Right errors)
      registered
  in
  match refused with
  | [] -> Ok (List.concat written)
  | refused -> Error (List.concat refused)
