(* What the gateway's HTTP model reads of an operation's upload, each form it
   refuses, the names it takes as one, what each SDK calls the names of a
   query, and which of an upload's members the Haskell SDK's models take for
   files. *)

open Xynolog_codegen
module M = Gateway_http.Model
module H = Haskell_sdk.Definitions

let case name test = Alcotest.test_case name `Quick test

let or_fail = function
  | Ok x -> x
  | Error errors ->
      Alcotest.fail
        (String.concat "\n" (List.map Decode.error_to_string errors))

let protocol = or_fail Pinned.protocol
let spec = protocol.spec

(* Protocol's upload of a resource, its form's schema given as [form] says of
   the one it states. *)
let with_form form =
  let file, path, method_, (operation : Openapi.operation) =
    List.find
      (fun (_, path, method_, _) -> method_ = "POST" && path = "/resources")
      (or_fail (M.operations spec))
  in
  let sent (body : Openapi.request_body) =
    {
      body with
      content =
        List.map
          (fun (media, (m : Openapi.media_type)) ->
            (media, { Openapi.schema = form m.schema }))
          body.content;
    }
  in
  ( file,
    path,
    method_,
    { operation with request_body = Option.map sent operation.request_body } )

let stated = function
  | Schema.Schema s -> s
  | Boolean_schema _ -> Alcotest.fail "the form is no schema object"

let refused form why () =
  match M.upload spec (with_form form) with
  | Ok _ -> Alcotest.fail "read a form it should refuse"
  | Error errors ->
      Alcotest.(check (list string))
        "why" [ why ]
        (List.map (fun (e : Decode.error) -> e.message) errors)

let in_place =
  "states its form in place, or states more of it than its schema's name, \
   which is an upload's, or a choice of such names"

(* The schema [name] beside the one [form] names. *)
let naming name form =
  let s = stated form in
  let beside (r : Decode.reference) =
    {
      r with
      target = Filename.concat (Filename.dirname r.target) (name ^ ".json");
    }
  in
  Schema.Schema { s with ref_ = Option.map beside s.ref_ }

let uploads =
  [
    case "an upload is its schema's name and members" (fun () ->
        match or_fail (M.upload spec (with_form Fun.id)) with
        | [ { schema; fields } ] ->
            Alcotest.(check string) "schema" "ResourceUpload" schema;
            Alcotest.(check (list string))
              "required"
              [ "name"; "file"; "format"; "storageUri" ]
              (List.filter_map
                 (fun (f : M.upload_field) ->
                   if f.required then Some f.field else None)
                 fields)
        | _ -> Alcotest.fail "the operation is sent no one upload");
    case "a choice of uploads is each of them" (fun () ->
        let choice form =
          Author.schema
            ~one_of:[ form; naming "MessageUpload" form ]
            ~discriminator:{ Schema.property_name = "format"; mapping = None }
            ()
        in
        Alcotest.(check (list string))
          "schemas"
          [ "ResourceUpload"; "MessageUpload" ]
          (List.map
             (fun (u : M.upload) -> u.schema)
             (or_fail (M.upload spec (with_form choice)))));
    case "a choice of an upload and a form stated in place is refused"
      (refused
         (fun form ->
           Author.schema
             ~one_of:[ form; Author.schema ~type_:[ Object ] () ]
             ~discriminator:{ Schema.property_name = "format"; mapping = None }
             ())
         in_place);
    case "a form stated in place is refused"
      (refused
         (fun _ ->
           Author.schema ~type_:[ Object ]
             ~properties:[ ("file", Author.schema ~type_:[ String ] ()) ]
             ())
         in_place);
    case "a form that states more than its schema's name is refused"
      (refused
         (fun form ->
           Schema.Schema { (stated form) with required = Some [ "language" ] })
         in_place);
    case "a form that is no record is refused"
      (refused (naming "ResourceId") "is an upload's form, and no record");
  ]

let names =
  let named what in_ names given =
    case what (fun () ->
        Alcotest.(check (list string)) "names" names (M.named in_ given))
  in
  [
    named "a header is one in any case" Header [ "ETag"; "Range" ]
      [ "Range"; "ETag"; "range"; "Range" ];
    named "a query parameter is one only as it is written" Query
      [ "Checksum"; "checksum" ]
      [ "checksum"; "Checksum"; "checksum" ];
  ]

(* Each SDK's names of what goes in a query, of a document that sends the
   media token as [ticket], and another key in a header: a constant is called
   for the token's security scheme, and holds the name the document gives the
   parameter. The header's is no query parameter. *)
let queries =
  let sent = function
    | scheme, Openapi.Api_key key ->
        [
          ( "signature",
            Openapi.Api_key { key with in_ = Header; name = "x-signature" } );
          (scheme, Openapi.Api_key { key with name = "ticket" });
        ]
    | other -> [ other ]
  in
  let gateway = spec.gateway in
  let components = gateway.components in
  let security_schemes = List.concat_map sent components.security_schemes in
  let files =
    or_fail
      (Gateway_http.files ~root:""
         {
           protocol with
           spec =
             {
               spec with
               gateway =
                 {
                   gateway with
                   components = { components with security_schemes };
                 };
             };
         })
  in
  let sends sdk path expected =
    case (sdk ^ " sends each query parameter by the document's name") (fun () ->
        match List.find_opt (fun (f : Output.file) -> f.path = path) files with
        | None -> Alcotest.failf "the group writes no %s" path
        | Some { text; _ } ->
            List.iter
              (fun sub ->
                if List.length (Text.split ~sub text) < 2 then
                  Alcotest.failf "%s lacks\n%s" path sub)
              expected)
  in
  [
    sends "Go" "go/gatewayhttp_gen.go"
      [ "\tqueryChecksum = \"checksum\"\n"; "\tMediaTokenQuery = \"ticket\"\n" ];
    sends "TypeScript" "typescript/core/src/gateway-http.ts"
      [ "checksum: 'checksum'"; "mediaToken: { in: 'query', name: 'ticket' }" ];
    sends "Python" "python/sdk/src/xynolog/http/gateway_http.py"
      [
        "    \"QUERY_CHECKSUM\",\n    \"QUERY_MEDIA_TOKEN\",\n";
        "\n\
         QUERY_CHECKSUM: Final = \"checksum\"\n\
         QUERY_MEDIA_TOKEN: Final = \"ticket\"\n";
      ];
    sends "Rust" "rust/sdk/src/generated/gateway_http.rs"
      [
        "\n\
         pub const QUERY_CHECKSUM: &str = \"checksum\";\n\
         pub const QUERY_MEDIA_TOKEN: &str = \"ticket\";\n";
      ];
    sends "Swift" "swift/sdk/Sources/Xynolog/Generated/GatewayHTTP.swift"
      [
        "\n\
         public enum GatewayQueryParameter {\n\
        \  public static let checksum = \"checksum\"\n\
        \  public static let mediaToken = \"ticket\"\n\
         }\n";
      ];
    sends "Kotlin" "kotlin/sdk/src/generated/kotlin/xynolog/http/GatewayHttp.kt"
      [
        "\n\
         internal const val QUERY_CHECKSUM = \"checksum\"\n\
         internal const val QUERY_MEDIA_TOKEN = \"ticket\"\n";
      ];
    sends "C#" "csharp/sdk/src/Xynolog/Generated/GatewayHttp.g.cs"
      [
        "\n\
         internal static class GatewayQueryParameter\n\
         {\n\
        \    internal const string Checksum = \"checksum\";\n\
        \    internal const string MediaToken = \"ticket\";\n\
         }\n";
      ];
    sends "Haskell"
      "haskell/sdk/generated/Xynolog/Internal/Generated/GatewayQueryParameter.hs"
      [
        "\n\
         queryChecksum :: ByteString\n\
         queryChecksum = \"checksum\"\n\n\
         queryMediaToken :: ByteString\n\
         queryMediaToken = \"ticket\"\n";
      ];
    sends "OCaml" "ocaml/sdk/lib/gateway_http.ml"
      [
        "\n\
         module Query_parameter = struct\n\
        \  let checksum = \"checksum\"\n\
        \  let media_token = \"ticket\"\n\
         end\n";
      ];
  ]

let files =
  [
    case "bytes and a list of bytes are files, and nothing else is" (fun () ->
        let binary = Author.schema ~type_:[ String ] ~format:Binary () in
        let refers =
          Schema.Schema
            {
              (stated (Author.schema ())) with
              ref_ =
                Some { Decode.target = "Binary.json"; file = ""; pointer = "" };
            }
        in
        let text = Author.schema ~type_:[ String ] () in
        let upload =
          Author.schema ~type_:[ Object ]
            ~properties:
              [
                ("file", refers);
                ("name", text);
                ( "representation",
                  Author.schema ~type_:[ Array ] ~items:refers () );
                ("stated", binary);
                ("words", Author.schema ~type_:[ Array ] ~items:text ());
              ]
            ()
        in
        Alcotest.(check (list string))
          "files"
          [ "file"; "representation"; "stated" ]
          (H.files_of [ ("Binary", binary) ] (stated upload)));
  ]

let paths =
  let file = "paths/things.json" in
  [
    case "a path names what the SDKs fill" (fun () ->
        Alcotest.(check bool)
          "filled" true
          (M.filled_by_hand file "/conversations/{conversationId}/runs/{runId}"
          = Ok ()));
    case "a path that names anything else is refused" (fun () ->
        match M.filled_by_hand file "/things/{id}/{thingId}" with
        | Ok () -> Alcotest.fail "read a path it should refuse"
        | Error errors ->
            Alcotest.(check (list string))
              "why"
              [
                "names the path parameter {thingId}; the SDKs fill {id}, \
                 {conversationId}, {turnId} and {runId}";
              ]
              (List.map (fun (e : Decode.error) -> e.message) errors));
  ]

(* Which operations a client asks with an [Idempotency-Key]: an emit, and
   each upload whose path does not name it already. *)
let keyed =
  [
    case "an operation is keyed where it takes an Idempotency-Key" (fun () ->
        let model = or_fail (M.derive spec) in
        Alcotest.(check (list string))
          "keyed"
          [ "emitOnBus"; "uploadResource"; "uploadRepresentation" ]
          (List.filter_map
             (fun (r : M.route) ->
               if r.keyed then Some r.operation_id else None)
             model.routes));
  ]

(* The media type a given text is sent as is the one the knowledge base's own
   cases keep its kind as. *)
let given =
  let module T = Tables.Archivist_conversation_file_cases in
  let stated = spec.tables.archivist_conversation_file_cases.given in
  let refused why cases () =
    match M.given_text_formats cases with
    | Ok _ -> Alcotest.fail "read what it should refuse"
    | Error errors ->
        Alcotest.(check (list string))
          "why" [ why ]
          (List.map (fun (e : Decode.error) -> e.message) errors)
  in
  [
    case "each kind of given text has the media type it is kept as" (fun () ->
        Alcotest.(check (list (pair string string)))
          "formats"
          [
            ("instructions", "text/plain");
            ("tool-definitions", "application/json");
          ]
          (or_fail (M.derive spec)).given_text_formats);
    case "a kind no case keeps is refused"
      (refused "states no media type of a text given as tool-definitions"
         (List.filter
            (fun (c : T.given_item) -> c.made_as = Instructions)
            stated));
    case "a kind kept as two media types is refused"
      (refused "states more than one media type of a text given as instructions"
         ({ (List.hd stated) with format = "text/markdown" } :: stated));
  ]

let () =
  Alcotest.run "uploads"
    [
      ("uploads", uploads);
      ("names", names);
      ("queries", queries);
      ("files", files);
      ("paths", paths);
      ("keyed", keyed);
      ("given", given);
    ]
