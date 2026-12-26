(* The gateway's HTTP surface as the Swift SDK reads it
   (swift/sdk/Sources/Xynolog/Generated/GatewayHTTP.swift): each operation as
   a GatewayRoute named for its operationId, with its method and path; the
   media types each sends and answers with, stated only where it has a body;
   each header it is asked with and each it answers with; each query
   parameter, a credential's by its security scheme; the members of each
   upload, by the name each is sent under; and the client secret form, its fixed
   members as they are and the others the account's. And the Archivist's
   operations as ArchivistRoutes, beside which is how long a caller waits for
   the Archivist ([Archivist_routes.waits]), a constant of whole seconds
   each. *)

module S = Swift_syntax

let path = "swift/sdk/Sources/Xynolog/Generated/GatewayHTTP.swift"
let decl ?(doc = []) modifiers body = { S.doc; modifiers; body }
let docs text = Text.wrapped ~lead:"/// " ~width:100 text
let member_docs text = Text.wrapped ~lead:"  /// " ~width:100 text
let uncapitalized = String.uncapitalize_ascii
let operation_name operation_id = uncapitalized (Text.pascal operation_id)
let route_name (r : Model.route) = operation_name r.operation_id

let header_name h =
  uncapitalized
    (String.concat "" (List.map String.capitalize_ascii (Model.words h)))

let constant ?(doc = []) name value =
  decl ~doc [ "public"; "static" ]
    (S.Property { var = false; name; type_ = None; value = Some value })

let property name type_ =
  decl [ "public" ]
    (S.Property
       { var = false; name; type_ = Some (S.Named type_); value = None })

let route ~type_ ~operation_id ~method_ ~path beside =
  constant
    ~doc:(member_docs ("`" ^ operation_id ^ "`."))
    (operation_name operation_id)
    (S.Call
       ( S.Name type_,
         { label = Some "method"; value = S.String method_ }
         :: { label = Some "path"; value = S.String path }
         :: beside ))

(* The operations [of_] answers, a constant each of the type [name]: its
   method, its path, and each of [members], what else it states, by its type.
   *)
let route_table ?(beside = []) ?(members = []) ~name ~of_ ~doc routes =
  decl
    ~doc:(docs ("An operation of " ^ of_ ^ ": " ^ doc))
    [ "public" ]
    (S.Struct
       {
         name;
         generics = [];
         inherits = [ S.Named "Sendable" ];
         layout = S.Lines;
         members =
           property "method" "String" :: property "path" "String"
           :: List.map (fun (name, type_) -> property name type_) members
           @ List.map
               (fun (operation_id, method_, path, stated) ->
                 route ~type_:name ~operation_id ~method_ ~path stated)
               routes
           @ beside;
       })

let routes (m : Model.t) =
  route_table ~name:"GatewayRoute" ~of_:"the gateway"
    ~doc:
      "its method, its path, a `{name}` for each parameter, which the caller \
       fills, and whether it is asked with an `Idempotency-Key`."
    ~members:[ ("keyed", "Bool") ]
    (List.map
       (fun (r : Model.route) ->
         ( r.operation_id,
           r.method_,
           r.path,
           [ { S.label = Some "keyed"; value = S.Bool r.keyed } ] ))
       m.routes)

(* The archivist's operations (archivist/openapi.json), by their
   operationIds, each path's parameters left for the caller to fill, and its
   waits. *)
let archivist_routes (spec : Spec.t) =
  route_table ~name:"ArchivistRoute" ~of_:"the archivist"
    ~doc:
      "its method, and its path, a `{name}` for each parameter, which the \
       caller fills."
    ~beside:
      (List.map
         (fun (w : Archivist_routes.wait) ->
           constant
             ~doc:(member_docs ("`" ^ w.limit ^ "`: " ^ w.about))
             (uncapitalized (Text.pascal w.limit))
             (S.Int w.seconds))
         (Archivist_routes.waits spec))
    (List.map
       (fun { Archivist_routes.method_; path; operation } ->
         (operation.operation_id, method_, path, []))
       (Archivist_routes.all spec))

let namespace ~doc name members =
  decl ~doc:(docs doc) [ "public" ]
    (S.Enum { name; generics = []; inherits = []; layout = S.Lines; members })

let media (m : Model.t) =
  namespace
    ~doc:
      "The media type each operation sends and answers with, where it has a \
       body."
    "GatewayMedia"
    (List.concat_map
       (fun (r : Model.route) ->
         List.filter_map Fun.id
           [
             Option.map
               (fun media -> constant (route_name r ^ "Sends") (S.String media))
               r.sends;
             Option.map
               (fun media ->
                 constant (route_name r ^ "Answers") (S.String media))
               r.answers;
           ])
       m.routes)

