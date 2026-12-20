(* Protocol's schemas as files: a schema by its file, the files a set of
   schemas reaches, and a file's text as a validator registers it under its
   [$id]. *)

exception Refused of Decode.error

let refuse file message = raise (Refused { Decode.file; pointer = ""; message })

let schema (spec : Spec.t) file =
  match List.assoc_opt file spec.schemas with
  | Some s -> s
  | None -> refuse file "is no JSON Schema of Protocol's"

let layer file = function
  | Schema.Schema s -> s
  | Schema.Boolean_schema _ -> refuse file "is a boolean schema"

let references : Schema.t -> Decode.reference list =
  Schema.cata
    ~boolean:(fun _ -> [])
    ~schema:(fun s -> Option.to_list s.ref_ @ List.concat (Schema.children s))

(* Every file the schemas of [files] refer to, and those, sorted. *)
let reach spec files =
  let rec visit reached file =
    if List.mem file reached then reached
    else
      List.fold_left visit (file :: reached)
        (List.map
           (fun r -> fst (Decode.resolve spec.Spec.ids r))
           (references (schema spec file)))
  in
  List.sort String.compare (List.fold_left visit [] files)

(* A file's JSON, compact. *)
let text protocol file = Yojson.Safe.to_string (Protocol.json protocol file)

(* The ["$id"] a schema's file states: what a validator registers its text
   by, and what a [$ref] to it names. *)
let id protocol file =
  match Protocol.json protocol file with
  | `Assoc members -> (
      match List.assoc_opt "$id" members with
      | Some (`String id) -> id
      | _ -> refuse file "states no $id")
  | _ -> refuse file "is not an object"

(* A group's files, or the refusal its derivation raised. *)
let files f =
  match f () with
  | files -> Ok files
  | exception Refused error -> Error [ error ]
