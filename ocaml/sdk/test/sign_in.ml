open Xynolog
module O = OAuth
module Store = Sign_in_store

let issuer_url = "https://issuer.example/realm"
let endpoint = issuer_url ^ "/token"
let get = function Ok value -> value | Error _ -> failwith "OAuth error"
let json fields = Yojson.Safe.to_string (`Assoc fields)
let str value = `String value
let timing = Client_timing.transport_defaults

let mock_clock env =
  Clock.make ~wall:(Eio.Stdenv.clock env)
    ~monotonic:(Eio.Stdenv.mono_clock env)
    ~jitter:(Random.State.make [| 1 |])

let discovery (request : O.request) =
  assert (request.meth = "GET");
  assert (request.url = issuer_url ^ "/.well-known/openid-configuration");
  ( 200,
    json
      [
        ("issuer", str issuer_url);
        ("authorization_endpoint", str (issuer_url ^ "/auth"));
        ("token_endpoint", str endpoint);
        ("device_authorization_endpoint", str (issuer_url ^ "/device"));
        ("revocation_endpoint", str (issuer_url ^ "/revoke"));
      ] )

let issuer ~clock () =
  O.discover ~clock ~timing ~issuer:issuer_url discovery |> get

(* The token of the account "worker" at the issuer, whose discovery is
   answered as [issuer]'s is and whose grants [grant] answers. *)
let account ~clock grant =
  Service_token.make ~clock ~timing
    ~http:(fun (request : O.request) ->
      if request.meth = "GET" then discovery request else grant request)
    ~authority:issuer_url ~client_id:"worker"
    ~proof:(Service_token.Secret "secret")
    ~jti:(fun () -> "unique")
    ()

let pkce () =
  Eio_mock.Backend.run_full @@ fun env ->
  let clock = mock_clock env in
  let issuer = issuer ~clock () in
  let next = ref 0 in
  let random count =
    incr next;
    String.make count (Char.chr !next)
  in
  let redirect_uri = "http://localhost:4000/callback" in
  let redirect =
    O.begin_redirect issuer ~random
      {
        target =
          Models.decode Models.http_endpoint
            {|{"kind":"http","host":"localhost","port":4000,"protocol":"http"}|}
          |> Result.get_ok;
        redirect_uri;
        kb_id = None;
        expected_did = None;
        expected_name = None;
      }
  in
  let uri = Uri.of_string (O.url redirect) in
  let param key = Option.get (Uri.get_query_param uri key) in
  let callback state = redirect_uri ^ "?code=abc&state=" ^ state in
  let calls = ref 0 in
  let http (request : O.request) =
    incr calls;
    assert (request.url = endpoint);
    assert (List.assoc "client_id" request.form = "xynolog-browser");
    assert (
      List.assoc "code_verifier" request.form
      = "AQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQE");
    (200, {|{"access_token":"access"}|})
  in
  let refused code = Error { O.code; status = None } in
  let finish callback =
    O.finish_redirect ~clock ~timing http redirect ~callback
  in
  assert (finish (callback "wrong") = refused Error_codes.Sign_in.State);
  assert (
    finish (redirect_uri ^ "?error=access_denied&state=" ^ param "state")
    = refused Error_codes.Sign_in.Denied);
  assert (
    finish (redirect_uri ^ "?error=server_error&state=" ^ param "state")
    = refused Error_codes.Sign_in.Exchange);
  assert (
    finish (redirect_uri ^ "?state=" ^ param "state")
    = refused Error_codes.Sign_in.Exchange);
  assert (!calls = 0);
  assert (
    (get
       (O.finish_redirect ~clock ~timing http redirect
          ~callback:(callback (param "state"))))
      .access_token = "access");
  assert (!calls = 1)

let token label =
  "header."
  ^ Base64.encode_exn ~pad:false ~alphabet:Base64.uri_safe_alphabet
      (json
         [
           ("iss", str issuer_url);
           ("email", str "test@example.org");
           ("jti", str label);
         ])
  ^ ".signature"

let token_response label =
  ( 200,
    json
      [
        ("access_token", str (token label));
        ("refresh_token", str ("refresh-" ^ label));
        ("expires_in", `Int 3600);
      ] )

let store () =
  Eio_mock.Backend.run_full @@ fun env ->
  let directory = Filename.temp_file "xynolog-sign-in" "" in
  Unix.unlink directory;
  Unix.mkdir directory 0o700;
  Fun.protect
    ~finally:(fun () ->
      Array.iter
        (fun name -> Unix.unlink (Filename.concat directory name))
        (Sys.readdir directory);
      Unix.rmdir directory)
    (fun () ->
      let clock =
        Clock.make ~wall:(Eio.Stdenv.clock env)
          ~monotonic:(Eio.Stdenv.mono_clock env)
          ~jitter:(Random.State.make [| 1 |])
      in
      let store = Store.make ~timing ~clock ~directory in
      let issuer = issuer ~clock () in
      let key = "local:example.org" in
      let device =
        get
          (O.begin_device ~clock ~timing
             (fun _ ->
               ( 200,
                 {|{"device_code":"device","user_code":"USER","verification_uri":"https://issuer.example/verify","expires_in":30}|}
               ))
             issuer)
      in
      let path = Filename.concat directory Sign_in_store_names.document in
      Out_channel.with_open_gen [ Open_wronly; Open_creat; Open_excl ]
        0o600 path (fun file ->
          output_string file {|{"future":{"newField":true}}|});
      let save label =
        match
          O.poll_device ~clock ~timing
            (fun _ -> token_response label)
            issuer device
        with
        | Ok (O.Issued tokens) ->
            get (Store.save_device store ~key ~issuer tokens)
        | _ -> failwith "the poll issued no tokens"
      in
      save "first";
      let refused error =
        O.poll_device ~clock ~timing
          (fun _ -> (400, {|{"error":"|} ^ error ^ {|"}|}))
          issuer device
      in
      assert (
        refused "access_denied"
        = Error { O.code = Error_codes.Sign_in.Denied; status = Some 400 });
      assert (
        refused "expired_token"
        = Error { O.code = Error_codes.Sign_in.Expired; status = Some 400 });
      assert (
        refused "invalid_grant"
        = Error { O.code = Error_codes.Sign_in.Exchange; status = Some 400 });
      assert ((Unix.stat path).st_perm = 0o600);
      assert (
        (Unix.stat (Filename.concat directory Sign_in_store_names.lock)).st_perm
        = 0o600);
      assert (
        Store.renew store ~key
          ~http:(fun _ -> assert false)
          ~holding:(Some "old")
        = Session.Renewed (token "first"));
      assert (
        Store.renew store ~key
          ~holding:(Some (token "first"))
          ~http:(fun _ ->
            save "other-writer";
            token_response "discarded")
        = Session.Renewed (token "other-writer"));
      assert (
        Store.renew store ~key
          ~holding:(Some (token "other-writer"))
          ~http:(fun _ ->
            Store.remove store ~key;
            token_response "discarded")
        = Session.Refused);
      assert (Store.find store ~key = None);
      save "for-revocation";
      assert (
        Store.sign_out store ~key ~http:(fun request ->
            assert (Store.find store ~key = None);
            assert (List.assoc "token" request.O.form = "refresh-for-revocation");
            (500, ""))
        = Error { O.code = Error_codes.Sign_in.Exchange; status = Some 500 });
      assert (Store.find store ~key = None);
      assert (
        Yojson.Safe.from_file path
        = `Assoc [ ("future", `Assoc [ ("newField", `Bool true) ]) ]))

(* An entry whose access token is empty is no sign-in: its token is an
   AccessToken, whose least length is one. The same entry with a token is
   one. *)
let empty_token () =
  Eio_mock.Backend.run_full @@ fun env ->
  let directory = Filename.temp_file "xynolog-sign-in" "" in
  Unix.unlink directory;
  Unix.mkdir directory 0o700;
  Fun.protect
    ~finally:(fun () ->
      Array.iter
        (fun name -> Unix.unlink (Filename.concat directory name))
        (Sys.readdir directory);
      Unix.rmdir directory)
    (fun () ->
      let clock =
        Clock.make ~wall:(Eio.Stdenv.clock env)
          ~monotonic:(Eio.Stdenv.mono_clock env)
          ~jitter:(Random.State.make [| 1 |])
      in
      let stored token =
        `Assoc
          [
            ("token", `String token);
            ("refreshToken", `String "refresh-1");
            ("obtainedAt", `String "2026-01-01T00:00:00Z");
            ("issuer", `String "https://issuer.example");
            ("tokenEndpoint", `String "https://issuer.example/token");
          ]
      in
      let path = Filename.concat directory Sign_in_store_names.document in
      Out_channel.with_open_gen [ Open_wronly; Open_creat ] 0o600 path
        (fun channel ->
          output_string channel
            (Yojson.Safe.to_string
               (`Assoc [ ("empty", stored ""); ("held", stored "access-1") ])));
      let store = Store.make ~timing ~clock ~directory in
      assert (Store.find store ~key:"empty" = None);
      assert (
        Option.map Store.access_token (Store.find store ~key:"held")
        = Some "access-1"))

let field = Yojson.Safe.Util.member
let optional = function `String value -> Some value | _ -> None
let get_text name value = Option.get (optional (field name value))

(* The sign-in a device grant saves, held to sign-in-store/SignIn.json both
   ways: it is written with every member the schema states and no other, and
   one stored without a member is found exactly when the schema does not
   require it. A member the schema gains, or one the store adds, fails
   here. *)
let sign_in_census () =
  Eio_mock.Backend.run_full @@ fun env ->
  let directory = Filename.temp_file "xynolog-sign-in" "" in
  Unix.unlink directory;
  Unix.mkdir directory 0o700;
  Fun.protect
    ~finally:(fun () ->
      Array.iter
        (fun name -> Unix.unlink (Filename.concat directory name))
        (Sys.readdir directory);
      Unix.rmdir directory)
    (fun () ->
      let clock =
        Clock.make ~wall:(Eio.Stdenv.clock env)
          ~monotonic:(Eio.Stdenv.mono_clock env)
          ~jitter:(Random.State.make [| 1 |])
      in
      let store = Store.make ~timing ~clock ~directory in
      let issuer = issuer ~clock () in
      let key = "local:example.org" in
      let device =
        get
          (O.begin_device ~clock ~timing
             (fun _ ->
               ( 200,
                 {|{"device_code":"device","user_code":"USER","verification_uri":"https://issuer.example/verify","expires_in":30}|}
               ))
             issuer)
      in
      (match
         O.poll_device ~clock ~timing
           (fun _ -> token_response "kept")
           issuer device
       with
      | Ok (O.Issued tokens) ->
          get (Store.save_device store ~key ~issuer tokens)
      | _ -> failwith "the poll issued no tokens");
      let path = Filename.concat directory Sign_in_store_names.document in
      let written =
        Yojson.Safe.Util.to_assoc (field key (Yojson.Safe.from_file path))
      in
      let schema =
        Xynolog.Protocol_data.schema Protocol_root.root
          "https://xynolog.org/protocol/SignIn.json"
      in
      let names value =
        List.sort compare (List.map fst (Yojson.Safe.Util.to_assoc value))
      in
      let members = names (field "properties" schema) in
      let required =
        List.map Yojson.Safe.Util.to_string
          (Yojson.Safe.Util.to_list (field "required" schema))
      in
      let found fields =
        Out_channel.with_open_gen [ Open_wronly; Open_trunc ] 0o600 path
          (fun file -> output_string file (json [ (key, `Assoc fields) ]));
        Store.find store ~key <> None
      in
      Alcotest.(check (list string))
        "a sign-in is written with the schema's members" members
        (names (`Assoc written));
      Alcotest.(check bool) "a sign-in is found as written" true (found written);
      List.iter
        (fun member ->
          Alcotest.(check bool)
            ("a sign-in without " ^ member ^ " is found only if not required")
            (not (List.mem member required))
            (found (List.remove_assoc member written)))
        members)

module Store_cases = Xynolog.Protocol_data.Sign_in_store_cases

let sign_in_store_cases =
  Xynolog.Protocol_data.sign_in_store_cases Protocol_root.root

module Assertion_cases = Xynolog.Protocol_data.Session_client_assertion_cases

let session_client_assertion_cases =
  Xynolog.Protocol_data.session_client_assertion_cases Protocol_root.root

(* Shared rows from sign-in-store/cases.json. *)
let paths () =
  List.iter
    (fun (row : Store_cases.cases_item) ->
      let system =
        Option.get
          (Xynolog.Enums.System.of_string (Store_cases.system_value row.os))
      in
      let actual =
        Store.state_directory ~system ~home:row.home
          ~xdg_state_home:row.xdg_state_home ~local_app_data:row.local_app_data
      in
      Alcotest.(check (option string)) row.why row.dir actual)
    sign_in_store_cases.cases

(* Shared rows from sign-in-store/cases.json: the text the store is written
   as, or that a document it cannot read is never written over and never
   read. *)
let layout () =
  Eio_mock.Backend.run_full @@ fun env ->
  let clock =
    Clock.make ~wall:(Eio.Stdenv.clock env)
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~jitter:(Random.State.make [| 1 |])
  in
  let run (row : Store_cases.layout_item) =
    let directory = Filename.temp_file "xynolog-layout" "" in
    Unix.unlink directory;
    Unix.mkdir directory 0o700;
    Fun.protect
      ~finally:(fun () ->
        Array.iter
          (fun name -> Unix.unlink (Filename.concat directory name))
          (Sys.readdir directory);
        Unix.rmdir directory)
      (fun () ->
        let path = Filename.concat directory Sign_in_store_names.document in
        Out_channel.with_open_gen [ Open_wronly; Open_creat; Open_excl ]
          0o600 path (fun file -> output_string file row.read);
        let store = Store.make ~timing ~clock ~directory in
        let refused =
          match Store.remove store ~key:"local:gone" with
          | () -> false
          | exception Store.Invalid_store -> true
        in
        let text = In_channel.with_open_bin path In_channel.input_all in
        match row.written with
        | Some written ->
            Alcotest.(check bool) row.why false refused;
            Alcotest.(check string) row.why written text
        | None ->
            Alcotest.(check bool) row.why true refused;
            Alcotest.(check string) row.why row.read text;
            Alcotest.(check (list string))
              row.why
              (List.sort String.compare
                 [ Sign_in_store_names.document; Sign_in_store_names.lock ])
              (List.sort String.compare (Array.to_list (Sys.readdir directory)));
            Alcotest.(check bool)
              row.why true
              (match Store.find store ~key:"local:gone" with
              | _ -> false
              | exception Store.Invalid_store -> true))
  in
  List.iter run sign_in_store_cases.layout

(* Shared rows from sign-in-store/cases.json: a keep of a sign-in never
   writes over a document the store cannot read or write. *)
let keep_refused () =
  Eio_mock.Backend.run_full @@ fun env ->
  let clock =
    Clock.make ~wall:(Eio.Stdenv.clock env)
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~jitter:(Random.State.make [| 1 |])
  in
  let issuer = issuer ~clock () in
  let tokens =
    let device =
      get
        (O.begin_device ~clock ~timing
           (fun _ ->
             ( 200,
               {|{"device_code":"device","user_code":"USER","verification_uri":"https://issuer.example/verify","expires_in":30}|}
             ))
           issuer)
    in
    match
      O.poll_device ~clock ~timing
        (fun _ -> token_response "kept")
        issuer device
    with
    | Ok (O.Issued tokens) -> tokens
    | _ -> failwith "the poll issued no tokens"
  in
  let run (row : Store_cases.layout_item) =
    let directory = Filename.temp_file "xynolog-keep" "" in
    Unix.unlink directory;
    Unix.mkdir directory 0o700;
    Fun.protect
      ~finally:(fun () ->
        Array.iter
          (fun name -> Unix.unlink (Filename.concat directory name))
          (Sys.readdir directory);
        Unix.rmdir directory)
      (fun () ->
        let path = Filename.concat directory Sign_in_store_names.document in
        Out_channel.with_open_gen [ Open_wronly; Open_creat; Open_excl ]
          0o600 path (fun file -> output_string file row.read);
        let store = Store.make ~timing ~clock ~directory in
        let refused =
          match
            Store.save_device store ~key:"local:example.org" ~issuer tokens
          with
          | Ok () | Error _ -> false
          | exception Store.Invalid_store -> true
        in
        Alcotest.(check bool) row.why true refused;
        Alcotest.(check string)
          row.why row.read
          (In_channel.with_open_bin path In_channel.input_all);
        Alcotest.(check (list string))
          row.why
          (List.sort String.compare
             [ Sign_in_store_names.document; Sign_in_store_names.lock ])
          (List.sort String.compare (Array.to_list (Sys.readdir directory))))
  in
  List.iter run
    (List.filter
       (fun (row : Store_cases.layout_item) -> Option.is_none row.written)
       sign_in_store_cases.layout)

let renewals () =
  Eio_mock.Backend.run_full @@ fun env ->
  (* The store reads its file at the instant the kept tokens were obtained,
     after the expired ones' expiry and before the others'. *)
  let obtained_at = "2026-01-01T00:00:00Z" in
  let wall = Eio_mock.Clock.make () in
  (match Ptime.of_rfc3339 obtained_at with
  | Ok (instant, _, _) ->
      Eio_mock.Clock.set_time wall (Ptime.to_float_s instant)
  | Error _ -> invalid_arg obtained_at);
  let clock =
    Clock.make ~wall
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~jitter:(Random.State.make [| 1 |])
  in
  let run (row : Store_cases.renewals_item) =
    let dir = Filename.temp_file "xynolog-renewal" "" in
    Unix.unlink dir;
    Unix.mkdir dir 0o700;
    let file = Filename.concat dir Sign_in_store_names.document in
    Fun.protect
      ~finally:(fun () ->
        Array.iter
          (fun name -> Unix.unlink (Filename.concat dir name))
          (Sys.readdir dir);
        Unix.rmdir dir)
      (fun () ->
        let why = row.why in
        (* The store's file holding [entry], with the members the store
           writes beside a sign-in's tokens. *)
        let write (entry : Store_cases.kept option) =
          let entries =
            match entry with
            | None -> []
            | Some kept ->
                [
                  ( "local:test",
                    `Assoc
                      (Yojson.Safe.Util.to_assoc (Store_cases.kept_json kept)
                      @ [
                          ("issuer", str issuer_url);
                          ("tokenEndpoint", str endpoint);
                          ("obtainedAt", str obtained_at);
                          ( "expiresAt",
                            str
                              (if List.mem kept.token row.expired then
                                 "2000-01-01T00:00:00Z"
                               else "2099-01-01T00:00:00Z") );
                        ]) );
                ]
          in
          Out_channel.with_open_gen [ Open_wronly; Open_creat; Open_trunc ]
            0o600 file (fun stream -> output_string stream (json entries))
        in
        write (Some row.kept);
        let meanwhile (moment : Store_cases.when_) =
          match row.meanwhile with
          | Some { when_; theirs; _ } when when_ = moment -> write theirs
          | Some _ | None -> ()
        in
        meanwhile Before;
        let store = Store.make ~timing ~clock ~directory:dir in
        let spent = ref [] in
        let http (request : O.request) =
          spent := List.assoc "refresh_token" request.form :: !spent;
          meanwhile During;
          ( 200,
            json
              (("access_token", str row.issues.token)
              :: Option.to_list
                   (Option.map
                      (fun value -> ("refresh_token", str value))
                      row.issues.refresh_token)) )
        in
        let actual =
          match
            Store.renew store ~key:"local:test" ~http ~holding:row.holding
          with
          | Session.Renewed value -> Some value
          | Session.Refused -> None
          | Session.Unavailable -> failwith why
        in
        Alcotest.(check (option string)) why row.gives actual;
        Alcotest.(check (list string)) why (Option.to_list row.spends) !spent;
        let kept = field "local:test" (Yojson.Safe.from_file file) in
        let left =
          match kept with
          | `Null -> None
          | value ->
              Some
                (get_text "token" value, optional (field "refreshToken" value))
        in
        Alcotest.(check (option (pair string (option string))))
          why
          (Option.map
             (fun ({ token; refresh_token } : Store_cases.kept) ->
               (token, Some refresh_token))
             row.leaves)
          left)
  in
  List.iter run sign_in_store_cases.renewals

(* Shared rows from session/client-assertion-cases.json. *)
let rsa () =
  Eio_mock.Backend.run_full @@ fun env ->
  Mirage_crypto_rng_unix.use_default ();
  let pem =
    In_channel.with_open_bin "../probes/peer-key.pem" In_channel.input_all
  in
  let key = Option.get (O.rsa_key_of_pem pem) in
  let public =
    X509.Private_key.public (get (X509.Private_key.decode_pem pem))
  in
  let vector = session_client_assertion_cases in
  let thumbprint ({ e; n; _ } : Assertion_cases.jwk) = O.rsa_thumbprint ~e ~n in
  List.iter
    (fun (row : Assertion_cases.thumbprints_item) ->
      Alcotest.(check string) row.why row.thumbprint (thumbprint row.jwk))
    vector.thumbprints;
  List.iter
    (fun (row : Assertion_cases.cases_item) ->
      let token_endpoint = row.token_endpoint in
      let issuer =
        get
          (O.discover ~clock:(mock_clock env) ~timing ~issuer:issuer_url
             (fun _ ->
               ( 200,
                 json
                   [
                     ("issuer", str issuer_url);
                     ("authorization_endpoint", str (issuer_url ^ "/auth"));
                     ("token_endpoint", str token_endpoint);
                   ] )))
      in
      let wall = Eio_mock.Clock.make () in
      Eio_mock.Clock.set_time wall (float row.issued_at);
      let clock =
        Clock.make ~wall
          ~monotonic:(Eio.Stdenv.mono_clock env)
          ~jitter:(Random.State.make [| 1 |])
      in
      let decode value =
        get (Base64.decode ~pad:false ~alphabet:Base64.uri_safe_alphabet value)
      in
      let http (request : O.request) =
        assert (request.url = token_endpoint);
        assert (List.map fst request.form = vector.form);
        assert (List.assoc "grant_type" request.form = vector.grant_type);
        assert (
          List.assoc "client_assertion_type" request.form
          = vector.assertion_type);
        (match
           String.split_on_char '.' (List.assoc "client_assertion" request.form)
         with
        | [ header; claims; signature ] ->
            let message = header ^ "." ^ claims in
            assert (
              Result.is_ok
                (X509.Public_key.verify `SHA256 ~scheme:`RSA_PKCS1
                   ~signature:(decode signature) public (`Message message)));
            let header = Yojson.Safe.from_string (decode header) in
            assert (get_text "alg" header = row.header.alg);
            assert (row.header.kid = thumbprint row.jwk);
            assert (String.length (get_text "kid" header) = 43);
            (* The assertion's claims, every one and no other. *)
            let sort json =
              List.sort compare (Yojson.Safe.Util.to_assoc json)
            in
            assert (
              sort (Yojson.Safe.from_string (decode claims))
              = sort (Assertion_cases.claims_json row.claims))
        | _ -> assert false);
        (200, {|{"access_token":"rsa-token"}|})
      in
      assert (
        (get
           (O.service_key ~clock ~timing http issuer
              ~jti:(fun () -> row.jti)
              ~client_id:row.client_id ~key))
          .access_token = "rsa-token"))
    vector.cases

(* A renewal the issuer answered with a status the refresh retry rule does not
   try again is refused, whatever its body; one it tries again, and one with
   no answer, is not. *)
let refusals () =
  Eio_mock.Backend.run_full @@ fun env ->
  let clock = mock_clock env in
  let renewal answer =
    O.refresh_script ~clock ~timing
      (fun _ -> answer)
      ~token_endpoint:endpoint ~refresh_token:"kept"
  in
  let refused answer =
    match renewal answer with
    | Error error -> O.refresh_refused error
    | Ok _ -> failwith "the renewal was granted"
  in
  assert (refused (400, {|{"error":"invalid_grant"}|}));
  assert (refused (401, "not JSON"));
  assert (refused (200, "{}"));
  assert (not (refused (503, "")));
  assert (not (refused (429, {|{"error":"slow_down"}|})));
  assert (
    renewal (503, "")
    = Error { O.code = Error_codes.Sign_in.Exchange; status = Some 503 });
  assert (
    not
      (O.refresh_refused
         { O.code = Error_codes.Sign_in.Exchange; status = None }))

let revoke () =
  Eio_mock.Backend.run_full @@ fun env ->
  let clock = mock_clock env in
  let http (request : O.request) =
    assert (request.url = issuer_url ^ "/revoke");
    assert (request.meth = "POST");
    assert (List.assoc "client_id" request.form = "xynolog-cli");
    assert (List.assoc "token_type_hint" request.form = "refresh_token");
    assert (List.assoc "token" request.form = "kept");
    (200, "")
  in
  assert (
    O.revoke ~clock ~timing http ~revocation_endpoint:(issuer_url ^ "/revoke")
      ~client_id:"xynolog-cli" ~refresh_token:"kept"
    = Ok ())

(* An issuer that does not answer fails each exchange with no status once the
   caller's request timeout has passed. *)
let unanswered () =
  Eio_mock.Backend.run @@ fun () ->
  let mono = Eio_mock.Clock.Mono.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let timing = { timing with Client_timing.http_request_timeout_ms = 1234 } in
  let silent (_ : O.request) = Eio.Fiber.await_cancel () in
  let waited exchange =
    Eio.Switch.run @@ fun sw ->
    let after milliseconds =
      Option.get
        (Mtime.add_span (Eio.Time.Mono.now mono) Mtime.Span.(milliseconds * ms))
    in
    let before_due = after 1233 and due = after 1234 in
    let outcome = Eio.Fiber.fork_promise ~sw exchange in
    Eio_mock.Clock.Mono.set_time mono before_due;
    Eio.Fiber.yield ();
    Alcotest.(check bool)
      "no outcome before the caller's timeout" false
      (Eio.Promise.is_resolved outcome);
    Eio_mock.Clock.Mono.set_time mono due;
    Eio.Promise.await_exn outcome
  in
  assert (
    waited (fun () -> O.discover ~clock ~timing silent ~issuer:issuer_url)
    = Error { O.code = Error_codes.Sign_in.Discovery; status = None });
  assert (
    waited (fun () ->
        O.revoke ~clock ~timing silent
          ~revocation_endpoint:(issuer_url ^ "/revoke") ~client_id:"xynolog-cli"
          ~refresh_token:"kept")
    = Error { O.code = Error_codes.Sign_in.Exchange; status = None })

let agent () =
  Eio_mock.Backend.run_full @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let clock =
    Clock.make ~wall:(Eio.Stdenv.clock env)
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~jitter:(Random.State.make [| 3 |])
  in
  let did = "did:web:kb.example:agents:worker" in
  let grants = ref 0 in
  let http (request : O.request) =
    incr grants;
    assert (request.url = endpoint);
    assert (List.assoc "client_secret" request.form = "secret");
    match !grants with
    | 1 -> (200, {|{"access_token":"initial"}|})
    | 2 -> (503, {|{"error":"unavailable"}|})
    | _ -> (200, {|{"access_token":"replacement"}|})
  in
  let call ~sw:_ ~meth ~path ~query:_ ~headers ~body:_ =
    assert (meth = "GET" && path = "/api/users/me");
    assert (List.assoc "authorization" headers = "Bearer initial");
    let identity =
      json
        [
          ("did", str did);
          ("domain", str "kb.example");
          ("email", `Null);
          ("name", `Null);
          ("image", `Null);
        ]
    in
    (200, [], Eio.Flow.string_source identity)
  in
  let agent =
    get
      (Agent.sign_in ~timing ~sw ~clock ~service:(account ~clock http)
         ~key:(fun () -> "unique")
         ~gateway:Unread_gateway.address ~call ())
  in
  assert (Identifiers.User_id.to_string (Agent.did agent) = did);
  let session = Agent.session agent in
  assert (Session.refresh_refused session ~refused:"initial" = None);
  assert (Session.credential session = Some "initial");
  assert (
    Session.refresh_refused session ~refused:"initial" = Some "replacement");
  Agent.close agent

(* A gateway that does not name the agent fails the sign-in at once: one grant,
   one request, whatever it answers. *)
let agent_named_once () =
  Eio_mock.Backend.run_full @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let clock =
    Clock.make ~wall:(Eio.Stdenv.clock env)
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~jitter:(Random.State.make [| 3 |])
  in
  let sign_in answer =
    let grants = ref 0 and asks = ref 0 in
    let http (_ : O.request) =
      incr grants;
      (200, {|{"access_token":"initial"}|})
    in
    let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
      assert (path = "/api/users/me");
      incr asks;
      answer ()
    in
    let outcome =
      Agent.sign_in ~timing ~sw ~clock ~service:(account ~clock http)
        ~key:(fun () -> "unique")
        ~gateway:Unread_gateway.address ~call ()
    in
    assert (!grants = 1 && !asks = 1);
    match outcome with
    | Error (Agent.Gateway failure) -> failure
    | _ -> failwith "the sign-in did not fail at the gateway"
  in
  let answered status =
    sign_in (fun () -> (status, [], Eio.Flow.string_source {|{"error":"no"}|}))
  in
  let unready = answered 503 in
  assert (unready.code = Error_codes.Transport.Unavailable);
  assert (unready.status = Some 503);
  let refused = answered 401 in
  assert (refused.code = Error_codes.Transport.Unauthorized);
  assert ((answered 404).code = Error_codes.Transport.Not_found);
  let unreachable = sign_in (fun () -> raise End_of_file) in
  assert (unreachable.code = Error_codes.Transport.Unavailable);
  assert (unreachable.status = None)

(* The agent's identity is read as every received body is: a member holding
   a text none its schema recognizes is absent, and a member its schema does
   not name is read past. UserResponse recognizes no texts; CommandError's
   code does. *)
let agent_reads_past () =
  let (command_error : Records.Command_error.t) =
    Result.get_ok
      (Client.gateway Models.command_error Records.Command_error.of_model
         (fun () -> {|{"message":"refused","code":"a-code-no-schema-states"}|}))
  in
  assert (command_error.code = None);
  assert (command_error.message = "refused");
  Eio_mock.Backend.run_full @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let clock =
    Clock.make ~wall:(Eio.Stdenv.clock env)
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~jitter:(Random.State.make [| 3 |])
  in
  let did = "did:web:kb.example:agents:worker" in
  let http (_ : O.request) = (200, {|{"access_token":"initial"}|}) in
  let call ~sw:_ ~meth:_ ~path:_ ~query:_ ~headers:_ ~body:_ =
    let identity =
      json
        [
          ("did", str did);
          ("domain", str "kb.example");
          ("email", `Null);
          ("name", `Null);
          ("image", `Null);
          ("kind", str "a-member-no-schema-names");
        ]
    in
    (200, [], Eio.Flow.string_source identity)
  in
  let agent =
    get
      (Agent.sign_in ~timing ~sw ~clock ~service:(account ~clock http)
         ~key:(fun () -> "unique")
         ~gateway:Unread_gateway.address ~call ())
  in
  assert (Identifiers.User_id.to_string (Agent.did agent) = did);
  Agent.close agent

let () =
  Alcotest.run "OCaml sign-in"
    [
      ( "OAuth",
        [
          Alcotest.test_case "redirect state and PKCE" `Quick pkce;
          Alcotest.test_case "RSA assertion and thumbprint" `Quick rsa;
          Alcotest.test_case "renewal refused by status" `Quick refusals;
          Alcotest.test_case "issuer revocation form" `Quick revoke;
          Alcotest.test_case "an issuer unanswered within the request timeout"
            `Quick unanswered;
          Alcotest.test_case "agent identity and renewal" `Quick agent;
          Alcotest.test_case "agent named once" `Quick agent_named_once;
          Alcotest.test_case "agent identity read past what it does not name"
            `Quick agent_reads_past;
        ] );
      ( "shared store",
        [
          Alcotest.test_case "state paths" `Quick paths;
          Alcotest.test_case "renewal interleavings" `Quick renewals;
          Alcotest.test_case "the text every SDK writes" `Quick layout;
          Alcotest.test_case "a keep never writes over what it cannot read"
            `Quick keep_refused;
        ] );
      ( "store",
        [
          Alcotest.test_case "permissions, concurrent update and sign-out"
            `Quick store;
          Alcotest.test_case "a sign-in is the schema's" `Quick sign_in_census;
          Alcotest.test_case "an empty access token is no sign-in" `Quick
            empty_token;
        ] );
    ]
