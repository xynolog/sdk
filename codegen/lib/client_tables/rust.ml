(* A clients' table as the Rust SDK carries it: the table's text, and the
   function that reads it as its schema's type, as the services' tables are
   read. The module that includes it (retry.rs, service_groups.rs) names the
   types and the error. *)

module R = Rust_syntax

let file ~at:(path, vis) protocol ~table =
  {
    Output.path;
    text =
      R.text
        ~header:(Banner.lines ~from_:("protocol/specs/src/" ^ table) __FILE__)
        (Rust_types.read protocol ~vis table);
  }
