(* JobEvent, written by hand, held to its schema in
   protocol/specs/src/client/types: a branch either side gains or loses
   fails. A match names every constructor, so the report gaining one does not
   compile until it is named here. *)

open Xynolog
module J = Yojson.Safe.Util

let properties schema =
  List.sort compare (List.map fst (J.to_assoc (J.member "properties" schema)))

let schema = Protocol_cases.Client_types_job_event_schema.schema

(* The kind each report is the event of: an attempt that failed is one the
   queue tries again. *)
let kind : Delegation.report_kind -> string = function
  | Created -> "created"
  | Progress -> "progress"
  | Retrying -> "failed"
  | Refused -> "refused"
  | Complete -> "complete"

let job_event () =
  let branches = J.to_list (J.member "oneOf" schema) in
  List.iter
    (fun branch ->
      Alcotest.(check (list string))
        "a branch is its kind and its data" [ "data"; "kind" ]
        (properties branch))
    branches;
  Alcotest.(check (list string))
    "kinds"
    (List.sort compare
       (List.map
          (fun branch ->
            J.to_string
              (List.hd
                 (J.to_list
                    (J.member "enum"
                       (J.member "kind" (J.member "properties" branch))))))
          branches))
    (List.sort compare
       (List.map kind [ Created; Progress; Retrying; Refused; Complete ]))

let () =
  Alcotest.run "client_types_census"
    [ ("census", [ Alcotest.test_case "JobEvent" `Quick job_event ]) ]
