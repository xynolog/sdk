(* A resource's anchored text, chosen, read and unpacked: every case of
   Protocol's text/anchored-text-cases.json and text/unpack-cases.json, and what
   a read does when the file a description names is not there, or holds other
   bytes. *)

open Eio.Std
open Xynolog
module J = Yojson.Safe.Util
module Chosen = Protocol_data.Text_anchored_text_cases
module Unpacked = Protocol_data.Text_unpack_cases

let text_anchored_text_cases =
  Protocol_data.text_anchored_text_cases Protocol_root.root

let text_unpack_cases = Protocol_data.text_unpack_cases Protocol_root.root

(* JSON as text, an object's members in the order of their names. *)
let written value = Yojson.Safe.(to_string (sort value))
let of_record value = Yojson.Safe.from_string (Yojson.Raw.to_string value)
let no_text_layer = {|{"declined":"no-text-layer"}|}
let encrypted = {|{"declined":"encrypted"}|}
let sum text = Digestif.SHA256.(to_hex (digest_string text))

(* What a failure says: its code and its words. *)
let said (failure : Request_failure.t) =
  Error (Error_codes.Request_failure_code.code failure.code, failure.message)

let unpack packed =
  match Resources.unpack_anchored_text packed with
  | Ok outcome ->
      Ok (written (of_record (Records.Extraction_outcome.to_json outcome)))
  | Error failure -> said failure

let outcome = Alcotest.(result string (pair string string))

let unpack_case : Unpacked.cases_item -> unit Alcotest.test_case = function
  | Unpacked { why; packed; unpacked } ->
      Alcotest.test_case why `Quick (fun () ->
          (* What the file does not say is absent from what is written. *)
          Alcotest.check outcome "what it holds"
            (Ok (written unpacked))
            (unpack packed))
  | Refused { why; packed; _ } ->
      Alcotest.test_case why `Quick (fun () ->
          match unpack packed with
          | Ok _ -> Alcotest.fail "it was taken"
          | Error (code, message) ->
              Alcotest.(check string) "its code" "error" code;
              Alcotest.(check bool)
                "it says what was refused" true
                (String.starts_with ~prefix:"The file is not an anchored text: "
                   message))

let faults () =
  let stray =
    {|{"text":"Ada","lines":[{"p":1,"y":0,"h":1,"words":[[0,1,0,3]]},|}
    ^ {|{"p":1,"y":0,"h":1,"words":[[0,1,0,3],[0,1,3,4]]}],"method":"ocr"}|}
  in
  List.iter
    (fun (packed, why) ->
      Alcotest.check outcome "why it is refused"
        (Error ("error", "The file is not an anchored text: " ^ why))
        (unpack packed))
    [
      ("no text at all", "it is no JSON");
      (* A byte that no UTF-8 has, inside a string of what is JSON otherwise. *)
      ("{\"declined\":\"\xff\"}", "it is no JSON");
      ({|{"text":"Ada","lines":[]}|}, "it has no `method`");
      (stray, "its `lines[1].words[1]` is no stretch of its text");
    ]

(* A read of res-1's anchored text: what it gave, how often its description was
   asked for, and the checksum of each file it read. *)
type read = {
  gave : (string, string * string) result;
  described : int;
  files : string list;
}

(* Reads res-1's anchored text where its description is each of [described],
   one each time it is asked for, and its files are answered as [reads]: a
   status and what was sent. *)
let reading described reads =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make ~wall:(Eio_mock.Clock.make ())
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let next what queue =
    match !queue with
    | first :: rest ->
        queue := rest;
        first
    | [] -> Alcotest.fail ("one more " ^ what ^ " was asked for")
  in
  let stream = Served_body.create () in
  let descriptions = ref described and answers = ref reads in
  let asked = ref 0 and files = ref [] in
  let call ~sw:_ ~meth:_ ~path ~query ~headers:_ ~body =
    match path with
    | "/bus/subscribe" -> (200, [], Served_body.source stream)
    | "/bus/emit" ->
        let envelope = Yojson.Safe.from_string (Served_body.text body) in
        Alcotest.(check string)
          "what is asked for" "browse:resource-requested"
          (J.to_string (J.member "channel" envelope));
        incr asked;
        let reply =
          `Assoc
            [
              ("channel", `String "browse:resource-result");
              ("correlationId", J.member "correlationId" envelope);
              ( "payload",
                `Assoc
                  [
                    ( "response",
                      `Assoc
                        [
                          ("resource", next "description" descriptions);
                          ("lastSequence", `Int 1);
                        ] );
                  ] );
            ]
        in
        Eio.Stream.add stream
          ("event: bus-event\ndata: " ^ Yojson.Safe.to_string reply ^ "\n\n");
        ( 202,
          [ ("content-type", "text/plain") ],
          Eio.Flow.string_source {|{"subscribers":1}|} )
    | "/resources/res-1" ->
        files := !files @ [ List.assoc "checksum" query ];
        let status, sent = next "file" answers in
        (status, [], Eio.Flow.string_source sent)
    | _ -> Alcotest.fail ("a read asked the gateway for " ^ path)
  in
  let serial = ref 0 in
  let key () =
    incr serial;
    Printf.sprintf "anchored-%d" !serial
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"anchored" ~key ~gateway:Unread_gateway.address ~call
      ~global:Bus_registry.bridged_channels ~on_event:ignore ()
  in
  let gave =
    match
      Client.Browse.resource_anchored_text client
        (Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
    with
    | Ok answer ->
        Ok (written (of_record (Records.Anchored_text_answer.to_json answer)))
    | Error failure -> said failure
  in
  Client.close client;
  Session.close session;
  { gave; described = !asked; files = !files }

let check_read (expected : read) (read : read) =
  Alcotest.check outcome "what it gave" expected.gave read.gave;
  Alcotest.(check int)
    "how often its description was asked for" expected.described read.described;
  Alcotest.(check (list string)) "the files it read" expected.files read.files

let refusal = (403, {|{"error":"Not this file"}|})

(* The code of a read's failure, whatever its words. *)
let check_failed code expected (read : read) =
  (match read.gave with
  | Error (failed, _) -> Alcotest.(check string) "its failure" code failed
  | Ok _ -> Alcotest.fail "it gave an answer");
  check_read { expected with gave = read.gave } read

let descriptor resource =
  match
    Models.decode Models.resource_descriptor (Yojson.Safe.to_string resource)
  with
  | Ok resource -> Records.Resource_descriptor.of_model resource
  | Error _ -> Alcotest.fail "the case's resource is no ResourceDescriptor"

let absent kind = written (`Assoc [ ("kind", `String kind) ])

(* The text of a resource is the one the table says, and a read takes it by its
   checksum. Where there is none to take, the answer says so, and no file is
   read. *)
let choose_case : Chosen.cases_item -> unit Alcotest.test_case =
  let chosen resource =
    Resources.anchored_text_checksum (descriptor resource)
    |> Result.map_error (fun (absent : Records.Anchored_text_absent.t) ->
        Records.Anchored_text_absent.Kind.to_string absent.kind)
  in
  let runs why resource expected read =
    Alcotest.test_case why `Quick (fun () ->
        Alcotest.(check (result string string))
          "the text to take, or why there is none" expected (chosen resource);
        read ())
  in
  function
  | Taken { why; resource; taken } ->
      runs why resource (Ok taken) (fun () ->
          check_failed "forbidden"
            { gave = Ok ""; described = 1; files = [ taken ] }
            (reading [ resource ] [ refusal ]))
  | Absent { why; resource; absent = kind } ->
      let kind = J.to_string (Chosen.absent_absent_json kind) in
      runs why resource (Error kind) (fun () ->
          check_read
            { gave = Ok (absent kind); described = 1; files = [] }
            (reading [ resource ] []))

(* A PDF's description: its anchored text is [packed], or it has none. *)
let paper packed =
  let display = sum "a PDF" in
  `Assoc
    [
      ("@context", `String "https://schema.org/");
      ("@id", `String "res-1");
      ("name", `String "A paper");
      ( "representations",
        `List
          (`Assoc
             [
               ("mediaType", `String "application/pdf");
               ("rel", `String "display");
               ("checksum", `String display);
             ]
          :: Option.to_list
               (Option.map
                  (fun packed ->
                    `Assoc
                      [
                        ( "mediaType",
                          `String "application/vnd.xynolog.anchored-text+json"
                        );
                        ("rel", `String "anchored-text");
                        ("checksum", `String (sum packed));
                        ("contentChecksum", `String display);
                      ])
                  packed)) );
    ]

let gone = (404, {|{"error":"gone"}|})
let another = (200, encrypted)

(* The file may be written over between the description and the read. What is
   there now is what a new description names, so it is asked for once more. *)
let missed_once missed () =
  check_read
    {
      gave =
        Ok
          (written
             (`Assoc
                [
                  ("kind", `String "declined"); ("declined", `String "encrypted");
                ]));
      described = 2;
      files = [ sum no_text_layer; sum encrypted ];
    }
    (reading
       [ paper (Some no_text_layer); paper (Some encrypted) ]
       [ missed; (200, encrypted) ])

let missed_then_none () =
  check_read
    {
      gave = Ok (absent "not-yet");
      described = 2;
      files = [ sum no_text_layer ];
    }
    (reading [ paper (Some no_text_layer); paper None ] [ gone ])

let twice =
  {
    gave = Ok "";
    described = 2;
    files = [ sum no_text_layer; sum no_text_layer ];
  }

let missed_twice first second check () =
  let paper = paper (Some no_text_layer) in
  check (reading [ paper; paper ] [ first; second ])

let is_gone = check_failed "not-found" twice

let is_another =
  check_read
    {
      twice with
      gave =
        Error
          ( "error",
            "The file read as res-1's anchored text is not the one of checksum "
            ^ sum no_text_layer );
    }

(* A file with the checksum its description says is the file. That it is no
   anchored text is not put right by reading it again, and nor is a refusal. *)
let fails_at_once () =
  let words = "no text at all" in
  check_read
    {
      gave = Error ("error", "The file is not an anchored text: it is no JSON");
      described = 1;
      files = [ sum words ];
    }
    (reading [ paper (Some words) ] [ (200, words) ]);
  check_failed "forbidden"
    { gave = Ok ""; described = 1; files = [ sum no_text_layer ] }
    (reading [ paper (Some no_text_layer) ] [ refusal ])

let () =
  Alcotest.run "a resource's anchored text"
    [
      ("chosen", List.map choose_case text_anchored_text_cases.cases);
      ( "unpacked",
        Alcotest.test_case "what is wrong with one is said" `Quick faults
        :: List.map unpack_case text_unpack_cases.cases );
      ( "read",
        [
          Alcotest.test_case "gone, then as a new description names it" `Quick
            (missed_once gone);
          Alcotest.test_case "other bytes, then as a new description names it"
            `Quick (missed_once another);
          Alcotest.test_case "gone, and a new description names none" `Quick
            missed_then_none;
          Alcotest.test_case "gone twice" `Quick
            (missed_twice gone gone is_gone);
          Alcotest.test_case "other bytes, then gone" `Quick
            (missed_twice another gone is_gone);
          Alcotest.test_case "other bytes twice" `Quick
            (missed_twice another another is_another);
          Alcotest.test_case "gone, then other bytes" `Quick
            (missed_twice gone another is_another);
          Alcotest.test_case "no anchored text, or refused" `Quick fails_at_once;
        ] );
    ]
