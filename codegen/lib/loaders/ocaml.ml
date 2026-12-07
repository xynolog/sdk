(* OCaml's loader writer, none until it is written. Registered here, and
   nowhere else, it makes coverage_census.exe refuse each hand-written read
   of the printed tree under ocaml/, and each use of its case-data literals,
   and hold the tests Case_coverage names for OCaml to reading through the
   loader it writes. *)
let writer : Writer.t option = None
