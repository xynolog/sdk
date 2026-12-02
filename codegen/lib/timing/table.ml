(* The timing a client keeps, as each SDK writes it: every entry of the table,
   of the kind its name says. A name ending in Ms is a duration, in Retry a
   retry budget, in Count a count. *)

let file = "client/timing.json"

type value =
  | Duration of int  (** Milliseconds. *)
  | Budget of { attempts : int; initial_delay_ms : int; max_delay_ms : int }
  | Count of int

(** A record of what a caller may set, as a row's [record] names it. A row
    overridden elsewhere, at its [member], is in neither. *)
type record = Tables.Client_timing.record = Client | Transport

type member = { owner : string; member : string }
(** A member of a client type a caller sets a row at, as a row's [member] names
    it, [Owner.member]. *)

type entry = {
  name : string;
  docs : string;
  value : value;
  record : record option;
  member : member option;
  claim_wait : bool;
      (** One of the waits a worker's claims keep: a row a worker case may
          override (Protocol's [Timing_rules.worker_overridable]) that its
          transport does not hold. *)
}

type t = entry list

let records = Tables.Client_timing.record_all

let record_name = function
  | Client -> "ClientTiming"
  | Transport -> "TransportTiming"

let record_docs record =
  Printf.sprintf
    "What a caller may set of the timing a %s keeps: each member is the entry \
     of protocol/specs/src/%s that its name says, and has the table's value \
     unless the caller states another."
    (match record with Client -> "client" | Transport -> "transport")
    file

let members record (t : t) = List.filter (fun e -> e.record = Some record) t

(** The client type whose members are the waits a worker's claims keep
    (Protocol's [Timing_rules.worker_overridable] names one), and each wait with
    the member that holds it: [derive] refuses a table of none. *)
let claim_waits (t : t) =
  let waits =
    List.filter_map
      (fun e ->
        match e.member with
        | Some m when e.claim_wait -> Some (e, m)
        | _ -> None)
      t
  in
  match waits with
  | (_, { owner; _ }) :: _ ->
      (owner, List.map (fun (e, (m : member)) -> (e, m.member)) waits)
  | [] -> invalid_arg "Timing.Table.claim_waits: a table derive did not make"

(** The entries no caller sets, each an SDK's constant. An entry a caller sets
    has its value in its record's defaults alone, so no request can wait the
    table's value where the caller stated another. *)
let fixed (t : t) = List.filter (fun e -> e.record = None) t

type kind = Of_duration | Of_budget | Of_count

(* The kind a name says: camel case, ending in Ms, Retry or Count. A name
   begins in lower case, so none is its suffix alone. *)
let kind name =
  let ends suffix = String.ends_with ~suffix name in
  let camel =
    name <> ""
    && (match name.[0] with 'a' .. 'z' -> true | _ -> false)
    && String.for_all
         (function 'a' .. 'z' | 'A' .. 'Z' -> true | _ -> false)
         name
  in
  if not camel then None
  else if ends "Ms" then Some Of_duration
  else if ends "Retry" then Some Of_budget
  else if ends "Count" then Some Of_count
  else None

let derive (table : Tables.Client_timing.t) =
  let refusals = ref [] in
  let refuse pointer message =
    refusals := { Decode.file; pointer; message } :: !refusals
  in
  let stated = Hashtbl.create 64 in
  let worker = Timing_rules.worker_overridable table in
  let entries =
    List.mapi
      (fun i (item : Tables.Client_timing.timing_item) ->
        let at = Printf.sprintf "/timing/%d" i in
        (match Hashtbl.find_opt stated item.name with
        | Some j ->
            refuse (at ^ "/name")
              (Printf.sprintf "is %s, which /timing/%d states already" item.name
                 j)
        | None -> Hashtbl.replace stated item.name i);
        let whole ~at ~what n =
          if n <= 0 then refuse at (Printf.sprintf "is %d: %s" n what)
        in
        let value : value option =
          match (kind item.name, item.value) with
          | None, _ ->
              refuse (at ^ "/name")
                (Printf.sprintf
                   "is %s, which says neither a duration, a budget nor a \
                    count: a name is camel case, ending in Ms, Retry or Count"
                   item.name);
              None
          | Some Of_duration, Integer ms ->
              whole ~at:(at ^ "/value")
                ~what:"a duration is a whole number of milliseconds above zero"
                ms;
              Some (Duration ms)
          | Some Of_count, Integer n ->
              whole ~at:(at ^ "/value")
                ~what:"a count is a whole number above zero" n;
              Some (Count n)
          | Some Of_budget, Object b ->
              if b.attempts < 1 then
                refuse (at ^ "/value/attempts")
                  (Printf.sprintf "is %d: a budget allows one attempt at least"
                     b.attempts);
              let delay =
                "a delay is a whole number of milliseconds above zero"
              in
              whole
                ~at:(at ^ "/value/initialDelayMs")
                ~what:delay b.initial_delay_ms;
              whole ~at:(at ^ "/value/maxDelayMs") ~what:delay b.max_delay_ms;
              if b.initial_delay_ms > b.max_delay_ms then
                refuse (at ^ "/value")
                  (Printf.sprintf
                     "starts its backoff at %d ms, above its ceiling of %d"
                     b.initial_delay_ms b.max_delay_ms);
              Some
                (Budget
                   {
                     attempts = b.attempts;
                     initial_delay_ms = b.initial_delay_ms;
                     max_delay_ms = b.max_delay_ms;
                   })
          | Some Of_duration, Object _ ->
              refuse (at ^ "/value")
                "is an object: a duration is a whole number of milliseconds \
                 above zero";
              None
          | Some Of_count, Object _ ->
              refuse (at ^ "/value")
                "is an object: a count is a whole number above zero";
              None
          | Some Of_budget, Integer n ->
              refuse (at ^ "/value")
                (Printf.sprintf
                   "is %d: a budget is attempts, initialDelayMs and maxDelayMs"
                   n);
              None
        in
        let member =
          Option.bind item.member (fun place ->
              match String.index_opt place '.' with
              | Some dot when dot > 0 && dot < String.length place - 1 ->
                  Some
                    {
                      owner = String.sub place 0 dot;
                      member =
                        String.sub place (dot + 1)
                          (String.length place - dot - 1);
                    }
              | _ ->
                  refuse (at ^ "/member")
                    (Printf.sprintf "is %s, which is no Owner.member" place);
                  None)
        in
        let claim_wait =
          List.mem item.name worker && item.record <> Some Transport
        in
        Option.map
          (fun value ->
            {
              name = item.name;
              docs = item.docs;
              value;
              record = item.record;
              member;
              claim_wait;
            })
          value)
      table.timing
  in
  let entries = List.filter_map Fun.id entries in
  if not (List.exists (fun e -> e.claim_wait) entries) then
    refuse "/timing" "states no wait a worker's claims keep";
  match List.rev !refusals with [] -> Ok entries | refusals -> Error refusals
