(* The fault words group's rules, on tables of its own and on the pinned
   one. *)

open Xynolog_codegen
module T = Fault_words.Table
module W = Tables.Client_fault_words

let case name test = Alcotest.test_case name `Quick test

let spec =
  match Pinned.protocol with
  | Ok { spec; _ } -> spec
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1

let row reason of_member said : W.faults_item =
  { reason; of_member; situation = "When."; said }

let lacks = row W.Lacks true "no `{member}`"
let malformed = row W.Malformed true "bad `{member}`"
let itself = row W.Malformed false "bad"

let derive faults =
  T.derive
    {
      spec with
      tables =
        { spec.tables with client_fault_words = { comment = "c"; faults } };
    }

let derived faults =
  match derive faults with
  | Ok t -> t
  | Error errors ->
      Alcotest.fail
        (String.concat "\n" (List.map Decode.error_to_string errors))

let refuses faults at () =
  match derive faults with
  | Ok _ -> Alcotest.fail "the table was not refused"
  | Error errors ->
      Alcotest.(check (list string))
        "where it is refused"
        [ Printf.sprintf "/faults/%d/said" at ]
        (List.map (fun (e : Decode.error) -> e.pointer) errors)

let said () =
  let t = derived [ lacks; malformed; itself ] in
  Alcotest.(check (list (pair string (option string))))
    "each reason, with what is said of the value's own fault"
    [ ("lacks", None); ("malformed", Some "bad") ]
    (List.map (fun (s : T.said) -> (s.reason, s.of_value)) t.said);
  Alcotest.(check (list string))
    "what is said of a member's"
    [ "no `<way>`"; "bad `<way>`" ]
    (List.map
       (fun (s : T.said) ->
         String.concat "" (T.pieces ~text:Fun.id ~hole:"<way>" s.of_member))
       t.said)

let rows () =
  Alcotest.(check (list (triple string string string)))
    "a fault of each row, and the row's text"
    [
      ("{member}", "lacks", "no `{member}`");
      ("{member}", "malformed", "bad `{member}`");
      ("", "malformed", "bad");
    ]
    (List.map
       (fun (r : T.row) -> (r.row_member, r.row_reason, r.row_said))
       (derived [ lacks; malformed; itself ]).rows)

let pinned () =
  match T.derive spec with
  | Ok t ->
      Alcotest.(check int)
        "a row a fault of the pinned table"
        (List.length spec.tables.client_fault_words.faults)
        (List.length t.rows)
  | Error errors ->
      Alcotest.fail
        (String.concat "\n" (List.map Decode.error_to_string errors))

let () =
  Alcotest.run "fault words"
    [
      ( "the table",
        [
          case "what is said is by reason, then by whether a member has it" said;
          case "a row is a fault whose member is its own placeholder" rows;
          case "the pinned table is one" pinned;
          case "a second text of a member's fault for a reason is refused"
            (refuses [ lacks; malformed; malformed ] 2);
          case "a text of the value's own before its reason's is refused"
            (refuses [ lacks; itself; malformed ] 1);
          case "a second text of the value's own is refused"
            (refuses [ lacks; malformed; itself; itself ] 3);
          case "a member's text that does not name it is refused"
            (refuses [ row W.Lacks true "nothing" ] 0);
          case "a value's own text that names a member is refused"
            (refuses
               [ lacks; malformed; row W.Malformed false "bad `{member}`" ]
               2);
          case "a placeholder other than the member's is refused"
            (refuses [ row W.Lacks true "no `{channel}`" ] 0);
        ] );
    ]
