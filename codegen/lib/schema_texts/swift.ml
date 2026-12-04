(* Swift: swift/sdk/Sources/Xynolog/Generated/SchemaTexts.swift, the caseless
   enum SchemaTexts. A text by its [$id] is an entry of a dictionary, written
   in the order the texts are derived. *)

module S = Swift_syntax

let path = "swift/sdk/Sources/Xynolog/Generated/SchemaTexts.swift"

let text (t : Model.t) =
  let constant name about type_ value =
    {
      S.doc =
        Text.wrapped ~lead:"  /// " ~width:100 (String.capitalize_ascii about);
      modifiers = [ "public"; "static" ];
      body =
        S.Property { var = false; name; type_ = Some type_; value = Some value };
    }
  in
  let string = S.Named "String" in
  let str name about value = constant name about string (S.String value) in
  let dictionary name about pairs =
    constant name about
      (S.Dictionary_of (string, string))
      (S.Dictionary
         (S.Lines, List.map (fun (k, v) -> (S.String k, S.String v)) pairs))
  in
  S.print
    {
      banner = Banner.lines ~from_:Model.from_ __FILE__;
      imports = [ { S.module_ = "Foundation"; testable = false } ];
      decls =
        [
          ( S.Blank,
            {
              S.doc =
                Text.wrapped ~lead:"/// " ~width:100
                  "The texts a service or the launcher validates against, each \
                   JSON as Protocol states it.";
              modifiers = [ "public" ];
              body =
                S.Enum
                  {
                    name = "SchemaTexts";
                    generics = [];
                    inherits = [];
                    layout = S.Lines;
                    members =
                      [
                        str "gatewayOpenAPI" Model.about_gateway
                          t.gateway_openapi;
                        str "archivistOpenAPI" Model.about_archivist
                          t.archivist_openapi;
                        str "serviceSchemas" Model.about_services
                          t.service_schemas;
                        dictionary "controlSchemas" Model.about_control
                          t.control_schemas;
                        dictionary "stackSchemas" Model.about_stack
                          t.stack_schemas;
                        dictionary "stackKindSchemas" Model.about_stack_kinds
                          t.stack_kinds;
                      ];
                  };
            } );
        ];
    }

let file t = { Output.path; text = text t }
