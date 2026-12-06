(* The schema-texts group: the texts a service or the launcher validates
   against ([Model]), in every SDK. *)

module Model = Model
module Kotlin = Kotlin

let files ~root:_ protocol =
  match Model.derive protocol with
  | t ->
      Ok
        [
          Go.file t;
          Rust.file t;
          Python.file t;
          Kotlin.file t;
          Csharp.file t;
          Swift.file t;
          Haskell.file t;
          Typescript.file t;
          Ocaml.file t;
        ]
  | exception Schema_files.Refused error -> Error [ error ]
