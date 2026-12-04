(* Rust: rust/sdk/src/generated/mcp_tools.rs, which rust/sdk/src/mcp_tools.rs
   includes. *)

module R = Rust_syntax

let path = "rust/sdk/src/generated/mcp_tools.rs"

let text (t : Model.t) =
  let about s = String.capitalize_ascii s in
  let field name ty doc =
    { R.doc = [ about doc ]; attrs = []; vis = Pub; name; ty }
  in
  let strs = R.Ref (Some "'static", R.Slice R.static_str) in
  let tool (tool : Model.tool) =
    R.Struct
      ( [ "Tool" ],
        [
          ("name", R.Str tool.name);
          ("title", R.Str tool.title);
          ("description", R.Str tool.description);
          ("calls", R.Ref_of (R.Array (List.map (fun c -> R.Str c) tool.calls)));
          ("read_only", R.Bool tool.read_only);
          ("destructive", R.Bool tool.destructive);
          ("input", R.Str (Yojson.Safe.to_string tool.input));
          ( "output",
            match tool.output with
            | Some output ->
                R.Call
                  (R.Path [ "Some" ], [ R.Str (Yojson.Safe.to_string output) ])
            | None -> R.Path [ "None" ] );
        ],
        None )
  in
  R.text
    ~header:(Banner.lines ~from_:Model.from_ __FILE__)
    [
      R.Struct_def
        {
          doc = [ about Model.about_tool ];
          attrs =
            [
              R.List
                ( [ "derive" ],
                  List.map
                    (fun n -> R.Word [ n ])
                    [ "Debug"; "Clone"; "Copy"; "PartialEq"; "Eq" ] );
            ];
          vis = Pub;
          name = "Tool";
          generics = [];
          body =
            R.Fields
              [
                field "name" R.static_str Model.about_name;
                field "title" R.static_str Model.about_title;
                field "description" R.static_str Model.about_description;
                field "calls" strs Model.about_calls;
                field "read_only" (R.named "bool") Model.about_read_only;
                field "destructive" (R.named "bool") Model.about_destructive;
                field "input" R.static_str Model.about_input;
                field "output"
                  (R.Named ([ "Option" ], [ R.static_str ]))
                  Model.about_output;
              ];
        };
      R.Blank;
      R.Const
        {
          doc = [ about Model.about_tools ];
          attrs = [];
          vis = Pub;
          name = "TOOLS";
          ty = R.Ref (None, R.Slice (R.named "Tool"));
          value = R.Ref_of (R.Array (List.map tool t.tools));
        };
    ]

let file t = { Output.path; text = text t }
