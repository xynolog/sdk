(* The mcp-tools group: the tools `xynolog mcp` serves ([Mcp.Model]),
   for cli's internal/launcher/verbs/mcp_tools_gen.go: every tool, with its
   input and output schema, and every SDK method no tool calls. *)

module G = Go_syntax
module M = Mcp.Model

let path = "internal/launcher/verbs/mcp_tools_gen.go"

let document (t : M.t) =
  `Assoc
    [
      ( "tools",
        `List
          (List.map
             (fun (tool : M.tool) ->
               `Assoc
                 ([
                    ("name", `String tool.name);
                    ("title", `String tool.title);
                    ("description", `String tool.description);
                    ("calls", `List (List.map (fun c -> `String c) tool.calls));
                    ("readOnly", `Bool tool.read_only);
                    ("destructive", `Bool tool.destructive);
                    ("input", tool.input);
                  ]
                 @
                 match tool.output with
                 | Some output -> [ ("output", output) ]
                 | None -> []))
             t.tools) );
      ( "leftOut",
        `Assoc
          (List.map
             (fun (k, v) -> (k, `String v))
             (List.sort (fun (a, _) (b, _) -> String.compare a b) t.left_out))
      );
    ]

let derive protocol =
  let t = M.derive protocol in
  [
    {
      Output.path;
      text =
        G.text
          {
            header =
              G.verbatim
                ("Code generated from protocol/specs/src/" ^ M.table
               ^ " and protocol/specs/src/components/schemas — DO NOT EDIT.\n\n\
                  Regenerate: make generate (xynolog/sdk's "
               ^ Banner.writer __FILE__ ^ ")");
            package = "verbs";
            imports = [];
            decls =
              [
                G.Const
                  (G.spec
                     ~doc:
                       (G.prose
                          "mcpToolsDocument: every tool xynolog mcp serves, in \
                           the order tools/list gives them, each with its \
                           input and output schema, and every method of the \
                           SDK's surface no tool calls, with its reason.")
                     "mcpToolsDocument"
                     (G.Quoted (Yojson.Safe.to_string (document t))));
              ];
          };
    };
  ]

let files ~root:_ protocol = Schema_files.files (fun () -> derive protocol)
