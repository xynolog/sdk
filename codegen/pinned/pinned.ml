(* The pinned Protocol as every group reads it: the model definitions/
   writes, or what the generator refuses of it. *)
let protocol =
  Result.bind Definitions.spec (fun spec ->
      Xynolog_codegen.Protocol.of_model spec Definitions.cases)

(* Writes Protocol's tree at [root] as Protocol's printer writes it of the
   model (Print): each JSON file of specs/src, each OpenAPI document's bundle
   and each case of the corpus, by its path from Protocol's root; and gives
   each file's path. The print is refused unless it is each file Protocol
   writes a value of (Definitions.modules), each bundle, and no other. *)
let print ~root =
  Result.bind Definitions.spec (fun spec ->
      Print.write ~root ~modules:Definitions.modules spec Definitions.cases)
