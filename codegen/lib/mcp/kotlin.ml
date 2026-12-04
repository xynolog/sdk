(* Kotlin: kotlin/sdk/src/generated/kotlin/xynolog/McpTools.kt, the data
   class xynolog.McpTool and the object xynolog.McpTools, whose TOOLS is
   every tool. *)

module K = Kotlin_syntax

let path = "kotlin/sdk/src/generated/kotlin/xynolog/McpTools.kt"

let text (t : Model.t) =
  let generated = K.annotation "Generated" in
  let doc about = K.Doc (String.capitalize_ascii about) in
  let string = K.Type "String" and boolean = K.Type "Boolean" in
  let field name type_ about =
    K.param ~about:(doc about)
      ~binding:(K.Bound { visibility = K.Public; mutable_ = false })
      name type_
  in
  let schema json = Schema_texts.Kotlin.literal (Yojson.Safe.to_string json) in
  let tool (tool : Model.tool) =
    K.named_call ~layout:K.Lines (K.Name "McpTool")
      [
        ("name", K.Str tool.name);
        ("title", K.Str tool.title);
        ("description", K.Str tool.description);
        ( "calls",
          K.call (K.Name "listOf") (List.map (fun c -> K.Str c) tool.calls) );
        ("readOnly", K.Bool tool.read_only);
        ("destructive", K.Bool tool.destructive);
        ("input", schema tool.input);
        ( "output",
          match tool.output with Some output -> schema output | None -> K.Null
        );
      ]
  in
  K.text
    {
      banner = Banner.lines ~from_:Model.from_ __FILE__;
      file_annotations = [];
      package = "xynolog";
      imports = [];
      decls =
        [
          K.class_ ~about:(doc Model.about_tool) ~annotations:[ generated ]
            ~visibility:K.Public
            ~constructor:
              (K.constructor
                 [
                   field "name" string Model.about_name;
                   field "title" string Model.about_title;
                   field "description" string Model.about_description;
                   field "calls"
                     (K.Generic ("List", [ string ]))
                     Model.about_calls;
                   field "readOnly" boolean Model.about_read_only;
                   field "destructive" boolean Model.about_destructive;
                   field "input" string Model.about_input;
                   field "output" (K.Nullable string) Model.about_output;
                 ])
            K.Data_class "McpTool";
          K.class_
            ~about:
              (K.Doc "The tools xynolog mcp serves, as tools/list gives them.")
            ~annotations:[ generated ] ~visibility:K.Public
            ~members:
              [
                K.property ~about:(doc Model.about_tools)
                  ~annotations:[ generated; K.annotation "JvmField" ]
                  ~visibility:K.Public
                  ~type_:(K.Generic ("List", [ K.Type "McpTool" ]))
                  ~value:
                    (K.Below
                       (K.call ~layout:K.Lines (K.Name "listOf")
                          (List.map tool t.tools)))
                  "TOOLS";
              ]
            K.Object "McpTools";
        ];
    }

let file t = { Output.path; text = text t }
