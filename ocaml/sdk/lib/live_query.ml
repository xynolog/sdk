open Eio.Std
open Records.Cache_state

type 'value observer = {
  id : unit ref;
  on_state : 'value Records.Cache_state.t -> unit;
  on_close : unit -> unit;
}

type 'value entry = {
  mutable restored : bool;
  mutable state : 'value Records.Cache_state.t;
  mutable observers : 'value observer list;
  mutable release : unit -> unit;
  mutable in_flight : ('value, Request_failure.t) result Promise.t option;
  mutable patches : ('value -> 'value) list;
  mutable invalidated : bool;
  mutable trailing : bool ref option;
}

type ('key, 'value) t = {
  sw : Switch.t;
  clock : Clock.t;
  window_ms : int;
  load : 'key -> ('value, Request_failure.t) result;
  hold : 'key -> unit -> unit;
  restore : 'key -> 'value option;
  save : 'key -> 'value option -> unit;
  entries : ('key, 'value entry) Hashtbl.t;
  stopped : unit Promise.t;
  stop : unit Promise.u;
}

let make ~window_ms ~sw ~clock ~load ?(restore = fun _ -> None)
    ?(save = fun _ _ -> ()) ~hold () =
  let stopped, stop = Promise.create () in
  {
    sw;
    clock;
    window_ms;
    load;
    hold;
    restore;
    save;
    entries = Hashtbl.create 8;
    stopped;
    stop;
  }

(* What a fetch of a cache that is closed fails with. *)
let closed = Request_outcome.of_error Subscription.Transport_closed

let entry t key =
  match Hashtbl.find_opt t.entries key with
  | Some entry -> entry
  | None ->
      let restored = t.restore key in
      let entry =
        {
          restored = Option.is_some restored;
          state =
            Option.fold ~none:Pending
              ~some:(fun value -> Ready { value })
              restored;
          observers = [];
          release = Fun.id;
          in_flight = None;
          patches = [];
          invalidated = false;
          trailing = None;
        }
      in
      Hashtbl.add t.entries key entry;
      entry

let publish entry state =
  entry.state <- state;
  List.iter (fun observer -> observer.on_state state) (List.rev entry.observers)

let saved = function Ready { value } -> Some value | _ -> None

let store t key entry state =
  t.save key (saved state);
  publish entry state

let held entry =
  match entry with
  | { state = Ready _ | Failed _; _ } | { in_flight = Some _; _ } -> true
  | _ -> false

