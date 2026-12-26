(* protocol/specs/src/session/cache-cases.json, every case through the
   persister of its query, under the keys session/stored.json gives a
   knowledge base and a person. *)

open Eio.Std
open Xynolog
module Cases = Xynolog.Protocol_data.Session_cache_cases

let session_cache_cases =
  Xynolog.Protocol_data.session_cache_cases Protocol_root.root

module Stored = Xynolog.Protocol_data.Session_stored

let session_stored = Xynolog.Protocol_data.session_stored Protocol_root.root

module J = Yojson.Safe.Util

let check condition reason = Alcotest.(check bool) reason true condition
let example = session_stored.last_event_id_key_prefix.example

let persistence storage =
  {
    Storage_persister.storage;
    kb_id = example.kb_id;
    person_key = Storage_persister.person_key example.did;
  }

let mock_clock () =
  let mono = Eio_mock.Clock.Mono.make () in
  let wall = Eio_mock.Clock.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall ~jitter:(Random.State.make [| 7 |])
    |> fun clock -> Clock.with_jitter clock (fun () -> 0.)
  in
  (clock, mono)

let advance mono milliseconds =
  Eio_mock.Clock.Mono.set_time mono
    (Mtime.add_span (Eio.Time.Mono.now mono) Mtime.Span.(milliseconds * ms)
    |> Option.get)

let settle () =
  for _ = 1 to 16 do
    Fiber.yield ()
  done

(* JSON with each object's members in one order, so two values compare by
   what they hold. *)
let rec canonical : Yojson.Safe.t -> Yojson.Safe.t = function
  | `Assoc members ->
      `Assoc
        (List.sort compare
           (List.map (fun (name, value) -> (name, canonical value)) members))
  | `List values -> `List (List.map canonical values)
  | value -> value

let as_map entries =
  List.sort compare
    (List.map (fun (key, value) -> (key, canonical value)) entries)

let entries_of json =
  List.map
    (fun entry -> (J.to_string (J.member "key" entry), J.member "value" entry))
    (J.to_list json)

let kept name =
  match
    List.find_opt
      (fun (Kept_queries.Kept query) -> query.name = name)
      Kept_queries.all
  with
  | Some kept -> kept
  | None -> Alcotest.fail (name ^ " is no query a client keeps")

let key_text : type key. key Storage_persister.key -> key -> string =
 fun witness key ->
  match witness with
  | Resource_id -> Identifiers.Resource_id.to_string key
  | Annotation_id -> Identifiers.Annotation_id.to_string key
  | Whole -> session_stored.whole_key.key

let key_of : type key. key Storage_persister.key -> string -> key =
 fun witness text ->
  match witness with
  | Resource_id -> Result.get_ok (Identifiers.Resource_id.of_string text)
  | Annotation_id -> Result.get_ok (Identifiers.Annotation_id.of_string text)
  | Whole -> ()

let raw json = Yojson.Raw.from_string (Yojson.Safe.to_string json)

let safe witness value =
  Yojson.Safe.from_string
    (Yojson.Raw.to_string (Storage_persister.json witness value))

let stored_text ~stored ~stored_text =
  match (stored, stored_text) with
  | Some json, None -> Yojson.Safe.to_string json
  | None, Some text -> text
  | _ ->
      Alcotest.fail "a case states both, or neither, of stored and storedText"

(* A load: what the persister keeps of the document stored under the query's
   key. *)
let load row () =
  Eio_mock.Backend.run @@ fun () ->
  let clock, _ = mock_clock () in
  let json = Cases.cases_item_json row in
  let name = J.to_string (J.member "query" json) in
  let (Kept_queries.Kept query) = kept name in
  let storage = Testing.shared_storage () |> Testing.storage_context in
  let key = Storage_persister.cache_key (persistence storage) name in
  Storage.set storage key
    (stored_text
       ~stored:(J.to_option Fun.id (J.member "stored" json))
       ~stored_text:(J.to_option J.to_string (J.member "storedText" json)));
  let loaded =
    Storage_persister.load
      (Storage_persister.make ~storage ~key ~clock query.key query.value)
  in
  check
    (as_map
       (List.map
          (fun (key, value) -> (key_text query.key key, safe query.value value))
          loaded)
    = as_map (entries_of (J.member "kept" json)))
    (J.to_string (J.member "name" json))

(* The document written under [key]: its version, and its entries as a map,
   each ending with a stamp that is a whole number of at least 0. *)
