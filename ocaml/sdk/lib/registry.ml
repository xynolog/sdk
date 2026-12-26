module J = Yojson.Safe.Util

type endpoint = [ `KbEndpoint ] Models.t
type knowledge_base = [ `KnowledgeBase ] Models.t

type session_factory_options = {
  kb : knowledge_base;
  storage : Storage.t;
  signals : State_units.Session_signals.t;
}

type session_factory =
  session_factory_options ->
  ( State_units.Session.t * Records.Connection_identity.t,
    Client.session_error )
  result

type xynolog_browser_config = {
  storage : Storage.t;
  clock : Clock.t;
  transport_timing : Client_timing.transport;
  http : Oauth.http;
  sw : Eio.Switch.t;
  fresh_id : unit -> string;
  factory : session_factory;
}

type connection = {
  session : State_units.Session.t;
  signals : State_units.Session_signals.t;
}

(* What is kept under a key by knowledge base: the resources open in each, or
   the one last viewed there. *)
type by_kb = { key : string; mutable held : (string * Yojson.Safe.t) list }

type xynolog_browser = {
  config : xynolog_browser_config;
  lock : Eio.Mutex.t;
  said : Client.session_error Kept_for_first_reader.t;
  mutable connected : connection option;
  mutable generation : unit ref;
  mutable closed : bool;
  mutable active : string option;
  mutable making : int;
  open_by_kb : by_kb;
  viewed_by_kb : by_kb;
  mutable hearing : (unit -> unit) list;
  mutable hearing_sign_in : (unit -> unit) option;
}

type forget_error = Unknown_kb of { kb_id : string }

type activation_error =
  | Unknown_kb of { kb_id : string }
  | Unavailable of Client.session_error
  | Identity_conflict of string
  | Superseded

type sign_in_error =
  | Sign_in of Error_codes.Sign_in.t
  | Identity of Error_codes.Kb_identity.t

let knowledge_bases_key = Registry_facts.knowledge_bases_key
let active_key = Registry_facts.active_key
let open_resources_by_kb_key = Registry_facts.open_resources_by_kb_key

let last_viewed_resource_by_kb_key =
  Registry_facts.last_viewed_resource_by_kb_key

let session_key id = Registry_facts.session_prefix ^ id

let kb_of_session_key key =
  let n = String.length Registry_facts.session_prefix in
  if
    String.starts_with ~prefix:Registry_facts.session_prefix key
    && String.length key > n
  then Some (String.sub key n (String.length key - n))
  else None

let text value = `String value

let optional name fields =
  match List.assoc_opt name fields with
  | Some (`String value) -> Some value
  | _ -> None

let parse text = Result.to_option (Strict_json.read text)

let decode_session source =
  Option.bind (parse source) (fun body ->
      Result.to_option (Records.Stored_session.of_json body))

let encode_session session =
  Strict_json.write (Records.Stored_session.to_json session)

(* The text of the access token [session] keeps. *)
let access_of (session : Records.Stored_session.t) =
  let (Records.Access_token.Access_token access) = session.access in
  access

let stored_session storage id =
  Option.bind (Storage.get storage (session_key id)) decode_session

(* Puts [next] in place of a knowledge base's stored sign-in, or nothing for
   None, as one step with reading the one it replaced. *)
let swap_stored_session storage id next =
  let replaced = ref None in
  Storage.update storage (session_key id) (fun stored ->
      replaced := Option.bind stored decode_session;
      Option.map encode_session next);
  !replaced

(* Deletes what a client kept, on a knowledge base, of the person a forgotten
   sign-in named: the stream's places and every persisted query's key, whether
   or not each holds anything. A sign-in that named nobody deletes nothing.
   Every delete of what forgetting a sign-in deletes goes through it. *)
let forget_kept storage id (forgotten : Records.Stored_session.t option) =
  Option.iter
    (fun person_key ->
      let persistence = { Storage_persister.storage; kb_id = id; person_key } in
      Storage.delete storage (Storage_persister.last_event_id_key persistence);
      List.iter
        (fun (Kept_queries.Kept kept) ->
          Storage.delete storage
            (Storage_persister.cache_key persistence kept.name))
        Kept_queries.all)
    (Option.bind forgotten (fun (session : Records.Stored_session.t) ->
         session.person_key))

