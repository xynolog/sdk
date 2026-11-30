(* The retry rules as the Rust SDK carries them (rust/sdk/src/generated/
   retry_rules.rs, which retry.rs includes): the table's text, and the
   function that reads it as RetryRules, as the services' tables are read. *)

module R = Rust_syntax

let file ~root ~table =
  {
    Output.path = "rust/sdk/src/generated/retry_rules.rs";
    text =
      R.text
        ~header:(Banner.lines ~from_:("protocol/specs/src/" ^ table) __FILE__)
        (Rust_types.read ~root ~vis:Private table);
  }
