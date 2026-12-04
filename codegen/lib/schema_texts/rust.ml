(* Rust: rust/sdk/src/generated/schema_texts.rs, which
   rust/sdk/src/schema_texts.rs includes. A text by its [$id] is a pair of a
   table, in the order the texts are derived. *)

module R = Rust_syntax

let path = "rust/sdk/src/generated/schema_texts.rs"

let text (t : Model.t) =
  let const name about ty value =
    [
      R.Const { doc = [ about ]; attrs = []; vis = Pub; name; ty; value };
      R.Blank;
    ]
  in
  let pairs = R.Ref (None, R.Slice (R.Tuple_of [ R.str_ty; R.str_ty ])) in
  let table rows =
    R.Ref_of
      (R.Array (List.map (fun (k, v) -> R.Tuple [ R.Str k; R.Str v ]) rows))
  in
  let about s = String.capitalize_ascii s in
  R.text
    ~header:(Banner.lines ~from_:Model.from_ __FILE__)
    (List.concat
       [
         const "GATEWAY_OPENAPI"
           (about Model.about_gateway)
           R.str_ty (R.Str t.gateway_openapi);
         const "ARCHIVIST_OPENAPI"
           (about Model.about_archivist)
           R.str_ty (R.Str t.archivist_openapi);
         const "SERVICE_SCHEMAS"
           (about Model.about_services)
           R.str_ty (R.Str t.service_schemas);
         const "CONTROL_SCHEMAS"
           (about Model.about_control)
           pairs (table t.control_schemas);
         const "STACK_SCHEMAS" (about Model.about_stack) pairs
           (table t.stack_schemas);
         const "STACK_KIND_SCHEMAS"
           (about Model.about_stack_kinds)
           pairs (table t.stack_kinds);
       ])

let file t = { Output.path; text = text t }