(* Revokes a forgotten sign-in at the issuer that issued it, where it states
   where, in a fiber of the registry's own: forgetting waits on no issuer, and
   what the issuer answers, or whether it answers, changes nothing. *)
let revoke_forgotten (config : xynolog_browser_config)
    (forgotten : Records.Stored_session.t option) =
  Option.iter
    (fun (session : Records.Stored_session.t) ->
      Option.iter
        (fun revocation_endpoint ->
          Eio.Fiber.fork ~sw:config.sw (fun () ->
              try
                ignore
                  (Oauth.revoke ~clock:config.clock
                     ~timing:config.transport_timing config.http
                     ~revocation_endpoint ~client_id:session.client_id
                     ~refresh_token:session.refresh)
              with
              | Eio.Cancel.Cancelled _ as cancelled -> raise cancelled
              | _ -> ()))
        session.revocation_endpoint)
    forgotten

let store_session storage id session =
  forget_kept storage id (swap_stored_session storage id (Some session))

let clear_stored_session storage id =
  forget_kept storage id (swap_stored_session storage id None)

let load_knowledge_bases storage =
  match Option.bind (Storage.get storage knowledge_bases_key) parse with
  | Some (`List values) ->
      List.filter_map
        (fun value ->
          Result.to_option
            (Models.read Models.knowledge_base
               (Yojson.Raw.from_string (Yojson.Safe.to_string value))))
        values
  | _ -> []

let save_knowledge_bases storage values =
  Storage.set storage knowledge_bases_key
    ("[" ^ String.concat "," (List.map Models.encode values) ^ "]")

let same_place a b =
  match (Records.Kb_endpoint.of_model a, Records.Kb_endpoint.of_model b) with
  | HttpEndpoint a, HttpEndpoint b ->
      a.protocol = b.protocol
      && String.lowercase_ascii a.host = String.lowercase_ascii b.host
      && a.port = b.port
  | LocalEndpoint a, LocalEndpoint b -> a.kb_id = b.kb_id
  | _ -> false

let sort_open_resources tabs =
  List.stable_sort
    (fun (a : Records.Open_resource.t) (b : Records.Open_resource.t) ->
      compare (a.order, a.opened_at) (b.order, b.opened_at))
    tabs

let apply_tab_checks tabs checks =
  List.filter_map
    (fun (tab : Records.Open_resource.t) ->
      match List.assoc_opt tab.id checks with
      | Some Records.Tab_check.Gone -> None
      | Some (Ready { name; media_type }) -> Some { tab with name; media_type }
      | _ -> Some tab)
    tabs

let knowledge_bases browser = load_knowledge_bases browser.config.storage
let active_id browser = browser.active

(* A storage refuses a write by raising, and the caller may try again. *)
let locked browser f = Lock.exclusively ~protect:false browser.lock f
let errors browser = Kept_for_first_reader.read browser.said

let active_client browser =
  Option.map
    (fun { session; _ } -> State_units.Session.client session)
    browser.connected

(* The registry is the one reader of a session's errors, from the first thing
   it said, until it ends. *)
let read browser { session; signals } =
  let _release =
    State_units.Session.errors session
      ~on_value:(function
        | Client.Own error -> Kept_for_first_reader.say browser.said error
        | Client.Transport_failure { code; message; _ }
          when code = Error_codes.Transport.Forbidden ->
            State_units.Session_signals.notify_permission_denied signals
              ~detail:(Some message)
        | Client.Transport_failure _ -> ())
      ~on_close:ignore
  in
  ()

(* The client closes first, so what its closing flush meets is said before the
   session's errors end. *)
let finish { session; signals } =
  Fun.protect
    ~finally:(fun () ->
      State_units.Session.dispose session;
      State_units.Session_signals.dispose signals)
    (fun () -> Client.close (State_units.Session.client session))

let disconnect browser =
  let connected = browser.connected in
  browser.connected <- None;
  Option.iter finish connected

let close browser =
  locked browser (fun () ->
      browser.closed <- true;
      browser.generation <- ref ();
      List.iter (fun stop -> stop ()) browser.hearing;
      browser.hearing <- [];
      Option.iter (fun stop -> stop ()) browser.hearing_sign_in;
      browser.hearing_sign_in <- None;
      disconnect browser);
  Kept_for_first_reader.close browser.said

let id kb = (Records.Knowledge_base.of_model kb).id
let did kb = (Records.Knowledge_base.of_model kb).did

let endpoint kb =
  Result.get_ok
    (Records.Kb_endpoint.to_model (Records.Knowledge_base.of_model kb).endpoint)

(* A refusal is the knowledge base answering that it cannot say what it is;
   any other failure, a reply that does not read among them, is not having
   reached it. A description read from its model writes back to one. *)
let describe_connection client =
  match Client.Browse.kb client with
  | Error
      {
        Request_failure.code = `Bus_request Error_codes.Bus_request.Rejected;
        _;
      } ->
      Error Error_codes.Kb_identity.Not_reported
  | Error _ -> Error Error_codes.Kb_identity.Unreachable
  | Ok (read : Records.Kb_description.t) -> (
      match Records.Kb_description.to_model read with
      | Error _ -> invalid_arg "a KbDescription read from its model writes back"
      | Ok description -> (
          match Identity.knowledge_base_did read.domain with
          | Ok did -> Ok { Records.Connection_identity.did; description }
          | Error _ -> Error Error_codes.Kb_identity.Not_reported))

