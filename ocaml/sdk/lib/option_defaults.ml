(* Generated from protocol/specs/src/client/option-defaults.json. Do not edit.
   Regenerate: make generate (codegen/lib/option_defaults/ocaml.ml) *)

let browse_files_dir_path = "."
let browse_files_sort = "name"
let gather_resource_depth = 2
let gather_resource_max_resources = 10
let gather_resource_include_content = true
let gather_resource_include_summary = false
let match_search_limit = 10
let kept_sign_in_session_from_kept_validate = true

let testing_create_test_session_kb =
  {
    Records.Kb_target.id = "test-kb";
    Records.Kb_target.label = "Test KB";
    Records.Kb_target.endpoint =
      Records.Kb_endpoint.HttpEndpoint
        {
          Records.Http_endpoint.kind = Records.Http_endpoint.Kind.Http;
          Records.Http_endpoint.host = "localhost";
          Records.Http_endpoint.port = 4000;
          Records.Http_endpoint.protocol = Records.Http_endpoint.Protocol.Http;
        };
  }
