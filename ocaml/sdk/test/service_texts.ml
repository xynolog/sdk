(* A text of the services' tables, filled by its function: each placeholder
   is the argument of its label, and a number is written in the digits its
   table states. *)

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
    (T.archivist_layout_event_stream_path ~shard:"2b/bb" ~resource_id:"res-1");
  Alcotest.(check string)
    "an event file's number is written in its digits" "events-000007.jsonl"
    (T.archivist_layout_event_file_name ~number:7);
  Alcotest.(check string)
    "a number longer than its digits is written whole" "events-1234567.jsonl"
    (T.archivist_layout_event_file_name ~number:1234567)

let () =
  Alcotest.run "service_texts"
    [
      ( "service texts",
        [
          Alcotest.test_case "filled" `Quick filled;
          Alcotest.test_case "constant" `Quick constant;
          Alcotest.test_case "path" `Quick path;
        ] );
    ]
