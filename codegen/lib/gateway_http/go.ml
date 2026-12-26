(* The gateway's HTTP surface as the Go SDK reads it (go/gatewayhttp_gen.go):
   each operation as a GatewayRoute named for its operationId, with its method
   and path, and the media types it sends and answers with as constants of
   their own, stated only where it has a body; each header it is asked with
   and each it answers with as a constant; where each credential the gateway
   takes as a key goes, and by what name; an upload's members, each a constant
   of its name, with whether every upload sends it, in the schema's order; a
   bus frame's members, each a constant of its name; and the client secret
   form, its fixed members as they are and the others the account's. A caller
   of the SDK, or a server of the gateway's surface, reads the routes, the
   headers and the keys; the rest is the SDK's own. *)

module G = Go_syntax

let path = "go/gatewayhttp_gen.go"
let route_name (r : Model.route) = "Route" ^ Text.pascal r.operation_id
let media_name (r : Model.route) = "route" ^ Text.pascal r.operation_id

(* A header's name as its constant's, after the way it goes, each word as the
   header writes it: [WWW-Authenticate], answered, is
   [ResponseHeaderWWWAuthenticate]. *)
let header_name way h =
  way ^ "Header"
  ^ String.concat ""
      (List.map String.capitalize_ascii (String.split_on_char '-' h))

(* A form member's name as a Go parameter's: [client_id] is [clientID]. *)
let param name =
  match String.split_on_char '_' name with
  | first :: rest ->
      String.concat ""
        (first
        :: List.map
             (function "id" -> "ID" | w -> String.capitalize_ascii w)
             rest)
  | [] -> name

let upload_name (u : Model.upload) = String.uncapitalize_ascii u.schema

let upload_constant u (f : Model.upload_field) =
  upload_name u ^ "Field" ^ Text.pascal f.field

let upload_fields (u : Model.upload) =
  [
    G.Consts
      {
        doc =
          G.prose
            (Printf.sprintf "The name each member of a %s is sent under."
               u.schema);
        specs =
          List.map
            (fun (f : Model.upload_field) ->
              G.spec (upload_constant u f) (G.Quoted f.field))
            u.fields;
        spacing = Packed;
      };
    G.Var
      (G.spec
         ~doc:
           (G.prose
              (Printf.sprintf
                 "%sFields is every member of a %s, in the schema's order."
                 (upload_name u) u.schema))
         (upload_name u ^ "Fields")
         (G.lines ~of_:(G.Slice (G.Named "uploadField"))
            (List.map
               (fun (f : Model.upload_field) ->
                 G.item
                   (G.inline
                      [
                        G.keyed "name" (G.Name (upload_constant u f));
                        G.keyed "required" (G.Name (string_of_bool f.required));
                      ]))
               u.fields)));
  ]

let route (r : Model.route) =
  G.Var
    (G.spec
       ~doc:(G.prose (Printf.sprintf "%s is %s." (route_name r) r.operation_id))
       (route_name r)
       (G.inline ~of_:(G.Named "GatewayRoute")
          [
            G.keyed "Method" (G.Quoted r.method_);
            G.keyed "Path" (G.Quoted r.path);
            G.keyed "Keyed" (G.Name (string_of_bool r.keyed));
          ]))

let media (m : Model.t) =
  List.concat_map
    (fun (r : Model.route) ->
      List.filter_map Fun.id
        [
          Option.map
            (fun media -> G.spec (media_name r ^ "Sends") (G.Quoted media))
            r.sends;
          Option.map
            (fun media -> G.spec (media_name r ^ "Answers") (G.Quoted media))
            r.answers;
        ])
    m.routes

(* A credential's key as its constant: the scheme, then where it goes, as
   [MediaTokenQuery]. *)
let api_key (scheme, (k : Model.api_key)) =
  let where, place =
    match k.in_ with
    | Path -> ("Path", "path parameter")
    | Query -> ("Query", "query parameter")
    | Header -> ("Header", "header")
  in
  let name = Text.pascal scheme ^ where in
  G.spec
    ~doc:
      (G.prose
         (Printf.sprintf "%s is the %s a %s credential is sent in." name place
            scheme))
    name (G.Quoted k.name)

let client_secret_form (m : Model.t) =
  let filled =
    List.filter_map
      (function Model.Filled name -> Some name | Fixed _ -> None)
      m.client_secret_form
  in
  let value = function
    | Model.Fixed { name; value; type_ } ->
        G.element ~key:(G.Quoted name)
          (G.inline
             [
               G.item
                 (G.Call
                    ( G.Name "string",
                      [ G.Name ("api." ^ type_ ^ Naming.variant value) ] ));
             ])
    | Filled name ->
        G.element ~key:(G.Quoted name)
          (G.inline [ G.item (G.Name (param name)) ])
  in
  G.func
    ~doc:
      (G.prose
         "clientSecretForm is the form a service account posts with a client \
          secret.")
    ~params:(List.map (fun name -> (param name, G.Named "string")) filled)
    ~results:(G.Unnamed [ G.Named "url.Values" ]) "clientSecretForm"
    (G.One_line
       (G.Return
          [
            G.inline ~of_:(G.Named "url.Values")
              (List.map value m.client_secret_form);
          ]))

let given_text_formats (m : Model.t) =
  G.Var
    (G.spec
       ~doc:
         (G.prose
            "givenTextFormats is the media type a text a model is given is \
             sent as, by which text it is: what the knowledge base keeps it \
             as.")
       "givenTextFormats"
       (G.lines
          ~of_:
            (G.Map (G.Named ("api." ^ Model.given_text_kind), G.Named "string"))
          (List.map
             (fun (value, format) ->
               G.element
                 ~key:
                   (G.Name
                      ("api." ^ Model.given_text_kind ^ Naming.variant value))
                 (G.Quoted format))
             m.given_text_formats)))

let headers way about named =
  G.Consts
    {
      doc = G.prose about;
      specs = List.map (fun h -> G.spec (header_name way h) (G.Quoted h)) named;
      spacing = Packed;
    }

let file (m : Model.t) =
  {
    Output.path;
    text =
      G.text
        {
          header =
            G.verbatim
              "Code generated from protocol/specs/src/openapi.json and its \
               paths; DO NOT EDIT.\n\n\
               Regenerate: make generate (codegen/lib/gateway_http/go.ml)";
          package = "xynolog";
          imports = [ [ "net/url" ]; [ "github.com/xynolog/sdk/go/api" ] ];
          decls =
            [
              G.Type
                {
                  params = [];
                  doc =
                    G.prose
                      "GatewayRoute is an operation of the gateway: its \
                       method, its path, a {name} for each parameter, which \
                       the caller fills, and whether it is asked with an \
                       Idempotency-Key.";
                  name = "GatewayRoute";
                  def =
                    G.Struct
                      {
                        fields =
                          [
                            {
                              doc = [];
                              names = [ "Method"; "Path" ];
                              type_ = G.Named "string";
                              tag = None;
                            };
                            {
                              doc = [];
                              names = [ "Keyed" ];
                              type_ = G.Named "bool";
                              tag = None;
                            };
                          ];
                        spacing = Packed;
                      };
                };
            ]
            @ List.map route m.routes
            @ [
                G.Consts
                  {
                    doc =
                      G.prose
                        "The media type each operation sends and answers with, \
                         where it has a body.";
                    specs = media m;
                    spacing = Packed;
                  };
                headers "Request"
                  "Each header the gateway's operations are asked with." m.asked;
                headers "Response"
                  "Each header the gateway's operations answer with." m.answered;
                G.Consts
                  {
                    doc =
                      G.prose
                        "Each query parameter the gateway's operations take.";
                    specs =
                      List.map
                        (fun p -> G.spec ("query" ^ Text.pascal p) (G.Quoted p))
                        m.queried;
                    spacing = Packed;
                  };
                G.Consts
                  {
                    doc = [];
                    specs = List.map api_key m.api_keys;
                    spacing = Packed;
                  };
                G.Type
                  {
                    params = [];
                    doc =
                      G.prose
                        "uploadField is a member of the multipart form an \
                         upload sends, and whether every upload sends it.";
                    name = "uploadField";
                    def =
                      G.Struct
                        {
                          fields =
                            [
                              {
                                doc = [];
                                names = [ "name" ];
                                type_ = G.Named "string";
                                tag = None;
                              };
                              {
                                doc = [];
                                names = [ "required" ];
                                type_ = G.Named "bool";
                                tag = None;
                              };
                            ];
                          spacing = Packed;
                        };
                  };
              ]
            @ List.concat_map upload_fields m.uploads
            @ [
                G.Consts
                  {
                    doc =
                      G.prose
                        "The name each member of a bus frame (BusFrame) is \
                         written under.";
                    specs =
                      List.map
                        (fun name ->
                          G.spec ("busFrame" ^ Text.pascal name) (G.Quoted name))
                        m.bus_frame;
                    spacing = Packed;
                  };
                client_secret_form m;
                given_text_formats m;
              ];
        };
  }
