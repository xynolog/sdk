(* Haskell: haskell/sdk/generated/Xynolog/McpTools.hs, the module
   Xynolog.McpTools. A record's fields take no doc comment of their own here,
   so the record's states each. *)

module H = Haskell_syntax

let text_type = H.T_name "Text"
let field = H.field "McpTool"

let module_ (t : Model.t) =
  let fields =
    [
      ("name", text_type, Model.about_name);
      ("title", text_type, Model.about_title);
      ("description", text_type, Model.about_description);
      ("calls", H.T_list text_type, Model.about_calls);
      ("readOnly", H.T_name "Bool", Model.about_read_only);
      ("destructive", H.T_name "Bool", Model.about_destructive);
      ("input", text_type, Model.about_input);
      ("output", H.T_apply ("Maybe", [ text_type ]), Model.about_output);
    ]
  in
  let bool b = H.Name (if b then "True" else "False") in
  let tool (tool : Model.tool) =
    H.Construct
      ( "McpTool",
        [
          (field "name", H.Str tool.name);
          (field "title", H.Str tool.title);
          (field "description", H.Str tool.description);
          (field "calls", H.List (List.map (fun c -> H.Str c) tool.calls));
          (field "readOnly", bool tool.read_only);
          (field "destructive", bool tool.destructive);
          (field "input", H.Str (Yojson.Safe.to_string tool.input));
          ( field "output",
            match tool.output with
            | Some output ->
                H.Apply (H.Name "Just", [ H.Str (Yojson.Safe.to_string output) ])
            | None -> H.Name "Nothing" );
        ] )
  in
  {
    H.banner = Banner.lines ~from_:Model.from_ __FILE__;
    extensions = [ "OverloadedStrings" ];
    name = "Xynolog.McpTools";
    imports = [ H.import "Data.Text" ~items:[ Plain "Text" ] ];
    body =
      [
        H.record
          ~about:
            (String.capitalize_ascii Model.about_tool
            :: List.concat_map
                 (fun (key, _, about) -> [ ""; field key ^ ": " ^ about ])
                 fields)
          ~deriving:[ "Eq"; "Show" ] ~constructor:"McpTool" "McpTool"
          (List.map (fun (key, type_, _) -> (field key, type_)) fields);
        H.value
          ~about:[ String.capitalize_ascii Model.about_tools ]
          "mcpTools" (H.T_list (H.T_name "McpTool"))
          (H.List (List.map tool t.tools));
      ];
  }

let file t = H.file ~under:"generated" (module_ t)
