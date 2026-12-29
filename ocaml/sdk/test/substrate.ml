let raw_json () =
  let source =
    "{\"large\":9007199254740993123456789,\"decimal\":0.12345678901234567890123456789,\"nullable\":null}"
  in
  let raw = Yojson.Raw.from_string source in
  let fields =
    match raw with `Assoc fields -> fields | _ -> failwith "object expected"
  in
  Alcotest.(check bool)
    "absent is absent" false
    (List.mem_assoc "missing" fields);
  Alcotest.(check bool)
    "null is null" true
    (List.assoc "nullable" fields = `Null);
  Alcotest.(check string)
    "integer retained" "9007199254740993123456789"
    (match List.assoc "large" fields with
    | `Intlit value -> value
    | _ -> failwith "integer literal expected");
  Alcotest.(check string)
    "decimal retained" "0.12345678901234567890123456789"
    (match List.assoc "decimal" fields with
    | `Floatlit value -> value
    | _ -> failwith "decimal literal expected");
  Alcotest.(check bool)
    "round trip" true
    (Yojson.Raw.equal raw (Yojson.Raw.from_string (Yojson.Raw.to_string raw)))

let presence () =
  let distinguish : int Xynolog.Types.presence -> string = function
    | Absent -> "absent"
    | Null -> "null"
    | Present value -> string_of_int value
  in
  Alcotest.(check (list string))
    "three meanings" [ "absent"; "null"; "7" ]
    (List.map distinguish [ Absent; Null; Present 7 ])

let exact_numbers () =
  let integer = Z.of_string "9007199254740993123456789" in
  Alcotest.(check string)
    "integer is not a machine int" "9007199254740993123456789"
    (Z.to_string integer);
  let value = Decimal.of_string "0.123456789012345678901234567890123456789" in
  let expected =
    Q.make
      (Z.of_string "123456789012345678901234567890123456789")
      (Z.pow (Z.of_int 10) 39)
  in
  Alcotest.(check bool)
    "decimal retains its entire coefficient" true
    (Q.equal expected (Decimal.to_rational value));
  Alcotest.(check bool)
    "exponent is exact" true
    (Decimal.equal (Decimal.of_string "1e3") (Decimal.of_int 1000))

let owned_fibers () =
  Eio_main.run @@ fun _ ->
  let finalized = ref false in
  Eio.Switch.run (fun sw ->
      Eio.Fiber.fork_daemon ~sw (fun () ->
          Fun.protect
            ~finally:(fun () -> finalized := true)
            (fun () -> Eio.Fiber.await_cancel ()));
      Eio.Fiber.yield ());
  Alcotest.(check bool) "scope joins child cleanup" true !finalized

(* One request as a gateway on the other end of a socket reads it: its first
   line, its headers, and its body, of its Content-Length or chunked. *)
let read_request flow =
  let input = Eio.Buf_read.of_flow ~max_size:max_int flow in
  let asked = Eio.Buf_read.line input in
  let rec head lines =
    match Eio.Buf_read.line input with
    | "" -> List.rev lines
    | line -> head (String.lowercase_ascii line :: lines)
  in
  let head = head [] in
  let header name =
    List.find_map
      (fun line ->
        let prefix = name ^ ": " in
        if String.starts_with ~prefix line then
          Some
            (String.sub line (String.length prefix)
               (String.length line - String.length prefix))
        else None)
      head
  in
  let body =
    match (header "content-length", header "transfer-encoding") with
    | Some length, None -> Eio.Buf_read.take (int_of_string length) input
    | None, Some "chunked" ->
        let rec chunks taken =
          match int_of_string ("0x" ^ Eio.Buf_read.line input) with
          | 0 ->
              ignore (Eio.Buf_read.line input);
              String.concat "" (List.rev taken)
          | size ->
              let chunk = Eio.Buf_read.take size input in
              ignore (Eio.Buf_read.line input);
              chunks (chunk :: taken)
        in
        chunks []
    | _ -> Alcotest.fail "a request with no length and no chunks"
  in
  (asked, header, body)

