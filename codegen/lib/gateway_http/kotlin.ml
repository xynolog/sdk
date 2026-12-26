(* The gateway's HTTP surface as the Kotlin SDK reads it
   (kotlin/sdk/src/generated/kotlin/xynolog/http/GatewayHttp.kt), all of it
   internal to the SDK: each operation as a GatewayRoute named for its
   operationId, with its method and path; the media types each sends and
   answers with, stated only where it has a body; each header it is asked
   with and each it answers with; each query parameter, a credential's by its
   security scheme; the members of each upload, an entry each, with the name
   each is sent under and whether every upload sends it, in the schema's
   order; a bus frame's members, by name; and the client secret form, its
   fixed members as they are and the others the account's. *)

module K = Kotlin_syntax

let package = "xynolog.http"
let route_name (r : Model.route) = Text.upper_snake r.operation_id

(* A header's name as its constant's, after the way it goes: [Retry-After],
   answered, is [RESPONSE_HEADER_RETRY_AFTER]. *)
let header_name way h =
  way ^ "_HEADER_"
  ^ String.uppercase_ascii (String.concat "_" (String.split_on_char '-' h))

let string = K.Type "String"
let doc text = Some (K.Doc text)

let constant ?about name value =
  K.property ?about ~visibility:K.Internal ~const:true
    ~value:(K.Same_line value) name

let route (r : Model.route) =
  K.property
    ~about:(K.Doc ("`" ^ r.operation_id ^ "`."))
    ~visibility:K.Internal
    ~value:
      (K.Same_line
         (K.named_call (K.Name "GatewayRoute")
            [
              ("method", K.Str r.method_);
              ("path", K.Str r.path);
              ("keyed", K.Bool r.keyed);
            ]))
    (route_name r)

let media (m : Model.t) =
  K.Packed
    (List.concat_map
       (fun (r : Model.route) ->
         List.filter_map Fun.id
           [
             Option.map
               (fun media -> constant (route_name r ^ "_SENDS") (K.Str media))
               r.sends;
             Option.map
               (fun media -> constant (route_name r ^ "_ANSWERS") (K.Str media))
               r.answers;
           ])
       m.routes)

let bound = K.Bound { visibility = K.Default; mutable_ = false }

let upload_fields (u : Model.upload) =
  K.class_
    ?about:
      (doc
         (Printf.sprintf "A member of a `%s`, in the schema's order." u.schema))
    ~visibility:K.Internal
    ~constructor:
      (K.constructor ~layout:K.Inline
         [
           K.param ~binding:bound "wire" string;
           K.param ~binding:bound "required" (K.Type "Boolean");
         ])
    ~entries:
      (List.map
         (fun (f : Model.upload_field) ->
           K.entry
             ~args:[ K.Str f.field; K.Bool f.required ]
             (Kotlin_sdk.Names.variant_of f.field))
         u.fields)
    K.Enum_class (u.schema ^ "Field")

let client_secret_form (m : Model.t) =
  let param name = String.uncapitalize_ascii (Text.pascal name) in
  let filled =
    List.filter_map
      (function Model.Filled name -> Some name | Fixed _ -> None)
      m.client_secret_form
  in
  K.function_
    ?about:
      (doc
         "The form a service account posts with a client secret, each member \
          by its name, in the schema's order.")
    ~visibility:K.Internal
    ~params:(List.map (fun name -> K.param (param name) string) filled)
    ~returns:(K.Generic ("List", [ K.Generic ("Pair", [ string; string ]) ]))
    "clientSecretForm"
    (K.Same_line
       (K.call (K.Name "listOf")
          (List.map
             (function
               | Model.Fixed { name; value; type_ } ->
                   K.Binary
                     ( K.Str name,
                       K.To,
                       K.Member
                         ( K.Member
                             (K.Name type_, Kotlin_sdk.Names.variant_of value),
                           "value" ) )
               | Filled name -> K.Binary (K.Str name, K.To, K.Name (param name)))
             m.client_secret_form)))

let given_text_format (m : Model.t) =
  K.function_
    ?about:
      (doc
         "The media type a text a model is given is sent as, by which text it \
          is: what the knowledge base keeps it as.")
    ~visibility:K.Internal
    ~params:[ K.param "madeAs" (K.Type Model.given_text_kind) ]
    ~returns:string "givenTextFormat"
    (K.Same_line
       (K.When
          {
            subject = Some (K.Name "madeAs");
            branches =
              List.map
                (fun (value, format) ->
                  {
                    K.conditions =
                      [
                        K.Equal
                          (K.Member
                             ( K.Name Model.given_text_kind,
                               Kotlin_sdk.Names.variant_of value ));
                      ];
                    result = K.Str format;
                  })
                m.given_text_formats;
          }))

let file (m : Model.t) =
  Kotlin_sdk.data_file
    ~banner:
      (Banner.lines ~from_:"protocol/specs/src/openapi.json and its paths"
         __FILE__)
    ~package ~name:"GatewayHttp"
    ~imports:
      (List.filter_map
         (function
           | Model.Fixed { type_; _ } -> Some ("xynolog.types." ^ type_)
           | Filled _ -> None)
         m.client_secret_form
      @ [ "xynolog.types." ^ Model.given_text_kind ])
    ([
       K.class_
         ?about:
           (doc
              "An operation of the gateway: its method, its path, a `{name}` \
               for each parameter, which the caller fills, and whether it is \
               asked with an `Idempotency-Key`.")
         ~visibility:K.Internal
         ~constructor:
           (K.constructor ~layout:K.Inline
              [
                K.param ~binding:bound "method" string;
                K.param ~binding:bound "path" string;
                K.param ~binding:bound "keyed" (K.Type "Boolean");
              ])
         K.Data_class "GatewayRoute";
     ]
    @ List.map route m.routes
    @ [
        media m;
        K.Packed
          (List.map
             (fun h -> constant (header_name "REQUEST" h) (K.Str h))
             m.asked
          @ List.map
              (fun h -> constant (header_name "RESPONSE" h) (K.Str h))
              m.answered);
        K.Packed
          (List.map
             (fun (called, name) ->
               constant ("QUERY_" ^ Text.upper_snake called) (K.Str name))
             (Model.query_parameters m));
      ]
    @ List.map upload_fields m.uploads
    @ [
        K.Packed
          (List.map
             (fun member ->
               constant ("BUS_FRAME_" ^ Text.upper_snake member) (K.Str member))
             m.bus_frame);
        client_secret_form m;
        given_text_format m;
      ])
