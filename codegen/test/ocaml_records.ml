(* What the OCaml records writer declares for what Protocol states. *)

open Xynolog_codegen
module O = Ocaml_syntax
module R = Ocaml_sdk.Records

let case name test = Alcotest.test_case name `Quick test

(* What the records writer declares for a source of bytes, [held] or not. *)
let source ~held =
  (O.implementation ~path:"x.ml" ~banner:"(* A banner. *)"
     [
       O.type_item
         (R.declaration
            {
              module_ = "Byte_source";
              parameters = [];
              form = Source { held };
              needs = [];
              wired = false;
            });
     ])
    .text

(* What the records writer declares for a type that holds a value of
   [base]. *)
let held base =
  (O.implementation ~path:"x.ml" ~banner:"(* A banner. *)"
     [
       O.type_item
         (R.declaration
            {
              module_ = "Access_token";
              parameters = [];
              form = Held { constructor = "Access_token"; base };
              needs = [];
              wired = true;
            });
     ])
    .text

let contains text part =
  let rec at i =
    i + String.length part <= String.length text
    && (String.sub text i (String.length part) = part || at (i + 1))
  in
  at 0

let has text part = Alcotest.(check bool) part true (contains text part)

let lacks text part =
  Alcotest.(check bool) ("no " ^ part) false (contains text part)

let records =
  [
    case "a source of bytes its host may hold is a file's path, or produced"
      (fun () ->
        let text = source ~held:true in
        has text "| Held of Eio.Fs.dir_ty Eio.Path.t";
        has text "| Produced of {";
        has text "open_ : unit -> Eio.Flow.source_ty Eio.Resource.t;";
        has text "length : int option;";
        has text "Its length is its size";
        has text "from the first byte");
    case "a source of bytes alone is what opens them afresh and their length"
      (fun () ->
        let text = source ~held:false in
        lacks text "Held";
        lacks text "Produced";
        has text "open_ : unit -> Eio.Flow.source_ty Eio.Resource.t;";
        has text "length : int option;");
  ]

let held_types =
  [
    case "a type that holds a value of another is its one constructor's"
      (fun () ->
        has (held R.Text_base) "type t = Access_token of string";
        has
          (held (R.Map_base (None, R.Int_base)))
          "type t = Access_token of (string * int) list";
        has
          (held (R.Map_base (Some "Resource_id", R.Int_base)))
          "type t = Access_token of (Identifiers.Resource_id.t * int) list");
  ]

let () =
  Alcotest.run "ocaml_records"
    [ ("a source of bytes", records); ("a held type", held_types) ]
