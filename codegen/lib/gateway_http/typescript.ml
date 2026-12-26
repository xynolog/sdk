(* The gateway's HTTP surface as the TypeScript SDK reads it
   (typescript/core/src/gateway-http.ts): each operation by its operationId,
   with its method, path and media types; each header it is asked with, and
   each it answers with, by its name in camel case; and each credential the gateway takes as a key, where it goes and
   its name there; and each query parameter an operation takes. An upload's
   members are its schema's, and the client
   secret form is ClientSecretForm, both of which the generated types already
   name. *)

module S = Typescript_syntax

let path = "typescript/core/src/gateway-http.ts"

let camel header =
  match Model.words header with
  | first :: rest ->
      String.concat "" (first :: List.map String.capitalize_ascii rest)
  | [] -> header

let route (r : Model.route) =
  let media key = Option.map (fun m -> S.entry (Ident key) (Str m)) in
  S.entry (Ident r.operation_id)
    (Object
       {
         layout = Inline;
         entries =
           [
             S.entry (Ident "method") (Str r.method_);
             S.entry (Ident "path") (Str r.path);
             S.entry (Ident "keyed") (Bool r.keyed);
           ]
           @ List.filter_map Fun.id
               [ media "sends" r.sends; media "answers" r.answers ];
       })

let headers name about named =
  S.const ~about:[ Doc about ] ~as_const:true name
    (S.rows (List.map (fun h -> S.entry (Ident (camel h)) (Str h)) named))

let api_key (scheme, (k : Model.api_key)) =
  let in_ =
    match k.in_ with Path -> "path" | Query -> "query" | Header -> "header"
  in
  S.entry (Ident scheme)
    (Object
       {
         layout = Inline;
         entries =
           [
             S.entry (Ident "in") (Str in_); S.entry (Ident "name") (Str k.name);
           ];
       })

let file (m : Model.t) =
  {
    Output.path;
    text =
      S.text
        {
          banner =
            Banner.lines ~from_:"protocol/specs/src/openapi.json and its paths"
              __FILE__;
          body =
            [
              S.const
                ~about:
                  [
                    Doc
                      "Each operation of the gateway, by its operationId: its \
                       method, its path (a `{name}` for each parameter, which \
                       the caller fills), whether it is asked with an \
                       `Idempotency-Key`, and the media types it sends and \
                       answers with.";
                  ]
                ~as_const:true "gatewayRoutes"
                (S.rows (List.map route m.routes));
              headers "gatewayRequestHeaders"
                "Each header the gateway's operations are asked with." m.asked;
              headers "gatewayResponseHeaders"
                "Each header the gateway's operations answer with." m.answered;
              headers "gatewayQueryParameters"
                "Each query parameter the gateway's operations take." m.queried;
              S.const
                ~about:
                  [
                    Doc
                      "Each credential the gateway takes as a key, by its \
                       security scheme: where it goes, and its name there.";
                  ]
                ~as_const:true "gatewayApiKeys"
                (S.rows (List.map api_key m.api_keys));
              S.const
                ~about:
                  [
                    Doc
                      "The media type a text a model is given is sent as, by \
                       which text it is: what the knowledge base keeps it as.";
                  ]
                ~as_const:true "givenTextFormats"
                (S.rows
                   (List.map
                      (fun (value, format) ->
                        S.entry (Quoted value) (Str format))
                      m.given_text_formats));
            ];
        };
  }
