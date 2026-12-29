(* What a client keeps of one person, and when it is read, written and
   deleted: one table, protocol/specs/src/session/persisted-cases.json, run by
   every SDK.

   [keys] holds the key builders and the generated list of persisted queries
   to the table, and a session the registry's HTTP factory makes to reading
   exactly those keys. [forget] forgets kb-a's stored sign-in over a storage
   seeded as the table says: by the registry's sign-out, removal or new
   sign-in, where a client kept for jo is stood in for by one whose closing
   writes under jo's [resource] key, as the table allows; or by the session the
   registry's HTTP factory makes expiring or being refused, over a gateway and
   an issuer that answer as the row says. [startup], [crossTab], [inProcess]
   and [resumeFrom] run sessions that factory makes over the testing
   transport's gateway, whose stream connects are recorded. *)

open Eio.Std
open Xynolog
module R = Registry
module T = Protocol_data.Session_persisted_cases

let session_persisted_cases =
  Protocol_data.session_persisted_cases Protocol_root.root

module Stored = Protocol_data.Session_stored

let session_stored = Protocol_data.session_stored Protocol_root.root
let check = Alcotest.(check bool)

let settle () =
  for _ = 1 to 40 do
    Fiber.yield ()
  done

(* Settles until [holds], failing with [what] when it never does: given
   [mono], each round first moves its time on to the next timer due, as a
   stream's change of scopes waits for one. *)
let until ?mono what holds =
  let rec wait rounds =
    if not (holds ()) then
      if rounds = 0 then Alcotest.fail ("never " ^ what)
      else (
        Option.iter
          (fun mono ->
            try Eio_mock.Clock.Mono.advance mono with Invalid_argument _ -> ())
          mono;
        settle ();
        wait (rounds - 1))
  in
  wait 200

let jo = List.assoc "jo" session_persisted_cases.people

let token claims =
  "header."
  ^ Base64.encode_exn ~pad:false ~alphabet:Base64.uri_safe_alphabet claims
  ^ ".signature"

(* The wall clock of a test starts at 0. *)
let unexpired serial =
  token (Printf.sprintf {|{"iat":0,"exp":3600,"serial":%d}|} serial)

let expired = token {|{"iat":-100,"exp":-1}|}

let decode model json =
  Result.get_ok (Models.decode model (Yojson.Safe.to_string json))

let endpoint =
  decode Models.kb_endpoint
    (Yojson.Safe.from_string
       {|{"kind":"http","host":"localhost","port":4010,"protocol":"http"}|})

let domain id = id ^ ".example"

let knowledge_base id =
  decode Models.knowledge_base
    (`Assoc
       [
         ("id", `String id);
         ("label", `String id);
         ( "did",
           `String
             (Identifiers.Kb_did.to_string
                (Result.get_ok (Identity.knowledge_base_did (domain id)))) );
         ("endpoint", Yojson.Safe.from_string (Models.encode endpoint));
       ])

