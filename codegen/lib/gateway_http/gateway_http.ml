(* The gateway HTTP group: what the gateway's HTTP surface states that an
   SDK's transport says (protocol/specs/src/openapi.json, its paths and
   schemas), for each SDK that does not generate its transport, and the
   client secret form, the given text's media type and the query parameters
   Haskell's transport sends. Model reads it once; each
   writes its language's file. *)

module Model = Model
module Typescript = Typescript
module Rust = Rust
module Go = Go
module Python = Python
module Swift = Swift
module Kotlin = Kotlin
module Csharp = Csharp
module Haskell = Haskell
module Ocaml = Ocaml

let files ~root:_ ({ spec; _ } : Protocol.t) =
  Result.bind (Model.derive spec) (fun m ->
      Result.map
        (fun haskell ->
          [
            Typescript.file m;
            Rust.file m;
            Rust.archivist spec;
            Go.file m;
            Python.file m;
            Swift.file spec m;
            Kotlin.file m;
            Csharp.file m;
            haskell;
            Haskell.given_text_format m;
            Haskell.query_parameters m;
            Ocaml.file m;
            Ocaml.archivist spec;
          ])
        (Haskell.file m))