let written storage key =
  match Storage.get storage key with
  | None -> None
  | Some text ->
      let document = Yojson.Safe.from_string text in
      let entries =
        List.map
          (function
            | `List [ `String key; value; `Int stamp ] when stamp >= 0 ->
                (key, value)
            | _ -> Alcotest.fail "an entry is not a key, a value and a stamp")
          (J.to_list (J.member "entries" document))
      in
      Some (J.to_int (J.member "version" document), as_map entries)

let expected json =
  let document = J.member "written" json in
  Some
    ( J.to_int (J.member "version" document),
      as_map (entries_of (J.member "entries" document)) )

(* A save: the document the persister writes of what the query holds. *)
let write row () =
  Eio_mock.Backend.run @@ fun () ->
  let clock, _ = mock_clock () in
  let json = Cases.writes_item_json row in
  let name = J.to_string (J.member "query" json) in
  let (Kept_queries.Kept query) = kept name in
  let storage = Testing.shared_storage () |> Testing.storage_context in
  let key = Storage_persister.cache_key (persistence storage) name in
  Storage_persister.save
    (Storage_persister.make ~storage ~key ~clock query.key query.value)
    (List.map
       (fun (key, value) ->
         ( key_of query.key key,
           Result.get_ok (Storage_persister.read query.value (raw value)) ))
       (entries_of (J.member "held" json)));
  check
    (written storage key = expected json)
    (J.to_string (J.member "name" json))

(* The live key a kept query's entry is held under. *)
let live_key : type key.
    string -> key Storage_persister.key -> string -> Live_query.key =
 fun name witness entry ->
  match witness with
  | Resource_id -> (name, Some entry, None)
  | Annotation_id -> (name, None, Some entry)
  | Whole -> (name, None, None)

(* A refused write, through a client: the storage refuses the first write of
   the query's document, the save stays owed, and the client's closing flush
   writes it. *)
let refused_write row () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, mono = mock_clock () in
  let json = Cases.refused_writes_item_json row in
  let why = J.to_string (J.member "name" json) in
  let name = J.to_string (J.member "query" json) in
  let (Kept_queries.Kept query) = kept name in
  let shared = Testing.storage_context (Testing.shared_storage ()) in
  let key = Storage_persister.cache_key (persistence shared) name in
  let refused = ref false in
  let storage =
    Storage.make ~get:(Storage.get shared)
      ~update:(fun at change ->
        if at = key && not !refused then (
          refused := true;
          failwith "the storage refuses the first write")
        else Storage.update shared at change)
      ()
  in
  let held = entries_of (J.member "held" json) in
  let requested, answered =
    match List.assoc_opt name Live_query.operations with
    | Some (Bus_registry.Operation operation) ->
        ( Bus_registry.name (Bus_registry.request operation),
          Bus_registry.name (Bus_registry.result operation) )
    | None -> Alcotest.fail (name ^ " asks no bus operation")
  in
  let transport =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel request ->
        if channel <> requested then None
        else
          let entry =
            match J.member "resourceId" request with
            | `String id -> id
            | _ -> session_stored.whole_key.key
          in
          (* A resource's answer also says the last of its events it reflects. *)
          let sequence =
            if name = "resource" then [ ("lastSequence", `Int 1) ] else []
          in
          Option.map
            (fun value ->
              ( answered,
                `Assoc [ ("response", `Assoc ((name, value) :: sequence)) ] ))
            (List.assoc_opt entry held))
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"cases"
      ~key:(fun () -> "key")
      ~gateway:Unread_gateway.address ~call:(Testing.call transport)
      ~persistence:(persistence storage) ~global:Bus_registry.bridged_channels
      ~on_event:ignore ()
  in
  let said = ref [] in
  let _release =
    Client.errors client
      ~on_value:(function
        | Client.Own { code; _ } -> said := !said @ [ code ] | _ -> ())
      ~on_close:ignore
  in
  List.iter
    (fun (entry, _) ->
      check
        (Result.is_ok
           (Client.fresh
              (Client.query client (live_key name query.key entry) Result.ok)))
        (why ^ ": the query answers"))
    held;
  advance mono Client_timing.save_debounce_ms;
  settle ();
  check !refused (why ^ ": the first write is made");
  check (written shared key = None) (why ^ ": the refused write leaves nothing");
  check
    (!said = [ Error_codes.Session.Save_refused ])
    (why ^ ": the refusal is said, not "
    ^ String.concat ", " (List.map Error_codes.Session.code !said));
  Client.close client;
  Client.await_closed client;
  Session.close session;
  check (written shared key = expected json) (why ^ ": the closing flush writes")

(* A load of where the stream was. *)
let place (row : Cases.places_item) () =
  let storage = Testing.shared_storage () |> Testing.storage_context in
  let persistence = persistence storage in
  let key = Storage_persister.last_event_id_key persistence in
  Storage.set storage key
    (stored_text ~stored:row.stored ~stored_text:row.stored_text);
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, _ = mock_clock () in
  let transport =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel:_ _ ->
        None)
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"cases"
      ~key:(fun () -> "key")
      ~gateway:Unread_gateway.address ~call:(Testing.call transport)
      ~persistence ~global:[] ~on_event:ignore ()
  in
  let places =
    List.sort compare (Subscription.positions (Client.subscription client))
  in
  Client.close client;
  Client.await_closed client;
  Session.close session;
  check (places = List.sort compare row.kept) row.name

let keys () =
  check
    (Storage_persister.last_event_id_key
       (persistence (Testing.shared_storage () |> Testing.storage_context))
    = example.key)
    "the places' key is the example's";
  let cache = session_stored.cache_key_prefix.example in
  check
    (Storage_persister.cache_key
       {
         Storage_persister.storage =
           Testing.shared_storage () |> Testing.storage_context;
         kb_id = cache.kb_id;
         person_key = Storage_persister.person_key cache.did;
       }
       cache.query
    = cache.key)
    "a query's key is the example's"

let () =
  let named name rows test =
    List.map (fun row -> Alcotest.test_case (name row) `Quick (test row)) rows
  in
  let name json = J.to_string (J.member "name" json) in
  Alcotest.run "cache cases"
    [
      ("keys", [ Alcotest.test_case "stored.json's examples" `Quick keys ]);
      ( "cases",
        named
          (fun row -> name (Cases.cases_item_json row))
          session_cache_cases.cases load );
      ( "writes",
        named
          (fun row -> name (Cases.writes_item_json row))
          session_cache_cases.writes write );
      ( "refusedWrites",
        named
          (fun row -> name (Cases.refused_writes_item_json row))
          session_cache_cases.refused_writes refused_write );
      ( "places",
        named
          (fun (row : Cases.places_item) -> row.name)
          session_cache_cases.places place );
    ]