let description id =
  decode Models.kb_description
    (`Assoc [ ("name", `String id); ("domain", `String (domain id)) ])

let identity id : Records.Connection_identity.t =
  {
    did = Result.get_ok (Identity.knowledge_base_did (domain id));
    description = description id;
  }

let kb_a = knowledge_base "kb-a"
let kb_b = knowledge_base "kb-b"

let sign_in ~access ~refresh person_key : Records.Stored_session.t =
  {
    access = Records.Access_token.Access_token access;
    refresh;
    client_id = "browser";
    token_endpoint = "https://issuer.example/token";
    revocation_endpoint = None;
    person_key;
  }

(* kb-a's stored sign-in as a row states it, holding [access]: one naming jo,
   one naming nobody, or none. *)
let store_signed_in storage (signed_in : T.signed_in) access =
  match signed_in with
  | Named ->
      R.store_session storage "kb-a"
        (sign_in ~access ~refresh:"refresh-1" (Some jo.person_key))
  | Unnamed ->
      R.store_session storage "kb-a" (sign_in ~access ~refresh:"refresh-1" None)
  | None -> ()

(* The table's [keys] row of a knowledge base and a person. *)
let key_row kb_id person_key =
  match
    List.find_opt
      (fun (row : T.keys_item) ->
        row.kb_id = kb_id && row.person_key = person_key)
      session_persisted_cases.keys
  with
  | Some row -> row
  | None -> Alcotest.fail ("the table keeps no keys of " ^ person_key)

(* Every key the table's [keys] says is kept on a knowledge base for a
   person: the stream's places, and each persisted query's. *)
let keys_of kb_id person_key =
  let row = key_row kb_id person_key in
  row.last_event_id_key :: List.map snd row.cache_keys

let jo_resource =
  List.assoc "resource" (key_row "kb-a" jo.person_key).cache_keys

let mock_clock () =
  let mono = Eio_mock.Clock.Mono.make () in
  ( mono,
    Clock.make ~monotonic:mono ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |]) )

let fresh_ids () =
  let serial = ref 0 in
  fun () ->
    incr serial;
    "id-" ^ string_of_int !serial

let resource id name =
  `Assoc
    [
      ("@context", `String "https://schema.org/");
      ("@id", `String id);
      ("name", `String name);
      ("representations", `List []);
    ]

(* A gateway's bus: a read of a resource is answered with it named [fresh],
   and the knowledge base says what it is. *)
let respond ~channel payload =
  let open Yojson.Safe.Util in
  if channel = "browse:resource-requested" then
    Some
      ( "browse:resource-result",
        `Assoc
          [
            ( "response",
              `Assoc
                [
                  ( "resource",
                    resource (to_string (member "resourceId" payload)) "fresh"
                  );
                  ("lastSequence", `Int 1);
                ] );
          ] )
  else if channel = "browse:kb-requested" then
    Some
      ( "browse:kb-result",
        `Assoc
          [
            ( "response",
              Yojson.Safe.from_string (Models.encode (description "kb-a")) );
          ] )
  else None

type gateway = {
  transport : Testing.transport;
  connects : Records.Bus_subscribe_request.t list ref;
  call :
    gateway:string ->
    sw:Switch.t ->
    meth:string ->
    path:string ->
    query:(string * string) list ->
    headers:(string * string) list ->
    body:Eio.Flow.source_ty Eio.Resource.t ->
    int * (string * string) list * Eio.Flow.source_ty Eio.Resource.t;
}

(* The testing transport's gateway, whose stream connects are recorded, and
   whose answer to who a token is is [who_is]'s. *)
let gateway ~sw ~clock ~who_is =
  let transport = Testing.transport ~sw ~clock ~schedule:[] ~respond in
  let connects = ref [] in
  let content ~meth:_ ~path ~query:_ ~headers ~body:_ =
    match path with
    | "/api/users/me" ->
        let status, body = who_is (List.assoc "authorization" headers) in
        (status, [], Eio.Flow.string_source body)
    | "/api/tokens/media" ->
        ( 200,
          [],
          Eio.Flow.string_source {|{"token":"minted","expiresInSeconds":90}|} )
    | _ -> Alcotest.fail ("the gateway is asked for " ^ path)
  in
  let call ~gateway:_ ~sw ~meth ~path ~query ~headers ~body =
    if path = "/bus/subscribe" then (
      let text = Eio.Buf_read.(take_all (of_flow ~max_size:max_int body)) in
      connects :=
        !connects
        @ [
            Records.Bus_subscribe_request.of_model
              (Result.get_ok (Models.decode Models.bus_subscribe_request text));
          ];
      Testing.call ~content transport ~sw ~meth ~path ~query ~headers
        ~body:(Eio.Flow.string_source text))
    else Testing.call ~content transport ~sw ~meth ~path ~query ~headers ~body
  in
  { transport; connects; call }

let names = (200, Yojson.Safe.to_string session_persisted_cases.who_am_i)

(* An issuer that renews every sign-in it is asked to, or refuses each. *)
let renews (_ : OAuth.request) =
  ( 200,
    Printf.sprintf {|{"access_token":"%s","refresh_token":"refresh-renewed"}|}
      (unexpired 99) )

let refuses (_ : OAuth.request) = (400, {|{"error":"invalid_grant"}|})

(* The session the registry's HTTP factory makes of kb-a over [storage], and
   its client. *)
let session_over ~sw ~clock ~gateway ~issuer storage =
  let signals = State_units.Session_signals.make () in
  let factory =
    R.http_session_factory ~sw ~clock
      ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~http:issuer
      ~call:gateway.call ~fresh_id:(fresh_ids ())
  in
  match factory { kb = kb_a; storage; signals } with
  | Ok (session, _) -> (session, State_units.Session.client session)
  | Error { message; _ } -> Alcotest.fail ("no session was made: " ^ message)

(* End a session as a registry does: its client, then the session. *)
let finish (session, client) =
  Client.close client;
  State_units.Session.dispose session;
  Client.await_closed client

(* The name of the first value the client gives for [id]. *)
let first_name client id =
  let named = ref None in
  let release =
    Client.observe
      (Browse.resource client
         (Result.get_ok (Identifiers.Resource_id.of_string id)))
      ~on_state:(function
        | Records.Cache_state.Ready { value } when !named = None ->
            named := Some value.Records.Resource_descriptor.name
        | _ -> ())
      ~on_close:ignore
  in
  until ("a value of " ^ id) (fun () -> Option.is_some !named);
  (Option.get !named, release)

(* The place the first connect that subscribes to [scope] resumes it from. *)
let scope_entry (connects : Records.Bus_subscribe_request.t list) scope =
  List.find_map
    (fun (connect : Records.Bus_subscribe_request.t) ->
      List.find_opt
        (fun (entry : Records.Bus_subscribe_request_scoped_item.t) ->
          entry.scope = scope)
        (Option.value connect.scoped ~default:[]))
    connects

(* ---- keys ---- *)

let keys (row : T.keys_item) () =
  let kept =
    {
      Storage_persister.storage = Table_storage.make (Hashtbl.create 1);
      kb_id = row.kb_id;
      person_key = row.person_key;
    }
  in
  Alcotest.(check string)
    (row.why ^ ": the person's key")
    row.person_key
    (Storage_persister.person_key row.did);
  Alcotest.(check string)
    (row.why ^ ": the places' key")
    row.last_event_id_key
    (Storage_persister.last_event_id_key kept);
  Alcotest.(check (list string))
    (row.why ^ ": the persisted queries, in order")
    (List.map fst row.cache_keys)
    (List.map (fun (Kept_queries.Kept query) -> query.name) Kept_queries.all);
  List.iter
    (fun (Kept_queries.Kept query) ->
      Alcotest.(check string)
        (row.why ^ ": the " ^ query.name ^ " key")
        (List.assoc query.name row.cache_keys)
        (Storage_persister.cache_key kept query.name))
    Kept_queries.all

let people () =
  List.iter
    (fun (name, (person : T.people_value)) ->
      Alcotest.(check string)
        (name ^ "'s key is the one their did makes")
        person.person_key
        (Storage_persister.person_key person.did))
    session_persisted_cases.people

(* A client kept for the person reads every persisted query's key and the
   stream's places as it is made, and no other kept key. *)
let keys_read (row : T.keys_item) () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let values = Hashtbl.create 8 in
  let reads = ref [] in
  let storage =
    let table = Table_storage.make values in
    Storage.make
      ~get:(fun key ->
        reads := !reads @ [ key ];
        Storage.get table key)
      ~update:(Storage.update table) ()
  in
  let kb = knowledge_base row.kb_id in
  R.store_session storage row.kb_id
    (sign_in ~access:(unexpired 1) ~refresh:"refresh-1" (Some row.person_key));
  let who = Yojson.Safe.Util.(to_assoc session_persisted_cases.who_am_i) in
  let gateway =
    gateway ~sw ~clock ~who_is:(fun _ ->
        ( 200,
          Yojson.Safe.to_string
            (`Assoc (("did", `String row.did) :: List.remove_assoc "did" who))
        ))
  in
  let signals = State_units.Session_signals.make () in
  let made =
    R.http_session_factory ~sw ~clock
      ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~http:renews
      ~call:gateway.call ~fresh_id:(fresh_ids ()) { kb; storage; signals }
  in
  let read = !reads in
  (match made with
  | Ok (session, _) ->
      State_units.Session.ready session;
      finish (session, State_units.Session.client session)
  | Error { message; _ } -> Alcotest.fail message);
  let under prefix =
    List.filter (fun key -> String.starts_with ~prefix key) read
  in
  Alcotest.(check (list string))
    (row.why ^ ": the persisted queries' keys read")
    (List.map snd row.cache_keys)
    (under session_stored.cache_key_prefix.prefix);
  Alcotest.(check (list string))
    (row.why ^ ": the places' key read")
    [ row.last_event_id_key ]
    (under session_stored.last_event_id_key_prefix.prefix)

(* ---- forget ---- *)

(* The sessions a registry makes in the forget rows: over the testing
   transport's gateway, asking nobody who their token is. A client of kb-a made
   while its stored sign-in names jo keeps for jo in the storage as it is, so
   that, given a value to save, its closing writes under jo's resource key. *)
let standing_in ~sw ~clock transport : R.session_factory =
 fun { kb; storage; _ } ->
  let registered = Records.Knowledge_base.of_model kb in
  let credentials =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some (unexpired 7))
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let persistence =
    match R.stored_session storage registered.id with
    | Some { person_key = Some person_key; _ } when registered.id = "kb-a" ->
        Some { Storage_persister.storage; kb_id = registered.id; person_key }
    | _ -> None
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ?persistence ~sw ~clock
      ~session:credentials ~client_id:registered.id ~key:(fresh_ids ())
      ~gateway:Unread_gateway.address ~call:(Testing.call transport)
      ~global:Bus_registry.bridged_channels ~on_event:ignore ()
  in
  Ok
    ( State_units.Session.make ~validate:false ~id:registered.id
        ~kb:
          {
            id = registered.id;
            label = registered.label;
            endpoint = registered.endpoint;
          }
        client,
      identity registered.id )

let forget_by_registry ~sw ~clock storage (row : T.forget_item) =
  let transport = Testing.transport ~sw ~clock ~schedule:[] ~respond in
  let browser =
    R.new_xynolog_browser
      {
        storage;
        clock;
        transport_timing = Client_timing.transport_defaults;
        http = (fun _ -> Alcotest.fail (row.why ^ ": the issuer was asked"));
        sw;
        fresh_id = fresh_ids ();
        factory = standing_in ~sw ~clock transport;
      }
  in
  (match R.activate browser (if row.open_ then "kb-a" else "kb-b") with
  | Ok _ -> ()
  | Error _ -> Alcotest.fail (row.why ^ ": nothing was activated"));
  (* A value its client has not yet written: its closing writes it. *)
  (if row.open_ then
     let _, _release =
       first_name (Option.get (R.active_client browser)) "res-1"
     in
     ());
  (match row.by with
  | Sign_out -> Result.get_ok (R.sign_out browser "kb-a")
  | Removal -> Result.get_ok (R.remove browser "kb-a")
  | Sign_in ->
      ignore
        (Result.get_ok
           (R.record_sign_in browser
              {
                endpoint;
                description = description "kb-a";
                session = sign_in ~access:"new" ~refresh:"refresh-new" None;
                kb_id = Some "kb-a";
                expected_did = None;
                expected_name = None;
              }))
  | Expiry | Refusal -> assert false);
  R.close browser

(* kb-a's own session, as the registry's HTTP factory makes it, ends: the
   gateway refuses every token it is asked about, and the issuer refuses the
   renewal (expiry) or makes it (refusal: the renewed token is refused too). *)
let forget_by_session ~sw ~mono ~clock storage (row : T.forget_item) =
  let gateway = gateway ~sw ~clock ~who_is:(fun _ -> (401, "{}")) in
  let issuer = match row.by with Refusal -> renews | _ -> refuses in
  let made =
    Fiber.fork_promise ~sw (fun () ->
        let signals = State_units.Session_signals.make () in
        R.http_session_factory ~sw ~clock
          ~client_timing:Client_timing.client_defaults
          ~transport_timing:Client_timing.transport_defaults ~http:issuer
          ~call:gateway.call ~fresh_id:(fresh_ids ())
          { kb = kb_a; storage; signals })
  in
  until (row.why ^ ": the sign-in forgotten") (fun () ->
      R.stored_session storage "kb-a" = None);
  let rec made_by rounds =
    match Promise.peek made with
    | Some outcome -> outcome
    | None when rounds = 0 -> Alcotest.fail (row.why ^ ": no session was made")
    | None ->
        Eio_mock.Clock.Mono.advance mono;
        settle ();
        made_by (rounds - 1)
  in
  match Result.get_ok (made_by 100) with
  | Ok (session, _) -> finish (session, State_units.Session.client session)
  | Error _ -> ()

let forget (row : T.forget_item) () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let values = Hashtbl.create 16 in
  let storage = Table_storage.make values in
  List.iter
    (fun (key, value) -> Storage.set storage key value)
    session_persisted_cases.forget_storage;
  store_signed_in storage row.signed_in
    (match row.stored with Some Expired -> expired | _ -> unexpired 1);
  R.save_knowledge_bases storage [ kb_a; kb_b ];
  Storage.set storage R.active_key (if row.open_ then "kb-a" else "kb-b");
  R.store_session storage "kb-b"
    (sign_in ~access:(unexpired 2) ~refresh:"refresh-2" None);
  (match row.by with
  | Sign_out | Removal | Sign_in -> forget_by_registry ~sw ~clock storage row
  | Expiry | Refusal -> forget_by_session ~sw ~mono ~clock storage row);
  let removed =
    match row.removes with
    | Person -> keys_of "kb-a" jo.person_key
    | Nothing -> []
  in
  List.iter
    (fun key ->
      Alcotest.(check (option string))
        (row.why ^ ": " ^ key)
        None
        (Hashtbl.find_opt values key))
    removed;
  List.iter
    (fun (key, value) ->
      if not (List.mem key removed) then
        Alcotest.(check (option string))
          (row.why ^ ": " ^ key)
          (Some value)
          (Hashtbl.find_opt values key))
    session_persisted_cases.forget_storage;
  check
    (row.why ^ ": kb-a's stored sign-in")
    true
    (R.stored_session storage "kb-a"
    =
    match row.by with
    | Sign_in -> Some (sign_in ~access:"new" ~refresh:"refresh-new" None)
    | _ -> None)

(* The client the registry's HTTP factory makes gives the address of a file
   under the address of the knowledge base's gateway. *)
let address () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let storage = Table_storage.make (Hashtbl.create 8) in
  store_signed_in storage Named (unexpired 1);
  let gateway = gateway ~sw ~clock ~who_is:(fun _ -> names) in
  let ((_, client) as made) =
    session_over ~sw ~clock ~gateway ~issuer:renews storage
  in
  let given =
    Client.Auth.media_url client
      (Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
      "checksum-1"
  in
  finish made;
  Alcotest.(check (option string))
    "the address"
    (Some
       "http://localhost:4010/api/resources/res-1?checksum=checksum-1&token=minted")
    (Option.map
       (fun (address : Records.Media_url.t) -> address.url)
       (Result.to_option given))

(* ---- startup ---- *)

let startup (row : T.startup_item) () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let values = Hashtbl.create 8 in
  let storage = Table_storage.make values in
  List.iter
    (fun (key, value) -> Storage.set storage key value)
    session_persisted_cases.startup_storage;
  store_signed_in storage row.signed_in (unexpired 1);
  let answered, answer = Promise.create () in
  let gateway =
    gateway ~sw ~clock ~who_is:(fun _ ->
        Promise.await answered;
        match row.gateway with Names -> names | Unreachable -> (503, "{}"))
  in
  let ((session, client) as made) =
    session_over ~sw ~clock ~gateway ~issuer:renews storage
  in
  let first, release_first = first_name client "res-2" in
  Promise.resolve answer ();
  State_units.Session.ready session;
  let recorded () =
    Option.bind (R.stored_session storage "kb-a")
      (fun (stored : Records.Stored_session.t) -> stored.person_key)
  in
  until (row.why ^ ": the person recorded") (fun () ->
      recorded () = row.recorded);
  let then_, release_then = first_name client "res-1" in
  until ~mono (row.why ^ ": res-1's scope subscribed") (fun () ->
      Option.is_some (scope_entry !(gateway.connects) "res-1"));
  let place =
    Option.bind (scope_entry !(gateway.connects) "res-1")
      (fun (entry : Records.Bus_subscribe_request_scoped_item.t) ->
        entry.last_event_id)
  in
  release_first ();
  release_then ();
  finish made;
  let named = function T.Kept -> "kept" | Fresh -> "fresh" in
  Alcotest.(check string) (row.why ^ ": first") (named row.first) first;
  Alcotest.(check string) (row.why ^ ": then") (named row.then_) then_;
  Alcotest.(check (option string)) (row.why ^ ": place") row.place place;
  if row.untouched = Some true then (
    List.iter
      (fun (key, value) ->
        Alcotest.(check (option string))
          (row.why ^ ": " ^ key)
          (Some value)
          (Hashtbl.find_opt values key))
      session_persisted_cases.startup_storage;
    let kept =
      Hashtbl.fold
        (fun key _ kept ->
          if
            String.starts_with ~prefix:session_stored.cache_key_prefix.prefix
              key
            || String.starts_with
                 ~prefix:session_stored.last_event_id_key_prefix.prefix key
          then key :: kept
          else kept)
        values []
    in
    Alcotest.(check (list string))
      (row.why ^ ": no other kept key")
      (List.sort compare (List.map fst session_persisted_cases.startup_storage))
      (List.sort compare kept))

(* ---- crossTab and inProcess ---- *)

(* Whether jo's resource key holds [id] as the gateway answered it. *)
let saved storage id =
  match Storage.get storage jo_resource with
  | None -> false
  | Some document -> (
      match Yojson.Safe.from_string document with
      | `Assoc members -> (
          match List.assoc_opt "entries" members with
          | Some (`List entries) ->
              List.exists
                (function
                  | `List [ `String kept; value; _ ] ->
                      kept = id
                      && Yojson.Safe.Util.(member "name" value)
                         = `String "fresh"
                  | _ -> false)
                entries
          | _ -> false)
      | _ -> false)

(* A session kept for jo, holding res-1 as the gateway answered it, which it
   writes only once its save's wait is over: [change] comes first, then the
   client closes. *)
let changed_while_held ~change here =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  store_signed_in here Named (unexpired 1);
  let gateway = gateway ~sw ~clock ~who_is:(fun _ -> names) in
  let ((session, client) as made) =
    session_over ~sw ~clock ~gateway ~issuer:renews here
  in
  State_units.Session.ready session;
  let name, release = first_name client "res-1" in
  Alcotest.(check string) "the gateway's answer is held" "fresh" name;
  change ();
  release ();
  finish made

let other_sign_in (stored : T.item_stored option) =
  Option.map
    (fun (stored : T.item_stored) ->
      sign_in ~access:(unexpired 5) ~refresh:"refresh-elsewhere"
        stored.person_key)
    stored

let cross_tab (row : T.cross_tab_item) () =
  let shared = Testing.shared_storage () in
  let here = Testing.storage_context shared in
  let elsewhere = Testing.storage_context shared in
  changed_while_held here ~change:(fun () ->
      match other_sign_in row.stored with
      | None -> Storage.delete elsewhere (R.session_key "kb-a")
      | Some stored ->
          Storage.set elsewhere (R.session_key "kb-a")
            (Yojson.Safe.to_string (Records.Stored_session.to_json stored)));
  check (row.why ^ ": saved") row.saved (saved here "res-1")

let in_process (row : T.in_process_item) () =
  let here = Testing.storage_context (Testing.shared_storage ()) in
  changed_while_held here ~change:(fun () ->
      let kept = R.kept_in here "kb-a" in
      let read = Option.get (kept.held ()) in
      match row.stored with
      | None ->
          let (Records.Access_token.Access_token holding) = read.access in
          kept.forget ~holding
      | Some { person_key = Some person } when person = jo.person_key ->
          let renewed = unexpired 6 in
          Alcotest.(check (option string))
            "the renewal is kept" (Some renewed)
            (kept.renewed read ~access:renewed ~refresh:"refresh-held")
      | Some { person_key } ->
          kept.keep
            (sign_in ~access:(unexpired 6) ~refresh:"refresh-held" person_key));
  check (row.why ^ ": saved") row.saved (saved here "res-1")

(* A write the storage refuses leaves what the session keeps working: the
   save stays owed and the next one makes it, and the session's forget of its
   sign-in, on a refused renewal, still forgets it and deletes the person's
   keys. *)
let refused_write () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let values = Hashtbl.create 8 in
  let table = Table_storage.make values in
  let refused = ref 0 in
  let storage =
    Storage.make ~get:(Storage.get table)
      ~update:(fun key change ->
        if key = jo_resource && !refused = 0 then (
          incr refused;
          failwith "full")
        else Storage.update table key change)
      ()
  in
  store_signed_in storage Named (unexpired 1);
  let gateway = gateway ~sw ~clock ~who_is:(fun _ -> names) in
  let ((session, client) as made) =
    session_over ~sw ~clock ~gateway ~issuer:refuses storage
  in
  State_units.Session.ready session;
  let _, release_first = first_name client "res-1" in
  until ~mono "the write refused" (fun () -> !refused = 1);
  let _, release_then = first_name client "res-2" in
  until ~mono "the owed write made" (fun () -> saved storage "res-1");
  ignore
    (State_units.Session.refresh session ~refused:(unexpired 1) ()
      : string option);
  check "the sign-in forgotten" true (R.stored_session storage "kb-a" = None);
  List.iter
    (fun key ->
      Alcotest.(check (option string)) key None (Hashtbl.find_opt values key))
    (keys_of "kb-a" jo.person_key);
  release_first ();
  release_then ();
  finish made

(* ---- resumeFrom ---- *)

let res_1 = Result.get_ok (Identifiers.Resource_id.of_string "res-1")

(* An annotation added to res-1, as its scope delivers it. *)
let mark_added =
  let annotation =
    Yojson.Safe.from_string
      {|{"@context":"http://www.w3.org/ns/anno.jsonld","type":"Annotation","id":"ann-1","motivation":"highlighting","target":"res-1","created":"2026-01-01T00:00:00Z"}|}
  in
  `Assoc
    [
      ("id", `String "evt-ann-1");
      ("type", `String "mark:added");
      ("timestamp", `String "2026-01-01T00:00:00Z");
      ("userId", `String jo.did);
      ("resourceId", `String "res-1");
      ("version", `Int 1);
      ("metadata", `Assoc [ ("sequenceNumber", `Int 2) ]);
      ("agent", `Assoc [ ("@type", `String "Person"); ("@id", `String jo.did) ]);
      ("payload", `Assoc [ ("annotation", annotation) ]);
      ("annotation", annotation);
    ]

let resume_from (row : T.resume_from_item) () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let storage = Table_storage.make (Hashtbl.create 8) in
  store_signed_in storage Named (unexpired 1);
  let gateway = gateway ~sw ~clock ~who_is:(fun _ -> names) in
  let ((session, client) as made) =
    session_over ~sw ~clock ~gateway ~issuer:renews storage
  in
  State_units.Session.ready session;
  check "the event is one of its channel" true
    (Result.is_ok
       (Bus_registry.decode_received Bus_registry.Channels.mark_added
          (Yojson.Safe.to_string mark_added)));
  let heard = ref 0 in
  let held =
    [
      Client.observe
        (Browse.resource client res_1)
        ~on_state:ignore ~on_close:ignore;
      Client.on_channel client Bus_registry.Channels.mark_added (fun _ ->
          incr heard);
    ]
  in
  until ~mono "res-1's scope subscribed" (fun () ->
      Option.is_some (scope_entry !(gateway.connects) "res-1"));
  List.iter
    (fun id ->
      Testing.deliver gateway.transport ~id ~scope:"res-1" "mark:added"
        mark_added)
    row.frames;
  until "every frame heard" (fun () -> !heard = List.length row.frames);
  (* The next subscription: another resource's scope, so the stream connects
     again naming res-1's. *)
  let next =
    Client.observe
      (Browse.resource client
         (Result.get_ok (Identifiers.Resource_id.of_string "res-2")))
      ~on_state:ignore ~on_close:ignore
  in
  until ~mono "res-2's scope subscribed" (fun () ->
      Option.is_some (scope_entry !(gateway.connects) "res-2"));
  let resumes =
    List.find_map
      (fun (connect : Records.Bus_subscribe_request.t) ->
        let scoped = Option.value connect.scoped ~default:[] in
        if
          List.exists
            (fun (entry : Records.Bus_subscribe_request_scoped_item.t) ->
              entry.scope = "res-2")
            scoped
        then
          List.find_opt
            (fun (entry : Records.Bus_subscribe_request_scoped_item.t) ->
              entry.scope = "res-1")
            scoped
        else None)
      !(gateway.connects)
  in
  List.iter (fun release -> release ()) (next :: held);
  finish made;
  match resumes with
  | None -> Alcotest.fail (row.why ^ ": the next connect names no res-1")
  | Some entry ->
      Alcotest.(check (option string))
        (row.why ^ ": resumes") row.resumes entry.last_event_id

(* ---- where a scope begins ---- *)

(* The gateway's word of where res-1's scope begins makes the client ask again
   for what it holds of res-1. Its id is the scope's place, kept for the next
   client only once that is answered: a save made before then writes none. *)
let scope_begins () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let values = Hashtbl.create 8 in
  let storage = Table_storage.make values in
  store_signed_in storage Named (unexpired 1);
  let gateway = gateway ~sw ~clock ~who_is:(fun _ -> names) in
  let ((session, client) as made) =
    session_over ~sw ~clock ~gateway ~issuer:renews storage
  in
  State_units.Session.ready session;
  let places () =
    Hashtbl.find_opt values (key_row "kb-a" jo.person_key).last_event_id_key
  in
  let request = "browse:resource-requested" in
  let asks () =
    List.filter
      (fun (entry : Testing.request_log_entry) ->
        entry.channel = request
        && Yojson.Safe.Util.member "resourceId" entry.payload = `String "res-1")
      (Testing.request_log gateway.transport)
  in
  let _, release_first = first_name client "res-1" in
  until ~mono "res-1's scope subscribed" (fun () ->
      Option.is_some (scope_entry !(gateway.connects) "res-1"));
  let asked = List.length (asks ()) in
  Testing.queue_reply gateway.transport None;
  let begins : Records.Bus_resume_gap.t =
    {
      scope = "res-1";
      last_seen_id = None;
      metadata = Some { sequence_number = 5 };
      reason = No_last_event_id;
    }
  in
  Testing.deliver gateway.transport ~id:"p-res-1-5" ~scope:"res-1"
    (Bus_registry.name Bus_registry.Channels.bus_resume_gap)
    (Yojson.Safe.from_string
       (Yojson.Raw.to_string (Records.Bus_resume_gap.to_json begins)));
  until "res-1 asked for again" (fun () -> List.length (asks ()) = asked + 1);
  let _, release_then = first_name client "res-2" in
  until ~mono "res-2 saved" (fun () -> saved storage "res-2");
  Alcotest.(check (option string))
    "no place is kept before the answer" None (places ());
  let ask = List.nth (asks ()) asked in
  Option.iter
    (fun (reply, payload) ->
      Testing.deliver gateway.transport ?correlation_id:ask.correlation_id reply
        payload)
    (respond ~channel:request ask.payload);
  until ~mono "the place kept" (fun () -> Option.is_some (places ()));
  Alcotest.(check (option string))
    "the place kept" (Some {|{"res-1":"p-res-1-5"}|}) (places ());
  release_first ();
  release_then ();
  finish made

let () =
  let cases name rows run why =
    ( name,
      List.map (fun row -> Alcotest.test_case (why row) `Quick (run row)) rows
    )
  in
  Alcotest.run "persisted cases"
    [
      cases "keys" session_persisted_cases.keys keys (fun row -> row.why);
      ("people", [ Alcotest.test_case "each person's key" `Quick people ]);
      cases "keys read" session_persisted_cases.keys keys_read (fun row ->
          row.why);
      cases "forget" session_persisted_cases.forget forget (fun row -> row.why);
      cases "startup" session_persisted_cases.startup startup (fun row ->
          row.why);
      cases "crossTab" session_persisted_cases.cross_tab cross_tab (fun row ->
          row.why);
      cases "inProcess" session_persisted_cases.in_process in_process
        (fun row -> row.why);
      cases "resumeFrom" session_persisted_cases.resume_from resume_from
        (fun row -> row.why);
      ( "where a scope begins",
        [
          Alcotest.test_case "is kept once what it asks for is answered" `Quick
            scope_begins;
        ] );
      ( "gateway's address",
        [
          Alcotest.test_case "the address of a file is under it" `Quick address;
        ] );
      ( "refused write",
        [
          Alcotest.test_case "leaves the keeping and its forget working" `Quick
            refused_write;
        ] );
    ]
