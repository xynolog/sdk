(* The service-texts group: each SDK's function for each text of the
   services' tables that is filled ([Model]), beside the tables it carries.
   The Kotlin and Haskell SDKs' groups write theirs, as they write every file
   of the directories they own. *)

module Model = Model
module Docs = Docs
module Rust = Rust
module Python = Python
module Typescript = Typescript
module Go = Go
module Csharp = Csharp
module Swift = Swift
module Ocaml = Ocaml

let files ~root spec =
  Result.map
    (fun texts ->
      [
        Rust.file texts;
        Python.file texts;
        Typescript.file texts;
        Go.file texts;
        Csharp.file texts;
        Swift.file texts;
        Ocaml.file texts;
      ])
    (Model.all ~root spec)
