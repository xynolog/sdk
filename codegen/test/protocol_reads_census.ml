(* protocol_reads_census.exe CODEGEN: no source of the generator, its tests
   among them, names a reader of Protocol's files. The generator reads
   Protocol as the model value definitions/ writes (Definitions.spec and
   Definitions.cases), which its executables hand every group, and never the
   files the printer writes of it. CODEGEN is the generator's directory.

   This file names each reader, so it is the one source not read.
   protocol_free_census.exe holds the groups to the same by running them on a
   checkout without Protocol, which also finds a read by a name not listed
   here. Protocol_paths reads Protocol's checkout, but as text, for the sdk
   paths its prose names, which no model holds. *)

let readers =
  [ "Spec.load"; "Decode.parse_file"; "Yojson.Safe.from_file"; "Corpus.load" ]

let directories = [ "bin"; "lib"; "test" ]
let itself = "test/protocol_reads_census.ml"

let rec sources codegen relative =
  let path = Filename.concat codegen relative in
  if Sys.is_directory path then
    Sys.readdir path |> Array.to_list |> List.sort compare
    |> List.concat_map (fun name -> sources codegen (relative ^ "/" ^ name))
  else if
    Filename.check_suffix relative ".ml" || Filename.check_suffix relative ".mli"
  then [ relative ]
  else []

let contains ~sub line =
  let n = String.length sub in
  let rec at i =
    i + n <= String.length line && (String.sub line i n = sub || at (i + 1))
  in
  at 0

(* Each line of [file] that names a reader, as [file:line: reader]. *)
let reads codegen file =
  In_channel.with_open_bin (Filename.concat codegen file) In_channel.input_lines
  |> List.mapi (fun index line ->
      List.filter_map
        (fun reader ->
          if contains ~sub:reader line then
            Some (Printf.sprintf "%s:%d: %s" file (index + 1) reader)
          else None)
        readers)
  |> List.concat

let () =
  let codegen =
    match Sys.argv with
    | [| _; codegen |] -> codegen
    | _ ->
        prerr_endline "usage: protocol_reads_census.exe CODEGEN";
        exit 2
  in
  let files =
    List.filter (( <> ) itself)
      (List.concat_map (sources codegen) directories)
  in
  match List.concat_map (reads codegen) files with
  | [] ->
      Printf.printf
        "No source of the generator's %d names a reader of Protocol's files\n"
        (List.length files)
  | found ->
      List.iter prerr_endline found;
      Printf.eprintf "%d reads of Protocol's files; read the model instead\n"
        (List.length found);
      exit 1
