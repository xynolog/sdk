(* The root of Protocol's printed tree, which every test reads
   Xynolog.Protocol_data from: the sdk checkout's protocol/, where
   scripts/print-protocol.sh lays the tree. Dune states the root of the
   sources it builds, this SDK's ocaml/sdk, to every action it runs, a test's
   among them, as DUNE_SOURCEROOT; the test itself runs in dune's build tree. *)

let root =
  match Sys.getenv_opt "DUNE_SOURCEROOT" with
  | Some sources -> Filename.concat sources "../../protocol"
  | None -> failwith "DUNE_SOURCEROOT is unset: dune runs the SDK's tests"
