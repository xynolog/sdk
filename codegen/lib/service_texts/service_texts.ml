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
module Rows = Rows

let files ~root:_ protocol =
  Result.map
    (fun texts ->
      [
        Rust.file texts;
        Rust.rows_file texts;
        Python.file texts;
        Python.rows_file texts;
        Typescript.file texts;
        Typescript.rows_file texts;
        Go.file texts;
        Go.rows_file texts;
        Csharp.file texts;
        Csharp.rows_file texts;
        Swift.file texts;
        Swift.rows_file texts;
        Ocaml.file texts;
        Ocaml.rows_file texts;
      ])
    (Model.all protocol)
