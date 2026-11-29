(* Each rule of protocol/specs/src/retry/rules.json as every writer of the
   group writes it: its name, the statuses it retries, the status at or above
   which it retries every status, the methods whose repeat cannot cause a
   second effect, and whether it retries a failure that had no response. A
   member a rule does not state is [None], or [false] for [no_response]. *)

module T = Tables.Retry_rules

type t = {
  name : string;
  statuses : int list;
  status_from : int option;
  idempotent_methods : string list option;
  no_response : bool;
}

let rule ?status_from ?idempotent_methods ?(no_response = false) name statuses =
  { name; statuses; status_from; idempotent_methods; no_response }

(* The pattern names every rule, so a rule retry/rules.json gains fails the
   build until it is written here. *)
let of_table (t : T.t) =
  let { T.comment = _; boot; job; transport; refresh } = t in
  [
    rule "boot" boot.statuses;
    rule "job" job.statuses ~status_from:job.status_from;
    rule "transport" transport.statuses
      ~idempotent_methods:transport.idempotent_methods;
    rule "refresh" refresh.statuses ~status_from:refresh.status_from
      ~no_response:refresh.no_response;
  ]

let about (r : t) = Printf.sprintf "The %s rule of retry/rules.json." r.name
