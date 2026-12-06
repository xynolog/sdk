(* The files of Protocol other than the case tables they run that an SDK's
   tests read, which the case-data group writes for them as it writes a case table's
   rows: a table, as values of its model; a schema, as the JSON it is, for a
   test that holds an SDK's own type to the members the schema states; the
   conformance corpus (Places.corpus), each case as the JSON it is, for a
   test that walks the cases' frames with no gateway. Each with the SDK's
   tests that read it, each a file under the SDK's directory that names the
   module the group writes (coverage_census.exe). *)

type read = Table of string | Schema of string | Corpus

(* What a read is of, as a refusal names it. *)
let name = function
  | Table file | Schema file -> file
  | Corpus ->
      "the conformance corpus ("
      ^ String.concat ", " (List.map Places.layer_directory Places.corpus)
      ^ ")"

let reads : Coverage_sdk.t -> (read * string list) list = function
  | Ocaml ->
      [
        ( Table "client/timing.json",
          [
            "ocaml/sdk/test/registry_behavior.ml";
            "ocaml/sdk/test/state_behavior.ml";
          ] );
        (Table "client/state-units.json", [ "ocaml/sdk/test/state_behavior.ml" ]);
        (Table "client/surface.json", [ "ocaml/sdk/test/surface_behavior.ml" ]);
        (Table "session/stored.json", [ "ocaml/sdk/test/cache_cases.ml" ]);
        ( Schema "session/StoredSession.json",
          [ "ocaml/sdk/test/registry_behavior.ml" ] );
        ( Schema "session/OpenResource.json",
          [ "ocaml/sdk/test/registry_behavior.ml" ] );
        (Schema "sign-in-store/SignIn.json", [ "ocaml/sdk/test/sign_in.ml" ]);
        ( Schema "client/types/RequestFailureCode.json",
          [ "ocaml/sdk/test/shape_cases.ml" ] );
        (Schema "control/ErrorData.json", [ "ocaml/sdk/test/shape_cases.ml" ]);
        (Corpus, [ "ocaml/sdk/test/corpus_payloads.ml" ]);
      ]
  | Typescript ->
      [
        ( Table "client/state-units.json",
          [ "typescript/sdk/src/__tests__/state-cases.test.ts" ] );
        ( Table "client/surface.json",
          [
            "typescript/sdk/src/__tests__/client-surface.test.ts";
            "typescript/sdk/src/__tests__/state-cases.test.ts";
          ] );
        ( Table "client/timing.json",
          [
            "typescript/sdk/src/__tests__/clock-cases.test.ts";
            "typescript/sdk/src/__tests__/state-cases.test.ts";
          ] );
        ( Table "errors/codes.json",
          [ "typescript/core/src/__tests__/builder-cases.test.ts" ] );
        ( Table "identifiers/kinds.json",
          [ "typescript/core/src/__tests__/identifiers.test.ts" ] );
        ( Table "media-types/registry.json",
          [ "typescript/core/src/__tests__/media-type-registry.test.ts" ] );
        ( Table "session/client-assertion-cases.json",
          [ "typescript/sdk/src/__tests__/worker-skill.test.ts" ] );
        ( Table "session/stored.json",
          [
            "typescript/core/src/__tests__/cache-cases.test.ts";
            "typescript/sdk/src/session/__tests__/persisted-cases.test.ts";
            "typescript/sdk/src/session/__tests__/stored-table.test.ts";
          ] );
        ( Table "sign-in-store/owner-only.json",
          [ "typescript/sdk/src/session/__tests__/sign-in-store.test.ts" ] );
        ( Schema "client/types/RequestFailureCode.json",
          [ "typescript/core/src/__tests__/shape-cases.test.ts" ] );
        ( Schema "control/ErrorData.json",
          [ "typescript/core/src/__tests__/shape-cases.test.ts" ] );
        ( Schema "components/schemas/BrowseResourcesRequest.json",
          [ "typescript/core/src/__tests__/bus-invariants.test.ts" ] );
        ( Schema "components/schemas/BusEmitRequest.json",
          [ "typescript/core/src/__tests__/correlated-reply-wire.test.ts" ] );
        ( Schema "components/schemas/BusSubscribeRequest.json",
          [ "typescript/core/src/__tests__/correlated-reply-wire.test.ts" ] );
        ( Schema "components/schemas/ListResourcesResponse.json",
          [ "typescript/core/src/__tests__/bus-invariants.test.ts" ] );
        ( Schema "components/schemas/MatchResourcesResponse.json",
          [ "typescript/core/src/__tests__/bus-invariants.test.ts" ] );
        ( Schema "session/OpenResource.json",
          [ "typescript/sdk/src/session/__tests__/stored-table.test.ts" ] );
        ( Schema "session/StoredSession.json",
          [ "typescript/sdk/src/session/__tests__/stored-table.test.ts" ] );
        (Corpus, [ "typescript/core/src/__tests__/corpus-payloads.test.ts" ]);
      ]
  | Python | Rust | Go | Csharp | Haskell | Kotlin | Swift -> []
