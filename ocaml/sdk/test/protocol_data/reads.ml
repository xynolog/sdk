(* Protocol_data, of Protocol's printed tree: each table, read as its
   type and written back, is the JSON its file states, each object's members
   in any order and each number by its value; each schema's $id reads the
   schema of that $id, and no other $id reads one; each OpenAPI document
   reads as one; and each suite of the corpus reads its cases, each a
   ConformanceCase, by names none of its cases shares. Of a tree whose file
   is no JSON, or JSON its model does not describe, each table's loader
   fails, naming the file. *)

module D = Protocol_data

let root = Protocol_root.root

let rec normal : Yojson.Safe.t -> Yojson.Safe.t = function
  | `Assoc members ->
      `Assoc
        (List.sort
           (fun (left, _) (right, _) -> String.compare left right)
           (List.map (fun (name, value) -> (name, normal value)) members))
  | `List values -> `List (List.map normal values)
  | `Int n -> `Float (float_of_int n)
  | `Intlit digits -> `Float (float_of_string digits)
  | value -> value

let json = Alcotest.testable Yojson.Safe.pretty_print Yojson.Safe.equal

let written_back (table : D.table) () =
  Alcotest.check json table.path
    (normal (table.stated root))
    (normal (table.read root))

let schemas () =
  Alcotest.(check (list string))
    "each schema's $id" D.schema_ids
    (List.map
       (fun id ->
         match D.schema root id with
         | `Assoc members -> (
             match List.assoc_opt "$id" members with
             | Some (`String stated) -> stated
             | _ -> Alcotest.failf "%s states no $id" id)
         | _ -> Alcotest.failf "%s is no object" id)
       D.schema_ids)

let no_schema () =
  Alcotest.check_raises "an $id of no schema"
    (Invalid_argument "no schema's $id is https://xynolog.org/protocol/None")
    (fun () -> ignore (D.schema root "https://xynolog.org/protocol/None"))

let documents () =
  List.iter
    (fun (name, document) ->
      match document root with
      | `Assoc members when List.mem_assoc "openapi" members -> ()
      | _ -> Alcotest.failf "%s is no OpenAPI document" name)
    [ ("openapi", D.openapi); ("archivist_openapi", D.archivist_openapi) ]

let suite read () =
  let cases = read root in
  if cases = [] then Alcotest.fail "the suite has no case";
  let names = List.map (fun (case : D.corpus_case) -> case.name) cases in
  Alcotest.(check (list string))
    "names two cases share" []
    (List.filter
       (fun name -> List.length (List.filter (String.equal name) names) > 1)
       names);
  List.iter
    (fun (case : D.corpus_case) ->
      match
        Xynolog.Models.decode Xynolog.Models.conformance_case
          (Yojson.Safe.to_string case.json)
      with
      | Ok _ -> ()
      | Error _ -> Alcotest.failf "%s is no ConformanceCase" case.name)
    cases

let rec directory path =
  if not (Sys.file_exists path) then (
    directory (Filename.dirname path);
    Sys.mkdir path 0o700)

(* A tree laid with [text] as every table's file. *)
let laid text =
  let tree = Filename.temp_dir "protocol-data" "" in
  List.iter
    (fun (table : D.table) ->
      let file = Filename.concat tree table.path in
      directory (Filename.dirname file);
      Out_channel.with_open_bin file (fun channel ->
          Out_channel.output_string channel text))
    D.tables;
  tree

(* A tree laid with each table's file as [alter] makes the file the tree
   states. *)
let altered alter =
  let tree = Filename.temp_dir "protocol-data" "" in
  List.iter
    (fun (table : D.table) ->
      let file = Filename.concat tree table.path in
      directory (Filename.dirname file);
      Out_channel.with_open_bin file (fun channel ->
          Out_channel.output_string channel
            (Yojson.Safe.to_string (alter (table.stated root)))))
    D.tables;
  tree

(* Of a tree laid by [alter], each table is read whole, as its file states
   it, or refused, naming the file; and how many are refused [holds]. *)
let whole_or_refused alter holds () =
  let tree = altered alter in
  let refused =
    List.filter
      (fun (table : D.table) ->
        match table.read tree with
        | read ->
            Alcotest.check json table.path
              (normal (table.stated tree))
              (normal read);
            false
        | exception Failure why ->
            if not (String.starts_with ~prefix:(table.path ^ ": ") why) then
              Alcotest.failf "%s: %s names no file" table.path why;
            true)
      D.tables
  in
  holds (List.length refused)

(* A member beside the file's own, by a name longer than each of theirs,
   which its record does not declare. *)
let unstated : Yojson.Safe.t -> Yojson.Safe.t = function
  | `Assoc members ->
      `Assoc
        (members @ [ (String.concat "_" ("" :: List.map fst members), `Null) ])
  | json -> json

(* Each list the file's object holds as one empty object. *)
let empty_rows : Yojson.Safe.t -> Yojson.Safe.t = function
  | `Assoc members ->
      `Assoc
        (List.map
           (function
             | name, `List (_ :: _) -> (name, `List [ `Assoc [] ])
             | member -> member)
           members)
  | json -> json

let refused text () =
  let tree = laid text in
  List.iter
    (fun (table : D.table) ->
      match table.read tree with
      | _ -> Alcotest.failf "%s: %S was read" table.path text
      | exception Failure why ->
          if not (String.starts_with ~prefix:(table.path ^ ": ") why) then
            Alcotest.failf "%s: %s names no file" table.path why)
    D.tables

let () =
  let case name test = Alcotest.test_case name `Quick test in
  Alcotest.run "protocol data"
    [
      ( "tables",
        List.map
          (fun (table : D.table) -> case table.path (written_back table))
          D.tables );
      ( "schemas",
        [ case "each by its $id" schemas; case "no other $id" no_schema ] );
      ("documents", [ case "each an OpenAPI document" documents ]);
      ( "suites",
        [ case "sdk" (suite D.sdk_suite); case "worker" (suite D.worker_suite) ]
      );
      ( "a tree not as its model says",
        [
          case "no JSON" (refused "{");
          case "not the table" (refused "[]");
          case "a member no record declares"
            (whole_or_refused unstated
               (Alcotest.(check int) "tables refused" (List.length D.tables)));
          case "rows of no member"
            (whole_or_refused empty_rows (fun refused ->
                 Alcotest.(check bool) "some table refused" true (refused > 0)));
        ] );
    ]
