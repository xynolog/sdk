(* Python's loader writer, none until it is written. Registered here, and
   nowhere else, it makes coverage_census.exe refuse each hand-written read
   of the printed tree under python/, and hold the tests Case_coverage names
   for Python to reading through the loader it writes. *)
let writer : Writer.t option = None
