(* TypeScript: typescript/core/src/schema-texts.ts, which index.ts exports. A
   text is typed [string] and a table [Readonly<Record<string, string>>], so
   no declaration file repeats a text as its type; a text by its [$id] is a
   member of a table, in the order the texts are derived. *)

module T = Typescript_syntax

let path = "typescript/core/src/schema-texts.ts"

let file (t : Model.t) =
  let about s = [ T.Doc_prose [ Text.Words (String.capitalize_ascii s) ] ] in
  let str name doc value =
    T.const name ~about:(about doc) ~annotation:(T_name "string") (T.Str value)
  in
  let table name doc pairs =
    T.const name ~about:(about doc)
      ~annotation:
        (T_generic
           ( "Readonly",
             [ T_generic ("Record", [ T_name "string"; T_name "string" ]) ] ))
      (T.rows (List.map (fun (k, v) -> T.entry (Quoted k) (T.Str v)) pairs))
  in
  {
    Output.path;
    text =
      T.text
        {
          banner = Banner.lines ~from_:Model.from_ __FILE__;
          body =
            [
              str "GATEWAY_OPENAPI" Model.about_gateway t.gateway_openapi;
              str "ARCHIVIST_OPENAPI" Model.about_archivist t.archivist_openapi;
              str "SERVICE_SCHEMAS" Model.about_services t.service_schemas;
              table "CONTROL_SCHEMAS" Model.about_control t.control_schemas;
              table "STACK_SCHEMAS" Model.about_stack t.stack_schemas;
              table "STACK_KIND_SCHEMAS" Model.about_stack_kinds t.stack_kinds;
            ];
        };
  }
