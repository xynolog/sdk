(* Python: python/sdk/src/xynolog/mcp_tools.py. Each literal is printable
   ASCII, the rest escaped, as schema_texts.py's are (RUF001). *)

module P = Python_syntax

let path = "python/sdk/src/xynolog/mcp_tools.py"

let text (t : Model.t) =
  let doc about = P.Wrapped (String.capitalize_ascii about) in
  let field name type_ about =
    P.assign name ~annotation:type_ ~doc:(doc about)
  in
  let str = P.Name "str" in
  let tool (tool : Model.tool) =
    P.item
      (P.call "Tool" ~magic:true
         [
           P.keyword "name" (P.Ascii tool.name);
           P.keyword "title" (P.Ascii tool.title);
           P.keyword "description" (P.Ascii tool.description);
           P.keyword "calls"
             (P.tuple (List.map (fun c -> P.item (P.Ascii c)) tool.calls));
           P.keyword "read_only"
             (P.Name (if tool.read_only then "True" else "False"));
           P.keyword "destructive"
             (P.Name (if tool.destructive then "True" else "False"));
           P.keyword "input" (P.Ascii (Yojson.Safe.to_string tool.input));
           P.keyword "output"
             (match tool.output with
             | Some output -> P.Ascii (Yojson.Safe.to_string output)
             | None -> P.Name "None");
         ])
  in
  let tools_type =
    P.sub "tuple" [ P.item (P.Name "Tool"); P.item P.Ellipsis ]
  in
  P.text
    {
      header = Banner.python_lines ~from_:Model.from_ __FILE__;
      doc = Wrapped "The tools xynolog mcp serves, as tools/list gives them.";
      imports =
        [
          [
            P.From ("dataclasses", [ "dataclass" ]);
            P.From ("typing", [ "Final"; "final" ]);
          ];
        ];
      body =
        [
          P.assign "__all__"
            ~value:
              (P.List
                 (P.items ~magic:true
                    [ P.item (P.Str "TOOLS"); P.item (P.Str "Tool") ]));
          P.frozen_dataclass "Tool" ~doc:(doc Model.about_tool)
            [
              field "name" str Model.about_name;
              field "title" str Model.about_title;
              field "description" str Model.about_description;
              field "calls"
                (P.sub "tuple" [ P.item str; P.item P.Ellipsis ])
                Model.about_calls;
              field "read_only" (P.Name "bool") Model.about_read_only;
              field "destructive" (P.Name "bool") Model.about_destructive;
              field "input" str Model.about_input;
              field "output"
                (P.Binary (str, P.Or, P.Name "None"))
                Model.about_output;
            ];
          P.assign "TOOLS"
            ~annotation:(P.sub "Final" [ P.item tools_type ])
            ~value:(P.Tuple (P.items ~magic:true (List.map tool t.tools)))
            ~doc:(doc Model.about_tools);
        ];
    }

let file t = { Output.path; text = text t }
