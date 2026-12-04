(* Haskell: haskell/sdk/generated/Xynolog/SchemaTexts.hs, the module
   Xynolog.SchemaTexts. A text by its [$id] is a pair of a list, in the order
   the texts are derived. *)

module H = Haskell_syntax

let text_type = H.T_name "Text"

let module_ (t : Model.t) =
  let about s = [ String.capitalize_ascii s ] in
  let text name about_ value =
    H.value ~about:(about about_) name text_type (H.Str value)
  in
  let pairs name about_ rows =
    H.value ~about:(about about_) name
      (H.T_list (H.T_tuple [ text_type; text_type ]))
      (H.List (List.map (fun (k, v) -> H.Tuple [ H.Str k; H.Str v ]) rows))
  in
  {
    H.banner = Banner.lines ~from_:Model.from_ __FILE__;
    extensions = [ "OverloadedStrings" ];
    name = "Xynolog.SchemaTexts";
    imports = [ H.import "Data.Text" ~items:[ Plain "Text" ] ];
    body =
      [
        text "gatewayOpenApi" Model.about_gateway t.gateway_openapi;
        text "archivistOpenApi" Model.about_archivist t.archivist_openapi;
        text "serviceSchemas" Model.about_services t.service_schemas;
        pairs "controlSchemas" Model.about_control t.control_schemas;
        pairs "stackSchemas" Model.about_stack t.stack_schemas;
        pairs "stackKindSchemas" Model.about_stack_kinds t.stack_kinds;
      ];
  }

let file t = H.file ~under:"generated" (module_ t)
