(* A client hands on what it was sent: every payload the conformance corpus
   (Protocol_cases.Conformance_corpus) states, read as its channel's payload
   and written back, is the JSON it was, and every case is a
   ConformanceCase. A frame's payload is read as its channel reads what it
   receives (Bus_registry.decode_received); a recorded event's payload, which
   a `record` step hands the backend to record, as the schema the registry
   names for it, by the library's private codec, copied here as test/dune
   copies it. What a payload states is resolved as the suite resolves it
   (protocol/conformance/sdk/README.md, Values): `$var` is a value the suite
   binds before a case begins or a `let` step binds, and `$join` the text its
   parts make. A payload that captures what only a run tells (an unbound
   `$var`, or `_`) states nothing to compare, and is passed over. So is a
   frame a `carry` step writes: the gateway never sends it, it is written for
   a client to refuse, and its case holds the refusal. A member that a gateway
   stamps (its name begins with `_`) and the schema does not name is left out
   as it is read. *)

module B = Xynolog.Bus_registry

(* The values the suite binds before every case begins. *)
let bound =
  List.map (fun name -> (name, `String name)) [ "r1"; "r2"; "r3"; "a1"; "a2" ]
  @ List.map
      (fun name -> (name, `String ("did:web:example.org:users:" ^ name)))
      [ "client"; "participant" ]

(* What a payload the corpus states to see a client turn it away is read as:
   refused, or read and written back without the members at the paths named,
   a code it does not recognize, which a reader leaves out (Schema_codec's
   [unrecognized]). *)
type turned_away = Refused | Read_without of string list

(* Each payload the corpus states to see a client turn it away, in the file
   it is in, with why: each must be found, and be read as it says. *)
let turned_away : (string * Yojson.Safe.t * turned_away * string) list =
  [
    ( "failure-codes.json",
      `Assoc
        [
          ("message", `String "a code from the future");
          ("code", `String "not-invented-yet");
        ],
      Read_without [ "$.code" ],
      "a failure's code no client knows: the request is rejected \
       (errors/codes.json, busRequest's unrecognizedFailure), and the failure \
       is its channel's" );
    ( "failure-codes.json",
      `Assoc [ ("code", `String "not-found") ],
      Refused,
      "a failure with no words, which the case expects every client to refuse"
    );
    ( "malformed-reply.json",
      `Assoc
        [
          ( "response",
            `Assoc
              [
                ("status", `String "running");
                ("params", `Assoc [ ("resourceId", `String "r1") ]);
              ] );
        ],
      Refused,
      "a reply missing what its schema requires, which the case expects a \
       client to refuse" );
  ]

(* [value] with what it states resolved by [names], or None when part of it
   is known only to a run. *)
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

