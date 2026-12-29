(* A resource's anchored text, unpacked by every case of Protocol's
   text/unpack-cases.json, and what a read of it makes of each answer. *)

open Eio.Std
open Xynolog
module Unpacked = Protocol_data.Text_unpack_cases

let text_unpack_cases = Protocol_data.text_unpack_cases Protocol_root.root

(* JSON as text, an object's members in the order of their names. *)
let written value = Yojson.Safe.(to_string (sort value))
let of_record value = Yojson.Safe.from_string (Yojson.Raw.to_string value)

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

(* A read of res-1's anchored text: what it gave, what the gateway was asked for
   and what it was to accept, and the codes of the failures told of. *)
type read = {
  gave : (string, string) result;
  asked : (string * string option) list;
  told : string list;
}

let code (failure : Http_wire.failure) = Error_codes.Transport.code failure.code

(* Asks a gateway that answers [status] with [sent] for what [ask] does. *)
let reading ask status sent =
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
  let asked = ref [] and told = ref [] in
  let call ~sw:_ ~meth:_ ~path ~query:_ ~headers ~body:_ =
    asked := !asked @ [ (path, List.assoc_opt "accept" headers) ];
    (status, [], Eio.Flow.string_source sent)
  in
  let http =
    Http_wire.make ~timing:Client_timing.transport_defaults ~clock ~session
      ~key:(fun () -> "no key")
      ~on_error:(fun failure -> told := !told @ [ code failure ])
      ~gateway:Unread_gateway.address ~call ()
  in
  let gave =
    match
      ask http (Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
    with
    | answer -> Ok answer
    | exception Http_wire.Failed failure -> Error (code failure)
  in
  Session.close session;
  { gave; asked = !asked; told = !told }

let reading_text =
  reading (fun http resource ->
      written
        (of_record
           (Records.Anchored_text_answer.to_json
              (Http_wire.anchored_text http resource))))

let says code = Printf.sprintf {|{"error":"No","code":"%s"}|} code

(* A resource's anchored text is one request, for its media type. Why there is
   none is an answer, and no failure. *)
let answers () =
  List.iter
    (fun (status, sent, answer) ->
      let read = reading_text status sent in
      Alcotest.(check (result string string)) sent (Ok answer) read.gave;
      Alcotest.(check (list (pair string (option string))))
        "what was asked for"
        [
          ("/resources/res-1", Some "application/vnd.xynolog.anchored-text+json");
        ]
        read.asked;
      Alcotest.(check (list string)) "the failures told of" [] read.told)
    [
      ( 200,
        {|{"declined":"no-text-layer"}|},
        {|{"declined":"no-text-layer","kind":"declined"}|} );
      (406, says "not-yet", {|{"kind":"not-yet"}|});
      (406, says "no-such-type", {|{"kind":"no-map"}|});
      (404, says "representation", {|{"kind":"no-map"}|});
    ]

(* An answer that does not say there is no text is a failure of the read, and is
   told of as one. *)
let failures () =
  List.iter
    (fun (status, sent, failure) ->
      let read = reading_text status sent in
      Alcotest.(check (result string string)) sent (Error failure) read.gave;
      Alcotest.(check (list string))
        "the failures told of" [ failure ] read.told)
    [
      (404, says "resource", "not-found");
      (404, {|{"error":"No"}|}, "not-found");
      (404, "no such page", "not-found");
      (404, says "not-yet", "not-found");
      (406, {|{"error":"No"}|}, "error");
      (403, says "representation", "forbidden");
      (200, "no text at all", "error");
    ]

let description () =
  let read = reading Http_wire.graph 200 "{}" in
  Alcotest.(check (list (pair string (option string))))
    "what was asked for"
    [ ("/resources/res-1", Some "application/ld+json") ]
    read.asked

let () =
  Alcotest.run "a resource's anchored text"
    [
      ( "unpacked",
        Alcotest.test_case "what is wrong with one is said" `Quick faults
        :: List.map unpack_case text_unpack_cases.cases );
      ( "read",
        [
          Alcotest.test_case "asked for by its media type" `Quick answers;
          Alcotest.test_case "not given, and not said why" `Quick failures;
          Alcotest.test_case "a description, by its own" `Quick description;
        ] );
    ]