let rec fetch ?(force = false) ?(retry = true) t key entry =
  match entry.in_flight with
  | Some pending when not force -> pending
  | _ ->
      let pending, settle = Promise.create () in
      entry.in_flight <- Some pending;
      entry.patches <- [];
      (* Only the key's current fetch writes (B9): one that an invalidation, a
         write or a removal let go of answers its own callers. *)
      let current () =
        match entry.in_flight with
        | Some active -> active == pending
        | None -> false
      in
      Fiber.fork ~sw:t.sw (fun () ->
          let result =
            Fiber.first
              (fun () ->
                match t.load key with
                | Error (failure : Request_failure.t)
                  when retry
                       && failure.code
                          <> `Bus_request Error_codes.Bus_request.Closed
                       && current () ->
                    (* The patches kept with the failed ask go with it; the
                       retry is asked after their events (B13b). *)
                    entry.patches <- [];
                    t.load key
                | result -> result)
              (fun () ->
                Promise.await t.stopped;
                Error closed)
          in
          let result =
            if Promise.is_resolved t.stopped || not (current ()) then result
            else (
              entry.in_flight <- None;
              let kept = entry.patches in
              entry.patches <- [];
              let result =
                Result.map
                  (fun value ->
                    List.fold_left (fun value change -> change value) value kept)
                  result
              in
              (match (result, entry.state) with
              | Ok value, _ -> store t key entry (Ready { value })
              | Error _, Ready _ -> ()
              | Error reason, _ -> publish entry (Failed { error = reason }));
              if entry.invalidated then (
                entry.invalidated <- false;
                ignore (fetch t key entry));
              result)
          in
          Promise.resolve settle result);
      pending

let observe t key ~on_state ~on_close =
  if Promise.is_resolved t.stopped then (
    on_close ();
    Fun.id)
  else
    let entry = entry t key in
    let first = entry.observers = [] in
    let id = ref () in
    entry.observers <- { id; on_state; on_close } :: entry.observers;
    if first then entry.release <- t.hold key;
    (match entry.state with
    | Failed _ when Option.is_none entry.in_flight ->
        publish entry Pending;
        ignore (fetch t key entry)
    | state ->
        on_state state;
        (* A yielding callback can let the pending fetch complete. *)
        if first && (entry.restored || entry.state = Pending) then (
          entry.restored <- false;
          ignore (fetch t key entry)));
    fun () ->
      let prior = entry.observers in
      let remaining = List.filter (fun observer -> observer.id != id) prior in
      entry.observers <- remaining;
      if remaining = [] && prior <> [] then (
        entry.release ();
        entry.release <- Fun.id)

let fresh t key =
  if Promise.is_resolved t.stopped then Error closed
  else Promise.await (fetch ~retry:false t key (entry t key))

let refetch_held t key =
  if not (Promise.is_resolved t.stopped) then
    match Hashtbl.find_opt t.entries key with
    | Some entry when held entry ->
        if Option.is_some entry.in_flight then entry.invalidated <- true
        else ignore (fetch t key entry)
    | _ -> ()

let invalidate t key =
  if not (Promise.is_resolved t.stopped) then
    ignore (fetch ~force:true t key (entry t key))

let refresh t key entry =
  match entry.trailing with
  | Some again -> again := true
  | None ->
      let again = ref false in
      entry.trailing <- Some again;
      let span =
        Mtime.Span.of_uint64_ns
          (Int64.mul (Int64.of_int t.window_ms) 1_000_000L)
      in
      let due =
        Mtime.add_span (Clock.monotonic_now t.clock) span
        |> Option.value ~default:Mtime.max_stamp
      in
      refetch_held t key;
      Fiber.fork ~sw:t.sw (fun () ->
          Fiber.first
            (fun () ->
              Clock.sleep_until t.clock due;
              entry.trailing <- None;
              if !again then refetch_held t key)
            (fun () -> Promise.await t.stopped))

type key = string * string option * string option

let operations =
  List.map
    (fun (query, name) ->
      let operation =
        List.find
          (fun (Bus_registry.Operation op) ->
            Bus_registry.name (Bus_registry.request op) = name)
          Bus_registry.operations
      in
      (query, operation))
    Live_facts.queries

let rec at path value =
  match (path, value) with
  | [], value -> value
  | key :: rest, `Assoc fields ->
      at rest (Option.value (List.assoc_opt key fields) ~default:`Null)
  | _ -> `Null

let rec valid_way valid path value =
  match (path, value) with
  | _, `Null -> true
  | [], value -> valid value
  | key :: rest, `Assoc fields ->
      valid_way valid rest
        (Option.value (List.assoc_opt key fields) ~default:`Null)
  | _ -> false

(* A whole write lets go of the key's fetch in flight and starts none
   (B13b, B13a). It is saved before the key changes: a value the save refuses
   leaves the key as it was. *)
let update t key state =
  if not (Promise.is_resolved t.stopped) then (
    t.save key (saved state);
    let entry = entry t key in
    entry.restored <- false;
    entry.in_flight <- None;
    entry.patches <- [];
    entry.invalidated <- false;
    publish entry state)

let set t key value = update t key (Ready { value })
let remove t key reason = update t key (Failed { error = reason })

(* A patch lets go of nothing (B13b): it is kept with the fetch in flight, to
   be applied to that fetch's reply, and applied at once to the value the key
   holds, saved before the key changes. It leaves the restored mark as it
   was. *)
let patch t key change =
  if not (Promise.is_resolved t.stopped) then
    match Hashtbl.find_opt t.entries key with
    | Some entry ->
        let patched =
          match entry.state with
          | Ready { value } -> Some (change value)
          | Pending | Failed _ -> None
        in
        Option.iter (fun patched -> t.save key (Some patched)) patched;
        if Option.is_some entry.in_flight then
          entry.patches <- entry.patches @ [ change ];
        Option.iter
          (fun patched -> publish entry (Ready { value = patched }))
          patched
    | None -> ()

(* An annotation an event carries, written into its resource's list: in place
   of the one with its id, or at the end, where the list's total grows by one,
   so that the count the gateway answered with stays the list's
   (specs/src/client/refresh.json). *)
let written_into annotation = function
  | `Assoc members ->
      let id = at [ "id" ] annotation in
      let held =
        match List.assoc_opt "annotations" members with
        | Some (`List values) ->
            List.exists (fun prior -> at [ "id" ] prior = id) values
        | _ -> false
      in
      `Assoc
        (List.map
           (function
             | "annotations", `List values ->
                 ( "annotations",
                   if held then
                     `List
                       (List.map
                          (fun prior ->
                            if at [ "id" ] prior = id then annotation else prior)
                          values)
                   else `List (values @ [ annotation ]) )
             | "total", `Int total when not held -> ("total", `Int (total + 1))
             | member -> member)
           members)
  | other -> other

let refetch t ~on ~payload =
  let known =
    List.exists
      (fun (channel, _, _, _, _, _, _, _) -> channel = on)
      Live_facts.refresh
  in
  if known && not (Promise.is_resolved t.stopped) then
    let valid_id parse = function
      | `String value -> Result.is_ok (parse value)
      | _ -> false
    in
    let valid_payload payload =
      List.for_all
        (fun (trigger, _, _, ways, _, _, _, _) ->
          let resource, annotation, conversation, run = ways in
          let names of_string way =
            way = [] || valid_way (valid_id of_string) way payload
          in
          trigger <> on
          || names Identifiers.Resource_id.of_string resource
             && names Identifiers.Annotation_id.of_string annotation
             && names Identifiers.Conversation_id.of_string conversation
             && names Identifiers.Run_id.of_string run)
        Live_facts.refresh
    in
    let trigger, payload =
      match payload with
      | None when on <> "reopened" -> ("unreadable", `Null)
      | None -> (on, `Null)
      | Some payload when valid_payload payload -> (on, payload)
      | Some _ -> ("unreadable", `Null)
    in
    let rules =
      List.filter
        (fun (channel, _, _, _, _, _, _, _) -> channel = trigger)
        Live_facts.refresh
    in
    let enriched =
      List.exists
        (fun (_, when_, _, _, carries, _, _, _) ->
          when_ = Some "enriched" && at carries payload <> `Null)
        rules
    in
    let name path =
      match at path payload with `String value -> Some value | _ -> None
    in
    let entries = Hashtbl.to_seq t.entries |> List.of_seq in
    List.iter
      (fun (key, entry) ->
        let query, subject, argument = key in
        if held entry then
          List.iter
            (fun (_, when_, held, ways, carries, queries, writes, removes) ->
              let resource_way, annotation_way, conversation_way, run_way =
                ways
              in
              (* An event that names nothing by [way] reaches whatever is
                 held. *)
              let reaches way held =
                Option.fold ~none:true
                  ~some:(fun value -> held = Some value)
                  (name way)
              in
              let applies =
                (match when_ with
                  | Some "enriched" -> enriched
                  | Some "unenriched" -> not enriched
                  | _ -> true)
                && (held
                   ||
                   if query = Live_facts.Query.conversation then
                     reaches conversation_way subject
                   else if query = Live_facts.Query.conversation_run then
                     reaches conversation_way subject
                     && reaches run_way argument
                   else
                     (subject = None || reaches resource_way subject)
                     && (List.mem query
                           Live_facts.Query.
                             [ annotations; events; referenced_by ]
                        || reaches annotation_way argument))
              in
              if applies then (
                if List.mem query removes then
                  remove t key
                    {
                      code = `Bus_request Error_codes.Bus_request.Not_found;
                      message = "What " ^ query ^ " holds was removed.";
                      status = None;
                      cause = None;
                    };
                (if List.mem query writes then
                   let value = at carries payload in
                   if query = Live_facts.Query.annotation then set t key value
                   else if query = Live_facts.Query.annotations then
                     patch t key (written_into value));
                if List.mem query queries then
                  if on = "reopened" then refetch_held t key
                  else refresh t key entry))
            rules)
      entries

let close t =
  if not (Promise.is_resolved t.stopped) then (
    Promise.resolve t.stop ();
    Hashtbl.iter
      (fun _ entry ->
        entry.release ();
        let observers = entry.observers in
        entry.observers <- [];
        List.iter (fun observer -> observer.on_close ()) (List.rev observers))
      t.entries;
    Hashtbl.clear t.entries)

let get t key =
  match Hashtbl.find_opt t.entries key with
  | Some { state = Ready { value }; _ } -> Some value
  | _ -> None

let known t key =
  match Hashtbl.find_opt t.entries key with
  | Some entry -> held entry
  | None -> false

let keys t =
  Hashtbl.fold
    (fun key _ keys -> if known t key then key :: keys else keys)
    t.entries []

let in_flight t =
  Hashtbl.fold
    (fun _ entry active -> active || Option.is_some entry.in_flight)
    t.entries false

let quiet t ~kept =
  Hashtbl.fold
    (fun (name, _, _) entry quiet ->
      quiet
      && ((not (kept name)) || Option.is_none entry.in_flight)
      && (not entry.invalidated)
      && Option.fold ~none:true ~some:(fun again -> not !again) entry.trailing)
    t.entries true

let invalidate_all t = List.iter (invalidate t) (keys t)
