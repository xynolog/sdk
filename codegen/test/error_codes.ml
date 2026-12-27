open Xynolog_codegen

let case name test = Alcotest.test_case name `Quick test
let file = "errors/codes.json"

(* Two docs of words that wrap where Go's width of 78 and Python's of 96
   break a line, and where a column more or less would not. *)
let go_wrapped =
  "transport the peer reply peer reply an refused reply a reply answered reply \
   refused peer an closed code transport a closed transport status status \
   reply an peer."

let python_wrapped =
  "an answered peer request gateway the request gateway an request the peer \
   transport status peer status request status peer a status transport failure \
   closed reply peer peer a refused answered answered."

module E = Tables.Errors_codes

(* A code of a bus request, that restates CommandError's [wire] where given. *)
let bus ?wire ?(docs = "Docs.") code : E.codes_item = { code; docs; wire }

(* A transport code read from one status, from a range of them that starts
   at [from], or from none. *)
let status ?(docs = "Docs.") status code : E.transport_codes_item =
  Status { code; docs; status; limit_refusals = None }

let range ?(docs = "Docs.") from code : E.transport_codes_item =
  Status_from { code; docs; status_from = from }

let no_status ?(docs = "Docs.") code : E.transport_codes_item =
  No_status { code; docs }

(* A code of a vocabulary of codes and docs alone. *)
let entry ?(docs = "Docs.") code : E.job_codes_item = { code; docs }
let plain docs codes : E.job = { docs; codes }

let bus_codes =
  [
    bus ~docs:"No reply came." "bus.timeout";
    bus ~docs:"The peer refused." "bus.rejected";
    bus ~docs:"Not there." ~wire:E.Not_found "bus.not-found";
    bus ~docs:"No peer." ~wire:E.Peer_unavailable "bus.peer-unavailable";
    bus ~docs:"No such worker." ~wire:E.Not_registered "bus.not-registered";
    bus ~docs:"Nothing waits." ~wire:E.None_pending "bus.none-pending";
  ]

let transport_codes =
  [
    status ~docs:"Who?" 401 "unauthorized";
    status ~docs:"Missing, */ even." 404 "not-found";
    range ~docs:"Down." 500 "unavailable";
    no_status ~docs:"Else." "error";
  ]

let session_codes = [ entry ~docs:"No auth." "session.auth-failed" ]

let table ?(bus = bus_codes) ?(unrecognized = "bus.rejected")
    ?(transport = transport_codes) ?(unclassified = "error")
    ?(session = session_codes)
    ?(control =
      ({
         code = "control.failed";
         docs = "Failed.";
         rpc = -32603;
         retryable = false;
       }
        : E.control_codes_item)) () : E.t =
  {
    comment = "c";
    bus_request =
      {
        docs = "Why a bus request failed.";
        unrecognized_failure = unrecognized;
        codes = bus;
      };
    transport = { docs = go_wrapped; unclassified; codes = transport };
    job = plain python_wrapped [ entry ~docs:"It failed." "job.failed" ];
    session = plain "Why a session broke." session;
    sign_in =
      plain "Why a sign-in failed." [ entry ~docs:"No issuer." "no-issuer" ];
    kb_identity =
      plain "Why an identity is unverified."
        [ entry ~docs:"Unreachable." "unreachable" ];
    span_refusal =
      plain "Why a span was refused."
        [ entry ~docs:"Out of range." "span-out-of-range" ];
    control = { docs = "Control."; codes = [ control ] };
  }

(* The JSON-RPC codes the control codes are answered under, as
   control/rpc-codes.json states them. *)
let rpc_codes : Tables.Control_rpc_codes.t =
  {
    comment = "c";
    codes =
      [
        {
          number = -32603;
          name = "internal-error";
          docs = "Broke.";
          data = None;
        };
        {
          number = -32000;
          name = "operation-failed";
          docs = "Failed.";
          data = None;
        };
      ];
  }

let derived t =
  match Error_codes.Table.derive ~rpc_codes t with
  | Ok t -> t
  | Error errors ->
      Alcotest.fail
        (String.concat "\n" (List.map Decode.error_to_string errors))

let refuses t expected () =
  match Error_codes.Table.derive ~rpc_codes t with
  | Ok _ ->
      Alcotest.failf "expected the refusals\n  %s\nand none came"
        (String.concat "\n  " expected)
  | Error errors ->
      Alcotest.(check (list string))
        "refusals"
        (List.map (fun e -> file ^ ": " ^ e) expected)
        (List.map Decode.error_to_string errors)

let code = Alcotest.(pair string string)

let rules =
  [
    case "the vocabularies, the wire's codes and the statuses" (fun () ->
        let t = derived (table ()) in
        Alcotest.(check (list (pair string string)))
          "wire"
          [
            ("not-found", "bus.not-found");
            ("peer-unavailable", "bus.peer-unavailable");
            ("not-registered", "bus.not-registered");
            ("none-pending", "bus.none-pending");
          ]
          (List.map
             (fun (wire, (c : Error_codes.Table.code)) -> (wire, c.code))
             t.wire);
        Alcotest.(check string)
          "unrecognized" "bus.rejected" t.unrecognized.code;
        Alcotest.(check (list (pair int string)))
          "exact"
          [ (401, "unauthorized"); (404, "not-found") ]
          (List.map
             (fun (status, (c : Error_codes.Table.code)) -> (status, c.code))
             t.exact);
        Alcotest.(check (option (pair int string)))
          "from"
          (Some (500, "unavailable"))
          (Option.map
             (fun (status, (c : Error_codes.Table.code)) -> (status, c.code))
             t.from);
        Alcotest.(check string) "unclassified" "error" t.unclassified.code;
        Alcotest.(check (list code))
          "names"
          [
            ("BusRequestErrorCode", "BusRequestErrorCode");
            ("TransportErrorCode", "TransportErrorCode");
            ("JobErrorCode", "JobErrorCode");
            ("XynologSessionErrorCode", "SessionErrorCode");
            ("SignInErrorCode", "SignInErrorCode");
            ("IdentityUnverifiableReason", "IdentityUnverifiableReason");
            ("SpanRefusal", "SpanRefusal");
          ]
          (List.map
             (fun (v : Error_codes.Table.vocabulary) -> (v.name, v.go_name))
             (t.bus :: t.transport :: t.others));
        Alcotest.(check (list string))
          "Go constants"
          [
            "BusRequestErrorCodeTimeout";
            "BusRequestErrorCodeRejected";
            "BusRequestErrorCodeNotFound";
            "BusRequestErrorCodePeerUnavailable";
            "BusRequestErrorCodeNotRegistered";
            "BusRequestErrorCodeNonePending";
          ]
          (List.map (fun (c : Error_codes.Table.code) -> c.go) t.bus.codes));
    case "a code's Go constant, from its part after its last dot" (fun () ->
        let t =
          derived (table ~session:[ entry "session.store.keep-failed" ] ())
        in
        Alcotest.(check (list string))
          "Go constants"
          [ "SessionErrorCodeKeepFailed" ]
          (List.map
             (fun (c : Error_codes.Table.code) -> c.go)
             (List.nth t.others 1).codes));
    case "no range and no exact status" (fun () ->
        let t = derived (table ~transport:[ no_status "error" ] ()) in
        Alcotest.(check int) "exact" 0 (List.length t.exact);
        Alcotest.(check bool) "from" true (t.from = None));
    case "a wire code no bus code restates is refused"
      (refuses
         (table
            ~bus:
              (List.filter
                 (fun e ->
                   e <> bus ~docs:"Not there." ~wire:E.Not_found "bus.not-found")
                 bus_codes)
            ())
         [
           "/busRequest/codes: restates no code as CommandError.code's \
            not-found";
         ]);
    case "each control code's JSON-RPC code, and whether it is retryable"
      (fun () ->
        let t = derived (table ()) in
        Alcotest.(check (list (triple string string bool)))
          "answered"
          [ ("control.failed", "internal-error", false) ]
          (List.map
             (fun (a : Error_codes.Table.answered) ->
               (a.control_code.code, a.rpc.name, a.retryable))
             t.answered));
    case "a control code answered under no JSON-RPC code is refused"
      (refuses
         (table
            ~control:
              {
                code = "control.failed";
                docs = "Failed.";
                rpc = -1;
                retryable = true;
              }
            ())
         [
           "/control/codes/0/rpc: is -1, which is none of \
            control/rpc-codes.json's numbers";
         ]);
    case "a wire code restated twice is refused"
      (refuses
         (table ~bus:(bus_codes @ [ bus ~wire:E.Not_found "bus.closed" ]) ())
         [
           "/busRequest/codes/6/wire: is not-found, which bus.not-found \
            restates already";
         ]);
    case "a code stated twice is refused"
      (refuses
         (table ~session:(session_codes @ [ entry "session.auth-failed" ]) ())
         [
           "/session/codes/1/code: is session.auth-failed, which \
            /session/codes/0 states already";
         ]);
    case "two codes that are one Go constant are refused"
      (refuses
         (table ~session:(session_codes @ [ entry "other.auth-failed" ]) ())
         [
           "/session/codes/1/code: is SessionErrorCodeAuthFailed in Go, which \
            /session/codes/0 is already";
         ]);
    case "a code whose last part names no Go constant is refused"
      (refuses
         (table
            ~session:[ entry "session.Auth_failed"; entry "session.a--b" ]
            ())
         [
           "/session/codes/0/code: is session.Auth_failed, whose last part \
            names no Go constant: it is lower-case words of letters and digits \
            joined by hyphens";
           "/session/codes/1/code: is session.a--b, whose last part names no \
            Go constant: it is lower-case words of letters and digits joined \
            by hyphens";
         ]);
    case "an unrecognized failure that restates a wire code is refused"
      (refuses
         (table ~unrecognized:"bus.not-found" ())
         [
           "/busRequest/unrecognizedFailure: is bus.not-found, which restates \
            the wire's not-found: an unrecognized failure is no recognized one";
         ]);
    case "an unrecognized failure that is none of the codes is refused"
      (refuses
         (table ~unrecognized:"bus.gone" ())
         [
           "/busRequest/unrecognizedFailure: is bus.gone, which is none of its \
            codes";
         ]);
    case "a status two codes are read from is refused"
      (refuses
         (table ~transport:(transport_codes @ [ status 404 "conflict" ]) ())
         [
           "/transport/codes/4/status: is 404, which not-found is read from \
            already";
         ]);
    case "a status in the range is refused"
      (refuses
         (table ~transport:(transport_codes @ [ status 503 "conflict" ]) ())
         [
           "/transport/codes/4/status: is 503, which is in unavailable's \
            statuses, from 500";
         ]);
    case "a status at the range's start is refused"
      (refuses
         (table ~transport:(transport_codes @ [ status 500 "conflict" ]) ())
         [
           "/transport/codes/4/status: is 500, which is in unavailable's \
            statuses, from 500";
         ]);
    case "a second range is refused"
      (refuses
         (table ~transport:(transport_codes @ [ range 600 "worse" ]) ())
         [
           "/transport/codes/4/statusFrom: is a second range of statuses: a \
            status falls in one";
         ]);
    case "a transport code nothing produces is refused"
      (refuses
         (table ~transport:(transport_codes @ [ no_status "gone" ]) ())
         [
           "/transport/codes/4: is gone, which no status is read as, and which \
            is not the unclassified code";
         ]);
    case "an unclassified code a status is read as is refused"
      (refuses
         (table ~unclassified:"not-found" ())
         [
           "/transport/codes/1: is not-found, the unclassified code, which a \
            status is read as already";
           "/transport/codes/3: is error, which no status is read as, and \
            which is not the unclassified code";
         ]);
    case "an unclassified code that is none of the codes is refused"
      (refuses
         (table ~unclassified:"lost" ())
         [
           "/transport/unclassified: is lost, which is none of its codes";
           "/transport/codes/3: is error, which no status is read as, and \
            which is not the unclassified code";
         ]);
  ]

(* A tab, in the expected texts below, is written as a tilde. *)
let tabs = Text.replace_all ~sub:"~" ~by:"\t"

let go =
  {|// Code generated from protocol/specs/src/errors/codes.json; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/error_codes/go.ml)
// The TypeScript, Python and Rust vocabularies are generated from the same
// table.

package api

// Why a bus request failed.
type BusRequestErrorCode string

const (
~// No reply came.
~BusRequestErrorCodeTimeout BusRequestErrorCode = "bus.timeout"
~// The peer refused.
~BusRequestErrorCodeRejected BusRequestErrorCode = "bus.rejected"
~// Not there.
~BusRequestErrorCodeNotFound BusRequestErrorCode = "bus.not-found"
~// No peer.
~BusRequestErrorCodePeerUnavailable BusRequestErrorCode = "bus.peer-unavailable"
~// No such worker.
~BusRequestErrorCodeNotRegistered BusRequestErrorCode = "bus.not-registered"
~// Nothing waits.
~BusRequestErrorCodeNonePending BusRequestErrorCode = "bus.none-pending"
)

// BusRequestErrorCodeOfWire is the code a failure's own code
// (CommandError.code) becomes, a case for each of CommandErrorCode's codes. A
// failure that states none is BusRequestErrorCodeRejected. A reader leaves a
// code the required table does not recognize out of the failure before it
// decodes it, so a code CommandErrorCode does not name is none a failure is
// read with: given one, it panics.
func BusRequestErrorCodeOfWire(code *CommandErrorCode) BusRequestErrorCode {
~if code == nil {
~~return BusRequestErrorCodeRejected
~}
~switch *code {
~case CommandErrorCodeNotFound:
~~return BusRequestErrorCodeNotFound
~case CommandErrorCodePeerUnavailable:
~~return BusRequestErrorCodePeerUnavailable
~case CommandErrorCodeNotRegistered:
~~return BusRequestErrorCodeNotRegistered
~case CommandErrorCodeNonePending:
~~return BusRequestErrorCodeNonePending
~default:
~~panic("a failure's code \"" + string(*code) + "\" is none of CommandErrorCode's: the required table recognizes a code CommandError does not list")
~}
}

// Wire is the wire code a peer stated, when this code restates one: what a
// service answers its own caller with. A failure only this side knows states
// none, and ok is false.
func (c BusRequestErrorCode) Wire() (code CommandErrorCode, ok bool) {
~switch c {
~case BusRequestErrorCodeNotFound:
~~return CommandErrorCodeNotFound, true
~case BusRequestErrorCodePeerUnavailable:
~~return CommandErrorCodePeerUnavailable, true
~case BusRequestErrorCodeNotRegistered:
~~return CommandErrorCodeNotRegistered, true
~case BusRequestErrorCodeNonePending:
~~return CommandErrorCodeNonePending, true
~default:
~~return "", false
~}
}

// transport the peer reply peer reply an refused reply a reply answered reply
// refused peer an closed code transport a closed transport status status
// reply an peer.
type TransportErrorCode string

const (
~// Who?
~TransportErrorCodeUnauthorized TransportErrorCode = "unauthorized"
~// Missing, */ even.
~TransportErrorCodeNotFound TransportErrorCode = "not-found"
~// Down.
~TransportErrorCodeUnavailable TransportErrorCode = "unavailable"
~// Else.
~TransportErrorCodeError TransportErrorCode = "error"
)

// TransportErrorCodeOfStatus is the code an HTTP status becomes.
func TransportErrorCodeOfStatus(status int) TransportErrorCode {
~switch {
~case status == 401:
~~return TransportErrorCodeUnauthorized
~case status == 404:
~~return TransportErrorCodeNotFound
~case status >= 500:
~~return TransportErrorCodeUnavailable
~default:
~~return TransportErrorCodeError
~}
}

// LimitRefusalTransportCode is a gateway refusal of a limit that is a
// transport code too: its status, its LimitRefusal code, and the transport
// code it is.
type LimitRefusalTransportCode struct {
~Status    int
~Code      string
~Transport TransportErrorCode
}

// LimitRefusalTransportCodes is each gateway refusal of a limit that is a
// transport code too.
var LimitRefusalTransportCodes = []LimitRefusalTransportCode{

}

// an answered peer request gateway the request gateway an request the peer
// transport status peer status request status peer a status transport failure
// closed reply peer peer a refused answered answered.
type JobErrorCode string

const (
~// It failed.
~JobErrorCodeFailed JobErrorCode = "job.failed"
)

// Why a session broke.
type SessionErrorCode string

const (
~// No auth.
~SessionErrorCodeAuthFailed SessionErrorCode = "session.auth-failed"
)

// Why a sign-in failed.
type SignInErrorCode string

const (
~// No issuer.
~SignInErrorCodeNoIssuer SignInErrorCode = "no-issuer"
)

// Why an identity is unverified.
type IdentityUnverifiableReason string

const (
~// Unreachable.
~IdentityUnverifiableReasonUnreachable IdentityUnverifiableReason = "unreachable"
)

// Why a span was refused.
type SpanRefusal string

const (
~// Out of range.
~SpanRefusalSpanOutOfRange SpanRefusal = "span-out-of-range"
)

// Control.
type ControlErrorCode string

const (
~// Failed.
~ControlErrorCodeFailed ControlErrorCode = "control.failed"
)

// ControlRpcCode is a JSON-RPC error code the launcher's control API answers
// with (control/rpc-codes.json).
type ControlRpcCode int

const (
~// Broke.
~ControlRpcCodeInternalError ControlRpcCode = -32603
~// Failed.
~ControlRpcCodeOperationFailed ControlRpcCode = -32000
)

// Rpc is the JSON-RPC code an answer carries the code under.
func (c ControlErrorCode) Rpc() ControlRpcCode {
~switch c {
~case ControlErrorCodeFailed:
~~return ControlRpcCodeInternalError
~default:
~~panic("a control code \"" + string(c) + "\" is none of ControlErrorCode's")
~}
}

// Retryable is whether the same request can succeed sent again unchanged,
// once something outside it changes: what ErrorData's retryable says of the
// code.
func (c ControlErrorCode) Retryable() bool {
~switch c {
~case ControlErrorCodeFailed:
~~return false
~default:
~~panic("a control code \"" + string(c) + "\" is none of ControlErrorCode's")
~}
}

// CodeVocabularies is each vocabulary of
// protocol/specs/src/errors/codes.json, by the name a schema's
// x-xynolog-codes names it by, with its codes in its order: a text a schema
// states is a code of the vocabularies it names is one of their codes.
var CodeVocabularies = map[string][]string{
~"busRequest": {
~~"bus.timeout",
~~"bus.rejected",
~~"bus.not-found",
~~"bus.peer-unavailable",
~~"bus.not-registered",
~~"bus.none-pending",
~},
~"transport": {
~~"unauthorized",
~~"not-found",
~~"unavailable",
~~"error",
~},
~"job": {
~~"job.failed",
~},
~"session": {
~~"session.auth-failed",
~},
~"signIn": {
~~"no-issuer",
~},
~"kbIdentity": {
~~"unreachable",
~},
~"spanRefusal": {
~~"span-out-of-range",
~},
~"control": {
~~"control.failed",
~},
}
|}

let python =
  {|# Generated from protocol/specs/src/errors/codes.json; do not edit.
# Regenerate: make generate (codegen/lib/error_codes/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The codes a Xynolog client reports a failure under.

Each vocabulary is a closed set: a `Literal` union, so a `match` over one that
ends in `assert_never` is checked to name every code, and a tuple of the same
codes to iterate.
"""

from collections.abc import Mapping
from typing import Final, Literal, assert_never

__all__ = [
    "BUS_REQUEST_ERROR_CODES",
    "BusRequestErrorCode",
    "CODE_VOCABULARIES",
    "CONTROL_ERROR_CODES",
    "CONTROL_RPC_INTERNAL_ERROR",
    "CONTROL_RPC_OPERATION_FAILED",
    "ControlErrorCode",
    "IDENTITY_UNVERIFIABLE_REASONS",
    "IdentityUnverifiableReason",
    "JOB_ERROR_CODES",
    "JobErrorCode",
    "LIMIT_REFUSAL_TRANSPORT_CODES",
    "SIGN_IN_ERROR_CODES",
    "SPAN_REFUSALS",
    "SignInErrorCode",
    "SpanRefusal",
    "TRANSPORT_ERROR_CODES",
    "TransportErrorCode",
    "XYNOLOG_SESSION_ERROR_CODES",
    "XynologSessionErrorCode",
    "bus_request_code_for_wire_code",
    "control_code_retryable",
    "control_rpc_code",
    "transport_error_code_for_status",
]

# Why a bus request failed.
type BusRequestErrorCode = Literal[
    # No reply came.
    "bus.timeout",
    # The peer refused.
    "bus.rejected",
    # Not there.
    "bus.not-found",
    # No peer.
    "bus.peer-unavailable",
    # No such worker.
    "bus.not-registered",
    # Nothing waits.
    "bus.none-pending",
]

BUS_REQUEST_ERROR_CODES: Final[tuple[BusRequestErrorCode, ...]] = (
    "bus.timeout",
    "bus.rejected",
    "bus.not-found",
    "bus.peer-unavailable",
    "bus.not-registered",
    "bus.none-pending",
)


def bus_request_code_for_wire_code(
    code: Literal["not-found", "peer-unavailable", "not-registered", "none-pending"] | None,
) -> BusRequestErrorCode:
    """The bus code a failure's own code (`CommandError.code`) becomes.

    A failure that states none is the unrecognized failure, and so is one
    whose code the wire does not list, which is read as stating none.
    """
    match code:
        case "not-found":
            return "bus.not-found"
        case "peer-unavailable":
            return "bus.peer-unavailable"
        case "not-registered":
            return "bus.not-registered"
        case "none-pending":
            return "bus.none-pending"
        case None:
            return "bus.rejected"
        case _:
            assert_never(code)


# transport the peer reply peer reply an refused reply a reply answered reply refused peer an
# closed code transport a closed transport status status reply an peer.
type TransportErrorCode = Literal[
    # Who?
    "unauthorized",
    # Missing, */ even.
    "not-found",
    # Down.
    "unavailable",
    # Else.
    "error",
]

TRANSPORT_ERROR_CODES: Final[tuple[TransportErrorCode, ...]] = (
    "unauthorized",
    "not-found",
    "unavailable",
    "error",
)


def transport_error_code_for_status(status: int) -> TransportErrorCode:
    """The transport code an HTTP status becomes."""
    match status:
        case 401:
            return "unauthorized"
        case 404:
            return "not-found"
        case _:
            pass
    if status >= 500:
        return "unavailable"
    return "error"


LIMIT_REFUSAL_TRANSPORT_CODES: Final[tuple[tuple[int, str, TransportErrorCode], ...]] = ()
"""Each gateway refusal of a limit that is a transport code too: its status, its `LimitRefusal` code, and the transport code it is."""

# an answered peer request gateway the request gateway an request the peer transport status peer
# status request status peer a status transport failure closed reply peer peer a refused
# answered answered.
type JobErrorCode = Literal[
    # It failed.
    "job.failed",
]

JOB_ERROR_CODES: Final[tuple[JobErrorCode, ...]] = ("job.failed",)

# Why a session broke.
type XynologSessionErrorCode = Literal[
    # No auth.
    "session.auth-failed",
]

XYNOLOG_SESSION_ERROR_CODES: Final[tuple[XynologSessionErrorCode, ...]] = ("session.auth-failed",)

# Why a sign-in failed.
type SignInErrorCode = Literal[
    # No issuer.
    "no-issuer",
]

SIGN_IN_ERROR_CODES: Final[tuple[SignInErrorCode, ...]] = ("no-issuer",)

# Why an identity is unverified.
type IdentityUnverifiableReason = Literal[
    # Unreachable.
    "unreachable",
]

IDENTITY_UNVERIFIABLE_REASONS: Final[tuple[IdentityUnverifiableReason, ...]] = ("unreachable",)

# Why a span was refused.
type SpanRefusal = Literal[
    # Out of range.
    "span-out-of-range",
]

SPAN_REFUSALS: Final[tuple[SpanRefusal, ...]] = ("span-out-of-range",)

# Control.
type ControlErrorCode = Literal[
    # Failed.
    "control.failed",
]

CONTROL_ERROR_CODES: Final[tuple[ControlErrorCode, ...]] = ("control.failed",)

CONTROL_RPC_INTERNAL_ERROR: Final = -32603
"""Broke."""

CONTROL_RPC_OPERATION_FAILED: Final = -32000
"""Failed."""


def control_rpc_code(code: ControlErrorCode) -> int:
    """The JSON-RPC code of control/rpc-codes.json an answer carries a control code under."""
    match code:
        case "control.failed":
            return CONTROL_RPC_INTERNAL_ERROR
        case _:
            assert_never(code)


def control_code_retryable(code: ControlErrorCode) -> bool:
    """Whether the same request can succeed sent again unchanged, once something outside it changes: what `ErrorData.retryable` says of the code."""
    match code:
        case "control.failed":
            return False
        case _:
            assert_never(code)


CODE_VOCABULARIES: Final[Mapping[str, tuple[str, ...]]] = {
    "busRequest": BUS_REQUEST_ERROR_CODES,
    "transport": TRANSPORT_ERROR_CODES,
    "job": JOB_ERROR_CODES,
    "session": XYNOLOG_SESSION_ERROR_CODES,
    "signIn": SIGN_IN_ERROR_CODES,
    "kbIdentity": IDENTITY_UNVERIFIABLE_REASONS,
    "spanRefusal": SPAN_REFUSALS,
    "control": CONTROL_ERROR_CODES,
}
"""Each vocabulary of protocol/specs/src/errors/codes.json, by the name a schema's x-xynolog-codes
names it by, with its codes in its order: a text a schema states is a code of the vocabularies
it names is one of their codes.
"""
|}

let typescript =
  {|// Generated from protocol/specs/src/errors/codes.json; do not edit.
// Regenerate: make generate (codegen/lib/error_codes/typescript.ml)

/** Why a bus request failed. */
export type BusRequestErrorCode =
  /** No reply came. */
  | 'bus.timeout'
  /** The peer refused. */
  | 'bus.rejected'
  /** Not there. */
  | 'bus.not-found'
  /** No peer. */
  | 'bus.peer-unavailable'
  /** No such worker. */
  | 'bus.not-registered'
  /** Nothing waits. */
  | 'bus.none-pending';

/** The bus code a failure's own wire code (`CommandError.code`) becomes. */
export const busRequestCodeByWireCode = {
  'not-found': 'bus.not-found',
  'peer-unavailable': 'bus.peer-unavailable',
  'not-registered': 'bus.not-registered',
  'none-pending': 'bus.none-pending',
} as const;

/** What a failure becomes when it states no code, or one CommandError does not list, which is read as none. */
export const unrecognizedFailureCode = 'bus.rejected' as const;

/** transport the peer reply peer reply an refused reply a reply answered reply refused peer an closed code transport a closed transport status status reply an peer. */
export type TransportErrorCode =
  /** Who? */
  | 'unauthorized'
  /** Missing, *\/ even. */
  | 'not-found'
  /** Down. */
  | 'unavailable'
  /** Else. */
  | 'error';

/** The transport code an HTTP status becomes. */
export function transportErrorCodeForStatus(status: number): TransportErrorCode {
  switch (status) {
    case 401: return 'unauthorized';
    case 404: return 'not-found';
  }
  if (status >= 500) return 'unavailable';
  return 'error';
}

/** Each gateway refusal of a limit that is a transport code too: its status, its `LimitRefusal` code, and the transport code it is. */
export const limitRefusalTransportCodes = [] as const;

/** an answered peer request gateway the request gateway an request the peer transport status peer status request status peer a status transport failure closed reply peer peer a refused answered answered. */
export type JobErrorCode =
  /** It failed. */
  | 'job.failed';

/** Why a session broke. */
export type XynologSessionErrorCode =
  /** No auth. */
  | 'session.auth-failed';

/** Why a sign-in failed. */
export type SignInErrorCode =
  /** No issuer. */
  | 'no-issuer';

/** Why an identity is unverified. */
export type IdentityUnverifiableReason =
  /** Unreachable. */
  | 'unreachable';

/** Why a span was refused. */
export type SpanRefusal =
  /** Out of range. */
  | 'span-out-of-range';

/** Control. */
export type ControlErrorCode =
  /** Failed. */
  | 'control.failed';

/** Each JSON-RPC error code the launcher's control API answers with (control/rpc-codes.json), by its name. */
export const controlRpcCodes = {
  /** Broke. */
  internalError: -32603,
  /** Failed. */
  operationFailed: -32000,
} as const;

/** A JSON-RPC error code the launcher's control API answers with. */
export type ControlRpcCode = (typeof controlRpcCodes)[keyof typeof controlRpcCodes];

/** Each control code's JSON-RPC code, the one an answer carries it under, and whether it is retryable: whether the same request can succeed sent again unchanged, once something outside it changes. */
export const controlErrorCodeAnswers = {
  'control.failed': { rpc: controlRpcCodes.internalError, retryable: false },
} as const satisfies { readonly [code in ControlErrorCode]: { readonly rpc: ControlRpcCode; readonly retryable: boolean } };

/** Each vocabulary of protocol/specs/src/errors/codes.json, by the name a schema's x-xynolog-codes names it by, with its codes in its order: a text a schema states is a code of the vocabularies it names is one of their codes. */
export const codeVocabularies: ReadonlyMap<string, readonly string[]> = new Map([
  [
    'busRequest',
    [
      'bus.timeout',
      'bus.rejected',
      'bus.not-found',
      'bus.peer-unavailable',
      'bus.not-registered',
      'bus.none-pending',
    ],
  ],
  [
    'transport',
    [
      'unauthorized',
      'not-found',
      'unavailable',
      'error',
    ],
  ],
  [
    'job',
    [
      'job.failed',
    ],
  ],
  [
    'session',
    [
      'session.auth-failed',
    ],
  ],
  [
    'signIn',
    [
      'no-issuer',
    ],
  ],
  [
    'kbIdentity',
    [
      'unreachable',
    ],
  ],
  [
    'spanRefusal',
    [
      'span-out-of-range',
    ],
  ],
  [
    'control',
    [
      'control.failed',
    ],
  ],
]);
|}

(* A code of the bus's and the transport's vocabularies, as the OCaml SDK
   writes it. *)
let ocaml_request_failure_code =
  [
    "module Request_failure_code = struct";
    "  type t = [ `Bus_request of Bus_request.t | `Transport of Transport.t ]";
    "";
    "  let code : t -> string = function";
    "    | `Bus_request code -> Bus_request.code code";
    "    | `Transport code -> Transport.code code";
    "";
    "  let of_code : string -> t option =";
    "   fun text ->";
    "    match Bus_request.of_code text with";
    "    | Some code -> Some (`Bus_request code)";
    "    | None -> (";
    "        match Transport.of_code text with";
    "        | Some code -> Some (`Transport code)";
    "        | None -> None)";
    "end";
  ]

