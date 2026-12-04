(* C#: csharp/sdk/src/Xynolog/Generated/McpTools.g.cs, the record
   Xynolog.McpTool and the class Xynolog.McpTools, whose Tools is every
   tool. *)

module C = Csharp_syntax

let path = "csharp/sdk/src/Xynolog/Generated/McpTools.g.cs"

let text (t : Model.t) =
  let string_ = C.T "string" and bool_ = C.T "bool" in
  let list_of type_ =
    C.Generic ("global::System.Collections.Generic.IReadOnlyList", [ type_ ])
  in
  let field name type_ about =
    C.Documented
      ( String.capitalize_ascii about,
        C.Property
          {
            attributes = [];
            modifiers = [ Public; Required ];
            type_;
            name;
            accessors = [ Get; Init ];
            value = None;
          } )
  in
  let schema json = C.Str (Yojson.Safe.to_string json) in
  let tool (tool : Model.tool) =
    C.New
      {
        type_ = Some (C.T "McpTool");
        args = None;
        init =
          Some
            (Members
               [
                 ("Name", C.Str tool.name);
                 ("Title", C.Str tool.title);
                 ("Description", C.Str tool.description);
                 ("Calls", C.Collection (List.map (fun c -> C.Str c) tool.calls));
                 ("ReadOnly", C.Bool tool.read_only);
                 ("Destructive", C.Bool tool.destructive);
                 ("Input", schema tool.input);
                 ( "Output",
                   match tool.output with
                   | Some output -> schema output
                   | None -> C.Null );
               ]);
      }
  in
  C.text
    {
      header = Banner.lines ~from_:Model.from_ __FILE__;
      nullable = true;
      usings = [];
      namespace = "Xynolog";
      decls =
        [
          C.Type
            {
              attributes = [];
              modifiers = [ Public; Sealed ];
              kind = Record;
              name = "McpTool";
              generics = [];
              params = None;
              base = None;
              body =
                Some
                  ( Packed,
                    [
                      field "Name" string_ Model.about_name;
                      field "Title" string_ Model.about_title;
                      field "Description" string_ Model.about_description;
                      field "Calls" (list_of string_) Model.about_calls;
                      field "ReadOnly" bool_ Model.about_read_only;
                      field "Destructive" bool_ Model.about_destructive;
                      field "Input" string_ Model.about_input;
                      field "Output" (C.Nullable string_) Model.about_output;
                    ] );
            };
          C.Type
            {
              attributes = [];
              modifiers = [ Public; Static ];
              kind = Class;
              name = "McpTools";
              generics = [];
              params = None;
              base = None;
              body =
                Some
                  ( Packed,
                    [
                      C.Documented
                        ( String.capitalize_ascii Model.about_tools,
                          C.Property
                            {
                              attributes = [];
                              modifiers = [ Public; Static ];
                              type_ = list_of (C.T "McpTool");
                              name = "Tools";
                              accessors = [ Get ];
                              value =
                                Some (C.Collection (List.map tool t.tools));
                            } );
                    ] );
            };
        ];
    }

let file t = { Output.path; text = text t }
