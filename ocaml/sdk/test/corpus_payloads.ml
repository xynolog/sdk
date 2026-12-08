(* A client hands on what it was sent: every payload the conformance corpus
   states, each case of its suites as Protocol_data reads it, read as its channel's payload
   and written back, is the JSON it was, and every case is a
   ConformanceCase. A frame's payload is read as its channel reads what it
   receives (Bus_registry.decode_received); a recorded event's payload, which
   a `record` step hands the backend to record, as the schema the registry
   names for it, found by that name (Models.of_name). What a payload states is resolved as the suite resolves it
   (protocol/conformance/sdk/README.md, Values): `$var` is a value the suite
   binds before a case begins or a `let` step binds, and `$join` the text its
   parts make. A payload that captures what only a run tells (an unbound
   `$var`, or `_`) states nothing to compare, and is passed over. So is one
   that holds a `$number`, a number by the text it is written as: that text
   is a read or a written text of json/number-cases.json, which number_cases
   holds. So is a frame a `carry` step writes: the proxy writes it past the gateway, one the
   gateway never sends for a client to refuse or one carrying its trace as a
   gateway that exports writes it, and its case holds what the client does
   with it. A member that a gateway stamps (its name begins with `_`) and the
   schema does not name is left out as it is read. A backend step that marks
   its payload `turnedAway` (protocol/conformance/sdk/README.md) is read as
   the mark says: `refused`, not read; `readWithout`, read and written back
   without the members named, each by the names of the members it is within
   and its own, joined by dots; and every payload no step marks is read
   whole. *)

module B = Xynolog.Bus_registry

(* Every case of the corpus, by its suite and its name. *)
let corpus =
  List.concat_map
    (fun (suite, cases) ->
      List.map
        (fun ({ name; json } : Xynolog.Protocol_data.corpus_case) ->
          (suite ^ " " ^ name, json))
        cases)
    [
      ("sdk", Xynolog.Protocol_data.sdk_suite Protocol_root.root);
      ("worker", Xynolog.Protocol_data.worker_suite Protocol_root.root);
    ]

(* The values the suite binds before every case begins. *)
let bound =
  List.map (fun name -> (name, `String name)) [ "r1"; "r2"; "r3"; "a1"; "a2" ]
  @ List.map
      (fun name -> (name, `String ("did:web:example.org:users:" ^ name)))
      [ "client"; "participant" ]

(* [value] with what it states resolved by [names], or None when part of it
   is known only to a run, or is a [$number]. *)