(* Every frame [value] states, each its channel and its payload as resolved,
   with the names bound by its `let` steps so far, in the case's order. *)
let frames value =
  let names = ref bound and found = ref [] in
  let rec walk : Yojson.Safe.t -> unit = function
    | `Assoc members
      when List.assoc_opt "backend" members = Some (`String "carry") ->
        ()
    | `Assoc members ->
        (match List.assoc_opt "let" members with
        | Some (`Assoc bindings) ->
            List.iter
              (fun (name, value) ->
                Option.iter
                  (fun value -> names := (name, value) :: !names)
                  (resolved !names value))
              bindings
        | _ -> ());
        (match
           (List.assoc_opt "channel" members, List.assoc_opt "payload" members)
         with
        | Some (`String channel), Some payload ->
            found := (channel, resolved !names payload) :: !found
        | _ -> ());
        List.iter (fun (_, member) -> walk member) members
    | `List items -> List.iter walk items
    | _ -> ()
  in
  walk value;
  List.rev !found

(* [value] with every object's members in order of their names. *)
let rec sorted : Yojson.Safe.t -> Yojson.Safe.t = function
  | `Assoc members ->
      `Assoc
        (List.sort compare (List.map (fun (key, v) -> (key, sorted v)) members))
  | `List items -> `List (List.map sorted items)
  | value -> value

(* The members of [read] that [written] leaves out, each its path and its
   name. *)
let rec left_out path (read : Yojson.Safe.t) (written : Yojson.Safe.t) =
  match (read, written) with
  | `Assoc read, `Assoc written ->
      List.concat_map
        (fun (key, value) ->
          let path = path ^ "." ^ key in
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
      match
        Schema_codec.decode_received "_userId"
          (Schema_shape.reference schema)
          json
      with
      | Ok read -> Ok (Yojson.Safe.from_string (Yojson.Raw.to_string read))
      | Error (Schema_codec.Invalid_json why) -> Error why
      | Error (Schema_codec.Invalid_payload fault) ->
          Error
            (Printf.sprintf "%s at %S"
               (Enums.Frame_refusal_reason.to_string fault.reason)
               fault.member))
  | B.Component _ | B.Envelope _ | B.Empty | B.Void -> (
      match B.decode_received channel json with
      | Ok read ->
          Ok (Yojson.Safe.from_string (Yojson.Raw.to_string (B.json read)))
      | Error (B.Invalid_json why) -> Error why
      | Error (B.Invalid_payload fault) -> Error (Xynolog.Refusals.said fault))

let cases () =
  if Protocol_cases.Conformance_corpus.cases = [] then
    Alcotest.fail "the corpus states no case";
  List.iter
    (fun (file, case) ->
      match
        Xynolog.Models.decode Xynolog.Models.conformance_case
          (Yojson.Safe.to_string case)
      with
      | Ok _ -> ()
      | Error _ -> Alcotest.failf "%s is no ConformanceCase" file)
    Protocol_cases.Conformance_corpus.cases

let payloads () =
  let failed = ref []
  and found = ref []
  and held = ref 0
  and recorded = ref 0 in
  let fail fmt = Printf.ksprintf (fun line -> failed := line :: !failed) fmt in
  List.iter
    (fun (file, case) ->
      let base = Filename.basename file in
      List.iter
        (fun (name, payload) ->
          match (channel name, payload) with
          | None, _ -> fail "%s: %s is no channel of the registry" file name
          | Some _, None -> ()
          | Some channel, Some payload -> (
              let shown = Yojson.Safe.to_string payload in
              let said =
                List.find_opt
                  (fun (file, turned, _, _) ->
                    (file, sorted turned) = (base, sorted payload))
                  turned_away
              in
              Option.iter (fun said -> found := said :: !found) said;
              match (read_back channel payload, said) with
              | Ok back, Some (_, _, Refused, _) ->
                  fail "%s %s: %s is said to be refused, and was read as %s"
                    file name shown
                    (Yojson.Safe.to_string back)
              | Error _, Some (_, _, Refused, _) -> ()
              | Ok back, Some (_, _, Read_without paths, _) ->
                  if
                    List.map fst (left_out "$" payload back) <> paths
                    || sorted (without payload back) <> sorted back
                  then
                    fail
                      "%s %s: %s is said to be read without %s, and was \
                       written back as %s"
                      file name shown (String.concat ", " paths)
                      (Yojson.Safe.to_string back)
              | Error why, Some (_, _, Read_without _, _) ->
                  fail "%s %s: %s is said to be read, and was not: %s" file name
                    shown why
              | Error why, None ->
                  fail "%s %s: %s was not read: %s" file name shown why
              | Ok back, None ->
                  incr held;
                  if recorded_event channel then incr recorded;
                  let left = left_out "$" payload back in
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
        (frames case))
    Protocol_cases.Conformance_corpus.cases;
  Alcotest.(check (list string))
    "every payload as it was read" [] (List.rev !failed);
  Alcotest.(check (list string))
    "every payload said to be turned away is in the corpus"
    (List.map (fun (_, _, _, why) -> why) turned_away)
    (List.filter_map
       (fun ((_, _, _, why) as said) ->
         if List.memq said !found then Some why else None)
       turned_away);
  if !held < 150 || !recorded = 0 then
    Alcotest.failf
      "the corpus gave %d payloads, %d of them recorded: the walk is reading \
       the wrong thing"
      !held !recorded;
  Printf.printf
    "%d payloads written back as they were read, %d of them recorded\n" !held
    !recorded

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
