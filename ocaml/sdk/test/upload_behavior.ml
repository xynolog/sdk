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
    entity_types = None;
    source_annotation_id = None;
    source_resource_id = None;
    generation_prompt = None;
    generator = None;
    job_id = None;
    is_draft = None;
    clone_token = None;
    archive_original = None;
  }

(* One sending as the gateway saw it: its headers, its body once read whole,
   and the Content-Length its headers carry. *)
type sending = {
  headers : (string * string) list;
  mutable body : string;
  length : int option;
}

let run f =
  Eio_mock.Backend.run_full @@ fun env ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make [| 1 |])
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  f ~clock ~session

(* Uploads [file] to a gateway whose answer to the [n]th sending is
   [answer n]: what the upload ends with, each sending, each progress report
   and each failure on the error stream. *)
let uploading ~answer file =
  run @@ fun ~clock ~session ->
  let sendings = ref [] and progress = ref [] and failures = ref [] in
  let call ~sw:_ ~meth:_ ~path:_ ~headers ~body =
    let length =
      Option.map int_of_string (List.assoc_opt "content-length" headers)
    in
    let sending = { headers; body = ""; length } in
    sendings := !sendings @ [ sending ];
    sending.body <- Served_body.text body;
    answer (List.length !sendings)
  in
  let keys = ref 0 in
  let http =
    Http_wire.make ~timing:Client_timing.transport_defaults ~clock ~session
      ~key:(fun () ->
        incr keys;
        "key-" ^ string_of_int !keys)
      ~on_error:(fun failure -> failures := !failures @ [ failure ])
      ~call ()
  in
  let ended =
    match
      Http_wire.put http (upload file) ~on_progress:(fun report ->
          progress := !progress @ [ report ])
    with
    | answered -> Ok answered
    | exception Http_wire.Failed failure -> Error failure
  in
  (ended, !sendings, !progress, !failures)

let created () = (202, [], Eio.Flow.string_source {|{"resourceId":"uploaded"}|})

let contains text part =
  let rec at i =
    i + String.length part <= String.length text
    && (String.sub text i (String.length part) = part || at (i + 1))
  in
  at 0

(* Each report of bytes sent, in order, with the length each states. *)
let sent progress =
  List.filter_map
    (function
      | Records.Upload_progress.Progress { bytes_uploaded; total_bytes } ->
          Some (bytes_uploaded, total_bytes)
      | Started _ | Finished _ -> None)
    progress

let resolved = function
  | Ok answered ->
      Alcotest.(check string)
        "it resolves with the answer" {|{"resourceId":"uploaded"}|} answered
  | Error (failure : Http_wire.failure) -> Alcotest.fail failure.message

let check_progress ~bytes ~total progress =
  (match progress with
  | Records.Upload_progress.Started { total_bytes } :: _ ->
      Alcotest.(check (option int))
        "the start states the length" total total_bytes
  | _ -> Alcotest.fail "the upload reports no start first");
  (match List.rev progress with
  | Records.Upload_progress.Finished { resource_id } :: _ ->
      Alcotest.(check string)
        "the end names the resource" "uploaded"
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
    "its last report is all of the source's bytes"
    (Some (String.length bytes))
    (List.nth_opt (List.rev counts) 0)

let sent_once ~bytes = function
  | [ sending ] ->
      Alcotest.(check bool)
        "every byte is sent" true
        (contains sending.body ("\r\n\r\n" ^ bytes ^ "\r\n"));
      sending
  | _ -> Alcotest.fail "the upload is not sent once"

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
  let key sending = List.assoc_opt "Idempotency-Key" sending.headers in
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
  let call ~sw:_ ~meth:_ ~path:_ ~headers:_ ~body =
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
      ~call ()
  in
  Fiber.first
    (fun () ->
      ignore
        (Http_wire.put http (upload file) ~on_progress:(fun report ->
             reported := report :: !reported)))
    (fun () -> Promise.await entered);
  if mid_body then
    Alcotest.(check (list (pair int (option int))))
      "it reports what the gateway read of the source"
      [ (4, None) ]
      (sent !reported);
  Alcotest.(check int) "the source is opened" 1 !opened;
  Alcotest.(check int) "a cancelled sending releases its opening" 1 !released

let () =
  Alcotest.run "OCaml uploads"
    [
      ( "a source of bytes",
        [
          Alcotest.test_case "upload-unsized-progress" `Quick unsized_progress;
          Alcotest.test_case "upload-unsized-unanswered" `Quick
            unsized_unanswered;
          Alcotest.test_case "a stated length" `Quick sized;
          Alcotest.test_case "an empty source" `Quick (empty ~length:None);
          Alcotest.test_case "an empty source stating its length" `Quick
            (empty ~length:(Some 0));
        ] );
      ( "a source that fails",
        [
          Alcotest.test_case "cannot be opened" `Quick cannot_open;
          Alcotest.test_case "cannot be read" `Quick cannot_read;
          Alcotest.test_case "fewer bytes than it states" `Quick short;
          Alcotest.test_case "more bytes than it states" `Quick long;
          Alcotest.test_case "the network, not the source" `Quick network;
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
