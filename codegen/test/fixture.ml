(* What the tests of a writer of types share: component schemas written as
   values, and checks of the code written for them. *)

open Xynolog_codegen
module D = Definitions

let case name test = Alcotest.test_case name `Quick test

(* The references here name schemas by path, so they need no index of [$id]s. *)
let ids = Result.get_ok (Decode.ids [])

(* A [$ref] to [target], as a fixture writes it: [written] says where. *)
let r target = { Decode.target; file = ""; pointer = "" }

(* The walk that writes each reference a value holds in the file the value
   is walked as, at its place there, as the reader read it. *)
let stamping =
  {
    Author.reference =
      (fun file pointer (r : Decode.reference) -> { r with file; pointer });
    schema = (fun _ _ _ -> ());
  }

(* [schema] as the file [file] holds it. *)
let written file schema = Author.stamp_schema stamping file "" schema

(* Schemas by name, each at its place, a [$ref] naming another by its place,
   each as a writer of types reads it ([Normalize.shape_only], as
   [Definitions.bundle] gives it). *)
let definitions_at schemas =
  let decoded = Hashtbl.create 8 in
  List.iter
    (fun (_, place, schema) ->
      Hashtbl.replace decoded place
        (Normalize.shape_only (written place schema)))
    schemas;
  let named place =
    List.find_map
      (fun (name, p, _) -> if p = place then Some name else None)
      schemas
  in
  let views =
    List.map
      (fun (name, place, _) ->
        ( name,
          D.view ~ids ~named ~schemas:decoded
            ~referred:(fun _ -> false)
            ~at:None
            (Hashtbl.find decoded place) ))
      schemas
  in
  {
    D.names = List.map (fun (name, _, _) -> name) schemas;
    schema = (fun n -> List.assoc n views);
  }

(* Schemas by name, each a file of a directory of schemas. *)
let definitions schemas =
  definitions_at
    (List.map
       (fun (name, schema) ->
         (name, "components/schemas/" ^ name ^ ".json", schema))
       schemas)

let contains ~sub text =
  let n = String.length sub and m = String.length text in
  let rec go i = i + n <= m && (String.sub text i n = sub || go (i + 1)) in
  go 0

let has code sub =
  if not (contains ~sub code) then Alcotest.failf "no %S in:\n%s" sub code

let lacks code sub =
  if contains ~sub code then Alcotest.failf "%S in:\n%s" sub code

let count code sub =
  let n = String.length sub in
  let rec go i acc =
    if i + n > String.length code then acc
    else if String.sub code i n = sub then go (i + n) (acc + 1)
    else go (i + 1) acc
  in
  go 0 0

let refused expected text () =
  match text () with
  | code -> Alcotest.failf "wrote:\n%s" code
  | exception D.Refused message ->
      if not (contains ~sub:expected message) then
        Alcotest.failf "refused for %S" message