let headers name ~doc named =
  namespace ~doc name
    (List.map (fun h -> constant (header_name h) (S.String h)) named)

let upload_fields (u : Model.upload) =
  decl
    ~doc:
      (docs
         (Printf.sprintf "A member of a `%s`, by the name it is sent under."
            u.schema))
    [ "public" ]
    (S.Enum
       {
         name = u.schema ^ "Field";
         generics = [];
         inherits =
           [ S.Named "String"; S.Named "Sendable"; S.Named "CaseIterable" ];
         layout = S.Lines;
         members =
           List.map
             (fun (f : Model.upload_field) ->
               let name = Swift_sdk.Models.enum_case f.field in
               decl []
                 (S.Case
                    {
                      name;
                      value =
                        (if name = f.field then S.Bare
                         else S.Raw (S.String f.field));
                    }))
             u.fields;
       })

(* A form member's name as a Swift parameter's: [client_id] is [clientId]. *)
let param name = uncapitalized (Text.pascal name)

let client_secret_form (m : Model.t) =
  let filled =
    List.filter_map
      (function Model.Filled name -> Some name | Fixed _ -> None)
      m.client_secret_form
  in
  decl
    ~doc:
      (docs
         "The form a service account posts with a client secret, each member \
          by its name, in the schema's order.")
    [ "public" ]
    (S.Func
       {
         name = "clientSecretForm";
         generics = [];
         params =
           List.map
             (fun name ->
               {
                 S.label = None;
                 name = param name;
                 type_ = S.Named "String";
                 default = None;
               })
             filled;
         async = false;
         throws = false;
         result =
           Some (S.Array_of (S.Tuple_of [ S.Named "String"; S.Named "String" ]));
         body =
           {
             layout = S.Lines;
             stmts =
               [
                 S.Return
                   (Some
                      (S.Array
                         ( S.Inline,
                           List.map
                             (function
                               | Model.Fixed { name; value; type_ } ->
                                   S.Tuple
                                     [
                                       S.String name;
                                       S.Member
                                         ( S.Member
                                             ( S.Name type_,
                                               Swift_sdk.Models.enum_case value
                                             ),
                                           "rawValue" );
                                     ]
                               | Filled name ->
                                   S.Tuple
                                     [ S.String name; S.Name (param name) ])
                             m.client_secret_form )));
               ];
           };
       })

let given_text_format (m : Model.t) =
  decl
    ~doc:
      (docs
         "The media type a text a model is given is sent as, by which text it \
          is: what the knowledge base keeps it as.")
    []
    (S.Func
       {
         name = "givenTextFormat";
         generics = [];
         params =
           [
             {
               S.label = Some "of";
               name = "madeAs";
               type_ = S.Named Model.given_text_kind;
               default = None;
             };
           ];
         async = false;
         throws = false;
         result = Some (S.Named "String");
         body =
           {
             layout = S.Lines;
             stmts =
               [
                 S.Switch
                   {
                     subject = S.Name "madeAs";
                     layout = S.Lines;
                     cases =
                       List.map
                         (fun (value, format) ->
                           {
                             S.patterns =
                               [
                                 S.Implicit_member
                                   (Swift_sdk.Models.enum_case value);
                               ];
                             body = [ S.Return (Some (S.String format)) ];
                           })
                         m.given_text_formats;
                   };
               ];
           };
       })

let file (spec : Spec.t) (m : Model.t) =
  {
    Output.path;
    text =
      S.print
        {
          S.banner =
            Banner.lines ~from_:"protocol/specs/src/openapi.json and its paths"
              __FILE__;
          imports = [ { S.module_ = "Foundation"; testable = false } ];
          decls =
            List.map
              (fun d -> (S.Blank, d))
              ([
                 routes m;
                 archivist_routes spec;
                 media m;
                 headers "GatewayRequestHeader"
                   ~doc:"Each header the gateway's operations are asked with."
                   m.asked;
                 headers "GatewayResponseHeader"
                   ~doc:"Each header the gateway's operations answer with."
                   m.answered;
                 namespace "GatewayQueryParameter"
                   ~doc:
                     "Each query parameter the gateway's operations take, a \
                      credential's by its security scheme."
                   (List.map
                      (fun (called, name) ->
                        constant
                          (uncapitalized (Text.pascal called))
                          (S.String name))
                      (Model.query_parameters m));
               ]
              @ List.map upload_fields m.uploads
              @ [ client_secret_form m; given_text_format m ]);
        };
  }
