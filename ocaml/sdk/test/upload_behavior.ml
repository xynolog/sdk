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
    entity_types = None;
    source_annotation_id = None;
    source_resource_id = None;
    generation_prompt = None;
    originated_from = None;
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

(* A clock and a session on [env]'s clocks, the session's on [sw]. *)
let started ~sw env f =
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

let run f =
  Eio_mock.Backend.run_full @@ fun env ->
  Switch.run @@ fun sw -> started ~sw env f

(* As [run], on the host's own clocks and file system. *)
let on_disk f =
  Eio_main.run @@ fun env ->
  Switch.run @@ fun sw -> started ~sw env (f ~fs:(Eio.Stdenv.fs env))

(* Uploads [file], as the [request] made of it, to a gateway whose answer to
   the [n]th sending is [answer n]: what the upload ends with, each sending,
   each progress report and each failure on the error stream. *)
let uploading_with ?(read = Served_body.text) ?(on_progress = ignore)
    ?(request = upload) ~answer file ~clock ~session =
  let sendings = ref [] and progress = ref [] and failures = ref [] in
  let call ~sw:_ ~meth:_ ~path:_ ~headers ~body =
    let length =
      Option.map int_of_string (List.assoc_opt "content-length" headers)
    in
    let sending = { headers; body = ""; length } in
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
      ~call ()
  in
  let ended =
    match
      Http_wire.put http (request file) ~on_progress:(fun report ->
          on_progress report;
          progress := !progress @ [ report ])
    with
    | answered -> Ok answered
    | exception Http_wire.Failed failure -> Error failure
  in
  (ended, !sendings, !progress, !failures)

let uploading ~answer file = run (uploading_with ~answer file)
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

(* Each text a sent form carries before its file, under its field's name. No
   text sent here holds a line break. *)
let texts sending =
  let rec from = function
    | _ :: disposition :: "" :: text :: rest ->
        (List.nth (String.split_on_char '"' disposition) 1, text) :: from rest
    | _ -> []
  in
  from (List.map String.trim (String.split_on_char '\n' sending.body))

(* The members of an upload's form, as the gateway's OpenAPI document lists
   ResourceUpload's. *)
let form_members =
  List.fold_left
    (fun shape name -> Yojson.Safe.Util.member name shape)
    (Result.get_ok (Json.read Schema_texts.gateway_openapi))
    [ "components"; "schemas"; "ResourceUpload"; "properties" ]
  |> Yojson.Safe.Util.keys

(* An upload of every member it can state. *)
let every =
  {|{
  "name": "A name",
  "format": "text/plain",
  "storageUri": "file://a.txt",
  "language": "en",
  "entityTypes": ["Person"],
  "sourceAnnotationId": "a1",
  "sourceResourceId": "r1",
  "generationPrompt": "Write it.",
  "originatedFrom": {
    "address": "https://example.org/a.txt",
    "learned": "read"
  },
  "generator": { "@type": "Software" },
  "jobId": "j1",
  "isDraft": true,
  "cloneToken": "t1",
  "archiveOriginal": false
}|}

let every_member () =
  let bytes = "its bytes" in
  let file = Byte_source.byte_source_of bytes in
  let input = Result.get_ok (Json.read every) in
  let request file = Upload_request.of_json input ~file in
  let answer _ = created () in
  let ended, sendings, _, _ = run (uploading_with ~request ~answer file) in
  resolved ended;
  let sent = texts (sent_once ~bytes sendings) in
  Alcotest.(check (list string))
    "each member but the file is a part under its own name"
    (List.filter (( <> ) "file") form_members)
    (List.map fst sent);
  Alcotest.(check (list string))
    "a text is sent as it is, any other value as its JSON"
    [
      "A name";
      "text/plain";
      "file://a.txt";
      "en";
      {|["Person"]|};
      "a1";
      "r1";
      "Write it.";
      {|{"address":"https://example.org/a.txt","learned":"read"}|};
      {|{"@type":"Software"}|};
      "j1";
      "true";
      "t1";
      "false";
    ]
    (List.map snd sent)

let unstated_members () =
  let bytes = "its bytes" in
  let file = Byte_source.byte_source_of bytes in
  let ended, sendings, _, _ = uploading ~answer:(fun _ -> created ()) file in
  resolved ended;
  Alcotest.(check (list (pair string string)))
    "a member the upload does not state is not sent"
    [
      ("name", "No length stated");
      ("format", "text/plain");
      ("storageUri", "file://uploads/no-length-stated.txt");
    ]
    (texts (sent_once ~bytes sendings))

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
  let call ~sw:_ ~meth:_ ~path:_ ~headers:_ ~body =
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
      ~call ()
  in
  Fiber.first
    (fun () ->
      ignore (Http_wire.put http (upload (Held path)) ~on_progress:ignore))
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
