(* The gateway's HTTP surface as the Python SDK reads it
   (python/sdk/src/xynolog/http/gateway_http.py): each operation as a
   GatewayRoute named for its operationId, with its method and path, and the
   media types it sends and answers with as constants of their own, stated
   only where it has a body; each header it is asked with and each it
   answers with as a constant, and each query parameter, a credential's by
   its security scheme; a bus frame's members, each a constant of its name;
   and the client secret form, its fixed members as they are and the others
   the account's. An upload's members are its schema's own, in
   xynolog.types. *)

module P = Python_syntax

let path = "python/sdk/src/xynolog/http/gateway_http.py"
let route_name (r : Model.route) = Text.upper_snake r.operation_id

(* A header's name as its constant's, after the way it goes: [Retry-After],
   answered, is [RESPONSE_HEADER_RETRY_AFTER]. *)
let header_name way h =
  way ^ "_HEADER_"
  ^ String.uppercase_ascii (String.concat "_" (String.split_on_char '-' h))

let headers (m : Model.t) =
  List.map (fun h -> ("REQUEST", h)) m.asked
  @ List.map (fun h -> ("RESPONSE", h)) m.answered

let query_name called = "QUERY_" ^ Text.upper_snake called
let bus_frame_name member = "BUS_FRAME_" ^ Text.upper_snake member
let final = P.Name "Final"

let constant ?about name value =
  P.assign ?about ~annotation:final ~value:(P.Str value) name

let route (r : Model.route) =
  P.assign
    ~about:[ Line ("`" ^ r.operation_id ^ "`.") ]
    ~annotation:final
    ~value:
      (P.call "GatewayRoute"
         [
           P.keyword "method" (P.Str r.method_);
           P.keyword "path" (P.Str r.path);
           P.keyword "keyed" (P.Name (if r.keyed then "True" else "False"));
         ])
    (route_name r)

let media (r : Model.route) =
  List.filter_map Fun.id
    [
      Option.map (constant (route_name r ^ "_SENDS")) r.sends;
      Option.map (constant (route_name r ^ "_ANSWERS")) r.answers;
    ]

let client_secret_form (m : Model.t) =
  let filled =
    List.filter_map
      (function Model.Filled name -> Some name | Fixed _ -> None)
      m.client_secret_form
  in
  P.Def
    {
      is_async = false;
      name = "client_secret_form";
      self = false;
      keyword_only = [];
      params =
        List.map
          (fun param -> { P.param; type_ = P.Name "str"; default = None })
          filled;
      returns =
        P.sub "list"
          [
            P.item
              (P.sub "tuple" [ P.item (P.Name "str"); P.item (P.Name "str") ]);
          ];
      doc =
        Some
          (As_is
             "The form a service account posts with a client secret, each \
              member by its name, in the schema's order.");
      body =
        (* Each fixed member's word, held to its generated type. *)
        List.filter_map
          (function
            | Model.Fixed { name; value; type_ } ->
                Some
                  (P.Assign
                     {
                       about = [];
                       target = name;
                       annotation = Some (P.Name type_);
                       value = Some (P.Str value);
                       doc = None;
                     })
            | Filled _ -> None)
          m.client_secret_form
        @ [
            P.Return
              (P.List
                 (P.items ~magic:true
                    (List.map
                       (function
                         | Model.Fixed { name; _ } ->
                             P.item
                               (P.tuple
                                  [ P.item (P.Str name); P.item (P.Name name) ])
                         | Filled name ->
                             P.item
                               (P.tuple
                                  [ P.item (P.Str name); P.item (P.Name name) ]))
                       m.client_secret_form)));
          ];
    }

let given_text_formats (m : Model.t) =
  P.assign "GIVEN_TEXT_FORMATS"
    ~annotation:
      (P.sub "Final"
         [
           P.item
             (P.sub "Mapping"
                [ P.item (P.Name Model.given_text_kind); P.item (P.Name "str") ]);
         ])
    ~value:
      (P.call "MappingProxyType"
         [
           P.item
             (P.Dict
                (P.items ~magic:true
                   (List.map
                      (fun (value, format) ->
                        P.entry (P.Str value) (P.Str format))
                      m.given_text_formats)));
         ])
    ~doc:
      (P.As_is
         "The media type a text a model is given is sent as, by which text it \
          is: what the\n\
          knowledge base keeps it as.")

let file (m : Model.t) =
  let routes = List.map route_name m.routes in
  let media_names =
    List.concat_map
      (fun (r : Model.route) ->
        List.map
          (fun suffix -> route_name r ^ suffix)
          ((if Option.is_some r.sends then [ "_SENDS" ] else [])
          @ if Option.is_some r.answers then [ "_ANSWERS" ] else []))
      m.routes
  in
  let exported =
    List.sort compare
      (("GIVEN_TEXT_FORMATS" :: "GatewayRoute" :: "client_secret_form" :: routes)
      @ media_names
      @ List.map (fun (way, h) -> header_name way h) (headers m)
      @ List.map
          (fun (called, _) -> query_name called)
          (Model.query_parameters m)
      @ List.map bus_frame_name m.bus_frame)
  in
  {
    Output.path;
    text =
      P.text
        {
          header =
            Banner.python_lines
              ~from_:"protocol/specs/src/openapi.json and its paths" __FILE__;
          doc =
            As_is
              "The gateway's HTTP surface: its operations, the media types \
               each sends and\n\
               answers with, the headers they name, their query parameters, a \
               bus frame's\n\
               members, and the client secret form.\n";
          imports =
            [
              [
                P.From ("collections.abc", [ "Mapping" ]);
                P.From ("dataclasses", [ "dataclass" ]);
                P.From ("types", [ "MappingProxyType" ]);
                P.From ("typing", [ "Final"; "final" ]);
              ];
              [
                P.From
                  ( "xynolog.types",
                    List.filter_map
                      (function
                        | Model.Fixed { type_; _ } -> Some type_
                        | Filled _ -> None)
                      m.client_secret_form
                    @ [ Model.given_text_kind ] );
              ];
            ];
          body =
            [
              P.assign "__all__"
                ~value:
                  (P.List
                     (P.items ~magic:true
                        (List.map (fun n -> P.item (P.Str n)) exported)));
              P.frozen_dataclass "GatewayRoute"
                ~doc:
                  (P.As_is
                     "An operation of the gateway: its method, its path, a \
                      `{name}` for each\n\
                      parameter, which the caller fills, and whether it is \
                      asked with an\n\
                      `Idempotency-Key`.")
                [
                  P.field "method" (P.Name "str");
                  P.field "path" (P.Name "str");
                  P.field "keyed" (P.Name "bool");
                ];
            ]
            @ List.map route m.routes
            @ [ P.Adjacent (List.concat_map media m.routes) ]
            @ [
                P.Adjacent
                  (List.map
                     (fun (way, h) -> constant (header_name way h) h)
                     (headers m));
                P.Adjacent
                  (List.map
                     (fun (called, name) -> constant (query_name called) name)
                     (Model.query_parameters m));
                P.Adjacent
                  (List.map
                     (fun member -> constant (bus_frame_name member) member)
                     m.bus_frame);
                client_secret_form m;
                given_text_formats m;
              ];
        };
  }
