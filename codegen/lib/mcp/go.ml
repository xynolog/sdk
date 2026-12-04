(* Go: go/mcptools/tools_gen.go, the package mcptools. A tool's output
   schema, where it has one, is a variable of its own, which the tool points
   to. *)

module G = Go_syntax

let path = "go/mcptools/tools_gen.go"

let output_name (tool : Model.tool) =
  String.uncapitalize_ascii (Text.pascal tool.name) ^ "Output"

let text (t : Model.t) =
  let q s = G.Quoted s in
  let field name type_ about =
    {
      G.doc = G.prose (name ^ ": " ^ about);
      names = [ name ];
      type_;
      tag = None;
    }
  in
  let string = G.Named "string" and bool = G.Named "bool" in
  let tool (tool : Model.tool) =
    G.item
      (G.lines
         [
           G.keyed "Name" (q tool.name);
           G.keyed "Title" (q tool.title);
           G.keyed "Description" (q tool.description);
           G.keyed "Calls"
             (G.inline ~of_:(G.Slice string)
                (List.map (fun c -> G.item (q c)) tool.calls));
           G.keyed "ReadOnly" (G.Name (string_of_bool tool.read_only));
           G.keyed "Destructive" (G.Name (string_of_bool tool.destructive));
           G.keyed "Input" (q (Yojson.Safe.to_string tool.input));
           G.keyed "Output"
             (match tool.output with
             | Some _ -> G.Unary (G.Address, G.Name (output_name tool))
             | None -> G.Name "nil");
         ])
  in
  G.text
    {
      header =
        G.verbatim
          ("Code generated from " ^ Model.from_
         ^ " — DO NOT EDIT.\n\nRegenerate: make generate ("
         ^ Banner.writer __FILE__ ^ ")");
      package = "mcptools";
      imports = [];
      decls =
        [
          G.Type
            {
              doc = G.prose ("Tool: " ^ Model.about_tool);
              name = "Tool";
              params = [];
              def =
                G.Struct
                  {
                    spacing = Spaced;
                    fields =
                      [
                        field "Name" string Model.about_name;
                        field "Title" string Model.about_title;
                        field "Description" string Model.about_description;
                        field "Calls" (G.Slice string) Model.about_calls;
                        field "ReadOnly" bool Model.about_read_only;
                        field "Destructive" bool Model.about_destructive;
                        field "Input" string Model.about_input;
                        field "Output" (G.Pointer string) Model.about_output;
                      ];
                  };
            };
          G.Var
            (G.spec
               ~doc:(G.prose ("Tools: " ^ Model.about_tools))
               "Tools"
               (G.lines ~of_:(G.Slice (G.Named "Tool")) ~spacing:Spaced
                  (List.map tool t.tools)));
          G.Vars
            {
              doc = [];
              spacing = Packed;
              specs =
                List.filter_map
                  (fun (tool : Model.tool) ->
                    Option.map
                      (fun output ->
                        G.spec (output_name tool)
                          (q (Yojson.Safe.to_string output)))
                      tool.output)
                  t.tools;
            };
        ];
    }

let file t = { Output.path; text = text t }