(* What a knowledge base said of itself at [time], beyond its name: the time
   in UTC, to the millisecond. *)
let kb_read (info : Records.Kb_description.t) time =
  {
    Records.Kb_read.at =
      Ptime.to_rfc3339 ~frac_s:3 ~tz_offset_s:0
        (Option.get (Ptime.of_float_s time));
    git_branch = info.git_branch;
  }

(* An activation another context's write brought has no caller to answer: a
   session its factory could not build is said on [errors]. *)
let activated_elsewhere (_ : (State_units.Session.t, activation_error) result) =
  ()

(* The registry holds which knowledge base is active: what was kept under
   [active_key] when it was made, then each it makes active. What another
   context keeps there changes nothing it holds. It hears another context's
   writes of the active one's sign-in, and of no other. *)
let rec hold_active browser next =
  if browser.active <> next then (
    Option.iter (fun stop -> stop ()) browser.hearing_sign_in;
    browser.active <- next;
    browser.hearing_sign_in <-
      (if browser.closed then None
       else
         Option.bind next (fun id ->
             Storage.subscribe browser.config.storage (session_key id)
               (active_sign_in_written_elsewhere browser id))))

and keep_active browser next =
  (match next with
  | Some key -> Storage.set browser.config.storage active_key key
  | None -> Storage.delete browser.config.storage active_key);
  hold_active browser next

and activate browser key =
  let begun =
    locked browser (fun () ->
        if browser.closed then Error Superseded
        else
          match
            List.find_opt (fun kb -> id kb = key) (knowledge_bases browser)
          with
          | None -> Error (Unknown_kb { kb_id = key })
          | Some kb ->
              let generation = ref () in
              browser.generation <- generation;
              browser.making <- browser.making + 1;
              Ok (generation, browser.active, kb))
  in
  match begun with
  | Error _ as refused -> refused
  | Ok (generation, before, kb) ->
      Fun.protect
        ~finally:(fun () ->
          Lock.exclusively ~protect:true browser.lock (fun () ->
              browser.making <- browser.making - 1))
        (fun () -> make_session browser key generation before kb)

and make_session browser key generation before kb =
  let storage = browser.config.storage in
  let signals = State_units.Session_signals.make () in
  match browser.config.factory { kb; storage; signals } with
  | Error (refused : Client.session_error) ->
      State_units.Session_signals.dispose signals;
      if not (locked browser (fun () -> browser.closed)) then
        Kept_for_first_reader.say browser.said
          {
            Client.code = Error_codes.Session.Construct_failed;
            message =
              "Could not construct the knowledge base's session: "
              ^ refused.message;
          };
      Error (Unavailable refused)
  | Ok (session, identity) ->
      let connection = { session; signals } in
      read browser connection;
      locked browser (fun () ->
          let reported = Identifiers.Kb_did.to_string identity.did in
          if reported <> did kb then (
            finish connection;
            Error (Identity_conflict reported))
          else if
            browser.generation != generation
            || browser.active <> before
            || not
                 (List.exists
                    (fun current ->
                      id current = key
                      && did current = did kb
                      && same_place (endpoint current) (endpoint kb))
                    (knowledge_bases browser))
          then (
            finish connection;
            Error Superseded)
          else (
            disconnect browser;
            browser.connected <- Some connection;
            keep_active browser (Some key);
            Ok session))

(* Another context wrote the active knowledge base's sign-in. Deleted, its
   session ends and it stays active with none, as a sign-out here leaves it;
   what was kept for its person the other context forgot. Stored while no
   session of it is held or being made, a session is opened over it. Written
   anew under a session, the session goes on: its client follows its own
   sign-in. *)
and active_sign_in_written_elsewhere browser key sign_in =
  let opens =
    locked browser (fun () ->
        if browser.closed || browser.active <> Some key then false
        else
          match sign_in with
          | None ->
              browser.generation <- ref ();
              disconnect browser;
              false
          | Some _ -> Option.is_none browser.connected && browser.making = 0)
  in
  if opens then activated_elsewhere (activate browser key)

(* Another context wrote the list of knowledge bases, which the registry reads
   where it is kept, writing nothing back. When the active one is gone from
   it, the first left is made active, or none, as a removal here does, and its
   session opened; its sign-in, and what was open in it, the other context
   forgot. *)
let knowledge_bases_written_elsewhere browser =
  let next =
    locked browser (fun () ->
        let held = knowledge_bases browser in
        match browser.active with
        | Some active
          when (not browser.closed)
               && not (List.exists (fun kb -> id kb = active) held) ->
            let next = Option.map id (List.nth_opt held 0) in
            browser.generation <- ref ();
            keep_active browser next;
            disconnect browser;
            next
        | _ -> None)
  in
  Option.iter (fun key -> activated_elsewhere (activate browser key)) next

let record_sign_in browser (signed : Records.Signed_in.t) =
  let info = Records.Kb_description.of_model signed.description in
  match Identity.knowledge_base_did info.domain with
  | Error _ -> Error (Identity Error_codes.Kb_identity.Not_reported)
  | Ok reported ->
      let identity =
        {
          Records.Connection_identity.did = reported;
          description = signed.description;
        }
      in
      let storage = browser.config.storage in
      let key, replaced, outcome =
        locked browser (fun () ->
            let values = knowledge_bases browser in
            let at_address =
              List.filter
                (fun kb -> same_place (endpoint kb) signed.endpoint)
                values
            in
            (* The address, the entry signed in to again and the row clicked
               say what the person believed, and are reported back, never acted
               on: the did the knowledge base reports decides the entry. An
               address with several entries singles out no belief of its own. *)
            let believed =
              match (signed.kb_id, at_address) with
              | Some key, _ -> List.find_opt (fun kb -> id kb = key) values
              | None, [ only ] -> Some only
              | None, _ -> None
            in
            (* An entry is read only when its did meets KbDid's pattern, so a
               believed entry's did parses. *)
            let expected =
              match (signed.expected_did, believed) with
              | Some did, _ ->
                  Some { Records.Expected.did; name = signed.expected_name }
              | None, Some kb ->
                  let entry = Records.Knowledge_base.of_model kb in
                  Some
                    {
                      did =
                        Result.get_ok (Identifiers.Kb_did.of_string entry.did);
                      name = Some entry.label;
                    }
              | None, None -> None
            in
            let prior =
              List.find_opt
                (fun kb -> did kb = Identifiers.Kb_did.to_string identity.did)
                at_address
            in
            let key =
              match prior with
              | Some kb -> id kb
              | None -> browser.config.fresh_id ()
            in
            (* An entry the sign-in lands on keeps its own address: it is the
               address the knowledge base answered at. *)
            let kb =
              let read =
                Some (kb_read info (Clock.wall_now browser.config.clock))
              in
              Result.get_ok
                (Records.Knowledge_base.to_model
                   (match prior with
                   | Some prior ->
                       {
                         (Records.Knowledge_base.of_model prior) with
                         label = info.name;
                         last_read = read;
                       }
                   | None ->
                       {
                         id = key;
                         label = info.name;
                         endpoint = Records.Kb_endpoint.of_model signed.endpoint;
                         did = Identifiers.Kb_did.to_string identity.did;
                         last_read = read;
                       }))
            in
            let values =
              match prior with
              | None -> values @ [ kb ]
              | Some _ ->
                  List.map
                    (fun prior -> if id prior = key then kb else prior)
                    values
            in
            let replaced =
              swap_stored_session storage key (Some signed.session)
            in
            save_knowledge_bases storage values;
            keep_active browser (Some key);
            browser.generation <- ref ();
            disconnect browser;
            (key, replaced, { Records.Sign_in_outcome.kb; expected }))
      in
      (* A new sign-in names nobody until its gateway names them: the person
         the one it replaced named is forgotten, once the client is closed, so
         nothing its closing writes is left. *)
      forget_kept storage key replaced;
      Ok outcome

let session_status browser key =
  match stored_session browser.config.storage key with
  | None -> Enums.Kb_session_status.Signed_out
  | Some session -> (
      match Session.token_expiry (access_of session) with
      | Some expiry when expiry <= Clock.wall_now browser.config.clock ->
          Expired
      | _ -> Authenticated)

(* A knowledge base is forgotten when the registry holds an entry of it or a
   sign-in is stored for it: a removal or a write cut short can leave one, so
   that no credential stays stored for want of an entry. *)
let forgettable browser key : (unit, forget_error) result =
  if
    List.exists (fun kb -> id kb = key) (knowledge_bases browser)
    || Option.is_some (Storage.get browser.config.storage (session_key key))
  then Ok ()
  else Error (Unknown_kb { kb_id = key })

let sign_out browser key =
  let storage = browser.config.storage in
  let forgotten =
    locked browser (fun () ->
        Result.map
          (fun () ->
            browser.generation <- ref ();
            let forgotten = swap_stored_session storage key None in
            (* It stays the active one, with no session, until another is made
               active or a sign-in brings one up. *)
            if browser.active = Some key then disconnect browser;
            forgotten)
          (forgettable browser key))
  in
  Result.map
    (fun forgotten ->
      forget_kept storage key forgotten;
      revoke_forgotten browser.config forgotten)
    forgotten

let by_kb_in text =
  match parse text with Some (`Assoc fields) -> Some fields | _ -> None

let committed_by_kb = function
  | None -> []
  | Some text -> (
      match by_kb_in text with
      | Some fields -> fields
      | None -> invalid_arg "invalid registry state document")

(* What is kept under [key] as the registry is made. Text that does not read as
   kept by knowledge base leaves it holding nothing, as it leaves what it holds
   when another context writes it. *)
let by_kb_at storage key =
  {
    key;
    held =
      (match Option.bind (Storage.get storage key) by_kb_in with
      | Some fields -> fields
      | None -> []);
  }

let open_resources browser ~kb_id =
  match List.assoc_opt kb_id browser.open_by_kb.held with
  | Some (`List tabs) ->
      List.filter_map
        (fun tab ->
          Result.to_option
            (Models.read Models.open_resource
               (Yojson.Raw.from_string (Yojson.Safe.to_string tab)))
          |> Option.map Records.Open_resource.of_model)
        tabs
      |> sort_open_resources
  | _ -> []

(* Changes what is kept for [kb_id] against what storage holds, as one step,
   and holds what is then kept. *)
let set_by_kb browser kept kb_id value =
  let written = ref kept.held in
  Storage.update browser.config.storage kept.key (fun stored ->
      let committed = committed_by_kb stored in
      let prior = List.remove_assoc kb_id committed in
      let fields =
        Option.fold ~none:prior
          ~some:(fun value -> (kb_id, value) :: prior)
          value
      in
      written := fields;
      if Option.is_none value && not (List.mem_assoc kb_id committed) then
        stored
      else Some (Strict_json.write (`Assoc fields)));
  kept.held <- !written

let set_open_resources browser ~kb_id tabs =
  let encode tab =
    Yojson.Safe.from_string
      (Yojson.Raw.to_string (Records.Open_resource.to_json tab))
  in
  locked browser (fun () ->
      set_by_kb browser browser.open_by_kb kb_id
        (Some (`List (List.map encode tabs))))

let last_viewed browser ~kb_id = optional kb_id browser.viewed_by_kb.held

let set_last_viewed browser ~kb_id resource =
  locked browser (fun () ->
      set_by_kb browser browser.viewed_by_kb kb_id (Option.map text resource))

let remove browser key =
  let storage = browser.config.storage in
  let forgotten =
    locked browser (fun () ->
        Result.map
          (fun () ->
            browser.generation <- ref ();
            let forgotten = swap_stored_session storage key None in
            List.iter
              (fun kept -> set_by_kb browser kept key None)
              [ browser.open_by_kb; browser.viewed_by_kb ];
            let rest =
              List.filter (fun kb -> id kb <> key) (knowledge_bases browser)
            in
            save_knowledge_bases storage rest;
            if browser.active = Some key then (
              keep_active browser (Option.map id (List.nth_opt rest 0));
              disconnect browser);
            forgotten)
          (forgettable browser key))
  in
  Result.map
    (fun forgotten ->
      forget_kept storage key forgotten;
      revoke_forgotten browser.config forgotten)
    forgotten

(* Another context wrote what is kept under [kept]'s key: the registry holds
   it, as it reads it when it is made. Text that does not read as kept by
   knowledge base, and a deletion, leave what it holds as it is. *)
let follow browser kept =
  Storage.subscribe browser.config.storage kept.key (fun written ->
      Option.iter
        (fun fields -> locked browser (fun () -> kept.held <- fields))
        (Option.bind written by_kb_in))

let new_xynolog_browser config =
  let storage = config.storage in
  let browser =
    {
      config;
      lock = Eio.Mutex.create ();
      said = Kept_for_first_reader.make ();
      connected = None;
      generation = ref ();
      closed = false;
      active = None;
      making = 0;
      open_by_kb = by_kb_at storage open_resources_by_kb_key;
      viewed_by_kb = by_kb_at storage last_viewed_resource_by_kb_key;
      hearing = [];
      hearing_sign_in = None;
    }
  in
  hold_active browser (Storage.get storage active_key);
  browser.hearing <-
    List.filter_map Fun.id
      [
        Storage.subscribe storage knowledge_bases_key (fun _ ->
            knowledge_bases_written_elsewhere browser);
        follow browser browser.open_by_kb;
        follow browser browser.viewed_by_kb;
      ];
  browser

let pending_authorization_key = Registry_facts.pending_authorization_key

type kept_sign_in = {
  held : unit -> Records.Stored_session.t option;
  keep : Records.Stored_session.t -> unit;
  renewed :
    Records.Stored_session.t -> access:string -> refresh:string -> string option;
  record_person_key : access:string -> person_key:string -> bool;
  forget : holding:string -> unit;
}

let kept_in storage id =
  let key = session_key id in
  {
    held = (fun () -> stored_session storage id);
    keep = store_session storage id;
    renewed =
      (fun read ~access ~refresh ->
        let kept = ref None in
        Storage.update storage key (fun stored ->
            match Option.bind stored decode_session with
            | None -> stored
            | Some current
              when access_of current <> access_of read
                   || current.refresh <> read.refresh ->
                kept := Some (access_of current);
                stored
            | Some current ->
                kept := Some access;
                Some
                  (encode_session
                     {
                       current with
                       access = Records.Access_token.Access_token access;
                       refresh;
                     }));
        !kept);
    record_person_key =
      (fun ~access ~person_key ->
        let names = ref false in
        Storage.update storage key (fun stored ->
            match Option.bind stored decode_session with
            | Some current when access_of current = access -> (
                match current.person_key with
                | Some named ->
                    names := named = person_key;
                    stored
                | None ->
                    names := true;
                    Some
                      (encode_session
                         { current with person_key = Some person_key }))
            | _ -> stored);
        !names);
    forget =
      (fun ~holding ->
        let forgotten = ref None in
        Storage.update storage key (fun stored ->
            match Option.bind stored decode_session with
            | Some current when access_of current = holding ->
                forgotten := Some current;
                None
            | _ -> stored);
        forget_kept storage id !forgotten);
  }

let renew_kept kept ~clock ~timing ~http ~holding =
  match kept.held () with
  | None -> Session.Refused
  | Some before
    when Kept_renewal.renewed_elsewhere ~now:(Clock.wall_now clock) ~holding
           ~expiry:(Tokens.token_expiry (access_of before))
           (access_of before) ->
      Session.Renewed (access_of before)
  | Some before ->
      (* An issuer that rotates refresh tokens spends the old one when it
         answers: the exchange and the write of what it brought run to their
         end, whoever stops waiting. *)
      Eio.Cancel.protect (fun () ->
          let issued =
            Oauth.refresh_kept ~clock ~timing http
              ~token_endpoint:before.token_endpoint ~client_id:before.client_id
              ~refresh_token:before.refresh
          in
          (* What is kept once the renewal is over: one renewed or replaced
             meanwhile stands, and is given. *)
          let kept_now ~otherwise =
            match kept.held () with
            | None -> Session.Refused
            | Some current when access_of current <> access_of before ->
                Session.Renewed (access_of current)
            | Some _ -> otherwise
          in
          match issued with
          | Ok tokens -> (
              match
                kept.renewed before ~access:tokens.access_token
                  ~refresh:
                    (Option.value tokens.refresh_token ~default:before.refresh)
              with
              | Some access -> Session.Renewed access
              | None -> Session.Refused)
          | Error failure when Oauth.refresh_refused failure ->
              kept.forget ~holding:(access_of before);
              kept_now ~otherwise:Session.Refused
          | Error _ -> kept_now ~otherwise:Session.Unavailable)

let start_kept_session kept ~sw ~clock ~timing ~http =
  Session.start ~keep_on_unavailable:true
    ~on_rejected:(fun token -> kept.forget ~holding:token)
    ~sw ~clock ~timing
    ~initial_token:
      (Option.map
         (fun (session : Records.Stored_session.t) -> access_of session)
         (kept.held ()))
    ~renew:(renew_kept kept ~clock ~timing ~http)
    ()

(* What a session's client keeps for the person its gateway names: nothing
   until it is attached for them. Each write is made only while the kept
   sign-in names that person, checked and made as one step under [lock]. Once
   a write finds it forgotten, or naming nobody or another person, or the
   session has stopped it, that write and every one after it are dropped. *)
type keeping = {
  lock : Eio.Mutex.t;
  mutable stopped : bool;
  mutable attached : bool;
}

let while_named storage kept keeping ~person_key =
  let update key change =
    Lock.exclusively ~protect:true keeping.lock (fun () ->
        if not keeping.stopped then
          match kept.held () with
          | Some { person_key = Some named; _ } when named = person_key ->
              Storage.update storage key change
          | _ -> keeping.stopped <- true)
  in
  Storage.make ~get:(Storage.get storage) ~update ()

let http_session_factory ~sw ~clock ~client_timing ~transport_timing ~http ~call
    ~fresh_id ({ kb; storage; signals } : session_factory_options) =
  let registered = Records.Knowledge_base.of_model kb in
  let refused message =
    Error { Client.code = Error_codes.Session.Construct_failed; message }
  in
  match registered.endpoint with
  | LocalEndpoint _ -> refused "The knowledge base is not reached over HTTP"
  | HttpEndpoint reached -> (
      match
        Option.bind
          (Result.to_option (Records.Http_endpoint.to_model reached))
          Host_name.gateway_url
      with
      | None -> refused "The knowledge base's host is no host's name"
      | Some gateway -> (
          let held = kept_in storage registered.id in
          let keeping =
            { lock = Eio.Mutex.create (); stopped = false; attached = false }
          in
          let stop () =
            Lock.exclusively ~protect:true keeping.lock (fun () ->
                keeping.stopped <- true)
          in
          (* The session's own forget of its sign-in, its expiry or its
             refusal, stops what its client keeps first: a write that passed
             its check lands before what was kept of the person is deleted,
             and none is made after. *)
          let kept =
            {
              held with
              forget =
                (fun ~holding ->
                  stop ();
                  held.forget ~holding);
            }
          in
          let credentials =
            start_kept_session kept ~sw ~clock ~timing:transport_timing ~http
          in
          let client =
            Client.connect ~client_timing ~transport_timing ~sw ~clock
              ~session:credentials ~client_id:(fresh_id ()) ~key:fresh_id
              ~gateway ~call:(call ~gateway)
              ~global:Bus_registry.bridged_channels ~on_event:ignore ()
          in
          let attach person_key =
            Lock.exclusively ~protect:true keeping.lock (fun () ->
                if not (keeping.stopped || keeping.attached) then (
                  keeping.attached <- true;
                  client.Client_record.keep
                    {
                      Storage_persister.storage =
                        while_named storage kept keeping ~person_key;
                      kb_id = registered.id;
                      person_key;
                    }))
          in
          Option.iter attach
            (Option.bind (kept.held ())
               (fun (session : Records.Stored_session.t) -> session.person_key));
          (* The person the gateway names is recorded on the sign-in while it
             still holds the token asked about and names nobody else, and what
             was kept for them is attached before the answer is taken. A
             sign-in that cannot record them is not known to name anyone: the
             client keeps nothing more, and that is said. *)
          let named ~token user =
            let person_key =
              Storage_persister.person_key
                (Records.User_response.of_model user).did
            in
            match kept.record_person_key ~access:token ~person_key with
            | true -> attach person_key
            | false -> ()
            | exception (Eio.Cancel.Cancelled _ as cancelled) -> raise cancelled
            | exception failure ->
                stop ();
                Kept_for_first_reader.say client.Client_record.said
                  (Client.Own
                     {
                       code = Error_codes.Session.Keep_failed;
                       message =
                         "Who the gateway named could not be recorded on the \
                          sign-in: " ^ Printexc.to_string failure;
                     })
          in
          let session =
            State_units.Session.make
              ~on_auth_failed:(fun reason ->
                State_units.Session_signals.notify_session_ended signals ~reason)
              ~named ~id:(fresh_id ())
              ~kb:
                {
                  id = registered.id;
                  label = registered.label;
                  endpoint = registered.endpoint;
                }
              client
          in
          match describe_connection client with
          | Ok identity -> Ok (session, identity)
          | Error unverifiable ->
              Fun.protect
                ~finally:(fun () -> State_units.Session.dispose session)
                (fun () -> Client.close client);
              refused (Error_codes.Kb_identity.code unverifiable)))

let begin_sign_in browser ~issuer ~random ~redirect_uri ~target ?kb_id
    ?expected_did ?expected_name () =
  Result.map
    (fun issuer ->
      let pending =
        Oauth.begin_redirect issuer ~random
          {
            Records.Begin_authorization_options.target;
            redirect_uri;
            kb_id;
            expected_did;
            expected_name;
          }
      in
      locked browser (fun () ->
          Storage.set browser.config.storage pending_authorization_key
            (Strict_json.write (Records.Pending_authorization.to_json pending)));
      Oauth.url pending)
    (Oauth.discover ~clock:browser.config.clock
       ~timing:browser.config.transport_timing browser.config.http ~issuer)

let complete_sign_in browser ~callback ~describe =
  let pending =
    locked browser (fun () ->
        let value = ref None in
        Storage.update browser.config.storage pending_authorization_key
          (fun stored ->
            value := stored;
            None);
        let value = !value in
        Option.bind value (fun source ->
            Option.bind (parse source) (fun body ->
                Result.to_option (Records.Pending_authorization.of_json body))))
  in
  let ( let* ) = Result.bind in
  let* pending =
    match pending with
    | Some pending -> Ok pending
    | None -> Error (Sign_in Error_codes.Sign_in.No_pending)
  in
  let* endpoint =
    Models.read Models.kb_endpoint (Models.json pending.target)
    |> Result.map_error (fun _ -> Sign_in Error_codes.Sign_in.No_pending)
  in
  let* tokens =
    Oauth.finish_redirect ~clock:browser.config.clock
      ~timing:browser.config.transport_timing browser.config.http pending
      ~callback
    |> Result.map_error (fun (error : Oauth.error) -> Sign_in error.code)
  in
  let* refresh =
    match tokens.refresh_token with
    | Some value -> Ok value
    | None -> Error (Sign_in Error_codes.Sign_in.Exchange)
  in
  let* description =
    describe endpoint ~access:tokens.access_token
    |> Result.map_error (fun code -> Identity code)
  in
  record_sign_in browser
    {
      Records.Signed_in.endpoint;
      description;
      session =
        {
          Records.Stored_session.access =
            Records.Access_token.Access_token tokens.access_token;
          refresh;
          client_id = Oauth_facts.browser;
          token_endpoint = pending.issuer.token;
          revocation_endpoint = pending.issuer.revocation;
          person_key = None;
        };
      kb_id = pending.kb_id;
      expected_did = pending.expected_did;
      expected_name = pending.expected_name;
    }
