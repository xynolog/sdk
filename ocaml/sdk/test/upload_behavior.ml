(* An upload's bytes are a source each sending opens afresh and releases
   (TRANSPORT-CONTRACT.md § Content and the gateway's own operations).
   Protocol's wire cases upload-unsized-progress and upload-unsized-unanswered
   are held here, for this repository runs no conformance suite, and so is
   each ruling on a source that fails, an empty one, and releasing. *)

open Eio.Std
open Xynolog

(* What a source does when it is opened or read. *)
type behaviour = Gives | Cannot_open | Cannot_read | Cannot_release
type Eio.Exn.Backend.t += Disk

(* What a failed read of a source raises: an Eio.Io, as the network's
   failures are, so a source's failure is told apart by where it rose, not by
   what it is. *)
let unreadable = Eio.Net.err (Eio.Net.Connection_reset Disk)
let unopenable = Failure "the file is gone"
let unreleasable = Failure "the file will not close"

(* Bytes read from the first, counting each release of an opening. *)
module Counted = struct
  type t = {
    bytes : string;
    mutable at : int;
    behaviour : behaviour;
    released : int ref;
  }

  let read_methods = []

  let single_read t buffer =
    if t.behaviour = Cannot_read then raise unreadable;
    if t.at = String.length t.bytes then raise End_of_file;
    let length = min (Cstruct.length buffer) (String.length t.bytes - t.at) in
    Cstruct.blit_from_string t.bytes t.at buffer 0 length;
    t.at <- t.at + length;
    length

  let close t =
    incr t.released;
    if t.behaviour = Cannot_release then raise unreleasable
end

let counted =
  Eio.Resource.handler
    (H (Eio.Resource.Close, Counted.close)
    :: Eio.Resource.bindings (Eio.Flow.Pi.source (module Counted)))

(* A source of [bytes], stating [length], and how many times it has been opened
   and released. *)
let source ?(behaviour = Gives) bytes ~length =
  let opened = ref 0 and released = ref 0 in
  let source : Records.Byte_source.t =
    Produced
      {
        open_ =
          (fun () ->
            incr opened;
            if behaviour = Cannot_open then raise unopenable;
            Eio.Resource.T
              ({ Counted.bytes; at = 0; behaviour; released }, counted));
        length;
      }
  in
  (source, opened, released)

let upload file : Records.Put_binary_request.t =
  {
    name = "No length stated";
    file;
    format = "text/plain";
    storage_uri = "file://uploads/no-length-stated.txt";
    language = None;
    representations = None;
    entity_types = None;
    source_annotation_id = None;
    source_resource_id = None;
    generation_prompt = None;
    originated_from = None;
    instrument = None;
    job_id = None;
    attempt = None;
    is_draft = None;
    clone_token = None;
    archive_original = None;
  }

(* One sending as the gateway saw it: its method and path, its headers, its
   body once read whole, and the Content-Length its headers carry. *)
type sending = {
  route : string * string;
  headers : (string * string) list;
  mutable body : string;
  length : int option;
}

(* A clock and a session on [env]'s clocks, the session's on [sw], whose token
   is renewed as [renewal] says. *)
let started ?(renewal = Session.Refused) ~sw env f =
  let clock =
    Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make [| 1 |])
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> renewal)
      ()
  in
  f ~clock ~session

let run ?renewal f =
  Eio_mock.Backend.run_full @@ fun env ->
  Switch.run @@ fun sw -> started ?renewal ~sw env f