let rec resolved names (value : Yojson.Safe.t) : Yojson.Safe.t option =
  let all values =
    List.fold_right
      (fun value rest ->
        match (resolved names value, rest) with
        | Some value, Some rest -> Some (value :: rest)
        | _ -> None)
      values (Some [])
  in
  let text = function
    | `String text -> Some text
    | `Int number -> Some (string_of_int number)
    | _ -> None
  in
  match value with
  | `Assoc members when List.mem_assoc "$number" members -> None
  | `Assoc members when List.mem_assoc "$var" members -> (
      match List.assoc "$var" members with
      | `String name -> List.assoc_opt name names
      | _ -> Alcotest.fail "a $var names no value")
  | `Assoc members when List.mem_assoc "$join" members -> (
      match List.assoc "$join" members with
      | `List parts ->
          Option.bind (all parts) (fun parts ->
              List.fold_right
                (fun part rest ->
                  Option.bind rest (fun rest ->
                      Option.map (fun text -> text ^ rest) (text part)))
                parts (Some "")
              |> Option.map (fun text -> `String text))
      | _ -> Alcotest.fail "a $join joins no list")
  | `Assoc members ->
      Option.map
        (fun values -> `Assoc (List.combine (List.map fst members) values))
        (all (List.map snd members))
  | `List items -> Option.map (fun items -> `List items) (all items)
  | `String "_" -> None
  | value -> Some value

module Step = Xynolog.Records.Conformance_step
module Backend_step = Xynolog.Records.Conformance_step_backend
module Turned_away = Xynolog.Records.Conformance_step_backend_turned_away

let safe raw = Yojson.Safe.from_string (Yojson.Raw.to_string raw)

(* Every frame [case] states, each its channel, its payload as resolved with
   the names bound by its `let` steps so far, and the mark of the backend step
   that states it, in the case's order. *)
let frames file (case : Yojson.Safe.t) =
  let steps =
    match
      Xynolog.Models.decode Xynolog.Models.conformance_case
        (Yojson.Safe.to_string case)
    with
    | Ok case -> (Xynolog.Records.Conformance_case.of_model case).steps
    | Error _ -> Alcotest.failf "%s is no ConformanceCase" file
  in
  let names = ref bound and found = ref [] in
  let rec walk marked : Yojson.Safe.t -> unit = function
    | `Assoc members ->
        (match
           (List.assoc_opt "channel" members, List.assoc_opt "payload" members)
         with
        | Some (`String channel), Some payload ->
            found := (channel, resolved !names payload, marked) :: !found
        | _ -> ());
        List.iter (fun (_, member) -> walk marked member) members
    | `List items -> List.iter (walk marked) items
    | _ -> ()
  in
  List.iter
    (fun (step : Step.t) ->
      match step with
      | Backend { backend = Backend_step.Backend.Carry; _ } -> ()
      | Backend { with_; turned_away; _ } ->
          let before = List.length !found in
          Option.iter
            (fun with_ ->
              walk turned_away
                (`Assoc
                   (List.map (fun (name, value) -> (name, safe value)) with_)))
            with_;
          if Option.is_some turned_away && List.length !found <> before + 1 then
            Alcotest.failf
              "%s: a backend step marks what it turns away, and states not one \
               payload"
              file
      | Let { let_ } ->
          List.iter
            (fun (name, value) ->
              let value = safe value in
              Option.iter
                (fun value -> names := (name, value) :: !names)
                (resolved !names value);
              walk None value)
            let_
      | step -> walk None (safe (Step.to_json step)))
    steps;
  List.rev !found

(* [value] with every object's members in order of their names. *)
let rec sorted : Yojson.Safe.t -> Yojson.Safe.t = function
  | `Assoc members ->
      `Assoc
        (List.sort compare (List.map (fun (key, v) -> (key, sorted v)) members))
  | `List items -> `List (List.map sorted items)
  | value -> value

(* The members of [read] that [written] leaves out, each its path, the names
   of the members it is within and its own joined by dots, and its name. *)
let rec left_out path (read : Yojson.Safe.t) (written : Yojson.Safe.t) =
  match (read, written) with
  | `Assoc read, `Assoc written ->
      List.concat_map
        (fun (key, value) ->
          let path = if path = "" then key else path ^ "." ^ key in
          match List.assoc_opt key written with
          | Some back -> left_out path value back
          | None -> [ (path, key) ])
        read
  | `List read, `List written when List.length read = List.length written ->
      List.concat
        (List.mapi
           (fun i (read, written) ->
             left_out (Printf.sprintf "%s[%d]" path i) read written)
           (List.combine read written))
  | _ -> []

(* [value] without the members [written] leaves out. *)
let rec without (value : Yojson.Safe.t) (written : Yojson.Safe.t) =
  match (value, written) with
  | `Assoc members, `Assoc back ->
      `Assoc
        (List.filter_map
           (fun (key, member) ->
             Option.map
               (fun back -> (key, without member back))
               (List.assoc_opt key back))
           members)
  | `List items, `List back when List.length items = List.length back ->
      `List (List.map2 without items back)
  | value, _ -> value

let channel name =
  List.find_opt (fun (B.Channel channel) -> B.name channel = name) B.channels

let recorded_event (B.Channel channel) =
  match B.payload channel with
  | B.Recorded _ -> true
  | B.Component _ | B.Envelope _ | B.Empty | B.Void -> false

(* [payload] as [channel] reads it and writes it back, or why it is not
   read. *)
let read_back (B.Channel channel) payload =
  let json = Yojson.Safe.to_string payload in
  match B.payload channel with
  | B.Recorded { payload = schema; _ } -> (
      match Xynolog.Models.of_name schema with
      | None -> Error ("the registry names " ^ schema ^ ", which is no schema")
      | Some (Descriptor descriptor) -> (
          match
            Xynolog.Models.read descriptor (Yojson.Raw.from_string json)
          with
          | Ok read -> Ok (Yojson.Safe.from_string (Xynolog.Models.encode read))
          | Error fault -> Error (Xynolog.Refusals.said fault)))
  | B.Component _ | B.Envelope _ | B.Empty | B.Void -> (
      match B.decode_received channel json with
      | Ok read ->
          Ok (Yojson.Safe.from_string (Yojson.Raw.to_string (B.json read)))
      | Error (B.Invalid_json why) -> Error why
      | Error (B.Invalid_payload fault) -> Error (Xynolog.Refusals.said fault))

let cases () =
  if corpus = [] then Alcotest.fail "the corpus states no case";
  List.iter
    (fun (file, case) ->
      match
        Xynolog.Models.decode Xynolog.Models.conformance_case
          (Yojson.Safe.to_string case)
      with
      | Ok _ -> ()
      | Error _ -> Alcotest.failf "%s is no ConformanceCase" file)
    corpus

let payloads () =
  let failed = ref []
  and held = ref 0
  and recorded = ref 0
  and refused = ref 0
  and read_without = ref 0 in
  let fail fmt = Printf.ksprintf (fun line -> failed := line :: !failed) fmt in
  List.iter
    (fun (file, case) ->
      List.iter
        (fun (name, payload, marked) ->
          match (channel name, payload) with
          | None, _ -> fail "%s: %s is no channel of the registry" file name
          | Some _, None -> ()
          | Some channel, Some payload -> (
              let shown = Yojson.Safe.to_string payload in
              match (read_back channel payload, marked) with
              | Ok back, Some (Turned_away.Refused _) ->
                  fail "%s %s: %s is marked refused, and was read as %s" file
                    name shown
                    (Yojson.Safe.to_string back)
              | Error _, Some (Turned_away.Refused _) -> incr refused
              | Ok back, Some (Turned_away.Object { read_without = paths }) ->
                  incr read_without;
                  if
                    List.map fst (left_out "" payload back) <> paths
                    || sorted (without payload back) <> sorted back
                  then
                    fail
                      "%s %s: %s is marked read without %s, and was written \
                       back as %s"
                      file name shown (String.concat ", " paths)
                      (Yojson.Safe.to_string back)
              | Error why, Some (Turned_away.Object _) ->
                  fail "%s %s: %s is marked read, and was not: %s" file name
                    shown why
              | Error why, None ->
                  fail "%s %s: %s was not read: %s" file name shown why
              | Ok back, None ->
                  incr held;
                  if recorded_event channel then incr recorded;
                  let left = left_out "" payload back in
                  let unstamped =
                    List.filter
                      (fun (_, key) -> not (String.starts_with ~prefix:"_" key))
                      left
                  in
                  if unstamped <> [] then
                    fail "%s %s: %s lost %s, written back as %s" file name shown
                      (String.concat ", " (List.map fst unstamped))
                      (Yojson.Safe.to_string back)
                  else if sorted (without payload back) <> sorted back then
                    fail "%s %s: %s was written back as %s" file name shown
                      (Yojson.Safe.to_string back)))
        (frames file case))
    corpus;
  Alcotest.(check (list string))
    "every payload as it was read" [] (List.rev !failed);
  if !held < 150 || !recorded = 0 || !refused = 0 || !read_without = 0 then
    Alcotest.failf
      "the corpus gave %d payloads, %d of them recorded, %d marked refused and \
       %d marked read without members: the walk is reading the wrong thing"
      !held !recorded !refused !read_without;
  Printf.printf
    "%d payloads written back as they were read, %d of them recorded; %d \
     refused and %d read without members, as marked\n"
    !held !recorded !refused !read_without

let () =
  Alcotest.run "corpus_payloads"
    [
      ( "corpus",
        [
          Alcotest.test_case "every case is a ConformanceCase" `Quick cases;
          Alcotest.test_case "every payload is written back as it was read"
            `Quick payloads;
        ] );
    ]
