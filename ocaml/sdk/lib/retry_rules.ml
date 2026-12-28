(* Generated from protocol/specs/src/retry/rules.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type boot = { statuses : int list }

let boot_json (r : boot) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some
           ( "statuses",
             (fun l -> `List (List.map (fun n -> `Int n) l)) r.statuses );
       ])

let boot_of_json : Yojson.Safe.t -> (boot, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "statuses" ] members in
      let* v_statuses = required (list int) "statuses" members in
      Ok ({ statuses = v_statuses } : boot)
  | _ -> malformed ""

type job = { statuses : int list; status_from : int }

let job_json (r : job) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some
           ( "statuses",
             (fun l -> `List (List.map (fun n -> `Int n) l)) r.statuses );
         Option.Some ("statusFrom", (fun n -> `Int n) r.status_from);
       ])

let job_of_json : Yojson.Safe.t -> (job, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "statuses"; "statusFrom" ] members in
      let* v_statuses = required (list int) "statuses" members in
      let* v_status_from = required int "statusFrom" members in
      Ok ({ statuses = v_statuses; status_from = v_status_from } : job)
  | _ -> malformed ""

type transport = { statuses : int list; idempotent_methods : string list }

let transport_json (r : transport) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some
           ( "statuses",
             (fun l -> `List (List.map (fun n -> `Int n) l)) r.statuses );
         Option.Some
           ( "idempotentMethods",
             (fun l -> `List (List.map (fun s -> `String s) l))
               r.idempotent_methods );
       ])

let transport_of_json : Yojson.Safe.t -> (transport, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "statuses"; "idempotentMethods" ] members in
      let* v_statuses = required (list int) "statuses" members in
      let* v_idempotent_methods =
        required (list string) "idempotentMethods" members
      in
      Ok
        ({ statuses = v_statuses; idempotent_methods = v_idempotent_methods }
          : transport)
  | _ -> malformed ""

type refresh = { statuses : int list; status_from : int; no_response : bool }

let refresh_json (r : refresh) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some
           ( "statuses",
             (fun l -> `List (List.map (fun n -> `Int n) l)) r.statuses );
         Option.Some ("statusFrom", (fun n -> `Int n) r.status_from);
         Option.Some ("noResponse", (fun b -> `Bool b) r.no_response);
       ])

let refresh_of_json : Yojson.Safe.t -> (refresh, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "statuses"; "statusFrom"; "noResponse" ] members in
      let* v_statuses = required (list int) "statuses" members in
      let* v_status_from = required int "statusFrom" members in
      let* v_no_response = required bool "noResponse" members in
      Ok
        ({
           statuses = v_statuses;
           status_from = v_status_from;
           no_response = v_no_response;
         }
          : refresh)
  | _ -> malformed ""

type follow = { codes : string list }

let follow_json (r : follow) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some
           ("codes", (fun l -> `List (List.map (fun s -> `String s) l)) r.codes);
       ])

let follow_of_json : Yojson.Safe.t -> (follow, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "codes" ] members in
      let* v_codes = required (list string) "codes" members in
      Ok ({ codes = v_codes } : follow)
  | _ -> malformed ""

type t = {
  comment : string;
  boot : boot;
  job : job;
  transport : transport;
  refresh : refresh;
  follow : follow;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some ("boot", boot_json r.boot);
         Option.Some ("job", job_json r.job);
         Option.Some ("transport", transport_json r.transport);
         Option.Some ("refresh", refresh_json r.refresh);
         Option.Some ("follow", follow_json r.follow);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [ "$comment"; "boot"; "job"; "transport"; "refresh"; "follow" ]
          members
      in
      let* v_comment = required string "$comment" members in
      let* v_boot = required (record boot_of_json) "boot" members in
      let* v_job = required (record job_of_json) "job" members in
      let* v_transport =
        required (record transport_of_json) "transport" members
      in
      let* v_refresh = required (record refresh_of_json) "refresh" members in
      let* v_follow = required (record follow_of_json) "follow" members in
      Ok
        ({
           comment = v_comment;
           boot = v_boot;
           job = v_job;
           transport = v_transport;
           refresh = v_refresh;
           follow = v_follow;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "What each retry rule retries, as sets: \
        definitions/tables/retry/cases.ml's rows are examples of them, and its \
        `$comment` says what each rule is for. `boot` and `job` are asked only \
        about a status, and retry one of `statuses` or, for `job`, one at or \
        above `statusFrom`. `transport` retries one of `statuses` when the \
        request carries an `Idempotency-Key` or its method is one of \
        `idempotentMethods`, and nothing with no status: a request whose \
        connection failed is the transport's to send again, not this rule's \
        (contract/TRANSPORT-CONTRACT.md). A session's ask of who its token is, \
        which `validate` makes, is no request this rule is asked about: it is \
        sent again only for want of an answer, and never after a status, 503 \
        among them (contract/TRANSPORT-CONTRACT.md \194\167 Failures; \
        definitions/tables/session/cases.ml, `startup`). `refresh` retries one \
        of `statuses`, one at or above `statusFrom`, and, as `noResponse` \
        says, an exchange the issuer did not answer. `follow` is asked only \
        about the code a request failed with, by whoever sends that request \
        again itself. When the code is one of `codes`, a job's follower asks \
        for the job's status again, a jobs unit lists the jobs again, and a \
        worker says who works here, claims and ends a job again, each after \
        `jobAskAgainMs`. A held job sends a batch of annotations again \
        (contract/WORKER-CONTRACT.md A5, which also sends one again, once, \
        after `error`). No rule retries 401: a refused credential is renewed \
        before any rule is asked.";
     boot = ({ statuses = [ 429; 503; 504 ] } : boot);
     job = ({ statuses = [ 408; 409; 429 ]; status_from = 500 } : job);
     transport =
       ({
          statuses = [ 408; 413; 429; 500; 502; 503; 504 ];
          idempotent_methods =
            [ "GET"; "HEAD"; "PUT"; "DELETE"; "OPTIONS"; "TRACE" ];
        }
         : transport);
     refresh =
       ({ statuses = [ 408; 429 ]; status_from = 500; no_response = true }
         : refresh);
     follow =
       ({
          codes =
            [
              "bus.timeout";
              "bus.peer-unavailable";
              "rate-limited";
              "unavailable";
            ];
        }
         : follow);
   }
    : t)
