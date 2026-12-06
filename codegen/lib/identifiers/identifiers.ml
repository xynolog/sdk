(* The identifiers group: the kinds of id (protocol/specs/src/identifiers/
   kinds.json), each with its schema's rule, for the Go, Python and TypeScript
   SDKs. Table reads each kind's schema. *)

module Table = Table
module Go = Go
module Python = Python
module Typescript = Typescript
module Ocaml = Ocaml
module Csharp = Csharp

let files ~root ({ spec; _ } : Protocol.t) =
  let ( let* ) = Result.bind in
  let* kinds = Table.derive spec in
  let go = Go.file kinds in
  let* derivation = Required.derive spec in
  let* ocaml = Ocaml.files spec derivation.shapes in
  Ok
    ([ go; Python.file kinds; Typescript.file kinds ]
    @ ocaml @ Csharp.files kinds)
