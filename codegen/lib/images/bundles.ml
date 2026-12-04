(* The bundles group: the documents the Rust services embed
   (packages/rust/core/src/spec.rs), the gateway's API and the Archivist's,
   each as the reader bundles it ([Bundle.document]), and the gateway's
   component schemas and the services' own ([Bundle.services]) as JSON Schema
   draft 7, which a service validates a request, a bus payload and its
   configuration against. The gateway serves its document as it is written
   here. *)

let directory = "packages/rust/core/src/generated/"

let files ~root (spec : Spec.t) =
  match Schema_texts.Model.documents ~root ~ids:spec.ids with
  | gateway, archivist, schemas ->
      Ok
        [
          {
            Output.path = directory ^ "openapi.json";
            text = Documents.text gateway;
          };
          {
            Output.path = directory ^ "archivist.openapi.json";
            text = Documents.text archivist;
          };
          {
            Output.path = directory ^ "schemas.json";
            text = Documents.text schemas;
          };
        ]
  | exception Schema_files.Refused error -> Error [ error ]
