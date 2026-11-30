(* Generated from protocol/specs/src/retry/rules.json. Do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

type boot = { statuses : int list }

let boot_json (r : boot) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some
           ( "statuses",
             (fun l -> `List (List.map (fun n -> `Int n) l)) r.statuses );
       ])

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

type t = {
  comment : string;
  boot : boot;
  job : job;
  transport : transport;
  refresh : refresh;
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
       ])

let table : t =
  ({
     comment =
       "What each retry rule retries, as sets: retry/cases.json's rows are \
        examples of them, and its `$comment` says what each rule is for. \
        `boot` and `job` are asked only about a status, and retry one of \
        `statuses` or, for `job`, one at or above `statusFrom`. `transport` \
        retries one of `statuses` when the request carries an \
        `Idempotency-Key` or its method is one of `idempotentMethods`, and \
        nothing with no status: a request whose connection failed is the \
        transport's to send again, not this rule's \
        (contract/TRANSPORT-CONTRACT.md). `refresh` retries one of `statuses`, \
        one at or above `statusFrom`, and, as `noResponse` says, an exchange \
        the issuer did not answer. No rule retries 401: a refused credential \
        is renewed before any rule is asked.";
     boot = ({ statuses = [ 429; 503; 504 ] } : boot);
     job = ({ statuses = [ 408; 429 ]; status_from = 500 } : job);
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
   }
    : t)
