(* What the typed loaders cover: everything Protocol prints that a test can
   read, from the pinned model, each with its path in the printed tree: every
   table but those no loader reads ([Roots.unread_tables]). A
   path is from Protocol's root, where sdk lays the tree over its protocol/
   checkout and a product over its own: specs/src/retry/cases.json. Each
   language's loader writer renders this; Printed_reads holds the SDKs' tests
   to reading none of [files] but through their loader. *)

module M = Xynolog_protocol_model.Model

(* The type Roots gives a table, by its schema's name, which each SDK's type
   of it has: a writer decodes a [Carried] or [Rooted] table into that type,
   and types a [From_model] one from its model, unless its SDK types it
   another way. *)
type typed =
  | Carried of string
      (** A table every SDK carries as a value of its schema's type
          ([Roots.carried_tables]). *)
  | Rooted of string  (** A table whose schema [Roots.all] roots. *)
  | From_model  (** A table Roots gives no type. *)

type table = {
  path : string;
  model : M.model;
      (** The model Protocol's compiler derives from the table's schema: its
          file under specs/src, its schema's, its name, and its declarations
          (records, enums and variants), each after what it names, its own [t]
          last. *)
  typed : typed;
}

type schema = { id : string; path : string }

type document = {
  path : string;  (** The document's own file. *)
  bundle : string;  (** The document bundled as one file. *)
}

type case = { name : string; path : string }

type suite = { name : string; cases : case list }
(** A suite of the conformance corpus, by the directory its layers' cases are
    under: sdk, worker. Its cases are in its layers' order, each layer's by
    name. *)

type t = {
  tables : table list;  (** Each table but [Roots.unread_tables]. *)
  schemas : schema list;
  documents : document list;
  suites : suite list;
  files : string list;
      (** Every file of the printed tree: each JSON file of specs/src, each
          document's bundle and each case of the corpus. *)
}

type item =
  | Table of table
  | Schema of schema
  | Document of document
  | Suite of suite

let is_case_table (table : table) = Places.is_case_table table.model.path
let in_specs file = Repository.specs ^ "/" ^ file

(* The suite [layer]'s cases are of: the directory under conformance/ its
   cases' directory is in. *)
let suite_of layer =
  match String.split_on_char '/' (Places.layer_directory layer) with
  | _ :: suite :: _ -> suite
  | _ -> invalid_arg (Places.layer_directory layer ^ " is under no suite")

let id (protocol : Protocol.t) file =
  match Protocol.json protocol file with
  | `Assoc members -> (
      match List.assoc_opt "$id" members with
      | Some (`String id) -> id
      | _ -> invalid_arg (file ^ " states no $id"))
  | _ -> invalid_arg (file ^ " is no JSON Schema")

let suites (cases : Corpus.case list) =
  let layer_cases layer =
    List.filter (fun (c : Corpus.case) -> c.layer = layer) cases
    |> List.map (fun (c : Corpus.case) ->
        ({ name = c.name; path = Corpus.file c } : case))
    |> List.sort (fun (a : case) b -> String.compare a.name b.name)
  in
  List.fold_left
    (fun names layer ->
      if List.mem (suite_of layer) names then names
      else names @ [ suite_of layer ])
    [] Places.corpus
  |> List.map (fun name ->
      {
        name;
        cases =
          List.concat_map layer_cases
            (List.filter (fun layer -> suite_of layer = name) Places.corpus);
      })

(* The type [roots] and [carried] give [model]'s table. *)
let typed ~roots ~carried (model : M.model) =
  if List.mem model.path carried then Carried (Definitions.stem model.schema)
  else
    match
      List.find_opt
        (fun (_, (reference : Decode.reference)) ->
          reference.file = model.schema)
        roots
    with
    | Some (name, _) -> Rooted name
    | None -> From_model

let of_protocol (protocol : Protocol.t) =
  let suites = suites protocol.cases in
  let typed =
    typed ~roots:(Roots.all protocol.spec)
      ~carried:(Roots.carried_tables protocol.spec)
  in
  {
    tables =
      List.filter_map
        (fun (model : M.model) ->
          if List.mem model.path Roots.unread_tables then None
          else Some { path = in_specs model.path; model; typed = typed model })
        protocol.models.tables;
    schemas =
      List.map
        (fun (file, _) -> { id = id protocol file; path = in_specs file })
        protocol.spec.schemas;
    documents =
      List.map
        (fun (source, bundle) -> { path = in_specs source; bundle })
        Bundle.documents;
    suites;
    files =
      List.map (fun (file, _) -> in_specs file) protocol.printed
      @ List.map snd Bundle.documents
      @ List.concat_map
          (fun (s : suite) -> List.map (fun (c : case) -> c.path) s.cases)
          suites;
  }
