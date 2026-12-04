(* C#: csharp/sdk/src/Xynolog/Generated/SchemaTexts.g.cs, the class
   Xynolog.SchemaTexts. A text by its [$id] is an entry of a read-only
   dictionary, in the order the texts are derived. *)

module C = Csharp_syntax

let path = "csharp/sdk/src/Xynolog/Generated/SchemaTexts.g.cs"

let text (t : Model.t) =
  let string_ = C.T "string" in
  let property name about type_ value =
    C.Documented
      ( String.capitalize_ascii about,
        C.Property
          {
            attributes = [];
            modifiers = [ Public; Static ];
            type_;
            name;
            accessors = [ Get ];
            value = Some value;
          } )
  in
  let str name about value = property name about string_ (C.Str value) in
  let dictionary name about pairs =
    property name about
      (C.Generic
         ( "global::System.Collections.Generic.IReadOnlyDictionary",
           [ string_; string_ ] ))
      (C.New
         {
           type_ =
             Some
               (C.Generic
                  ( "global::System.Collections.Generic.Dictionary",
                    [ string_; string_ ] ));
           args = Some [ Arg (Name "global::System.StringComparer.Ordinal") ];
           init =
             Some (Keyed (List.map (fun (k, v) -> (C.Str k, C.Str v)) pairs));
         })
  in
  C.text
    {
      header = Banner.lines ~from_:Model.from_ __FILE__;
      nullable = false;
      usings = [];
      namespace = "Xynolog";
      decls =
        [
          C.Type
            {
              attributes = [];
              modifiers = [ Public; Static ];
              kind = Class;
              name = "SchemaTexts";
              generics = [];
              params = None;
              base = None;
              body =
                Some
                  ( Spaced,
                    [
                      str "GatewayOpenApi" Model.about_gateway t.gateway_openapi;
                      str "ArchivistOpenApi" Model.about_archivist
                        t.archivist_openapi;
                      str "ServiceSchemas" Model.about_services
                        t.service_schemas;
                      dictionary "ControlSchemas" Model.about_control
                        t.control_schemas;
                      dictionary "StackSchemas" Model.about_stack
                        t.stack_schemas;
                      dictionary "StackKindSchemas" Model.about_stack_kinds
                        t.stack_kinds;
                    ] );
            };
        ];
    }

let file t = { Output.path; text = text t }
