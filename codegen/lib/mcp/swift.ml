(* Swift: swift/sdk/Sources/Xynolog/Generated/McpTools.swift, the struct
   McpTool. Protocol's table type is McpTools in the same module, so the list
   is McpTool.tools. *)

module S = Swift_syntax

let path = "swift/sdk/Sources/Xynolog/Generated/McpTools.swift"

let text (t : Model.t) =
  let doc lead about =
    Text.wrapped ~lead ~width:100 (String.capitalize_ascii about)
  in
  let property name type_ about =
    {
      S.doc = doc "  /// " about;
      modifiers = [ "public" ];
      body = S.Property { var = false; name; type_ = Some type_; value = None };
    }
  in
  let string = S.Named "String" in
  let arg label value = { S.label = Some label; value } in
  let tool (tool : Model.tool) =
    S.Call
      ( S.Name "McpTool",
        [
          arg "name" (S.String tool.name);
          arg "title" (S.String tool.title);
          arg "description" (S.String tool.description);
          arg "calls"
            (S.Array (S.Inline, List.map (fun c -> S.String c) tool.calls));
          arg "readOnly" (S.Bool tool.read_only);
          arg "destructive" (S.Bool tool.destructive);
          arg "input" (S.String (Yojson.Safe.to_string tool.input));
          arg "output"
            (match tool.output with
            | Some output -> S.String (Yojson.Safe.to_string output)
            | None -> S.Nil);
        ] )
  in
  S.print
    {
      banner = Banner.lines ~from_:Model.from_ __FILE__;
      imports = [ { S.module_ = "Foundation"; testable = false } ];
      decls =
        [
          ( S.Blank,
            {
              S.doc = doc "/// " Model.about_tool;
              modifiers = [ "public" ];
              body =
                S.Struct
                  {
                    name = "McpTool";
                    generics = [];
                    inherits = [ S.Named "Sendable"; S.Named "Equatable" ];
                    layout = S.Lines;
                    members =
                      [
                        property "name" string Model.about_name;
                        property "title" string Model.about_title;
                        property "description" string Model.about_description;
                        property "calls" (S.Array_of string) Model.about_calls;
                        property "readOnly" (S.Named "Bool")
                          Model.about_read_only;
                        property "destructive" (S.Named "Bool")
                          Model.about_destructive;
                        property "input" string Model.about_input;
                        property "output" (S.Optional string) Model.about_output;
                        {
                          S.doc = doc "  /// " Model.about_tools;
                          modifiers = [ "public"; "static" ];
                          body =
                            S.Property
                              {
                                var = false;
                                name = "tools";
                                type_ = Some (S.Array_of (S.Named "McpTool"));
                                value =
                                  Some
                                    (S.Array (S.Lines, List.map tool t.tools));
                              };
                        };
                      ];
                  };
            } );
        ];
    }

let file t = { Output.path; text = text t }
