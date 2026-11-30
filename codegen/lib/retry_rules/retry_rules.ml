(* The retry rules group: protocol/specs/src/retry/rules.json, one of the
   clients' tables ([Roots.client_tables]), as the Go, Rust and Python SDKs
   carry it, a value of its schema's type, RetryRules, which each SDK's retry
   module asks. The TypeScript (typescript-types), Swift (swift-sdk), Kotlin
   (kotlin-sdk), C# (csharp-sdk), Haskell (haskell-sdk) and OCaml (ocaml-sdk)
   SDKs carry it among their other tables. *)

let table = "retry/rules.json"

let files ~root (_ : Spec.t) =
  if not (List.mem table Roots.client_tables) then
    Error
      [
        {
          Decode.file = table;
          pointer = "";
          message = "is not one of the clients' tables, which the SDKs type";
        };
      ]
  else
    let json =
      Yojson.Safe.to_string
        (Yojson.Safe.from_file
           (Filename.concat root ("protocol/specs/src/" ^ table)))
    in
    Ok
      [ Go.file ~table ~json; Rust.file ~root ~table; Python.file ~table ~json ]