(* As [run], on the host's own clocks and file system. *)
let on_disk f =
  Eio_main.run @@ fun env ->
  Switch.run @@ fun sw -> started ~sw env (f ~fs:(Eio.Stdenv.fs env))

(* A resource of [file], and of [further] files. *)
let resource ?further file http =
  Http_wire.put http { (upload file) with representations = further }

(* Uploads [file], as [send] does, to a gateway whose answer to the [n]th
   sending is [answer n]: what the upload ends with, each sending, each
   progress report and each failure on the error stream. *)
let uploading_with ?(gateway = Unread_gateway.address)
    ?(read = Served_body.text) ?(on_progress = ignore)
    ?(send = resource ?further:None) ~answer file ~clock ~session =
  let sendings = ref [] and progress = ref [] and failures = ref [] in
  let call ~sw:_ ~meth ~path ~query:_ ~headers ~body =
    let length =
      Option.map int_of_string (List.assoc_opt "content-length" headers)
    in
    let sending = { route = (meth, path); headers; body = ""; length } in
    sendings := !sendings @ [ sending ];
    sending.body <- read body;
    answer (List.length !sendings)
  in
  let keys = ref 0 in
  let http =
    Http_wire.make ~timing:Client_timing.transport_defaults ~clock ~session
      ~key:(fun () ->
        incr keys;
        "key-" ^ string_of_int !keys)
      ~on_error:(fun failure -> failures := !failures @ [ failure ])
      ~gateway ~call ()
  in
  let ended =
    match
      send file http ~on_progress:(fun report ->
          on_progress report;
          progress := !progress @ [ report ])
    with
    | answered -> Ok answered
    | exception Http_wire.Failed failure -> Error failure
  in
  (ended, !sendings, !progress, !failures)

let uploading ?renewal ?send ~answer file =
  run ?renewal (uploading_with ?send ~answer file)

let created () = (202, [], Eio.Flow.string_source {|{"resourceId":"uploaded"}|})

(* [text] on either side of the first [part] in it. *)
let cut text part =
  let length = String.length part in
  let rec from at =
    if at + length > String.length text then None
    else if String.sub text at length = part then
      Some
        ( String.sub text 0 at,
          String.sub text (at + length) (String.length text - at - length) )
    else from (at + 1)
  in
  from 0

let contains text part = Option.is_some (cut text part)

(* Each report of bytes sent, in order, with the length each states. *)
let sent progress =
  List.filter_map
    (function
      | Records.Upload_progress.Progress { bytes_uploaded; total_bytes } ->
          Some (bytes_uploaded, total_bytes)
      | Started _ | Finished _ -> None)
    progress

let resolved ?(answer = {|{"resourceId":"uploaded"}|}) = function
  | Ok answered ->
      Alcotest.(check string) "it resolves with the answer" answer answered
  | Error (failure : Http_wire.failure) -> Alcotest.fail failure.message

let check_progress ?(resource = "uploaded") ~bytes ~total progress =
  (match progress with
  | Records.Upload_progress.Started { total_bytes } :: _ ->
      Alcotest.(check (option int))
        "the start states the length" total total_bytes
  | _ -> Alcotest.fail "the upload reports no start first");
  (match List.rev progress with
  | Records.Upload_progress.Finished { resource_id } :: _ ->
      Alcotest.(check string)
        "the end names the resource" resource
        (Identifiers.Resource_id.to_string resource_id)
  | _ -> Alcotest.fail "the upload reports no end last");
  let reports = sent progress in
  List.iter
    (fun (_, total_bytes) ->
      Alcotest.(check (option int))
        "each report states the length" total total_bytes)
    reports;
  let counts = List.map fst reports in
  Alcotest.(check bool)
    "never less than it last said" true
    (List.sort compare counts = counts);
  Alcotest.(check (option int))
    "its last report is all of its sources' bytes"
    (Some (String.length bytes))
    (List.nth_opt (List.rev counts) 0)

let sent_once ~bytes = function
  | [ sending ] ->
      Alcotest.(check bool)
        "every byte is sent" true
        (contains sending.body ("\r\n\r\n" ^ bytes ^ "\r\n"));
      sending
  | _ -> Alcotest.fail "the upload is not sent once"

(* Each part of a form sent with [headers], in order: its name, and what it
   holds. *)
let parts ~headers body =
  let _, boundary =
    Option.get (cut (List.assoc "content-type" headers) "boundary=")
  in
  let delimiter = "\r\n--" ^ boundary in
  let rec from rest =
    match cut rest delimiter with
    | None ->
        Alcotest.(check string) "the form is ended" "--\r\n" rest;
        []
    | Some (part, rest) ->
        let head, held = Option.get (cut part "\r\n\r\n") in
        (List.nth (String.split_on_char '"' head) 1, held) :: from rest
  in
  match cut ("\r\n" ^ body) delimiter with
  | Some ("", rest) -> from rest
  | _ -> Alcotest.fail "the body does not begin with its form"

let sent_parts sending = parts ~headers:sending.headers sending.body

(* The schemas of the gateway's OpenAPI document. *)
let gateway_schemas () =
  let open Yojson.Safe.Util in
  Result.get_ok (Json.read Schema_texts.gateway_openapi)
  |> member "components" |> member "schemas"

(* The members of the upload form [name], as the gateway's OpenAPI document
   lists them: its own, and those of each schema it is made of. *)
let form_members name =
  let open Yojson.Safe.Util in
  let schemas = gateway_schemas () in
  let rec members schema =
    (match member "$ref" schema with
      | `String reference -> named (Filename.basename reference)
      | _ -> [])
    @ (match member "properties" schema with `Null -> [] | own -> keys own)
    @ List.concat_map members
        (match member "allOf" schema with `Null -> [] | all -> to_list all)
  and named name = members (member name schemas) in
  named name

let check_parts = Alcotest.(check (list (pair string string)))

let check_every_member form sent =
  Alcotest.(check (list string))
    "each member of the form is a part under its own name"
    (List.sort compare (form_members form))
    (List.sort compare (List.map fst sent))

(* An upload of every member it can state. *)
let every =
  {|{
  "name": "A name",
  "format": "text/plain",
  "storageUri": "file://a.txt",
  "language": "en",
  "representations": [
    {
      "file": "its outline",
      "format": "text/markdown",
      "rel": "source",
      "storageUri": "file://a.md",
      "language": "fr",
      "instrument": [{ "name": "an outliner" }]
    }
  ],
  "entityTypes": ["Person"],
  "sourceAnnotationId": "a1",
  "sourceResourceId": "r1",
  "generationPrompt": "Write it.",
  "originatedFrom": {
    "address": "https://example.org/a.txt",
    "learned": "read"
  },
  "instrument": [
    {
      "name": "gemma3:27b",
      "provider": "ollama",
      "settings": { "temperature": 0.70, "maxTokens": 5e2, "stream": true }
    },
    { "name": "notes-app", "version": "3.1" }
  ],
  "jobId": "j1",
  "attempt": 2,
  "isDraft": true,
  "cloneToken": "t1",
  "archiveOriginal": false
}|}

let every_member () =
  let input = Result.get_ok (Json.read every) in
  let further added =
    Byte_source.byte_source_of
      Yojson.Safe.Util.(to_string (member "file" added))
  in
  let send file http =
    Http_wire.put http (Upload_request.of_json input ~file ~further)
  in
  let bytes = "its bytes" in
  let ended, sendings, _, _ =
    uploading ~send
      ~answer:(fun _ -> created ())
      (Byte_source.byte_source_of bytes)
  in
  resolved ended;
  let sent = sent_parts (sent_once ~bytes sendings) in
  check_every_member "ResourceUpload" sent;
  check_parts "a text is sent as it is, any other value as its JSON"
    [
      ("name", "A name");
      ("format", "text/plain");
      ("storageUri", "file://a.txt");
      ("language", "en");
      ( "representationFields",
        {|[{"format":"text/markdown","rel":"source","storageUri":"file://a.md","language":"fr","instrument":"[{\"name\":\"an outliner\"}]"}]|}
      );
      ("entityTypes", {|["Person"]|});
      ("sourceAnnotationId", "a1");
      ("sourceResourceId", "r1");
      ("generationPrompt", "Write it.");
      ( "originatedFrom",
        {|{"address":"https://example.org/a.txt","learned":"read"}|} );
      ( "instrument",
        {|[{"name":"gemma3:27b","provider":"ollama","settings":{"temperature":0.7,"maxTokens":500,"stream":true}},{"name":"notes-app","version":"3.1"}]|}
      );
      ("jobId", "j1");
      ("attempt", "2");
      ("isDraft", "true");
      ("cloneToken", "t1");
      ("archiveOriginal", "false");
      ("file", bytes);
      ("representation", "its outline");
    ]
    sent

let unstated_members () =
  let bytes = "its bytes" in
  List.iter
    (fun further ->
      let ended, sendings, _, _ =
        uploading ~send:(resource ?further)
          ~answer:(fun _ -> created ())
          (Byte_source.byte_source_of bytes)
      in
      resolved ended;
      check_parts "a member the upload does not state is not sent"
        [
          ("name", "No length stated");
          ("format", "text/plain");
          ("storageUri", "file://uploads/no-length-stated.txt");
          ("file", bytes);
        ]
        (sent_parts (sent_once ~bytes sendings)))
    [ None; Some [] ]

let unsized_progress () =
  let bytes = "no length stated, every byte sent" in
  let file, opened, released = source bytes ~length:None in
  let ended, sendings, progress, failures =
    uploading ~answer:(fun _ -> created ()) file
  in
  resolved ended;
  check_progress ~bytes ~total:None progress;
  let sending = sent_once ~bytes sendings in
  Alcotest.(check (option int))
    "it is sent with no Content-Length" None sending.length;
  Alcotest.(check int) "the source is opened once" 1 !opened;
  Alcotest.(check int) "each opening is released" !opened !released;
  Alcotest.(check int) "nothing is reported" 0 (List.length failures)

let key sending = List.assoc_opt "Idempotency-Key" sending.headers

let unsized_unanswered () =
  let bytes = "opened again, sent whole, recorded once" in
  let file, opened, released = source bytes ~length:None in
  let ended, sendings, _, failures =
    uploading ~answer:(function 1 -> raise End_of_file | _ -> created ()) file
  in
  resolved ended;
  Alcotest.(check int) "it is sent twice" 2 (List.length sendings);
  Alcotest.(check int) "each sending opens the source afresh" 2 !opened;
  Alcotest.(check int) "each opening is released" !opened !released;
  List.iter
    (fun sending ->
      Alcotest.(check (option int))
        "it is sent with no Content-Length" None sending.length;
      Alcotest.(check bool)
        "each sending has every byte" true
        (contains sending.body ("\r\n\r\n" ^ bytes ^ "\r\n")))
    sendings;
  (match sendings with
  | [ first; second ] ->
      Alcotest.(check bool) "it carries a key" true (Option.is_some (key first));
      Alcotest.(check (option string))
        "the resend has the key it was sent with" (key first) (key second)
  | _ -> ());
  Alcotest.(check int) "nothing is reported" 0 (List.length failures)

let sized () =
  let bytes = "a length stated" in
  let file, opened, released =
    source bytes ~length:(Some (String.length bytes))
  in
  let ended, sendings, progress, _ =
    uploading ~answer:(fun _ -> created ()) file
  in
  resolved ended;
  check_progress ~bytes ~total:(Some (String.length bytes)) progress;
  let sending = sent_once ~bytes sendings in
  Alcotest.(check (option int))
    "its Content-Length is the body's"
    (Some (String.length sending.body))
    sending.length;
  Alcotest.(check int) "each opening is released" !opened !released

(* What an upload's request is sent to is the whole path of its URL, as a URL
   states it: the gateway's own, less the slash at its end, and then the
   operation's. *)
let under_the_gateways_path () =
  let file, _, _ = source "bytes" ~length:None in
  let _, sendings, _, _ =
    run
      (uploading_with ~gateway:"http://gateway.test/a%20kb/"
         ~answer:(fun _ -> created ())
         file)
  in
  Alcotest.(check (list (pair string string)))
    "where it is sent"
    [ ("POST", "/a%20kb/resources") ]
    (List.map (fun sending -> sending.route) sendings)

let empty ~length () =
  let file, _, _ = source "" ~length in
  let ended, _, progress, _ = uploading ~answer:(fun _ -> created ()) file in
  resolved ended;
  check_progress ~bytes:"" ~total:length progress;
  match progress with
  | [ Started _; Progress { bytes_uploaded = 0; _ }; Finished _ ] -> ()
  | _ -> Alcotest.fail "an empty source reports started, 0 bytes, then its end"

(* The upload ends with a failure of its source: [Error], in words saying so
   and with [cause], reported on the error stream, sent [sends] times and never
   again, and each opening made released. *)
let failed_source ~sends ~cause (ended, sendings, _, failures) ~opened ~released
    =
  (match ended with
  | Ok _ -> Alcotest.fail "an upload whose source failed resolves"
  | Error (failure : Http_wire.failure) ->
      Alcotest.(check bool)
        "it fails as error" true
        (failure.code = Error_codes.Transport.Error);
      Alcotest.(check bool)
        "it says the source failed" true
        (contains failure.message "The upload's source");
      Alcotest.(check bool)
        "it carries the source's cause" true (failure.cause = cause);
      Alcotest.(check int)
        "it is reported on the error stream" 1 (List.length failures));
  Alcotest.(check int) "it is not sent again" sends (List.length sendings);
  Alcotest.(check int) "it is opened once" 1 !opened;
  Alcotest.(check int)
    "each opening made is released"
    (Bool.to_int (sends > 0))
    !released

let cannot_open () =
  let file, opened, released =
    source ~behaviour:Cannot_open "never read" ~length:None
  in
  failed_source ~sends:0 ~cause:(Some unopenable)
    (uploading ~answer:(fun _ -> created ()) file)
    ~opened ~released

let cannot_read () =
  let file, opened, released =
    source ~behaviour:Cannot_read "never read" ~length:None
  in
  failed_source ~sends:1 ~cause:(Some unreadable)
    (uploading ~answer:(fun _ -> created ()) file)
    ~opened ~released

let short () =
  let bytes = "fewer than stated" in
  let file, opened, released =
    source bytes ~length:(Some (String.length bytes + 5))
  in
  failed_source ~sends:1 ~cause:None
    (uploading ~answer:(fun _ -> created ()) file)
    ~opened ~released

let long () =
  let bytes = "more than stated" in
  let file, opened, released =
    source bytes ~length:(Some (String.length bytes - 3))
  in
  failed_source ~sends:1 ~cause:None
    (uploading ~answer:(fun _ -> created ()) file)
    ~opened ~released

(* A sending whose opening cannot be released ends as it would have: the
   release's failure is reported as error, never raised. *)
let unreleased failures =
  match failures with
  | [ (failure : Http_wire.failure) ] ->
      Alcotest.(check bool)
        "the release's failure is error" true
        (failure.code = Error_codes.Transport.Error);
      Alcotest.(check bool)
        "it says the source failed" true
        (contains failure.message "The upload's source");
      Alcotest.(check bool)
        "it carries the release's cause" true
        (failure.cause = Some unreleasable)
  | _ -> Alcotest.fail "the release's failure is not reported once"

let cannot_release () =
  let bytes = "sent, never closed" in
  let file, opened, released =
    source ~behaviour:Cannot_release bytes ~length:None
  in
  let ended, sendings, progress, failures =
    uploading ~answer:(fun _ -> created ()) file
  in
  resolved ended;
  check_progress ~bytes ~total:None progress;
  ignore (sent_once ~bytes sendings);
  unreleased failures;
  Alcotest.(check int) "its opening is released" !opened !released

(* A sending the network lost, whose opening then cannot be released: the
   network's failure stands, so it is sent again, and then answered. *)
let lost_and_unreleasable () =
  let file, opened, released =
    source ~behaviour:Cannot_release "lost, never closed" ~length:None
  in
  let ended, sendings, _, failures =
    uploading ~answer:(function 1 -> raise End_of_file | _ -> created ()) file
  in
  resolved ended;
  Alcotest.(check int) "it is sent again" 2 (List.length sendings);
  Alcotest.(check int)
    "each release's failure is reported" 2 (List.length failures);
  List.iter (fun failure -> unreleased [ failure ]) failures;
  Alcotest.(check int) "each opening is released" !opened !released

(* A sending the gateway refused, whose opening cannot be released: the
   refusal stands. *)
let refused_and_unreleasable () =
  let file, _, _ =
    source ~behaviour:Cannot_release "refused, never closed" ~length:None
  in
  let ended, sendings, _, failures =
    uploading
      ~answer:(fun _ -> (400, [], Eio.Flow.string_source {|{"error":"no"}|}))
      file
  in
  (match ended with
  | Ok _ -> Alcotest.fail "a refused upload resolves"
  | Error failure ->
      Alcotest.(check (option int))
        "the refusal stands" (Some 400) failure.status);
  Alcotest.(check int) "it is sent once" 1 (List.length sendings);
  match failures with
  | [ release; refusal ] ->
      unreleased [ release ];
      Alcotest.(check (option int))
        "the refusal is reported" (Some 400) refusal.status
  | _ -> Alcotest.fail "the release and the refusal are not each reported"

let network () =
  let file, opened, released = source "lost twice" ~length:None in
  let ended, sendings, _, failures =
    uploading ~answer:(fun _ -> raise End_of_file) file
  in
  (match ended with
  | Ok _ -> Alcotest.fail "an upload never answered resolves"
  | Error failure ->
      Alcotest.(check bool)
        "it fails as unavailable" true
        (failure.code = Error_codes.Transport.Unavailable);
      Alcotest.(check int)
        "it is reported on the error stream" 1 (List.length failures));
  Alcotest.(check int) "it is sent once more" 2 (List.length sendings);
  Alcotest.(check int) "each sending opens the source" 2 !opened;
  Alcotest.(check int) "each opening is released" !opened !released

(* The caller cancels the upload once the gateway is waiting: with none of its
   body read, or [mid_body], with 4 of its source's bytes read. *)
let cancelled ~mid_body () =
  let file, opened, released = source "abandoned" ~length:None in
  let reported = ref [] in
  run @@ fun ~clock ~session ->
  let entered, enter = Promise.create () in
  let never, _ = Promise.create () in
  let call ~sw:_ ~meth:_ ~path:_ ~query:_ ~headers:_ ~body =
    if mid_body then (
      ignore (Eio.Flow.single_read body (Cstruct.create 65536));
      ignore (Eio.Flow.single_read body (Cstruct.create 4)));
    Promise.resolve enter ();
    Promise.await never
  in
  let http =
    Http_wire.make ~timing:Client_timing.transport_defaults ~clock ~session
      ~key:(fun () -> "key")
      ~on_error:(fun _ -> Alcotest.fail "a cancelled upload reports a failure")
      ~gateway:Unread_gateway.address ~call ()
  in
  Fiber.first
    (fun () ->
      ignore
        (resource file http ~on_progress:(fun report ->
             reported := report :: !reported)))
    (fun () -> Promise.await entered);
  if mid_body then
    Alcotest.(check (list (pair int (option int))))
      "it reports what the gateway read of the source"
      [ (4, None) ]
      (sent !reported);
  Alcotest.(check int) "the source is opened" 1 !opened;
  Alcotest.(check int) "a cancelled sending releases its opening" 1 !released

(* The strokes a picture was drawn as, and the words written on it: files of
   its resource beside its display. *)
let strokes = "\x00\x01\x02\x03\xfe\xfd\xfc\xff"

let drawing file : Records.Put_representation_request.t =
  {
    file;
    format = "application/vnd.apple.drawing";
    rel = Source;
    storage_uri = "file://uploads/sketch.drawing";
    language = None;
    instrument = None;
  }

let words = "Las palabras"

let reader =
  Result.get_ok
    (Records.Instrument.to_model
       {
         name = "tesseract";
         provider = None;
         version = Some "5.5";
         settings = None;
       })

let written file : Records.Put_representation_request.t =
  {
    file;
    format = "text/plain";
    rel = Other;
    storage_uri = "file://uploads/sketch.txt";
    language = Some "es";
    instrument = Some [ reader ];
  }

(* The gateway never answers the first sending, so that every source is opened
   and sent twice, and its bytes counted from the first again. [length] is what
   the last source states of its own. *)
let further_files ~length () =
  let picture = "the picture" in
  let stated bytes = Some (String.length bytes) in
  let file, opened, released = source picture ~length:(stated picture) in
  let second, second_opened, second_released =
    source strokes ~length:(stated strokes)
  in
  let third, third_opened, third_released = source words ~length in
  let ended, sendings, progress, failures =
    uploading
      ~send:(resource ~further:[ drawing second; written third ])
      ~answer:(function 1 -> raise End_of_file | _ -> created ())
      file
  in
  resolved ended;
  let bytes = picture ^ strokes ^ words in
  check_progress ~bytes
    ~total:(Option.map (fun _ -> String.length bytes) length)
    progress;
  Alcotest.(check int) "it is sent twice" 2 (List.length sendings);
  List.iter
    (fun sending ->
      check_parts "each file is a part, in the order given, after its fields"
        [
          ("name", "No length stated");
          ("format", "text/plain");
          ("storageUri", "file://uploads/no-length-stated.txt");
          ( "representationFields",
            {|[{"format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://uploads/sketch.drawing"},{"format":"text/plain","rel":"other","storageUri":"file://uploads/sketch.txt","language":"es","instrument":"[{\"name\":\"tesseract\",\"version\":\"5.5\"}]"}]|}
          );
          ("file", picture);
          ("representation", strokes);
          ("representation", words);
        ]
        (sent_parts sending);
      Alcotest.(check (option int))
        "its Content-Length is the body's, when every source states its length"
        (Option.map (fun _ -> String.length sending.body) length)
        sending.length)
    sendings;
  List.iter
    (fun (opened, released) ->
      Alcotest.(check int) "each sending opens each source" 2 !opened;
      Alcotest.(check int) "each opening is released" 2 !released)
    [
      (opened, released);
      (second_opened, second_released);
      (third_opened, third_released);
    ];
  Alcotest.(check int) "nothing is reported" 0 (List.length failures)

(* A further file's source fails as the display's does, and the display's
   opening is released. *)
let further_fails behaviour ~sends ~cause () =
  let file, opened, released = source "the picture" ~length:None in
  let second, second_opened, second_released =
    source ~behaviour strokes ~length:None
  in
  failed_source ~sends ~cause:(Some cause)
    (uploading
       ~send:(resource ~further:[ drawing second ])
       ~answer:(fun _ -> created ())
       file)
    ~opened:second_opened ~released:second_released;
  Alcotest.(check int) "the display's source is opened" 1 !opened;
  Alcotest.(check int) "its opening is released" 1 !released

(* A further file that cannot be opened, once the display's opening is made
   and cannot be released: each is reported, and the upload fails as its
   source did. *)
let further_unopenable_and_unreleasable () =
  let file, _, released =
    source ~behaviour:Cannot_release "the picture" ~length:None
  in
  let second, _, _ = source ~behaviour:Cannot_open strokes ~length:None in
  let ended, sendings, _, failures =
    uploading
      ~send:(resource ~further:[ drawing second ])
      ~answer:(fun _ -> created ())
      file
  in
  Alcotest.(check int) "it is never sent" 0 (List.length sendings);
  Alcotest.(check int) "the display's opening is released" 1 !released;
  match (ended, failures) with
  | Error (failure : Http_wire.failure), [ release; reported ] ->
      Alcotest.(check bool)
        "it carries the source's cause" true
        (failure.cause = Some unopenable);
      unreleased [ release ];
      Alcotest.(check bool) "its failure is reported" true (reported = failure)
  | _ -> Alcotest.fail "the release and the source are not each reported"

let added_answer =
  {|{"representation":{"mediaType":"application/vnd.apple.drawing","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","storageUri":"file://uploads/sketch.drawing","byteSize":8,"rel":"source"}}|}

let added () = (202, [], Eio.Flow.string_source added_answer)

(* Uploads [file] as the drawing of the resource res-1. *)
let to_resource file http =
  Http_wire.put_representation http
    (Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
    (drawing file)

let representation () =
  let file, opened, released =
    source strokes ~length:(Some (String.length strokes))
  in
  let ended, sendings, progress, failures =
    uploading ~send:to_resource ~answer:(fun _ -> added ()) file
  in
  resolved ~answer:added_answer ended;
  check_progress ~resource:"res-1" ~bytes:strokes
    ~total:(Some (String.length strokes))
    progress;
  let sending = sent_once ~bytes:strokes sendings in
  Alcotest.(check (pair string string))
    "it is sent to its resource's representations"
    ("POST", "/resources/res-1/representations")
    sending.route;
  Alcotest.(check bool) "it carries a key" true (Option.is_some (key sending));
  check_parts "its form"
    [
      ("format", "application/vnd.apple.drawing");
      ("rel", "source");
      ("storageUri", "file://uploads/sketch.drawing");
      ("file", strokes);
    ]
    (sent_parts sending);
  Alcotest.(check int) "each opening is released" !opened !released;
  Alcotest.(check int) "nothing is reported" 0 (List.length failures)

let representation_every_member () =
  let send file http =
    Http_wire.put_representation http
      (Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
      (written file)
  in
  let ended, sendings, _, _ =
    uploading ~send
      ~answer:(fun _ -> added ())
      (Byte_source.byte_source_of words)
  in
  resolved ~answer:added_answer ended;
  let sent = sent_parts (sent_once ~bytes:words sendings) in
  check_every_member "RepresentationUpload" sent;
  check_parts "each member as it is stated"
    [
      ("format", "text/plain");
      ("rel", "other");
      ("storageUri", "file://uploads/sketch.txt");
      ("language", "es");
      ("instrument", {|[{"name":"tesseract","version":"5.5"}]|});
      ("file", words);
    ]
    sent

(* An anchored text's form states its type and its role, which no caller says,
   and what it was read from. Its file is named by that role. An empty language
   is none, and what is not given is not sent. *)
let anchored_text () =
  let packed = {|{"declined":"no-text-layer"}|} in
  let format = "application/vnd.xynolog.anchored-text+json" in
  let sent request =
    let send file http =
      Http_wire.put_anchored_text http
        (Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
        (request file)
    in
    let ended, sendings, _, _ =
      uploading ~send
        ~answer:(fun _ -> added ())
        (Byte_source.byte_source_of packed)
    in
    resolved ~answer:added_answer ended;
    let sending = sent_once ~bytes:packed sendings in
    Alcotest.(check (pair string string))
      "it is sent to its resource's representations"
      ("POST", "/resources/res-1/representations")
      sending.route;
    Alcotest.(check bool)
      "its file states the role it is named by, and its type" true
      (contains sending.body
         ("name=\"file\"; filename=\"anchored-text\"\r\nContent-Type: " ^ format
        ^ "\r\n\r\n"));
    sent_parts sending
  in
  let least file : Records.Put_anchored_text_request.t =
    {
      file;
      content_checksum = "9f86d081";
      replaces = None;
      job_id = None;
      attempt = None;
      language = Some "";
      instrument = None;
    }
  in
  let stated =
    [
      ("format", format);
      ("rel", "anchored-text");
      ("contentChecksum", "9f86d081");
    ]
  in
  check_parts "what is not given is not sent"
    (stated @ [ ("file", packed) ])
    (sent least);
  let whole =
    sent (fun file ->
        {
          (least file) with
          replaces = Some "60303ae2";
          job_id = Some (Result.get_ok (Identifiers.Job_id.of_string "job-1"));
          attempt = Some (Job_attempt 2);
          language = Some "es";
          instrument = Some [ reader ];
        })
  in
  check_every_member "AnchoredTextUpload" whole;
  check_parts "each member as it is stated"
    (stated
    @ [
        ("replaces", "60303ae2");
        ("jobId", "job-1");
        ("attempt", "2");
        ("language", "es");
        ("instrument", {|[{"name":"tesseract","version":"5.5"}]|});
        ("file", packed);
      ])
    whole

(* The gateway turns the first sending away as [turned_away] does, and takes
   the second, sent with [token]. *)
let representation_sent_again ~turned_away ~token () =
  let file, opened, released = source strokes ~length:None in
  let ended, sendings, progress, failures =
    uploading ~renewal:(Session.Renewed "renewed") ~send:to_resource
      ~answer:(function 1 -> turned_away () | _ -> added ())
      file
  in
  resolved ~answer:added_answer ended;
  check_progress ~resource:"res-1" ~bytes:strokes ~total:None progress;
  (match sendings with
  | [ first; second ] ->
      Alcotest.(check (option string))
        "it has the key it was sent with" (key first) (key second);
      Alcotest.(check (option string))
        "it is sent with the token held"
        (Some ("Bearer " ^ token))
        (List.assoc_opt "authorization" second.headers);
      check_parts "it is sent whole" (sent_parts first) (sent_parts second)
  | _ -> Alcotest.fail "the upload is not sent twice");
  Alcotest.(check int) "each sending opens the source" 2 !opened;
  Alcotest.(check int) "each opening is released" 2 !released;
  Alcotest.(check int) "nothing is reported" 0 (List.length failures)

let representation_unnamed () =
  let ended, _, progress, failures =
    uploading ~send:to_resource
      ~answer:(fun _ -> created ())
      (Byte_source.byte_source_of strokes)
  in
  (match ended with
  | Ok _ -> Alcotest.fail "an answer that names no representation resolves"
  | Error failure ->
      Alcotest.(check string)
        "it says what the answer lacks"
        "The gateway's answer to the upload names no representation"
        failure.message);
  Alcotest.(check int)
    "it is reported on the error stream" 1 (List.length failures);
  Alcotest.(check bool)
    "it reports no end" false
    (List.exists
       (function Records.Upload_progress.Finished _ -> true | _ -> false)
       progress)

let conversation = Result.get_ok (Identifiers.Conversation_id.of_string "c-1")
let turn id = Result.get_ok (Identifiers.Turn_id.of_string id)

(* A message that states every member it can. *)
let answer file : Records.Put_message_request.t =
  {
    name = "In the hills";
    file;
    format = "text/markdown";
    prior_turn_id = Some (turn "t-1");
    run_id = Some (Result.get_ok (Identifiers.Run_id.of_string "run-1"));
    instrument = Some [ reader ];
  }

(* A message that states only what it must. *)
let question file =
  { (answer file) with prior_turn_id = None; run_id = None; instrument = None }

let message of_file file http =
  Http_wire.put_message http conversation (turn "t-2") (of_file file)

let given_text made_as file http =
  Http_wire.put_given_text http { made_as; file }

(* What heads the file's part of [sending]'s form, after its name. *)
let file_head sending =
  let _, after = Option.get (cut sending.body "name=\"file\"") in
  fst (Option.get (cut after "\r\n\r\n"))

let headed ~filename ~media_type =
  "; filename=\"" ^ filename ^ "\"\r\nContent-Type: " ^ media_type

(* An upload whose route takes no key, sent once: to [route], the members of
   its [form] it states in the form's order, each holding what [members] has
   for it, and its file's part under [head]. *)
let unkeyed ~send ~form ~route ~members ~head () =
  let bytes = "It begins in the hills." in
  let file, opened, released =
    source bytes ~length:(Some (String.length bytes))
  in
  let ended, sendings, progress, failures =
    uploading ~send ~answer:(fun _ -> created ()) file
  in
  resolved ended;
  check_progress ~bytes ~total:(Some (String.length bytes)) progress;
  let sending = sent_once ~bytes sendings in
  Alcotest.(check (pair string string)) "its route" route sending.route;
  Alcotest.(check (option string)) "it carries no key" None (key sending);
  let members = ("file", bytes) :: members in
  check_parts "each member it states, in the form's order"
    (List.filter_map
       (fun member ->
         Option.map
           (fun value -> (member, value))
           (List.assoc_opt member members))
       (form_members form))
    (sent_parts sending);
  Alcotest.(check string) "its file's part" head (file_head sending);
  Alcotest.(check int) "each opening is released" !opened !released;
  Alcotest.(check int) "nothing is reported" 0 (List.length failures)

let to_turn = ("PUT", "/conversations/c-1/turns/t-2")

let message_every_member () =
  let members =
    [
      ("name", "In the hills");
      ("format", "text/markdown");
      ("priorTurnId", "t-1");
      ("runId", "run-1");
      ("instrument", {|[{"name":"tesseract","version":"5.5"}]|});
    ]
  in
  Alcotest.(check (list string))
    "each member of the form is stated"
    (List.sort compare (form_members "MessageUpload"))
    (List.sort compare ("file" :: List.map fst members));
  unkeyed ~send:(message answer) ~form:"MessageUpload" ~route:to_turn ~members
    ~head:(headed ~filename:"In the hills" ~media_type:"text/markdown")
    ()

let message_unstated_members =
  unkeyed ~send:(message question) ~form:"MessageUpload" ~route:to_turn
    ~members:[ ("name", "In the hills"); ("format", "text/markdown") ]
    ~head:(headed ~filename:"In the hills" ~media_type:"text/markdown")

(* A message's name is its file's, whose part's header it can neither end nor
   add a line to. *)
let message_name_escaped =
  let name = "\"Where?\" \\ she\r\nasked" in
  unkeyed
    ~send:(message (fun file -> { (question file) with name }))
    ~form:"MessageUpload" ~route:to_turn
    ~members:[ ("name", name); ("format", "text/markdown") ]
    ~head:
      (headed ~filename:{|\"Where?\" \\ she%0D%0Aasked|}
         ~media_type:"text/markdown")

let message_format_of_two_lines () =
  let file, opened, _ = source "never sent" ~length:None in
  let ended, sendings, _, failures =
    uploading
      ~send:
        (message (fun file ->
             { (question file) with format = "text/plain\r\nX-Added: 1" }))
      ~answer:(fun _ -> created ())
      file
  in
  (match ended with
  | Ok _ -> Alcotest.fail "a message whose format is two lines resolves"
  | Error (failure : Http_wire.failure) ->
      Alcotest.(check bool)
        "it fails as error" true
        (failure.code = Error_codes.Transport.Error));
  Alcotest.(check int)
    "it is reported on the error stream" 1 (List.length failures);
  Alcotest.(check int) "it is never sent" 0 (List.length sendings);
  Alcotest.(check int) "its source is never opened" 0 !opened

let given_text_every_member (made_as, word, media_type) =
  Alcotest.(check (list string))
    "each member of the form is stated" [ "file"; "madeAs" ]
    (List.sort compare (form_members "GivenTextUpload"));
  unkeyed ~send:(given_text made_as) ~form:"GivenTextUpload"
    ~route:("POST", "/given-texts")
    ~members:[ ("madeAs", word) ]
    ~head:(headed ~filename:word ~media_type)
    ()

let given_texts () =
  let texts =
    [
      (Enums.Given_text_kind.Instructions, "instructions", "text/plain");
      (Tool_definitions, "tool-definitions", "application/json");
    ]
  in
  let kinds =
    let open Yojson.Safe.Util in
    gateway_schemas () |> member "GivenTextKind" |> member "enum" |> to_list
    |> List.map to_string
  in
  Alcotest.(check (list string))
    "each kind there is" kinds
    (List.map (fun (_, word, _) -> word) texts);
  List.iter given_text_every_member texts

let lost () = raise End_of_file
let unavailable () = (503, [], Eio.Flow.string_source {|{"error":"later"}|})
let refused () = (401, [], Eio.Flow.string_source {|{"error":"no"}|})

(* The gateway turns the first sending away as [turned_away] does, and takes
   the second, sent with [token]: the same upload, which carries no key. *)
let unkeyed_sent_again ~send ~turned_away ~token () =
  let bytes = "It begins in the hills." in
  let file, opened, released = source bytes ~length:None in
  let ended, sendings, progress, failures =
    uploading ~renewal:(Session.Renewed "renewed") ~send
      ~answer:(function 1 -> turned_away () | _ -> created ())
      file
  in
  resolved ended;
  check_progress ~bytes ~total:None progress;
  (match sendings with
  | [ first; second ] ->
      Alcotest.(check (pair string string))
        "it is sent where it was sent" first.route second.route;
      Alcotest.(check string) "it is sent whole" first.body second.body;
      Alcotest.(check (list (option string)))
        "neither carries a key" [ None; None ]
        [ key first; key second ];
      Alcotest.(check (option string))
        "it is sent with the token held"
        (Some ("Bearer " ^ token))
        (List.assoc_opt "authorization" second.headers)
  | _ -> Alcotest.fail "the upload is not sent twice");
  Alcotest.(check int) "each sending opens the source" 2 !opened;
  Alcotest.(check int) "each opening is released" 2 !released;
  Alcotest.(check int) "nothing is reported" 0 (List.length failures)

(* A given text is neither keyed nor put, so one the gateway may have taken is
   not sent again: it ends as its last sending did, after as many sendings as
   there are [answers]. *)
let given_text_not_sent_again answers () =
  let file, opened, released = source "Answer briefly." ~length:None in
  let ended, sendings, _, failures =
    uploading ~renewal:(Session.Renewed "renewed")
      ~send:(given_text Instructions)
      ~answer:(fun n ->
        match List.nth_opt answers (n - 1) with
        | Some answer -> answer ()
        | None -> created ())
      file
  in
  (match ended with
  | Ok _ -> Alcotest.fail "a given text the gateway did not take resolves"
  | Error (failure : Http_wire.failure) ->
      Alcotest.(check bool)
        "it fails as unavailable" true
        (failure.code = Error_codes.Transport.Unavailable));
  let sends = List.length answers in
  Alcotest.(check int) "it is not sent again" sends (List.length sendings);
  Alcotest.(check int) "each sending opens the source" sends !opened;
  Alcotest.(check int) "each opening is released" sends !released;
  Alcotest.(check int)
    "it is reported on the error stream" 1 (List.length failures)

(* What an upload's form states of [added_file]: its representationFields, sent
   with a new resource, and its member [name], added to one there is. *)
let stated added_file name =
  let sent send ~answer =
    let ended, sendings, _, _ =
      uploading ~send
        ~answer:(fun _ -> answer ())
        (Byte_source.byte_source_of words)
    in
    Alcotest.(check bool) "it resolves" true (Result.is_ok ended);
    sent_parts (sent_once ~bytes:words sendings)
  in
  ( List.assoc_opt "representationFields"
      (sent (resource ~further:[ added_file ]) ~answer:created),
    List.assoc_opt name
      (sent
         (fun _ http ->
           Http_wire.put_representation http
             (Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
             added_file)
         ~answer:added) )

let check_stated = Alcotest.(check (pair (option string) (option string)))

(* An empty language is none, of a file sent with its resource and of one added
   to it. *)
let empty_language () =
  check_stated "neither form states one"
    ( Some
        {|[{"format":"text/plain","rel":"other","storageUri":"file://uploads/sketch.txt","instrument":"[{\"name\":\"tesseract\",\"version\":\"5.5\"}]"}]|},
      None )
    (stated
       { (written (Byte_source.byte_source_of words)) with language = Some "" }
       "language")

(* An empty instrument is sent as it is given, for the gateway to refuse: a
   resource's, that of a file sent with it, and that of one added to it. *)
let empty_instrument () =
  check_stated "each form states it"
    ( Some
        {|[{"format":"text/plain","rel":"other","storageUri":"file://uploads/sketch.txt","language":"es","instrument":"[]"}]|},
      Some "[]" )
    (stated
       {
         (written (Byte_source.byte_source_of words)) with
         instrument = Some [];
       }
       "instrument");
  let _, sendings, _, _ =
    uploading
      ~send:(fun file http ->
        Http_wire.put http { (upload file) with instrument = Some [] })
      ~answer:(fun _ -> created ())
      (Byte_source.byte_source_of words)
  in
  Alcotest.(check (option string))
    "a resource's form states it" (Some "[]")
    (List.assoc_opt "instrument" (sent_parts (sent_once ~bytes:words sendings)))

(* A client's uploads, each awaited: what the gateway answered, after the
   progress that ends with the resource. A clone's format is its source's
   display's, wherever the source lists it. *)
let through_a_client () =
  run @@ fun ~clock ~session ->
  Switch.run @@ fun sw ->
  let forms = ref [] in
  let content ~meth:_ ~path ~query:_ ~headers ~body =
    forms := !forms @ [ (path, parts ~headers body) ];
    if path = "/resources" then created () else added ()
  in
  let source_resource =
    Result.get_ok
      (Json.read
         {|{"response":{"sourceResource":{"@context":"https://schema.org","@id":"res-1","name":"A page","representations":[{"mediaType":"image/png","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","rel":"thumbnail"},{"mediaType":"text/markdown","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","rel":"display"}]},"expiresAt":"2030-01-01T00:00:00.000Z"}}|})
  in
  let respond ~channel _ =
    if channel = "yield:clone-resource-requested" then
      Some ("yield:clone-resource-result", source_resource)
    else None
  in
  let serial = ref 0 in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"uploads"
      ~key:(fun () ->
        incr serial;
        "key-" ^ string_of_int !serial)
      ~gateway:Unread_gateway.address
      ~call:
        (Testing.call ~content
           (Testing.transport ~sw ~clock ~schedule:[] ~respond))
      ~global:Bus_registry.bridged_channels ~on_event:ignore ()
  in
  let awaited start =
    let progress = ref [] in
    let ended =
      Upload.await
        (start ~on_progress:(fun report -> progress := !progress @ [ report ]))
    in
    match ended with
    | Ok answer -> (answer, !progress)
    | Error (failure : Request_failure.t) -> Alcotest.fail failure.message
  in
  let created, progress =
    awaited
      (Client.Yield.resource client
         (upload (Byte_source.byte_source_of "the picture")))
  in
  Alcotest.(check string)
    "yield.resource gives the new resource's id" "uploaded" created.resource_id;
  check_progress ~bytes:"the picture"
    ~total:(Some (String.length "the picture"))
    progress;
  let ({ representation } : Records.Add_representation_response.t), progress =
    awaited
      (Client.Yield.representation client
         (Result.get_ok (Identifiers.Resource_id.of_string created.resource_id))
         (drawing (Byte_source.byte_source_of strokes)))
  in
  Alcotest.(check (triple string (option string) (option int)))
    "yield.representation gives the representation as the resource holds it"
    ( "application/vnd.apple.drawing",
      Some "file://uploads/sketch.drawing",
      Some 8 )
    ( representation.media_type,
      representation.storage_uri,
      representation.byte_size );
  Alcotest.(check bool)
    "and what it is for" true
    (representation.rel = Some Source);
  check_progress ~bytes:strokes ~total:(Some (String.length strokes)) progress;
  (match
     Client.Yield.create_from_token client
       {
         token = "t1";
         name = "A copy";
         content = "copied";
         storage_uri = "file://drafts/second.md";
         instrument = None;
         archive_original = None;
       }
   with
  | Ok copy ->
      Alcotest.(check string)
        "yield.createFromToken gives the copy's id" "uploaded" copy.resource_id
  | Error failure -> Alcotest.fail failure.message);
  Alcotest.(check (list (pair string (option string))))
    "each upload's path and format"
    [
      ("/resources", Some "text/plain");
      ( "/resources/uploaded/representations",
        Some "application/vnd.apple.drawing" );
      ("/resources", Some "text/markdown");
    ]
    (List.map
       (fun (path, parts) -> (path, List.assoc_opt "format" parts))
       !forms);
  Client.close client;
  Client.await_closed client

(* A file of [bytes] the host holds, at a fresh path. *)
let held_file ~fs bytes =
  let name = Filename.temp_file "held" ".bin" in
  let path = Eio.Path.(fs / name) in
  Eio.Path.save ~create:(`Or_truncate 0o600) path bytes;
  (name, path)

(* How many of this process's open files are [name]. *)
let open_files name =
  Array.fold_left
    (fun count fd ->
      match Unix.readlink ("/proc/self/fd/" ^ fd) with
      | target when target = name -> count + 1
      | _ -> count
      | exception Unix.Unix_error _ -> count)
    0
    (Sys.readdir "/proc/self/fd")

let held_sent_again () =
  on_disk @@ fun ~fs ~clock ~session ->
  let bytes = String.init 10_000 (fun i -> Char.chr (97 + (i mod 26))) in
  let name, path = held_file ~fs bytes in
  let open_while_sent = ref [] in
  let ended, sendings, progress, failures =
    uploading_with ~clock ~session (Held path) ~answer:(fun n ->
        open_while_sent := !open_while_sent @ [ open_files name ];
        if n = 1 then raise End_of_file else created ())
  in
  resolved ended;
  check_progress ~bytes ~total:(Some (String.length bytes)) progress;
  Alcotest.(check int) "it is sent again" 2 (List.length sendings);
  List.iter
    (fun sending ->
      Alcotest.(check bool)
        "each sending reads the file from its first byte" true
        (contains sending.body ("\r\n\r\n" ^ bytes ^ "\r\n"));
      Alcotest.(check (option int))
        "its Content-Length is the body's"
        (Some (String.length sending.body))
        sending.length)
    sendings;
  Alcotest.(check (list int))
    "each sending opens the file" [ 1; 1 ] !open_while_sent;
  Alcotest.(check int) "each opening is closed" 0 (open_files name);
  Alcotest.(check int) "nothing is reported" 0 (List.length failures)

(* A held file the upload cannot open: [Error], its cause what the file system
   raised, reported once, never sent, and nothing of it left open. *)
let held_failed name (ended, sendings, _, failures) =
  (match ended with
  | Ok _ -> Alcotest.fail "an upload whose file failed resolves"
  | Error (failure : Http_wire.failure) ->
      Alcotest.(check bool)
        "it fails as error" true
        (failure.code = Error_codes.Transport.Error);
      Alcotest.(check bool)
        "it carries the file system's cause" true
        (match failure.cause with Some (Eio.Io _) -> true | _ -> false));
  Alcotest.(check int)
    "it is reported on the error stream" 1 (List.length failures);
  Alcotest.(check int) "it is never sent" 0 (List.length sendings);
  Alcotest.(check int) "nothing of it is left open" 0 (open_files name)

let held_missing () =
  on_disk @@ fun ~fs ~clock ~session ->
  let name = Filename.concat (Filename.get_temp_dir_name ()) "no-such-file" in
  let ((_, _, progress, _) as uploaded) =
    uploading_with ~clock ~session
      (Held Eio.Path.(fs / name))
      ~answer:(fun _ -> created ())
  in
  held_failed name uploaded;
  Alcotest.(check bool)
    "it begins stating no size" true
    (progress = [ Records.Upload_progress.Started { total_bytes = None } ])

let held_further_missing () =
  on_disk @@ fun ~fs ~clock ~session ->
  let name, path = held_file ~fs "the picture" in
  let missing =
    Filename.concat (Filename.get_temp_dir_name ()) "no-such-file"
  in
  held_failed name
    (uploading_with ~clock ~session (Held path)
       ~send:(resource ~further:[ drawing (Held Eio.Path.(fs / missing)) ])
       ~answer:(fun _ -> created ()))

(* The opening a held file's size is taken from as the upload begins is the
   one its first sending reads: a file put in its place after that is not what
   the first sending sends. A sending sent again opens the file afresh, and
   finds the one in its place. *)
let held_first_opening () =
  on_disk @@ fun ~fs ~clock ~session ->
  let first = String.make 10_000 'a' and later = String.make 10_000 'b' in
  let name, path = held_file ~fs first in
  let open_as_begun = ref (-1) in
  let on_progress = function
    | Records.Upload_progress.Started _ ->
        open_as_begun := open_files name;
        let replacement, _ = held_file ~fs later in
        Unix.rename replacement name
    | Progress _ | Finished _ -> ()
  in
  let ended, sendings, _, failures =
    uploading_with ~on_progress ~clock ~session (Held path) ~answer:(fun n ->
        if n = 1 then raise End_of_file else created ())
  in
  resolved ended;
  Alcotest.(check int) "it is opened once as the upload begins" 1 !open_as_begun;
  (match sendings with
  | [ sent; again ] ->
      Alcotest.(check bool)
        "the first sending reads that opening" true
        (contains sent.body ("\r\n\r\n" ^ first ^ "\r\n"));
      Alcotest.(check bool)
        "the second opens the file afresh" true
        (contains again.body ("\r\n\r\n" ^ later ^ "\r\n"))
  | _ -> Alcotest.fail "the upload is not sent twice");
  Alcotest.(check int) "each opening is closed" 0 (open_files name);
  Alcotest.(check int) "nothing is reported" 0 (List.length failures)

(* A directory opens, and is no regular file: the upload begins stating no
   size, fails as [Error] with no cause, reported once and never sent, and
   nothing of it is left open. *)
let held_directory () =
  on_disk @@ fun ~fs ~clock ~session ->
  let name = Filename.get_temp_dir_name () in
  let ended, sendings, progress, failures =
    uploading_with ~clock ~session
      (Held Eio.Path.(fs / name))
      ~answer:(fun _ -> created ())
  in
  (match ended with
  | Ok _ -> Alcotest.fail "an upload of a directory resolves"
  | Error (failure : Http_wire.failure) ->
      Alcotest.(check bool)
        "it fails as error" true
        (failure.code = Error_codes.Transport.Error);
      Alcotest.(check string)
        "it says it is no regular file"
        "The upload's source could not be opened: it is not a regular file"
        failure.message;
      Alcotest.(check bool) "it has no cause" true (failure.cause = None));
  Alcotest.(check int)
    "it is reported on the error stream" 1 (List.length failures);
  Alcotest.(check int) "it is never sent" 0 (List.length sendings);
  Alcotest.(check bool)
    "it begins stating no size" true
    (progress = [ Records.Upload_progress.Started { total_bytes = None } ]);
  Alcotest.(check int) "nothing of it is left open" 0 (open_files name)

let held_grows () =
  on_disk @@ fun ~fs ~clock ~session ->
  let bytes = String.make 10_000 'g' in
  let name, path = held_file ~fs bytes in
  let read body =
    let buffer = Cstruct.create 4096 in
    let before = Eio.Flow.single_read body buffer in
    let first = Cstruct.to_string ~len:before buffer in
    let some = Eio.Flow.single_read body buffer in
    let next = Cstruct.to_string ~len:some buffer in
    Eio.Path.with_open_out ~append:true ~create:`Never path (fun file ->
        Eio.Flow.copy_string "grown" file);
    first ^ next ^ Served_body.text body
  in
  let ended, sendings, _, failures =
    uploading_with ~read ~clock ~session (Held path) ~answer:(fun _ ->
        created ())
  in
  (match ended with
  | Ok _ -> Alcotest.fail "an upload whose file grew resolves"
  | Error (failure : Http_wire.failure) ->
      Alcotest.(check bool)
        "it fails as error" true
        (failure.code = Error_codes.Transport.Error);
      Alcotest.(check bool)
        "it says the file gave more than its size" true
        (contains failure.message "more than the 10000 bytes");
      Alcotest.(check bool) "a mismatch has no cause" true (failure.cause = None));
  Alcotest.(check int)
    "it is reported on the error stream" 1 (List.length failures);
  Alcotest.(check int) "it is not sent again" 1 (List.length sendings);
  Alcotest.(check int) "its opening is closed" 0 (open_files name)

(* A held file that grows after a first sending the gateway leaves
   unanswered: the resend finds it at another size, so the upload fails as
   [Error], sent no more, and every total it reported is the first size. *)
let held_resized () =
  on_disk @@ fun ~fs ~clock ~session ->
  let bytes = String.make 10_000 'r' in
  let name, path = held_file ~fs bytes in
  let ended, sendings, progress, failures =
    uploading_with ~clock ~session (Held path) ~answer:(fun _ ->
        Eio.Path.save ~create:(`Or_truncate 0o600) path (bytes ^ "resized");
        raise End_of_file)
  in
  (match ended with
  | Ok _ -> Alcotest.fail "an upload whose file was resized resolves"
  | Error (failure : Http_wire.failure) ->
      Alcotest.(check bool)
        "it fails as error" true
        (failure.code = Error_codes.Transport.Error);
      Alcotest.(check bool)
        "it says the file is not the size it states" true
        (contains failure.message "is 10007 bytes, not the 10000 it states");
      Alcotest.(check bool) "a mismatch has no cause" true (failure.cause = None));
  Alcotest.(check int)
    "it is reported on the error stream" 1 (List.length failures);
  Alcotest.(check int) "it is not sent again" 1 (List.length sendings);
  (match progress with
  | Records.Upload_progress.Started { total_bytes } :: _ ->
      Alcotest.(check (option int))
        "the start states the first size" (Some 10_000) total_bytes
  | _ -> Alcotest.fail "the upload reports no start first");
  List.iter
    (fun (_, total_bytes) ->
      Alcotest.(check (option int))
        "each report states the first size" (Some 10_000) total_bytes)
    (sent progress);
  Alcotest.(check bool)
    "it reports no end" false
    (List.exists
       (function Records.Upload_progress.Finished _ -> true | _ -> false)
       progress);
  Alcotest.(check int) "nothing of it is left open" 0 (open_files name)

let held_cancelled () =
  on_disk @@ fun ~fs ~clock ~session ->
  let name, path = held_file ~fs (String.make 10_000 'c') in
  let open_mid_body = ref 0 in
  let entered, enter = Promise.create () in
  let never, _ = Promise.create () in
  let call ~sw:_ ~meth:_ ~path:_ ~query:_ ~headers:_ ~body =
    ignore (Eio.Flow.single_read body (Cstruct.create 65536));
    ignore (Eio.Flow.single_read body (Cstruct.create 4));
    open_mid_body := open_files name;
    Promise.resolve enter ();
    Promise.await never
  in
  let http =
    Http_wire.make ~timing:Client_timing.transport_defaults ~clock ~session
      ~key:(fun () -> "key")
      ~on_error:(fun _ -> Alcotest.fail "a cancelled upload reports a failure")
      ~gateway:Unread_gateway.address ~call ()
  in
  Fiber.first
    (fun () -> ignore (resource (Held path) http ~on_progress:ignore))
    (fun () -> Promise.await entered);
  Alcotest.(check int) "the file is open mid-body" 1 !open_mid_body;
  Alcotest.(check int) "a cancelled sending closes it" 0 (open_files name)

let () =
  Alcotest.run "OCaml uploads"
    [
      ( "a source of bytes",
        [
          Alcotest.test_case "upload-unsized-progress" `Quick unsized_progress;
          Alcotest.test_case "upload-unsized-unanswered" `Quick
            unsized_unanswered;
          Alcotest.test_case "a stated length" `Quick sized;
          Alcotest.test_case "a gateway whose address has a path" `Quick
            under_the_gateways_path;
          Alcotest.test_case "an empty source" `Quick (empty ~length:None);
          Alcotest.test_case "an empty source stating its length" `Quick
            (empty ~length:(Some 0));
        ] );
      ( "its form",
        [
          Alcotest.test_case "every member, as text" `Quick every_member;
          Alcotest.test_case "no member it does not state" `Quick
            unstated_members;
        ] );
      ( "further files",
        [
          Alcotest.test_case "each a part, counted as one" `Quick
            (further_files ~length:(Some (String.length words)));
          Alcotest.test_case "one that states no length" `Quick
            (further_files ~length:None);
          Alcotest.test_case "one that cannot be opened" `Quick
            (further_fails Cannot_open ~sends:0 ~cause:unopenable);
          Alcotest.test_case "one that cannot be read" `Quick
            (further_fails Cannot_read ~sends:1 ~cause:unreadable);
          Alcotest.test_case
            "one that cannot be opened, the display's opening unreleasable"
            `Quick further_unopenable_and_unreleasable;
          Alcotest.test_case "a held one missing" `Quick held_further_missing;
          Alcotest.test_case "one whose language is empty" `Quick empty_language;
          Alcotest.test_case "one whose instrument is empty" `Quick
            empty_instrument;
        ] );
      ( "a file added to a resource",
        [
          Alcotest.test_case "its route, form, progress and answer" `Quick
            representation;
          Alcotest.test_case "every member, as text" `Quick
            representation_every_member;
          Alcotest.test_case "an anchored text" `Quick anchored_text;
          Alcotest.test_case "unanswered, sent again" `Quick
            (representation_sent_again ~token:"token" ~turned_away:(fun () ->
                 raise End_of_file));
          Alcotest.test_case "unavailable, sent again" `Quick
            (representation_sent_again ~token:"token" ~turned_away:(fun () ->
                 (503, [], Eio.Flow.string_source {|{"error":"later"}|})));
          Alcotest.test_case "its credential refused, renewed" `Quick
            (representation_sent_again ~token:"renewed" ~turned_away:(fun () ->
                 (401, [], Eio.Flow.string_source {|{"error":"no"}|})));
          Alcotest.test_case "an answer that names no representation" `Quick
            representation_unnamed;
        ] );
      ( "a message",
        [
          Alcotest.test_case "its route and form, every member" `Quick
            message_every_member;
          Alcotest.test_case "no member it does not state" `Quick
            message_unstated_members;
          Alcotest.test_case "a name its file's part has to escape" `Quick
            message_name_escaped;
          Alcotest.test_case "a format of two lines" `Quick
            message_format_of_two_lines;
          Alcotest.test_case "unanswered, sent again" `Quick
            (unkeyed_sent_again ~send:(message answer) ~turned_away:lost
               ~token:"token");
          Alcotest.test_case "unavailable, sent again" `Quick
            (unkeyed_sent_again ~send:(message answer) ~turned_away:unavailable
               ~token:"token");
          Alcotest.test_case "its credential refused, renewed" `Quick
            (unkeyed_sent_again ~send:(message answer) ~turned_away:refused
               ~token:"renewed");
        ] );
      ( "a given text",
        [
          Alcotest.test_case "each kind's route and form" `Quick given_texts;
          Alcotest.test_case "unanswered, not sent again" `Quick
            (given_text_not_sent_again [ lost ]);
          Alcotest.test_case "unavailable, not sent again" `Quick
            (given_text_not_sent_again [ unavailable ]);
          Alcotest.test_case "its credential refused, renewed" `Quick
            (unkeyed_sent_again ~send:(given_text Instructions)
               ~turned_away:refused ~token:"renewed");
          Alcotest.test_case "renewed, then unavailable" `Quick
            (given_text_not_sent_again [ refused; unavailable ]);
        ] );
      ( "a client's",
        [
          Alcotest.test_case "progress, then the answer" `Quick through_a_client;
        ] );
      ( "a source that fails",
        [
          Alcotest.test_case "cannot be opened" `Quick cannot_open;
          Alcotest.test_case "cannot be read" `Quick cannot_read;
          Alcotest.test_case "fewer bytes than it states" `Quick short;
          Alcotest.test_case "more bytes than it states" `Quick long;
          Alcotest.test_case "the network, not the source" `Quick network;
        ] );
      ( "a held file",
        [
          Alcotest.test_case "its size, sent again from its first byte" `Quick
            held_sent_again;
          Alcotest.test_case "missing" `Quick held_missing;
          Alcotest.test_case "its first opening, read by its first sending"
            `Quick held_first_opening;
          Alcotest.test_case "a directory" `Quick held_directory;
          Alcotest.test_case "grows as it is sent" `Quick held_grows;
          Alcotest.test_case "resized before it is sent again" `Quick
            held_resized;
          Alcotest.test_case "cancelled mid-body" `Quick held_cancelled;
        ] );
      ( "releasing",
        [
          Alcotest.test_case "cancelled before the body" `Quick
            (cancelled ~mid_body:false);
          Alcotest.test_case "cancelled mid-body" `Quick
            (cancelled ~mid_body:true);
          Alcotest.test_case "answered, then cannot be released" `Quick
            cannot_release;
          Alcotest.test_case "lost, then cannot be released" `Quick
            lost_and_unreleasable;
          Alcotest.test_case "refused, then cannot be released" `Quick
            refused_and_unreleasable;
        ] );
    ]
