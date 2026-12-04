(* TypeScript: typescript/core/src/mcp-tools.ts, which index.ts exports. The
   names are [McpTool] and [MCP_TOOLS], since index.ts exports every name at
   the package's root. A tool with no output schema leaves [output] out. *)

module T = Typescript_syntax

let path = "typescript/core/src/mcp-tools.ts"

let file (t : Model.t) =
  let about s = [ T.Doc_prose [ Text.Words (String.capitalize_ascii s) ] ] in
  let field ?(optional = false) name type_ doc =
    T.member ~about:(about doc) ~readonly:true ~optional (Ident name) type_
  in
  let string = T.T_name "string" and boolean = T.T_name "boolean" in
  let tool (tool : Model.tool) =
    T.rows
      ([
         T.entry (Ident "name") (T.Str tool.name);
         T.entry (Ident "title") (T.Str tool.title);
         T.entry (Ident "description") (T.Str tool.description);
         T.entry (Ident "calls") (T.strings tool.calls);
         T.entry (Ident "readOnly") (T.Bool tool.read_only);
         T.entry (Ident "destructive") (T.Bool tool.destructive);
         T.entry (Ident "input") (T.Str (Yojson.Safe.to_string tool.input));
       ]
      @
      match tool.output with
      | Some output ->
          [ T.entry (Ident "output") (T.Str (Yojson.Safe.to_string output)) ]
      | None -> [])
  in
  {
    Output.path;
    text =
      T.text
        {
          banner = Banner.lines ~from_:Model.from_ __FILE__;
          body =
            [
              T.Interface
                {
                  about = about Model.about_tool;
                  export = true;
                  name = "McpTool";
                  members =
                    [
                      field "name" string Model.about_name;
                      field "title" string Model.about_title;
                      field "description" string Model.about_description;
                      field "calls" (T.T_readonly (T.T_array string))
                        Model.about_calls;
                      field "readOnly" boolean Model.about_read_only;
                      field "destructive" boolean Model.about_destructive;
                      field "input" string Model.about_input;
                      field ~optional:true "output" string Model.about_output;
                    ];
                };
              T.const "MCP_TOOLS" ~about:(about Model.about_tools)
                ~annotation:(T.T_readonly (T.T_array (T.T_name "McpTool")))
                (T.array (List.map tool t.tools));
            ];
        };
  }
