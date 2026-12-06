(* The testing group: the testing kit's facts (protocol/specs/src/client/
   testing.json) for the Haskell, OCaml, TypeScript, Rust, Go, Python, Swift, Kotlin and C# SDKs. Table
   holds the table to what they read of it; each writes its language's file. *)

module Table = Table
module Haskell = Haskell
module Ocaml = Ocaml
module Typescript = Typescript
module Rust = Rust
module Go = Go
module Python = Python
module Swift = Swift
module Kotlin = Kotlin
module Csharp = Csharp

let files ~root:_ ({ spec; _ } : Protocol.t) =
  let ( let* ) = Result.bind in
  let* table = Table.derive spec.tables.client_testing in
  let* haskell = Haskell.file table in
  let* typescript = Typescript.file table in
  let* rust = Rust.file table in
  let* go = Go.file table in
  let* python = Python.files table in
  let* swift = Swift.file table in
  let* kotlin = Kotlin.file table in
  let* csharp = Csharp.file table in
  Ok
    ([ haskell; Ocaml.file table; typescript; rust; go; swift; kotlin; csharp ]
    @ python)