let upload file : Xynolog.Records.Put_binary_request.t =
  {
    name = "Streamed";
    file;
    format = "text/plain";
    storage_uri = "file://streamed.txt";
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

(* A wire that sends through cohttp-eio, as the README's adapter and the
   conformance driver's make it, to a gateway on a socket that [serve]s each
   connection: what [f] does with it on the host's clock, each failure on the
   error stream, and how many connections the gateway accepted. The wire and
   the adapter are given the gateway's address, the socket's [origin] and then
   [base]. [f] is handed the origin, and the client the adapter sends through.
*)
let on_cohttp ?(base = "") ~serve f =
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let net = Eio.Stdenv.net env in
  let socket =
    Eio.Net.listen ~sw ~backlog:4 net (`Tcp (Eio.Net.Ipaddr.V4.loopback, 0))
  in
  (* The gateway's receive buffer is pinned small, so the kernel cannot take
     in a body the gateway stops reading: the client's write blocks. *)
  Eio_unix.Fd.use_exn "receive buffer" (Eio_unix.Net.fd socket) (fun fd ->
      Unix.setsockopt_int fd Unix.SO_RCVBUF 65536);
  let port =
    match Eio.Net.listening_addr socket with
    | `Tcp (_, port) -> port
    | _ -> Alcotest.fail "the socket is no TCP socket"
  in
  let accepted = ref 0 in
  Eio.Fiber.fork_daemon ~sw (fun () ->
      let rec accept () =
        Eio.Net.accept_fork ~sw socket ~on_error:ignore (fun flow _ ->
            incr accepted;
            serve flow);
        accept ()
      in
      accept ());
  let origin = "http://127.0.0.1:" ^ string_of_int port in
  let gateway = origin ^ base in
  let http = Cohttp_eio.Client.make ~https:None net in
  let call ~sw ~meth ~path ~query ~headers ~body =
    let response, body =
      try
        Cohttp_eio.Client.call http ~sw
          ~headers:(Cohttp.Header.of_list headers)
          ~body
          (Cohttp.Code.method_of_string meth)
          (Uri.with_query' (Uri.with_path (Uri.of_string gateway) path) query)
      with Failure message when message = "connection closed by peer" ->
        raise End_of_file
    in
    ( Cohttp.Code.code_of_status (Cohttp.Response.status response),
      Cohttp.Header.to_list (Cohttp.Response.headers response),
      (body :> Eio.Flow.source_ty Eio.Resource.t) )
  in
  let clock =
    Xynolog.Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make [| 1 |])
  in
  let session =
    Xynolog.Session.start ~timing:Xynolog.Client_timing.transport_defaults ~sw
      ~clock ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Xynolog.Session.Refused)
      ()
  in
  let failures = ref [] in
  let wire =
    Xynolog.Http_wire.make ~timing:Xynolog.Client_timing.transport_defaults
      ~clock ~session
      ~key:(fun () -> "key")
      ~on_error:(fun failure -> failures := !failures @ [ failure ])
      ~gateway ~call ()
  in
  let done_ = f ~clock:(Eio.Stdenv.clock env) ~http ~origin wire in
  Xynolog.Session.close session;
  (done_, !failures, !accepted)

(* Uploads [file] through cohttp-eio to a gateway that [serve]s each
   connection: what the upload ends with, each failure on the error stream,
   and how many connections the gateway accepted. *)
let through_cohttp ~serve file =
  on_cohttp ~serve (fun ~clock:_ ~http:_ ~origin:_ wire ->
      match Xynolog.Http_wire.put wire (upload file) ~on_progress:ignore with
      | answered -> Ok answered
      | exception Xynolog.Http_wire.Failed failure -> Error failure)

(* A source of a stated length is streamed with its Content-Length, one of
   none chunked, each with every byte. *)
let streamed_upload ~length () =
  let seen, see = Eio.Promise.create () in
  let serve flow =
    Eio.Promise.resolve see (read_request flow);
    Eio.Flow.copy_string
      "HTTP/1.1 202 Accepted\r\n\
       content-length: 25\r\n\
       connection: close\r\n\
       \r\n\
       {\"resourceId\":\"uploaded\"}"
      flow
  in
  let bytes = String.make 100_000 'x' in
  let ended, _, _ =
    through_cohttp ~serve
      (Produced
         {
           open_ = (fun () -> Eio.Flow.string_source bytes);
           length = (if length then Some (String.length bytes) else None);
         })
  in
  let _, header, body = Eio.Promise.peek seen |> Option.get in
  (match ended with
  | Ok answered ->
      Alcotest.(check string)
        "it resolves with the answer" {|{"resourceId":"uploaded"}|} answered
  | Error (failure : Xynolog.Http_wire.failure) -> Alcotest.fail failure.message);
  if length then (
    Alcotest.(check (option string))
      "it carries its Content-Length"
      (Some (string_of_int (String.length body)))
      (header "content-length");
    Alcotest.(check (option string))
      "it is not chunked" None
      (header "transfer-encoding"))
  else (
    Alcotest.(check (option string))
      "it carries no Content-Length" None (header "content-length");
    Alcotest.(check (option string))
      "it is chunked" (Some "chunked")
      (header "transfer-encoding"));
  Alcotest.(check bool)
    "every byte is sent" true
    (let part = "\r\n\r\n" ^ bytes ^ "\r\n" in
     let rec at i =
       i + String.length part <= String.length body
       && (String.sub body i (String.length part) = part || at (i + 1))
     in
     at 0)

let res_1 = Result.get_ok (Xynolog.Identifiers.Resource_id.of_string "res-1")

(* A read by checksum asks for it in its URL's query, percent-encoded, and one
   without asks nothing after its path. *)
let queried_read ?checksum ~asked () =
  let seen, see = Eio.Promise.create () in
  let serve flow =
    Eio.Promise.resolve see (read_request flow);
    Eio.Flow.copy_string
      "HTTP/1.1 200 OK\r\ncontent-length: 5\r\nconnection: close\r\n\r\nbytes"
      flow
  in
  let read, _, _ =
    on_cohttp ~serve (fun ~clock:_ ~http:_ ~origin:_ wire ->
        Xynolog.Http_wire.with_content wire ?checksum res_1
          (fun ~content_type:_ stream ->
            Eio.Buf_read.(take_all (of_flow ~max_size:max_int stream))))
  in
  let line, _, _ = Eio.Promise.peek seen |> Option.get in
  Alcotest.(check string)
    "what is asked for"
    ("GET " ^ asked ^ " HTTP/1.1")
    line;
  Alcotest.(check string) "the bytes answered" "bytes" read

(* A gateway that gives [answers] in turn, one to a request, each a 200, and
   what it was asked: each request's first line, its Authorization and its
   body. *)
let answering answers =
  let left = ref answers and seen = ref [] in
  let serve flow =
    let line, header, body = read_request flow in
    seen := !seen @ [ (line, header "authorization", body) ];
    match !left with
    | [] -> Alcotest.fail ("no answer is left for " ^ line)
    | answer :: rest ->
        left := rest;
        Eio.Flow.copy_string
          (Printf.sprintf
             "HTTP/1.1 200 OK\r\n\
              content-length: %d\r\n\
              connection: close\r\n\
              \r\n\
              %s"
             (String.length answer) answer)
          flow
  in
  (serve, seen)

(* The address of one file is made of the token the gateway mints for it, under
   the address the wire is given, [base] on the socket's own: a slash at its end
   is dropped, and [path] is what is left of it. It is good for as long as the
   gateway says, opens the file for whoever is given it and nothing else, and is
   made of a new token each time. *)
let media_url ~base ~path () =
  let serve, seen =
    answering
      [
        {|{"token":"a&b=c+d","expiresInSeconds":90}|};
        {|{"token":"the.next.one","expiresInSeconds":60}|};
        "bytes";
      ]
  in
  let (first, second, opened, origin), _, _ =
    on_cohttp ~base ~serve (fun ~clock:_ ~http ~origin wire ->
        let ask () = Xynolog.Http_wire.media_url wire res_1 ~checksum:"1+2 3" in
        let first = ask () in
        let second = ask () in
        let opened =
          Eio.Switch.run @@ fun sw ->
          let _, body =
            Cohttp_eio.Client.get http ~sw (Uri.of_string first.url)
          in
          Eio.Buf_read.(take_all (of_flow ~max_size:max_int body))
        in
        (first, second, opened, origin))
  in
  let file = path ^ "/api/resources/res-1?checksum=1%2B2%203&token=" in
  let given (address : Xynolog.Records.Media_url.t) =
    (address.url, address.expires_in_seconds)
  in
  Alcotest.(check (pair string int))
    "the address, and how long it is good for"
    (origin ^ file ^ "a%26b=c%2Bd", 90)
    (given first);
  Alcotest.(check (pair string int))
    "one asked for again is of the new token"
    (origin ^ file ^ "the.next.one", 60)
    (given second);
  Alcotest.(check string) "the address opens the file" "bytes" opened;
  let asked =
    ( "POST " ^ path ^ "/api/tokens/media HTTP/1.1",
      Some "bearer token",
      {|{"resourceId":"res-1","checksum":"1+2 3"}|} )
  in
  Alcotest.(check (list (triple string (option string) string)))
    "what the gateway is asked"
    [ asked; asked; ("GET " ^ file ^ "a%26b=c%2Bd HTTP/1.1", None, "") ]
    !seen

(* Each request goes under the path of the gateway's own address: a read of
   bytes, the ask who a token is, and the stream's. *)
let under_the_gateways_path () =
  let serve, seen = answering [ "bytes"; "{}"; "" ] in
  let (), _, _ =
    on_cohttp ~base:"/a%20kb/" ~serve (fun ~clock:_ ~http:_ ~origin:_ wire ->
        Xynolog.Http_wire.with_content wire res_1 (fun ~content_type:_ _ -> ());
        ignore (Xynolog.Http_wire.check_user wire "token");
        Eio.Switch.run @@ fun sw ->
        ignore
          (Xynolog.Http_wire.subscribe wire ~sw
             {
               client_id = "client";
               global = Xynolog.Bus_registry.bridged_channels;
               scoped = [];
               pending_replies = [];
             }
             ~bearer:"token"))
  in
  Alcotest.(check (list string))
    "what the gateway is asked"
    [
      "GET /a%20kb/resources/res-1 HTTP/1.1";
      "GET /a%20kb/api/users/me HTTP/1.1";
      "POST /a%20kb/bus/subscribe HTTP/1.1";
    ]
    (List.map (fun (line, _, _) -> line) !seen)

(* No address is made of an answer that is not its schema's: it fails as
   error, with the answer's status, saying the first fault, [said]. *)
let refused_token answer ~said () =
  let serve, _ = answering [ answer ] in
  let ended, failures, _ =
    on_cohttp ~serve (fun ~clock:_ ~http:_ ~origin:_ wire ->
        match Xynolog.Http_wire.media_url wire res_1 ~checksum:"1" with
        | address -> Alcotest.fail ("an address is made: " ^ address.url)
        | exception Xynolog.Http_wire.Failed failure -> failure)
  in
  let told (failure : Xynolog.Http_wire.failure) =
    ( Xynolog.Error_codes.Transport.code failure.code,
      failure.status,
      failure.message )
  in
  let refusal =
    ( "error",
      Some 200,
      "The reply does not read as MediaTokenResponse: " ^ said ^ "." )
  in
  Alcotest.(check (triple string (option int) string))
    "it fails" refusal (told ended);
  Alcotest.(check (list (triple string (option int) string)))
    "the failure is reported" [ refusal ] (List.map told failures)

type Eio.Exn.Backend.t += Disk

let unreadable = Eio.Net.err (Eio.Net.Connection_reset Disk)

(* [bytes], read in pieces of at most 4096, then [unreadable] when it
   [fails]; counting each release. *)
module Failing = struct
  type t = {
    bytes : string;
    mutable at : int;
    fails : bool;
    released : int ref;
  }

  let read_methods = []

  let single_read t buffer =
    if t.at = String.length t.bytes then
      if t.fails then raise unreadable else raise End_of_file
    else
      let length =
        min 4096 (min (Cstruct.length buffer) (String.length t.bytes - t.at))
      in
      Cstruct.blit_from_string t.bytes t.at buffer 0 length;
      t.at <- t.at + length;
      length

  let close t = incr t.released
end

let failing =
  Eio.Resource.handler
    (H (Eio.Resource.Close, Failing.close)
    :: Eio.Resource.bindings (Eio.Flow.Pi.source (module Failing)))

(* A source that fails partway, through cohttp-eio's own writer: the upload
   fails as error with the source's cause, on one connection, its opening
   released. A gateway that never answers reads what it is sent. *)
let failing_upload ~fails ~stated () =
  let bytes = String.make 100_000 'x' in
  let released = ref 0 in
  let file : Xynolog.Records.Byte_source.t =
    Produced
      {
        open_ =
          (fun () ->
            Eio.Resource.T ({ Failing.bytes; at = 0; fails; released }, failing));
        length = stated (String.length bytes);
      }
  in
  let serve flow =
    ignore Eio.Buf_read.(take_all (of_flow ~max_size:max_int flow))
  in
  let ended, failures, accepted = through_cohttp ~serve file in
  (match ended with
  | Ok _ -> Alcotest.fail "an upload whose source failed resolves"
  | Error (failure : Xynolog.Http_wire.failure) ->
      Alcotest.(check bool)
        "it fails as error" true
        (failure.code = Xynolog.Error_codes.Transport.Error);
      Alcotest.(check bool)
        "it carries the source's cause" true
        (failure.cause = if fails then Some unreadable else None));
  Alcotest.(check int)
    "it is reported on the error stream" 1 (List.length failures);
  Alcotest.(check int) "it is sent on one connection" 1 accepted;
  Alcotest.(check int) "its opening is released" 1 !released

(* A gateway that hangs up partway through each upload's body: the network's
   failure, not the source's, so it is sent again on a fresh opening, then
   unavailable, each opening released. *)
let dropped_upload () =
  let released = ref 0 and opened = ref 0 in
  let bytes = String.make 100_000 'x' in
  let file : Xynolog.Records.Byte_source.t =
    Produced
      {
        open_ =
          (fun () ->
            incr opened;
            Eio.Resource.T
              ({ Failing.bytes; at = 0; fails = false; released }, failing));
        length = Some (String.length bytes);
      }
  in
  let serve flow =
    let input = Eio.Buf_read.of_flow ~max_size:max_int flow in
    ignore (Eio.Buf_read.take 4096 input);
    Eio.Flow.shutdown flow `All
  in
  let ended, failures, accepted = through_cohttp ~serve file in
  (match ended with
  | Ok _ -> Alcotest.fail "an upload the gateway hung up on resolves"
  | Error (failure : Xynolog.Http_wire.failure) ->
      Alcotest.(check bool)
        "it fails as unavailable" true
        (failure.code = Xynolog.Error_codes.Transport.Unavailable));
  Alcotest.(check int)
    "it is reported on the error stream" 1 (List.length failures);
  Alcotest.(check int) "it is sent on two connections" 2 accepted;
  Alcotest.(check int) "each sending opens the source" 2 !opened;
  Alcotest.(check int) "each opening is released" 2 !released

(* A gateway that reads an upload's head and the first 64 KiB of its body,
   then reads nothing more and never answers until the test ends, so the
   upload's socket write blocks on a source too big for the socket's buffers:
   cancelled then, the upload releases its opening while the gateway still
   holds the connection. cohttp-eio copies the body into its write buffer
   without waiting for the socket, so the source is read through before the
   write blocks; its opening is held all the same until the sending ends. *)
let stalled_upload_cancelled () =
  let bytes = String.make (32 * 1024 * 1024) 'x' in
  let opened = ref 0 and released = ref 0 in
  let file : Xynolog.Records.Byte_source.t =
    Produced
      {
        open_ =
          (fun () ->
            incr opened;
            Eio.Resource.T
              ({ Failing.bytes; at = 0; fails = false; released }, failing));
        length = Some (String.length bytes);
      }
  in
  let stalled, stall = Eio.Promise.create () in
  let ended, finish = Eio.Promise.create () in
  let serve flow =
    let input = Eio.Buf_read.of_flow ~max_size:max_int flow in
    let rec head () = if Eio.Buf_read.line input <> "" then head () in
    head ();
    ignore (Eio.Buf_read.take 65536 input);
    Eio.Promise.resolve stall ();
    Eio.Promise.await ended
  in
  let (), _, _ =
    on_cohttp ~serve (fun ~clock ~http:_ ~origin:_ wire ->
        let cancelled, cancel = Eio.Promise.create () in
        let answered = ref false in
        Eio.Fiber.both
          (fun () ->
            Eio.Fiber.first
              (fun () ->
                ignore
                  (Xynolog.Http_wire.put wire (upload file) ~on_progress:ignore);
                answered := true)
              (fun () -> Eio.Promise.await cancelled))
          (fun () ->
            Eio.Promise.await stalled;
            Alcotest.(check bool) "the upload is unanswered" false !answered;
            Alcotest.(check int) "the source is opened once" 1 !opened;
            Alcotest.(check int) "its opening is held" 0 !released;
            Eio.Promise.resolve cancel ();
            ignore
              (Eio.Time.with_timeout clock 5. (fun () ->
                   while !released < !opened do
                     Eio.Time.sleep clock 0.01
                   done;
                   Ok ()));
            Alcotest.(check int)
              "within 5 s, while the gateway holds the connection, its opening \
               is released"
              !opened !released;
            Eio.Promise.resolve finish ()))
  in
  ()

let () =
  Alcotest.run "OCaml substrate"
    [
      ( "json",
        [
          Alcotest.test_case "literal fidelity" `Quick raw_json;
          Alcotest.test_case "exact numbers" `Quick exact_numbers;
          Alcotest.test_case "raw membership" `Quick presence;
        ] );
      ( "ownership",
        [ Alcotest.test_case "owned fiber cleanup" `Quick owned_fibers ] );
      ( "adapter",
        [
          Alcotest.test_case "a stated length is streamed with it" `Quick
            (streamed_upload ~length:true);
          Alcotest.test_case "no length is streamed chunked" `Quick
            (streamed_upload ~length:false);
          Alcotest.test_case "a read by checksum" `Quick
            (queried_read ~checksum:"a+b&c d"
               ~asked:"/resources/res-1?checksum=a%2Bb%26c%20d");
          Alcotest.test_case "a read of the display" `Quick
            (queried_read ~asked:"/resources/res-1");
          Alcotest.test_case "the address of a file" `Quick
            (media_url ~base:"" ~path:"");
          Alcotest.test_case "the address of a file, under one with a slash"
            `Quick
            (media_url ~base:"/" ~path:"");
          Alcotest.test_case "the address of a file, under one with a path"
            `Quick
            (media_url ~base:"/kb/" ~path:"/kb");
          Alcotest.test_case "each request, under a gateway's own path" `Quick
            under_the_gateways_path;
          Alcotest.test_case "a media token of no stated lifetime" `Quick
            (refused_token {|{"token":"unstated"}|}
               ~said:"it has no `expiresInSeconds`");
          Alcotest.test_case "a media token's answer that is no JSON" `Quick
            (refused_token "<html>" ~said:"it is malformed");
          Alcotest.test_case "a source that cannot be read" `Quick
            (failing_upload ~fails:true ~stated:(fun length -> Some length));
          Alcotest.test_case "a source shorter than it states" `Quick
            (failing_upload ~fails:false ~stated:(fun length ->
                 Some (length + 10)));
          Alcotest.test_case "a gateway that hangs up mid-body" `Quick
            dropped_upload;
          Alcotest.test_case
            "an upload cancelled while its connection is stalled releases its \
             opening"
            `Quick stalled_upload_cancelled;
        ] );
    ]
