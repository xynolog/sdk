(* What the schema-texts group writes in every SDK, derived once: the texts a
   service or the launcher validates against, each as Protocol states it.

   - The documents a service is built against: the gateway's OpenAPI
     document and the Archivist's, each as the reader bundles it
     ([Bundle.document]), and their component schemas and the services' own
     ([Bundle.services]) as JSON Schema draft 7 ([Documents.definitions]).
     The gateway serves its document as it is written here. Every text is
   JSON written compact, as [Yojson.Safe.to_string] writes it.
   - The control API's schemas: the text of every schema a control message
     is read against (control/methods.json names them), and of every schema
     those refer to, by its [$id].
   - The stack's schemas: the text of every schema a stack document is read
     against, and of every schema those refer to, by its [$id], and the
     schema each kind of document is read against, by its [kind] (the
     project file, kb-identity/ProjectConfig.json, by its title). A stack
     document is each schema at the top of stack/ whose [kind] is a const. *)

open Schema_files

type t = {
  gateway_openapi : string;
  archivist_openapi : string;
  service_schemas : string;
  control_schemas : (string * string) list;  (** Each text, by its [$id]. *)
  stack_schemas : (string * string) list;  (** Each text, by its [$id]. *)
  stack_kinds : (string * string) list;
      (** The [$id] of each kind's schema, by its kind. *)
}

let gateway = "openapi.json"
let archivist = "archivist/openapi.json"
let stack = "stack/"
let project = "kb-identity/ProjectConfig.json"
let control_table = "control/methods.json"
let bundled = function Ok json -> json | Error error -> raise (Refused error)

let documented f =
  match f () with
  | value -> value
  | exception Documents.Refused error -> raise (Refused error)

(* The two OpenAPI documents, bundled, and the component schemas as draft
   7, as JSON. *)
let documents (protocol : Protocol.t) =
  documented (fun () ->
      let ids = protocol.spec.ids and files = Protocol.files protocol in
      let document file = bundled (Bundle.document ~ids ~files file) in
      let gateway_document = document gateway in
      ( gateway_document,
        document archivist,
        Documents.definitions
          [
            (gateway, gateway_document);
            ( "services.json",
              bundled
                (Bundle.services ~ids ~files ~services:protocol.spec.services)
            );
          ] ))

(* A file control/methods.json names, by the [$id] it names it by. *)
let control_file (spec : Spec.t) target =
  fst
    (Decode.resolve spec.ids
       { Decode.target; file = control_table; pointer = "" })

(* Every file a control message is read against: the API version's, the
   error data's, and each method's and notification's. *)
let control_files (spec : Spec.t) =
  let t = spec.tables.control_methods in
  List.map (control_file spec)
    (t.api_version :: t.error_data
     :: List.concat_map
          (fun (m : Tables.Control_methods.methods_item) ->
            [ m.params; m.result ])
          t.methods
    @ List.map
        (fun (n : Tables.Control_methods.notifications_item) -> n.params)
        t.notifications)

(* A document's kind: the const of its [kind], when it states one. *)
let kind spec file =
  match layer file (schema spec file) with
  | { properties = Some properties; _ } -> (
      match List.assoc_opt "kind" properties with
      | Some (Schema.Schema { const = Some (String_literal kind); _ }) ->
          Some kind
      | _ -> None)
  | _ -> None

(* Each kind of stack document: its schema's file, and its kind, in the
   files' order. *)
let stack_kinds (spec : Spec.t) =
  List.filter_map
    (fun (file, _) ->
      if
        String.starts_with ~prefix:stack file
        && (not
              (String.contains
                 (String.sub file (String.length stack)
                    (String.length file - String.length stack))
                 '/'))
        && Filename.check_suffix file ".json"
      then Option.map (fun kind -> (file, kind)) (kind spec file)
      else None)
    spec.schemas
  |> List.sort compare

(* A document's schema, an object with a title, and the title. *)
let titled spec file =
  match layer file (schema spec file) with
  | { type_ = Some [ Object ]; title = Some title; _ } as l -> (title, l)
  | _ -> refuse file "a document is not an object with a title"

(* Every stack document's schema's file: each kind's, then the project
   file's. *)
let stack_documents spec = List.map fst (stack_kinds spec) @ [ project ]

(* The [$id] of each kind's schema, by its kind, and the project file's by
   its title. *)
let stack_kind_schemas (protocol : Protocol.t) =
  let spec = protocol.spec in
  List.map (fun (file, kind) -> (kind, id protocol file)) (stack_kinds spec)
  @ [ (fst (titled spec project), id protocol project) ]

(* Each file's text, by its [$id]. *)
let texts protocol files =
  List.map (fun file -> (id protocol file, text protocol file)) files

let derive (protocol : Protocol.t) =
  let spec = protocol.spec in
  let gateway_openapi, archivist_openapi, service_schemas =
    documents protocol
  in
  let compact = Yojson.Safe.to_string in
  {
    gateway_openapi = compact gateway_openapi;
    archivist_openapi = compact archivist_openapi;
    service_schemas = compact service_schemas;
    control_schemas = texts protocol (reach spec (control_files spec));
    stack_schemas = texts protocol (reach spec (stack_documents spec));
    stack_kinds = stack_kind_schemas protocol;
  }

(* What every SDK's texts are generated from. *)
let from_ =
  "protocol/specs/src: openapi.json, archivist/openapi.json, the services' \
   schemas, control/methods.json and the schemas it names, and stack/ and \
   kb-identity/ProjectConfig.json"

(* What each text is, as every SDK's documents it. *)
let about_gateway =
  "the gateway's OpenAPI document, bundled whole, as the gateway serves it."

let about_archivist = "the Archivist's OpenAPI document, bundled whole."

let about_services =
  "the gateway's component schemas and the services' own, as JSON Schema draft \
   7 under definitions, where each reference names its schema: what a service \
   validates a request, a bus payload and its configuration against."

let about_control =
  "the text of every schema a control message is read against, and of every \
   schema those refer to, by its $id."

let about_stack =
  "the text of every schema a stack document is read against, and of every \
   schema those refer to, by its $id."

let about_stack_kinds =
  "the $id of the schema each kind of stack document is read against, by its \
   kind, and the project file's by its title."
