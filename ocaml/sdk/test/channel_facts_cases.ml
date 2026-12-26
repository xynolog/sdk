(* What the SDK says of each channel, against Protocol's bus/registry.json:
   Bus_registry.facts holds what the registry states of every channel, how each
   is delivered (protocol/contract/TRANSPORT-CONTRACT.md § Delivery) and the
   stamps its payload's schema declares; each set of channels names those the
   registry does, in its event map's order; an emit is refused on a channel
   nobody may emit, and on no other; and a payload received holds the stamps its
   channel declares, and no other. *)

open Xynolog
module B = Bus_registry
module T = Protocol_data.Bus_registry
module J = Yojson.Safe.Util

let registry = Protocol_data.bus_registry Protocol_root.root

let definitions =
  Result.get_ok (Json.read Schema_texts.service_schemas)
  |> J.member "definitions"

(* The properties of [schema] whose names begin "_", and those of each schema
   it refers to or is composed of. *)
let rec stamps schema =
  match J.member "$ref" schema with
  | `String reference -> stamps_of (Filename.basename reference)
  | _ ->
      let own =
        match J.member "properties" schema with
        | `Assoc properties ->
            List.filter
              (String.starts_with ~prefix:"_")
              (List.map fst properties)
        | _ -> []
      in
      List.sort_uniq compare
        (own
        @ List.concat_map
            (fun composed ->
              match J.member composed schema with
              | `List parts -> List.concat_map stamps parts
              | _ -> [])
            [ "allOf"; "anyOf"; "oneOf" ])

and stamps_of component =
  match J.member component definitions with
  | `Null -> Alcotest.failf "%s is no component schema" component
  | schema -> stamps schema

(* What the registry states of a channel's payload: its name, its shape, the
   component it is validated against, and the one a frame of it is read as,
   where it is one. *)
let stated : T.channels_item -> _ = function
  | Schema { channel; schema = component; validate; _ } ->
      (channel, B.Schema { component }, validate, Some component)
  | Envelope { channel; schema = component; validate; _ } ->
      (channel, B.Envelope { component }, validate, None)
  | Stored_event { channel; payload; enriched; stream; validate; _ } ->
      let enriched = Option.value enriched ~default:false in
      let kind : B.record_stream_kind =
        match stream.kind with
        | Resource -> Resource
        | Vocabulary -> Vocabulary
        | Principal -> Principal
        | Conversation -> Conversation
      in
      ( channel,
        B.Stored_event
          { payload; enriched; stream = { kind; named_by = stream.named_by } },
        validate,
        Some
          (if enriched then "EnrichedResourceEvent" else "StoredEventResponse")
      )
  | Void { channel; validate; _ } -> (channel, B.Void, validate, None)
  | Empty { channel; validate; _ } -> (channel, B.Empty, validate, None)

let replies =
  List.concat_map
    (fun (o : T.operations_item) -> [ o.result; o.failure ])
    registry.operations

(* The value whose list names [channel], where one does. *)
let placed channel lists =
  List.find_map
    (fun (value, names) -> if List.mem channel names then Some value else None)
    lists

(* Who may emit [channel]: whom mayEmit names, the role that answers for a
   reply no role lists, and nobody for one that never leaves a process. *)
let emitter channel : B.may_emit =
  let { T.anyone; roles; nobody; replies = answering; _ } = registry.may_emit in
  if List.mem channel anyone then Anyone
  else if
    List.mem channel nobody || List.mem channel registry.in_process.channels
  then Nobody
  else
    match
      List.find_opt
        (fun (r : T.roles_item) -> List.mem channel r.channels)
        roles
    with
    | Some { role; _ } -> Role role
    | None when List.mem channel replies -> Role answering
    | None -> Alcotest.failf "mayEmit says nothing of %s" channel

(* The facts of [channel], whose payload is a [shape] validated against
   [validate], a frame of it read as [component]. *)
let facts_of (channel, shape, validate, component) : B.channel_facts =
  let in_process = List.mem channel registry.in_process.channels in
  {
    shape;
    validate;
    kind =
      placed channel
        [ (B.Command, registry.kind.command); (Event, registry.kind.event) ];
    audience =
      placed channel
        [
          (B.Everyone, registry.audience.everyone);
          (Scoped, registry.audience.scoped);
          (Declared, registry.audience.declared);
        ];
    effect_ =
      placed channel
        [ (B.Writes, registry.effect_.writes); (Reads, registry.effect_.reads) ];
    in_process;
    may_emit = emitter channel;
    instrument = List.mem channel registry.instrument.takes;
    delivery =
      (if in_process then None
       else if List.mem channel replies then Some Correlated
       else
         match shape with
         | Stored_event _ when List.mem channel registry.audience.scoped ->
             Some Positioned
         | _ -> Some Passing);
    stamps = Option.fold ~none:[] ~some:stamps_of component;
  }

let facts () =
  Alcotest.(check (list string))
    "a table of every channel" registry.channel_order.event_map
    (List.map fst B.channel_facts);
  let stamped = ref false in
  List.iter
    (fun item ->
      let ((channel, _, _, _) as said) = stated item in
      let facts = List.assoc channel B.channel_facts in
      Alcotest.(check bool)
        channel true
        ({ facts with stamps = List.sort compare facts.stamps } = facts_of said);
      if facts.stamps <> [] then stamped := true)
    registry.channels;
  Alcotest.(check int)
    "no channel but the registry's"
    (List.length registry.channels)
    (List.length B.channel_facts);
  Alcotest.(check bool) "a payload declares a stamp" true !stamped;
  List.iter
    (fun (B.Channel channel) ->
      Alcotest.(check bool)
        (B.name channel) true
        (B.facts channel = List.assoc (B.name channel) B.channel_facts))
    B.channels

(* Those of the registry's channels, in its event map's order, that [holds] is
   true of the facts of. *)
let those holds =
  List.filter
    (fun channel -> holds (List.assoc channel B.channel_facts))
    registry.channel_order.event_map

let names = List.map (fun (B.Channel channel) -> B.name channel)
let requests = List.map (fun (B.Operation o) -> B.name (B.request o))

let sets () =
  let check = Alcotest.(check (list string)) in
  check "channels" registry.channel_order.event_map (names B.channels);
  check "operations"
    (List.map (fun (o : T.operations_item) -> o.request) registry.operations)
    (requests B.operations);
  check "bridged_channels"
    (List.filter
       (fun channel ->
         List.mem channel replies || List.mem channel registry.audience.everyone)
       registry.channel_order.event_map)
    (names B.bridged_channels);
  check "scoped_channels"
    (those (fun facts -> facts.audience = Some Scoped))
    (names B.scoped_channels);
  check "persisted_event_types"
    (those (fun facts ->
         match facts.shape with Stored_event _ -> true | _ -> false))
    B.persisted_event_types;
  check "limits_operations"
    (List.filter
       (String.ends_with ~suffix:":limits-requested")
       (requests B.operations))
    (requests B.limits_operations)

let emits () =
  List.iter
    (fun (B.Channel channel) ->
      let name = B.name channel in
      Alcotest.(check bool)
        name
        (emitter name = Nobody)
        (Wire_stream.encode_emit channel "{}" = Error Not_emittable))
    B.channels

let received () =
  let reads channel payload expected =
    Alcotest.(check string)
      (B.name channel) expected
      (B.encode (Result.get_ok (B.decode_received channel payload)))
  in
  reads B.Channels.job_cancel_requested
    {|{"jobId":"job-1","_userId":"did:web:example.org:users:alice","_roles":7}|}
    {|{"jobId":"job-1","_userId":"did:web:example.org:users:alice"}|};
  reads B.Channels.beckon_focus
    {|{"resourceId":"res-1","annotationId":"ann-1","_userId":7,"_roles":7}|}
    {|{"resourceId":"res-1","annotationId":"ann-1"}|}

let () =
  Alcotest.run "channel facts"
    [
      ( "bus registry",
        [
          Alcotest.test_case "each channel's facts are the registry's" `Quick
            facts;
          Alcotest.test_case
            "each set of channels is the registry's, in its event map's order"
            `Quick sets;
          Alcotest.test_case "an emit is refused where nobody may emit" `Quick
            emits;
          Alcotest.test_case "a payload holds the stamps its channel declares"
            `Quick received;
        ] );
    ]
