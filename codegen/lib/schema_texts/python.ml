(* Python: python/sdk/src/xynolog/schema_texts.py. A text by its [$id] is an
   entry of a read-only mapping, in the order the texts are derived. Each
   literal is printable ASCII, the rest escaped: ruff refuses a character a
   reader could take for another (RUF001), and Protocol's texts have some. *)

module P = Python_syntax

let path = "python/sdk/src/xynolog/schema_texts.py"

let names =
  [
    "ARCHIVIST_OPENAPI";
    "CONTROL_SCHEMAS";
    "GATEWAY_OPENAPI";
    "SERVICE_SCHEMAS";
    "STACK_KIND_SCHEMAS";
    "STACK_SCHEMAS";
  ]

let text (t : Model.t) =
  let doc about = Some (P.Wrapped (String.capitalize_ascii about)) in
  let str name about value =
    P.assign name ~annotation:(P.Name "Final") ~value:(P.Ascii value)
      ?doc:(doc about)
  in
  let mapping name about pairs =
    P.assign name
      ~annotation:
        (P.sub "Final"
           [
             P.item
               (P.sub "Mapping"
                  [ P.item (P.Name "str"); P.item (P.Name "str") ]);
           ])
      ~value:
        (P.call "MappingProxyType"
           [
             P.item
               (P.Dict
                  (P.items ~magic:true
                     (List.map
                        (fun (k, v) -> P.entry (P.Ascii k) (P.Ascii v))
                        pairs)));
           ])
      ?doc:(doc about)
  in
  P.text
    {
      header = Banner.python_lines ~from_:Model.from_ __FILE__;
      doc =
        Wrapped
          "The texts a service or the launcher validates against, each JSON as \
           Protocol states it.";
      imports =
        [
          [
            P.From ("collections.abc", [ "Mapping" ]);
            P.From ("types", [ "MappingProxyType" ]);
            P.From ("typing", [ "Final" ]);
          ];
        ];
      body =
        [
          P.assign "__all__"
            ~value:
              (P.List
                 (P.items ~magic:true
                    (List.map (fun n -> P.item (P.Str n)) names)));
          str "GATEWAY_OPENAPI" Model.about_gateway t.gateway_openapi;
          str "ARCHIVIST_OPENAPI" Model.about_archivist t.archivist_openapi;
          str "SERVICE_SCHEMAS" Model.about_services t.service_schemas;
          mapping "CONTROL_SCHEMAS" Model.about_control t.control_schemas;
          mapping "STACK_SCHEMAS" Model.about_stack t.stack_schemas;
          mapping "STACK_KIND_SCHEMAS" Model.about_stack_kinds t.stack_kinds;
        ];
    }

let file t = { Output.path; text = text t }
