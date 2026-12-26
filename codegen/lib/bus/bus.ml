(* The bus group: every SDK's bus vocabulary, from
   protocol/specs/src/bus/registry.json; the names a credential goes by,
   which the bus logs withhold (protocol/specs/src/bus/log-cases.json); and
   the ops and parts a bus log line names
   (protocol/specs/src/service-telemetry/log-lines.json). *)

module Registry = Registry
module Fact_words = Fact_words
module Typescript = Typescript
module Go = Go
module Python = Python
module Kotlin = Kotlin
module Csharp = Csharp
module Rust = Rust
module Credentials = Credentials
module Log_lines = Log_lines

let errors = function Ok _ -> [] | Error errors -> errors

let files ~root:_ ({ spec; _ } : Protocol.t) =
  match Registry.of_spec spec with
  | Ok bus -> (
      let kotlin =
        Result.bind (Kotlin_sdk.types_of spec) (fun types ->
            Kotlin.files ~types bus)
      in
      match
        ( Go.files bus,
          Python.files bus,
          Rust.files bus,
          kotlin,
          Credentials.files spec.tables.bus_log_cases,
          Log_lines.files spec.tables.service_telemetry_log_lines )
      with
      | Ok go, Ok python, Ok rust, Ok kotlin, Ok credentials, Ok log_lines ->
          Ok
            (Typescript.files bus @ go @ python @ rust @ kotlin
            @ [ Csharp.file bus ]
            @ credentials @ log_lines)
      | go, python, rust, kotlin, credentials, log_lines ->
          Error
            (errors go @ errors python @ errors rust @ errors kotlin
           @ errors credentials @ errors log_lines))
  | Error errors -> Error errors
