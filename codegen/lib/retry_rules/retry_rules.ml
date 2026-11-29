(* The retry rules group: what each rule of protocol/specs/src/retry/rules.json
   retries, for the Go, Rust, Python and Kotlin SDKs, as the values of the
   RetryRule each SDK's retry module asks. The TypeScript (typescript-types),
   Swift (swift-sdk), C# (csharp-sdk) and Haskell (haskell-sdk) SDKs carry the
   table as their groups write it. *)

let files ~root:_ (spec : Spec.t) =
  let rules = Rules.of_table spec.tables.retry_rules in
  Ok [ Go.file rules; Rust.file rules; Python.file rules; Kotlin.file rules ]
