(* The gateway's HTTP surface as the OCaml SDK reads it
   (ocaml/sdk/lib/gateway_http.ml): each operation as its method and path,
   named for its operationId in snake case, and [keyed], each that is asked
   with an [Idempotency-Key]; the media types each sends and
   answers with, in [Media], stated only where it has a body; each header it
   is asked with, in [Request_header], and each it answers with, in
   [Response_header]; each query parameter, in [Query_parameter], a
   credential's by its security scheme; the members of each upload, in a
   module named for its schema ([Resource_upload_field]),
   each by the name it is sent under and [all] in the schema's order; a bus frame's members, in
   [Bus_frame]; and the client secret form, its fixed members as they are
   and the others the account's. *)

module O = Ocaml_syntax

let path = "ocaml/sdk/lib/gateway_http.ml"
let operation_name = Text.snake
let route_name (r : Model.route) = operation_name r.operation_id
let header_name h = String.concat "_" (Model.words h)

let route (r : Model.route) =
  O.let_ (route_name r) (O.tuple [ O.string r.method_; O.string r.path ])

let media (m : Model.t) =
  O.module_ "Media"
    (List.concat_map
       (fun (r : Model.route) ->
         List.filter_map Fun.id
           [
             Option.map
               (fun media -> O.let_ (route_name r ^ "_sends") (O.string media))
               r.sends;
             Option.map
               (fun media ->
                 O.let_ (route_name r ^ "_answers") (O.string media))
               r.answers;
           ])
       m.routes)

let upload_fields (u : Model.upload) =
  let name (f : Model.upload_field) = Text.snake f.field in
  O.module_
    (String.capitalize_ascii (Text.snake (u.schema ^ "Field")))
    (List.map
       (fun (f : Model.upload_field) -> O.let_ (name f) (O.string f.field))
       u.fields
    @ [ O.let_ "all" (O.list (List.map (fun f -> O.ident (name f)) u.fields)) ]
    )

(* The word of the client secret form's fixed [member], as the generated
   record names its one value ([Records.stated_enum]):
   [Records.Client_secret_form.Grant_type.(to_string Grant_type)]. *)
let fixed_word ~member value =
  let stated_in =
    String.capitalize_ascii (Ocaml_sdk.Records.field_name member)
  in
  let module_ =
    "Records."
    ^ Ocaml_sdk.Enums.module_name (Definitions.stem Model.secret_form)
    ^ "." ^ stated_in
  in
  match
    Ocaml_sdk.Records.stated_enum stated_in [ Schema.String_literal value ] None
  with
  | Some { variants = [ (constructor, _, _) ]; _ } ->
      O.call (module_ ^ ".to_string")
        [ O.construct (module_ ^ "." ^ constructor) ]
  | _ ->
      Definitions.refuse "%s: the client secret form's %s is no one word" value
        member

let client_secret_form (m : Model.t) =
  let filled =
    List.filter_map
      (function Model.Filled name -> Some name | Fixed _ -> None)
      m.client_secret_form
  in
  O.let_ "client_secret_form"
    (O.fun_labeled
       (List.map
          (fun name -> (Asttypes.Labelled name, O.Pattern.var name))
          filled)
       (O.list
          (List.map
             (function
               | Model.Fixed { name; value; type_ = _ } ->
                   O.tuple [ O.string name; fixed_word ~member:name value ]
               | Filled name -> O.tuple [ O.string name; O.ident name ])
             m.client_secret_form)))

let given_text_format (m : Model.t) =
  let module_ = "Enums." ^ Ocaml_sdk.Enums.module_name Model.given_text_kind in
  O.let_ "given_text_format"
    ~about:
      "The media type a text a model is given is sent as, by which text it is: \
       what the knowledge base keeps it as."
    (O.function_
       (List.map
          (fun (value, format) ->
            O.case
              (O.Pattern.construct
                 (module_ ^ "." ^ Ocaml_sdk.Enums.constructor value))
              (O.string format))
          m.given_text_formats))

let file (m : Model.t) =
  O.implementation ~path
    ~banner:
      (Banner.ocaml ~from_:"protocol/specs/src/openapi.json and its paths"
         __FILE__)
    (List.map route m.routes
    @ [
        O.let_ "keyed"
          (O.list
             (List.filter_map
                (fun (r : Model.route) ->
                  if r.keyed then Some (O.ident (route_name r)) else None)
                m.routes));
        media m;
        O.module_ "Request_header"
          (List.map (fun h -> O.let_ (header_name h) (O.string h)) m.asked);
        O.module_ "Response_header"
          (List.map (fun h -> O.let_ (header_name h) (O.string h)) m.answered);
        O.module_ "Query_parameter"
          (List.map
             (fun (called, name) -> O.let_ (Text.snake called) (O.string name))
             (Model.query_parameters m));
      ]
    @ List.map upload_fields m.uploads
    @ [
        O.module_ "Bus_frame"
          (List.map
             (fun member -> O.let_ (Text.snake member) (O.string member))
             m.bus_frame);
        client_secret_form m;
        given_text_format m;
      ])

(* The Archivist's HTTP operations as the OCaml SDK states them
   (ocaml/sdk/lib/archivist_http.ml): each as its method and its path, whose
   [{name}]s the caller fills, named for its operationId in snake case; and
   how long a caller waits for the Archivist ([Archivist_routes.waits]), a
   value of whole seconds each, named for its limit in snake case. *)
let archivist (spec : Spec.t) =
  O.implementation ~path:"ocaml/sdk/lib/archivist_http.ml"
    ~banner:
      (Banner.ocaml
         ~from_:"protocol/specs/src/archivist/openapi.json and its paths"
         __FILE__)
    (List.map
       (fun { Archivist_routes.method_; path; operation } ->
         O.let_
           (operation_name operation.operation_id)
           (O.tuple [ O.string method_; O.string path ]))
       (Archivist_routes.all spec)
    @ List.map
        (fun (w : Archivist_routes.wait) ->
          O.let_ (Text.snake w.limit) (O.int w.seconds)
            ~about:("`" ^ w.limit ^ "`: " ^ w.about))
        (Archivist_routes.waits spec))
