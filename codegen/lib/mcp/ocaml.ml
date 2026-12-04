(* OCaml: ocaml/sdk/lib/mcp_tools.ml, the library's Mcp_tools: the record
   [tool], each field documented, and [tools]. *)

module O = Ocaml_syntax

let path = "ocaml/sdk/lib/mcp_tools.ml"

let file (t : Model.t) =
  let about s = String.capitalize_ascii s in
  let field name type_ doc =
    Ast_helper.Type.field ~attrs:[ O.doc (about doc) ] (O.named name) type_
  in
  let string = O.type_ "string" and bool = O.type_ "bool" in
  let tool (tool : Model.tool) =
    O.record
      [
        ("name", O.string tool.name);
        ("title", O.string tool.title);
        ("description", O.string tool.description);
        ("calls", O.list (List.map O.string tool.calls));
        ("read_only", O.bool tool.read_only);
        ("destructive", O.bool tool.destructive);
        ("input", O.string (Yojson.Safe.to_string tool.input));
        ( "output",
          match tool.output with
          | Some output -> O.some (O.string (Yojson.Safe.to_string output))
          | None -> O.none );
      ]
  in
  O.implementation ~path
    ~banner:(Banner.ocaml ~from_:Model.from_ __FILE__)
    [
      O.type_item
        (Ast_helper.Type.mk (O.named "tool")
           ~attrs:[ O.doc (about Model.about_tool) ]
           ~kind:
             (Parsetree.Ptype_record
                [
                  field "name" string Model.about_name;
                  field "title" string Model.about_title;
                  field "description" string Model.about_description;
                  field "calls"
                    (O.type_ "list" ~args:[ string ])
                    Model.about_calls;
                  field "read_only" bool Model.about_read_only;
                  field "destructive" bool Model.about_destructive;
                  field "input" string Model.about_input;
                  field "output"
                    (O.type_ "option" ~args:[ string ])
                    Model.about_output;
                ]));
      O.let_ "tools" ~about:(about Model.about_tools)
        ~type_:(O.type_ "list" ~args:[ O.type_ "tool" ])
        (O.list (List.map tool t.tools));
    ]
