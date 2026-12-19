(* The fault words group: what every SDK says of a value's first fault, from
   client/fault-words.json, as the body of its faultSaid (Rust's Display of a
   Fault, Go's String, Python's and OCaml's said), and the rows its test
   holds that body to. It is the only way an SDK says a fault: none carries
   the table or reads it ([Roots.unread_tables]). *)

module Table = Table
module Typescript = Typescript
module Python = Python
module Rust = Rust
module Go = Go
module Csharp = Csharp
module Haskell = Haskell
module Kotlin = Kotlin
module Ocaml = Ocaml
module Swift = Swift

let files ~root:_ ({ spec; _ } : Protocol.t) =
  Result.map
    (fun t ->
      [
        Typescript.file t;
        Typescript.rows_file t;
        Python.file t;
        Python.rows_file t;
        Rust.file t;
        Rust.rows_file t;
        Go.file t;
        Go.rows_file t;
        Csharp.file t;
        Csharp.rows_file t;
        Haskell.file t;
        Haskell.rows_file t;
        Kotlin.file t;
        Kotlin.rows_file t;
        Ocaml.file t;
        Ocaml.rows_file t;
        Swift.file t;
        Swift.rows_file t;
      ])
    (Table.derive spec)
