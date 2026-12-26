open Xynolog_codegen

let case name test = Alcotest.test_case name `Quick test
let file = "client/timing.json"

(* Two docs of words that wrap where Go's width of 78 (behind a field's
   "Linger is lingerMs: ") and Python's of 96 break a line, and where a column
   more or less would not. *)
let go_wrapped =
  "closed closed emit request the request a a gateway peer closed reply a a \
   request retry an gateway an closed reply peer the an an gateway emit peer \
   closed a closed closed closed the open."

let python_wrapped =
  "timer wait request a retry retry wait open an the wait gateway request \
   stream closed peer peer an timer peer reply gateway an gateway closed the \
   wait request emit emit emit an emit reply the closed."

module T = Tables.Client_timing

let entry ?(docs = "Docs.") ?record ?member name value : T.timing_item =
  { name; value; record; member; docs }

let budget attempts initial_delay_ms max_delay_ms : T.item_value =
  Object { attempts; initial_delay_ms; max_delay_ms }

let entries =
  [
    entry ~docs:go_wrapped ~record:T.Transport "lingerMs" (T.Integer 1000);
    entry ~docs:"Emitted." ~record:T.Transport "emitRetry" (budget 4 1000 4000);
    entry ~docs:python_wrapped "refreshRetry" (budget 4 500 4000);
    entry ~docs:"Counted, */ even." "seenEventIdsCount" (T.Integer 512);
    entry ~docs:"Asked." ~record:T.Client "jobAskAgainMs" (T.Integer 5000);
    entry ~docs:"Hovered." ~member:"hoverDwell.delay" "hoverDelayMs"
      (T.Integer 150);
  ]

(* A table states a wait a worker's claims keep, which Table.derive holds it
   to, so each table here ends with one. *)
let claim_wait =
  entry ~docs:"Claimed." ~member:"ClaimOptions.jobClaimTimeoutMs"
    "jobClaimTimeoutMs" (T.Integer 10000)

let table entries : T.t = { comment = "c"; timing = entries @ [ claim_wait ] }

let derived t =
  match Timing.Table.derive t with
  | Ok t -> t
  | Error errors ->
      Alcotest.fail
        (String.concat "\n" (List.map Decode.error_to_string errors))

let refuses t expected () =
  match Timing.Table.derive t with
  | Ok _ ->
      Alcotest.failf "expected the refusals\n  %s\nand none came"
        (String.concat "\n  " expected)
  | Error errors ->
      Alcotest.(check (list string))
        "refusals"
        (List.map (fun e -> file ^ ": " ^ e) expected)
        (List.map Decode.error_to_string errors)

let value =
  Alcotest.testable
    (fun formatter (value : Timing.Table.value) ->
      Format.pp_print_string formatter
        (match value with
        | Duration ms -> Printf.sprintf "%d ms" ms
        | Budget { attempts; initial_delay_ms; max_delay_ms } ->
            Printf.sprintf "%d attempts, %d to %d ms" attempts initial_delay_ms
              max_delay_ms
        | Count n -> Printf.sprintf "%d" n))
    ( = )

let rules =
  [
    case "each entry, by its name's kind, in the table's order" (fun () ->
        Alcotest.(check (list (pair string value)))
          "entries"
          [
            ("lingerMs", Duration 1000);
            ( "emitRetry",
              Budget
                { attempts = 4; initial_delay_ms = 1000; max_delay_ms = 4000 }
            );
            ( "refreshRetry",
              Budget
                { attempts = 4; initial_delay_ms = 500; max_delay_ms = 4000 } );
            ("seenEventIdsCount", Count 512);
            ("jobAskAgainMs", Duration 5000);
            ("hoverDelayMs", Duration 150);
            ("jobClaimTimeoutMs", Duration 10000);
          ]
          (List.map
             (fun (e : Timing.Table.entry) -> (e.name, e.value))
             (derived (table entries))));
    case "an entry is in the record it names, and in no other" (fun () ->
        let t = derived (table entries) in
        Alcotest.(check (list (pair string (list string))))
          "records"
          [
            ("ClientTiming", [ "jobAskAgainMs" ]);
            ("TransportTiming", [ "lingerMs"; "emitRetry" ]);
          ]
          (List.map
             (fun record ->
               ( Timing.Table.record_name record,
                 List.map
                   (fun (e : Timing.Table.entry) -> e.name)
                   (Timing.Table.members record t) ))
             Timing.Table.records));
    case "the waits a worker's claims keep are the members of ClaimOptions"
      (fun () ->
        let owner, waits = Timing.Table.claim_waits (derived (table entries)) in
        Alcotest.(check (pair string (list (pair string string))))
          "claim waits"
          ("ClaimOptions", [ ("jobClaimTimeoutMs", "jobClaimTimeoutMs") ])
          ( owner,
            List.map
              (fun ((e : Timing.Table.entry), member) -> (e.name, member))
              waits ));
    case "a table of no wait a worker's claims keep is refused"
      (refuses
         {
           comment = "c";
           timing = [ entry ~docs:"d" "lingerMs" (T.Integer 1) ];
         }
         [ "/timing: states no wait a worker's claims keep" ]);
    case "a name of no kind is refused"
      (refuses
         (table
            [
              entry "linger" (T.Integer 1);
              entry "LingerMs" (T.Integer 1);
              entry "linger_Ms" (T.Integer 1);
              entry "Ms" (T.Integer 1);
              entry "lingers" (T.Integer 1);
            ])
         (List.map
            (fun (i, name) ->
              Printf.sprintf
                "/timing/%d/name: is %s, which says neither a duration, a \
                 budget nor a count: a name is camel case, ending in Ms, Retry \
                 or Count"
                i name)
            [
              (0, "linger");
              (1, "LingerMs");
              (2, "linger_Ms");
              (3, "Ms");
              (4, "lingers");
            ]));
    case "a name stated twice is refused"
      (refuses
         (table
            [ entry "lingerMs" (T.Integer 1); entry "lingerMs" (T.Integer 2) ])
         [ "/timing/1/name: is lingerMs, which /timing/0 states already" ]);
    case "a duration not above zero is refused"
      (refuses
         (table
            [
              entry "lingerMs" (T.Integer 0);
              entry "emitTimeoutMs" (T.Integer (-5));
            ])
         [
           "/timing/0/value: is 0: a duration is a whole number of \
            milliseconds above zero";
           "/timing/1/value: is -5: a duration is a whole number of \
            milliseconds above zero";
         ]);
    case "a duration that is a budget is refused"
      (refuses
         (table [ entry "lingerMs" (budget 4 1 2) ])
         [
           "/timing/0/value: is an object: a duration is a whole number of \
            milliseconds above zero";
         ]);
    case "a count not above zero is refused"
      (refuses
         (table [ entry "seenEventIdsCount" (T.Integer 0) ])
         [ "/timing/0/value: is 0: a count is a whole number above zero" ]);
    case "a count that is a budget is refused"
      (refuses
         (table [ entry "seenEventIdsCount" (budget 4 1 2) ])
         [
           "/timing/0/value: is an object: a count is a whole number above zero";
         ]);
    case "a budget that is a number is refused"
      (refuses
         (table [ entry "emitRetry" (T.Integer 4) ])
         [
           "/timing/0/value: is 4: a budget is attempts, initialDelayMs and \
            maxDelayMs";
         ]);
    case "a budget that allows no attempt is refused"
      (refuses
         (table [ entry "refreshRetry" (budget 0 500 4000) ])
         [
           "/timing/0/value/attempts: is 0: a budget allows one attempt at \
            least";
         ]);
    case "a budget's delays not above zero are refused"
      (refuses
         (table [ entry "refreshRetry" (budget 1 0 0) ])
         [
           "/timing/0/value/initialDelayMs: is 0: a delay is a whole number of \
            milliseconds above zero";
           "/timing/0/value/maxDelayMs: is 0: a delay is a whole number of \
            milliseconds above zero";
         ]);
    case "a backoff that starts above its ceiling is refused"
      (refuses
         (table [ entry "refreshRetry" (budget 4 5000 4000) ])
         [
           "/timing/0/value: starts its backoff at 5000 ms, above its ceiling \
            of 4000";
         ]);
    case "a backoff that starts at its ceiling is accepted" (fun () ->
        Alcotest.(check int)
          "entries" 2
          (List.length
             (derived (table [ entry "refreshRetry" (budget 1 4000 4000) ]))));
  ]

let names =
  [
    case "a name as a constant's" (fun () ->
        Alcotest.(check (list string))
          "constants"
          [
            "EMIT_RETRY";
            "SEEN_EVENT_IDS_COUNT";
            "BUS_REQUEST_ERROR_CODE";
            "A_BC";
          ]
          (List.map Text.upper_snake
             [ "emitRetry"; "seenEventIdsCount"; "BusRequestErrorCode"; "aBC" ]));
  ]

(* A tab, in the expected text below, is written as a tilde. *)
let tabs = Text.replace_all ~sub:"~" ~by:"\t"

let go_values =
  {|// Code generated from protocol/specs/src/client/timing.json; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/timing/go.ml)
// The TypeScript, Python and Rust constants are generated from the same table.

package timing

import (
~"time"

~"github.com/xynolog/sdk/go/api"
)

// RefreshRetry is refreshRetry: timer wait request a retry retry wait open an
// the wait gateway request stream closed peer peer an timer peer reply
// gateway an gateway closed the wait request emit emit emit an emit reply the
// closed.
var RefreshRetry = api.RetryBudget{Attempts: 4, InitialDelayMs: 500, MaxDelayMs: 4000}

// SeenEventIdsCount is seenEventIdsCount: Counted, */ even.
const SeenEventIdsCount = 512

// HoverDelay is hoverDelayMs: Hovered.
const HoverDelay = 150 * time.Millisecond

// JobClaimTimeout is jobClaimTimeoutMs: Claimed.
const JobClaimTimeout = 10000 * time.Millisecond
|}

let go_records =
  {|// Code generated from protocol/specs/src/client/timing.json; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/timing/go.ml)
// The TypeScript, Python and Rust constants are generated from the same table.

package xynolog

import (
~"time"

~"github.com/xynolog/sdk/go/api"
)

// ClientTiming holds what a caller may set of the timing a client keeps, one
// field per entry of protocol/specs/src/client/timing.json under the entry's
// name. DefaultClientTiming is the table's values; a caller that wants
// another sets that field.
type ClientTiming struct {
~// JobAskAgain is jobAskAgainMs: Asked.
~JobAskAgain time.Duration
}

// DefaultClientTiming is the table's values of ClientTiming.
func DefaultClientTiming() ClientTiming {
~return ClientTiming{
~~JobAskAgain: 5000 * time.Millisecond,
~}
}

// TransportTiming holds what a caller may set of the timing a transport
// keeps, one field per entry of protocol/specs/src/client/timing.json under
// the entry's name. DefaultTransportTiming is the table's values; a caller
// that wants another sets that field.
type TransportTiming struct {
~// Linger is lingerMs: closed closed emit request the request a a gateway
~// peer closed reply a a request retry an gateway an closed reply peer the an
~// an gateway emit peer closed a closed closed closed the open.
~Linger time.Duration
~// EmitRetry is emitRetry: Emitted.
~EmitRetry api.RetryBudget
}

// DefaultTransportTiming is the table's values of TransportTiming.
func DefaultTransportTiming() TransportTiming {
~return TransportTiming{
~~Linger:    1000 * time.Millisecond,
~~EmitRetry: api.RetryBudget{Attempts: 4, InitialDelayMs: 1000, MaxDelayMs: 4000},
~}
}
|}

let python =
  {|# Generated from protocol/specs/src/client/timing.json; do not edit.
# Regenerate: make generate (codegen/lib/timing/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The timing a Xynolog client keeps: its deadlines, its retry budgets, the
cadence of its stream, and what it keeps count of.

Each constant is an entry of the table every SDK generates from that no
caller sets, under the entry's own name: `refreshRetry` is
`REFRESH_RETRY`. `ClientTiming` and `TransportTiming` hold the entries a
caller may set, with the table's values as their defaults.
`TIMING_NAMES` lists every name as the table states it.
"""

from dataclasses import dataclass
from typing import Final, final

from xynolog.types import RetryBudget

__all__ = [
    "ClientTiming",
    "HOVER_DELAY_MS",
    "JOB_CLAIM_TIMEOUT_MS",
    "REFRESH_RETRY",
    "SEEN_EVENT_IDS_COUNT",
    "TIMING_NAMES",
    "TransportTiming",
]

# timer wait request a retry retry wait open an the wait gateway request stream closed peer peer
# an timer peer reply gateway an gateway closed the wait request emit emit emit an emit reply
# the closed.
REFRESH_RETRY: Final = RetryBudget(attempts=4, initial_delay_ms=500, max_delay_ms=4000)

# Counted, */ even.
SEEN_EVENT_IDS_COUNT: Final = 512

# Hovered.
HOVER_DELAY_MS: Final = 150

# Claimed.
JOB_CLAIM_TIMEOUT_MS: Final = 10000

# Every entry's name, as the table states it.
TIMING_NAMES: Final[tuple[str, ...]] = (
    "lingerMs",
    "emitRetry",
    "refreshRetry",
    "seenEventIdsCount",
    "jobAskAgainMs",
    "hoverDelayMs",
    "jobClaimTimeoutMs",
)


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class ClientTiming:
    """What a caller may set of the timing a client keeps: each member is the entry of protocol/specs/src/client/timing.json that its name says, and has the table's value unless the caller states another."""

    job_ask_again_ms: int = 5000
    """Asked."""


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class TransportTiming:
    """What a caller may set of the timing a transport keeps: each member is the entry of protocol/specs/src/client/timing.json that its name says, and has the table's value unless the caller states another."""

    linger_ms: int = 1000
    """closed closed emit request the request a a gateway peer closed reply a a request retry an gateway an closed reply peer the an an gateway emit peer closed a closed closed closed the open."""
    emit_retry: RetryBudget = RetryBudget(attempts=4, initial_delay_ms=1000, max_delay_ms=4000)
    """Emitted."""
|}

let typescript =
  {|// Generated from protocol/specs/src/client/timing.json; do not edit.
// Regenerate: make generate (codegen/lib/timing/typescript.ml)

import type { RetryBudget } from './types';

/** timer wait request a retry retry wait open an the wait gateway request stream closed peer peer an timer peer reply gateway an gateway closed the wait request emit emit emit an emit reply the closed. */
export const REFRESH_RETRY: RetryBudget = { attempts: 4, initialDelayMs: 500, maxDelayMs: 4000 };

/** Counted, *\/ even. */
export const SEEN_EVENT_IDS_COUNT = 512;

/** Hovered. */
export const HOVER_DELAY_MS = 150;

/** Claimed. */
export const JOB_CLAIM_TIMEOUT_MS = 10000;

/** What a caller may set of the timing a client keeps: each member is the entry of protocol/specs/src/client/timing.json that its name says, and has the table's value unless the caller states another. */
export interface ClientTiming {
  /** Asked. */
  jobAskAgainMs: number;
}

/** The table's values of ClientTiming. */
export const DEFAULT_CLIENT_TIMING: ClientTiming = {
  jobAskAgainMs: 5000,
};

/** What a caller may set of the timing a transport keeps: each member is the entry of protocol/specs/src/client/timing.json that its name says, and has the table's value unless the caller states another. */
export interface TransportTiming {
  /** closed closed emit request the request a a gateway peer closed reply a a request retry an gateway an closed reply peer the an an gateway emit peer closed a closed closed closed the open. */
  lingerMs: number;
  /** Emitted. */
  emitRetry: RetryBudget;
}

/** The table's values of TransportTiming. */
export const DEFAULT_TRANSPORT_TIMING: TransportTiming = {
  lingerMs: 1000,
  emitRetry: { attempts: 4, initialDelayMs: 1000, maxDelayMs: 4000 },
};
|}

let writers =
  [
    case "Go's timing values" (fun () ->
        Alcotest.(check string)
          "text" (tabs go_values)
          (Timing.Go.values (derived (table entries))));
    case "Go's timing records" (fun () ->
        Alcotest.(check string)
          "text" (tabs go_records)
          (Timing.Go.records (derived (table entries))));
    case "Python's timing" (fun () ->
        Alcotest.(check string)
          "text" python
          (Timing.Python.text (derived (table entries))));
    case "TypeScript's timing" (fun () ->
        Alcotest.(check string)
          "text" typescript
          (Timing.Typescript.text (derived (table entries))));
  ]

let () =
  Alcotest.run "timing"
    [ ("the rules", rules); ("names", names); ("the writers", writers) ]
