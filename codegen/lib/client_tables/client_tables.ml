(* The clients' tables ([Roots.client_tables]) as the Go, Rust and Python
   SDKs carry them, each a value of its schema's type: the retry rules
   (retry/rules.json), which each SDK's retry module asks, and the group each
   service role is in (control/service-groups.json), which a caller of the
   SDK reads. The TypeScript (typescript-types), Swift (swift-sdk), Kotlin
   (kotlin-sdk), C# (csharp-sdk), Haskell (haskell-sdk) and OCaml (ocaml-sdk)
   SDKs carry them among their other tables. *)

(* Where each SDK carries a table, and by what name. *)
type carried = {
  go : string * string;  (** Its file, and its variable's name. *)
  rust : string * Rust_syntax.vis;  (** Its file, and its reader's reach. *)
  python : string * string;  (** Its module's file, and its constant's name. *)
}

let carried =
  [
    ( "retry/rules.json",
      {
        go = ("go/retry_gen.go", "retryRules");
        rust = ("rust/sdk/src/generated/retry_rules.rs", Private);
        python = ("python/sdk/src/xynolog/_retry_rules.py", "RULES");
      } );
    ( "control/service-groups.json",
      {
        go = ("go/service_groups_gen.go", "ControlServiceGroups");
        rust = ("rust/sdk/src/generated/service_groups.rs", Pub);
        python =
          ("python/sdk/src/xynolog/service_groups.py", "CONTROL_SERVICE_GROUPS");
      } );
  ]

let refusal table message = { Decode.file = table; pointer = ""; message }

let files ~root (_ : Spec.t) =
  let stray =
    List.filter_map
      (fun (table, _) ->
        if List.mem table Roots.client_tables then None
        else
          Some
            (refusal table "is carried, but is not one of the clients' tables"))
      carried
  in
  let written, unnamed =
    List.partition_map
      (fun table ->
        match List.assoc_opt table carried with
        | None ->
            Right
              (refusal table
                 "is one of the clients' tables no SDK file is named for")
        | Some { go; rust; python } ->
            let json =
              Yojson.Safe.to_string
                (Yojson.Safe.from_file
                   (Filename.concat root ("protocol/specs/src/" ^ table)))
            in
            Left
              [
                Go.file ~at:go ~table ~json;
                Rust.file ~at:rust ~root ~table;
                Python.file ~at:python ~table ~json;
              ])
      Roots.client_tables
  in
  match stray @ unnamed with
  | [] -> Ok (List.concat written)
  | refused -> Error refused
