(* The mcp-tools group: the tools xynolog mcp serves ([Model]), in every
   SDK. *)

module Model = Model

let files ~root:_ protocol =
  match Model.derive protocol with
  | t ->
      Ok
        [
          Go.file t;
          Rust.file t;
          Python.file t;
          Typescript.file t;
          Ocaml.file t;
          Swift.file t;
          Haskell.file t;
          Kotlin.file t;
          Csharp.file t;
        ]
  | exception Schema_files.Refused error -> Error [ error ]