let writers =
  [
    case "Go's vocabularies" (fun () ->
        Alcotest.(check string)
          "text" (tabs go)
          (Error_codes.Go.text (derived (table ()))));
    case "Python's vocabularies" (fun () ->
        Alcotest.(check string)
          "text" python
          (Error_codes.Python.text (derived (table ()))));
    case "TypeScript's vocabularies" (fun () ->
        Alcotest.(check string)
          "text" typescript
          (Error_codes.Typescript.text (derived (table ()))));
    case "OCaml's code of several vocabularies is a tag per vocabulary"
      (fun () ->
        let several =
          [
            {
              Error_codes.Ocaml.name = "RequestFailureCode";
              vocabularies = [ "busRequest"; "transport" ];
            };
          ]
        in
        match Error_codes.Ocaml.written ~several (derived (table ())) with
        | Error errors ->
            Alcotest.fail
              (String.concat "\n" (List.map Decode.error_to_string errors))
        | Ok files ->
            let text path =
              (List.find (fun (f : Output.file) -> f.path = path) files).text
            in
            let module_ =
              let lines =
                String.split_on_char '\n' (text "ocaml/sdk/lib/error_codes.ml")
              in
              let rec from = function
                | [] -> []
                | line :: rest
                  when line = "module Request_failure_code = struct" ->
                    let rec upto = function
                      | [] -> []
                      | "end" :: _ -> [ "end" ]
                      | line :: rest -> line :: upto rest
                    in
                    line :: upto rest
                | _ :: rest -> from rest
              in
              from lines
            in
            Alcotest.(check (list string))
              "module" ocaml_request_failure_code module_;
            Alcotest.(check bool)
              "its test reads a bus code as it" true
              (let test = text "ocaml/sdk/test/error_codes_cases.ml"
               and sub =
                 "(`Bus_request Xynolog.Error_codes.Bus_request.Timeout)"
               in
               let n = String.length sub in
               let rec at i =
                 i + n <= String.length test
                 && (String.sub test i n = sub || at (i + 1))
               in
               at 0));
    case "OCaml refuses a code of a vocabulary codes.json does not state"
      (fun () ->
        match
          Error_codes.Ocaml.written
            ~several:
              [
                {
                  Error_codes.Ocaml.name = "LostCode";
                  vocabularies = [ "busRequest"; "lost" ];
                };
              ]
            (derived (table ()))
        with
        | Ok _ -> Alcotest.fail "a code of no vocabulary was written"
        | Error errors ->
            Alcotest.(check (list string))
              "refusals"
              [
                file
                ^ ": /: LostCode is a code of lost, which errors/codes.json \
                   states no vocabulary of";
              ]
              (List.map Decode.error_to_string errors));
    case "with no range, no line for one" (fun () ->
        let t = derived (table ~transport:[ no_status "error" ] ()) in
        let lines text =
          List.filter
            (fun line -> String.trim line <> "")
            (String.split_on_char '\n' text)
        in
        let around text first =
          let rec from = function
            | [] -> []
            | line :: rest when line = first -> line :: rest
            | _ :: rest -> from rest
          in
          List.filteri (fun i _ -> i < 5) (from (lines text))
        in
        Alcotest.(check (list string))
          "Go"
          [
            "func TransportErrorCodeOfStatus(status int) TransportErrorCode {";
            "\tswitch {";
            "\tdefault:";
            "\t\treturn TransportErrorCodeError";
            "\t}";
          ]
          (around (Error_codes.Go.text t)
             "func TransportErrorCodeOfStatus(status int) TransportErrorCode {");
        Alcotest.(check (list string))
          "Python"
          [
            "def transport_error_code_for_status(status: int) -> \
             TransportErrorCode:";
            "    \"\"\"The transport code an HTTP status becomes.\"\"\"";
            "    match status:";
            "        case _:";
            "            pass";
          ]
          (around
             (Error_codes.Python.text t)
             "def transport_error_code_for_status(status: int) -> \
              TransportErrorCode:");
        Alcotest.(check (list string))
          "TypeScript"
          [
            "export function transportErrorCodeForStatus(status: number): \
             TransportErrorCode {";
            "  switch (status) {";
            "  }";
            "  return 'error';";
            "}";
          ]
          (around
             (Error_codes.Typescript.text t)
             "export function transportErrorCodeForStatus(status: number): \
              TransportErrorCode {"));
  ]

let () =
  Alcotest.run "error-codes" [ ("the rules", rules); ("the writers", writers) ]
