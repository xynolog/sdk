(* A language's loader writer, registered in the language's own file here:
   the loader module it writes from the catalog into its SDK's package, and
   what a test that reads an item through that module names, which
   coverage_census.exe looks for in each of the SDK's tests that
   Case_coverage and Test_reads name. *)
type t = {
  files : Catalog.t -> (Output.file list, Decode.error list) result;
  reference : Catalog.item -> string;
}
