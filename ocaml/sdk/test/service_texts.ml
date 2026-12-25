(* A text of the services' tables, filled by its function: each placeholder
   is the argument of its label, and a number is written in the digits its
   table states. Every function, each placeholder given its own name, answers
   the text of its table as the SDK holds it. *)

module T = Xynolog.Service_texts

let filled () =
  Alcotest.(check string)
    "a refusal is its text with each placeholder filled"
    "mark:commit refused: cites job job-1, but the log of res-1 holds no \
     assignment of it, and the job did not make it"
    (T.archivist_messages_refusals_unassigned_job ~channel:"mark:commit"
       ~job_id:"job-1" ~resource_id:"res-1")

let constant () =
  Alcotest.(check string)
    "a text with no placeholder is its text" "Not found"
    (T.gateway_messages_messages_not_found ())

let path () =
  Alcotest.(check string)
    "a path is filled" ".xynolog/events/2b/bb/res-1"
    (T.archivist_layout_streams_resource_path ~shard:"2b/bb"
       ~resource_id:"res-1");
  Alcotest.(check string)
    "an event file's number is written in its digits" "events-000007.jsonl"
    (T.archivist_layout_event_file_name ~number:7);
  Alcotest.(check string)
    "a number longer than its digits is written whole" "events-1234567.jsonl"
    (T.archivist_layout_event_file_name ~number:1234567)

(* The text at [place] in a table's JSON. *)
let rec text_at place (json : Yojson.Safe.t) =
  match (place, json) with
  | [], `String text -> text
  | step :: rest, `Assoc members -> text_at rest (List.assoc step members)
  | step :: rest, `List rows ->
      text_at rest (List.nth rows (int_of_string step))
  | _ -> Alcotest.fail "no text at the place"

(* [text] with its one [{number}] written as [number]. *)
let numbered ~number text =
  let sub = "{number}" in
  let n = String.length sub in
  let rec at i =
    if i + n > String.length text then Alcotest.fail "no {number} in the text"
    else if String.sub text i n = sub then
      String.sub text 0 i ^ number
      ^ String.sub text (i + n) (String.length text - i - n)
    else at (i + 1)
  in
  at 0

let every () =
  List.iter
    (fun (row : Service_text_rows.row) ->
      Alcotest.(check string)
        row.function_
        (text_at row.place row.json)
        row.filled)
    Service_text_rows.rows;
  List.iter
    (fun (row : Service_text_rows.numbered) ->
      Alcotest.(check string)
        row.function_
        (numbered ~number:row.number (text_at row.place row.json))
        row.filled)
    Service_text_rows.numbered

let () =
  Alcotest.run "service_texts"
    [
      ( "service texts",
        [
          Alcotest.test_case "filled" `Quick filled;
          Alcotest.test_case "constant" `Quick constant;
          Alcotest.test_case "path" `Quick path;
          Alcotest.test_case "every text" `Quick every;
        ] );
    ]
