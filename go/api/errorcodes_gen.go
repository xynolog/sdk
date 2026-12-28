// Code generated from protocol/specs/src/errors/codes.json; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/error_codes/go.ml)
// The TypeScript, Python and Rust vocabularies are generated from the same
// table.

package api

// Why a bus request did not resolve. Some members restate a failure the
// answering peer declared on the wire (`wire` names its `CommandError.code`);
// the rest are facts only the requesting side knows, which is why this
// vocabulary and the wire's stay separate.
type BusRequestErrorCode string

const (
	// No reply arrived within the time the request allowed.
	BusRequestErrorCodeTimeout BusRequestErrorCode = "bus.timeout"
	// The peer answered with a failure that states no code, or one CommandError
	// does not list, which is read as none.
	BusRequestErrorCodeRejected BusRequestErrorCode = "bus.rejected"
	// The bus stopped before a reply came: its client was disposed, or its
	// transport closed. A held job's commit fails so too, when its attempt is
	// over or its worker stops before the record has answered.
	BusRequestErrorCodeClosed BusRequestErrorCode = "bus.closed"
	// The peer says that what it was asked for is not there: a resource, or an
	// annotation, its knowledge base does not have, or a job the queue has no
	// record of.
	BusRequestErrorCodeNotFound BusRequestErrorCode = "bus.not-found"
	// THIS transport is not subscribed to the reply channel: a local
	// misconfiguration, caught before emitting. Not to be confused with
	// `bus.peer-unavailable`, which is the opposite end.
	BusRequestErrorCodeUnsubscribed BusRequestErrorCode = "bus.unsubscribed"
	// The service that answers this channel is not connected, or could not reach
	// or write what it needs for an answer. Transient by nature, and therefore
	// the one failure on this list worth retrying.
	BusRequestErrorCodePeerUnavailable BusRequestErrorCode = "bus.peer-unavailable"
	// The dispatcher has no such worker of this account: a `job:claim` named one
	// that the account's registration does not have. A client that registers its
	// workers again is given jobs again.
	BusRequestErrorCodeNotRegistered BusRequestErrorCode = "bus.not-registered"
	// The peer declined and nothing went wrong: a `job:claim` found no job that
	// the worker takes. The one member a consumer parks on.
	BusRequestErrorCodeNonePending BusRequestErrorCode = "bus.none-pending"
)

// BusRequestErrorCodeOfWire is the code a failure's own code
// (CommandError.code) becomes, a case for each of CommandErrorCode's codes. A
// failure that states none is BusRequestErrorCodeRejected. A reader leaves a
// code the required table does not recognize out of the failure before it
// decodes it, so a code CommandErrorCode does not name is none a failure is
// read with: given one, it panics.
func BusRequestErrorCodeOfWire(code *CommandErrorCode) BusRequestErrorCode {
	if code == nil {
		return BusRequestErrorCodeRejected
	}
	switch *code {
	case CommandErrorCodeNotFound:
		return BusRequestErrorCodeNotFound
	case CommandErrorCodePeerUnavailable:
		return BusRequestErrorCodePeerUnavailable
	case CommandErrorCodeNotRegistered:
		return BusRequestErrorCodeNotRegistered
	case CommandErrorCodeNonePending:
		return BusRequestErrorCodeNonePending
	default:
		panic("a failure's code \"" + string(*code) + "\" is none of CommandErrorCode's: the required table recognizes a code CommandError does not list")
	}
}

// Wire is the wire code a peer stated, when this code restates one: what a
// service answers its own caller with. A failure only this side knows states
// none, and ok is false.
func (c BusRequestErrorCode) Wire() (code CommandErrorCode, ok bool) {
	switch c {
	case BusRequestErrorCodeNotFound:
		return CommandErrorCodeNotFound, true
	case BusRequestErrorCodePeerUnavailable:
		return CommandErrorCodePeerUnavailable, true
	case BusRequestErrorCodeNotRegistered:
		return CommandErrorCodeNotRegistered, true
	case BusRequestErrorCodeNonePending:
		return CommandErrorCodeNonePending, true
	default:
		return "", false
	}
}

// Transport-neutral failure vocabulary. Every transport maps its native
// failures to one of these, so a routing layer matches on the code without
// knowing the wire kind. Over HTTP the mapping is by status: `status` is an
// exact status, `statusFrom` every status at or above it.
type TransportErrorCode string

const (
	// Authentication is required: the token is missing, expired, or refused. A
	// refusal of `limitRefusals` refuses the token too
	// (contract/TRANSPORT-CONTRACT.md § A refused credential), and is reported
	// as this code with its own status.
	TransportErrorCodeUnauthorized TransportErrorCode = "unauthorized"
	// Authenticated, and lacking permission.
	TransportErrorCodeForbidden TransportErrorCode = "forbidden"
	// The resource is missing.
	TransportErrorCodeNotFound TransportErrorCode = "not-found"
	// A concurrent modification, a duplicate, or another conflict with current
	// state.
	TransportErrorCodeConflict TransportErrorCode = "conflict"
	// The request is malformed.
	TransportErrorCodeBadRequest TransportErrorCode = "bad-request"
	// The request is well formed and cannot be carried out as it stands: an
	// `Idempotency-Key` used for two different requests. Sent again, it is
	// refused again.
	TransportErrorCodeUnprocessable TransportErrorCode = "unprocessable"
	// A limit refused it; the refusal's `Retry-After` says when to return.
	TransportErrorCodeRateLimited TransportErrorCode = "rate-limited"
	// The gateway is unreachable, the network failed, or the server answered
	// 5xx.
	TransportErrorCodeUnavailable TransportErrorCode = "unavailable"
	// A failure no other member names.
	TransportErrorCodeError TransportErrorCode = "error"
)

// TransportErrorCodeOfStatus is the code an HTTP status becomes.
func TransportErrorCodeOfStatus(status int) TransportErrorCode {
	switch {
	case status == 401:
		return TransportErrorCodeUnauthorized
	case status == 403:
		return TransportErrorCodeForbidden
	case status == 404:
		return TransportErrorCodeNotFound
	case status == 409:
		return TransportErrorCodeConflict
	case status == 400:
		return TransportErrorCodeBadRequest
	case status == 422:
		return TransportErrorCodeUnprocessable
	case status == 429:
		return TransportErrorCodeRateLimited
	case status >= 500:
		return TransportErrorCodeUnavailable
	default:
		return TransportErrorCodeError
	}
}

// LimitRefusalTransportCode is a gateway refusal of a limit that is a
// transport code too: its status, its LimitRefusal code, and the transport
// code it is.
type LimitRefusalTransportCode struct {
	Status    int
	Code      string
	Transport TransportErrorCode
}

// LimitRefusalTransportCodes is each gateway refusal of a limit that is a
// transport code too.
var LimitRefusalTransportCodes = []LimitRefusalTransportCode{
	{Status: 429, Code: "refusal-rate", Transport: TransportErrorCodeUnauthorized},
}

// Why a job its client follows ended without a result. A failure after which
// the job waits again is not one of these: the job goes on, and its follower
// is told of the setback and keeps following.
type JobErrorCode string

const (
	// The job failed and is not tried again. The failure is the one the job
	// states.
	JobErrorCodeFailed JobErrorCode = "job.failed"
	// The job stopped before it was done, as somebody asked.
	JobErrorCodeCancelled JobErrorCode = "job.cancelled"
)

// Why a session itself is unusable, or what its client keeps could not be
// kept or written. Per-request failures stay with their caller.
type SessionErrorCode string

const (
	// A session for the knowledge base could not be built or made ready.
	SessionErrorCodeConstructFailed SessionErrorCode = "session.construct-failed"
	// The stored credential could not be validated at startup, for a reason
	// other than the gateway refusing it.
	SessionErrorCodeAuthFailed SessionErrorCode = "session.auth-failed"
	// The session could not be renewed: the issuer refused, or stayed
	// unreachable until the retry budget was spent. Not a prompt to retry:
	// retrying already happened.
	SessionErrorCodeRefreshExhausted SessionErrorCode = "session.refresh-exhausted"
	// The gateway refused a token the issuer had just issued. The two disagree
	// about who may sign in, and renewing again cannot change the answer: the
	// session is over, and signing in again is what is left.
	SessionErrorCodeCredentialRefused SessionErrorCode = "session.credential-refused"
	// The sign-in the session holds could not be read before its client saved
	// what it keeps, or could not record the person the gateway named, so it is
	// not known to name the person that is kept for: the client keeps nothing
	// more for the rest of its life. The session itself goes on, and says so
	// once on its errors stream.
	SessionErrorCodeKeepFailed SessionErrorCode = "session.keep-failed"
	// The storage refused a write of what the session's client keeps. The save
	// stays owed: the client's next change, or its closing, writes it again, and
	// what its closing cannot write is lost. The session says so on its errors
	// stream once for each write the storage refuses, with what the storage
	// said, a refusal of its closing among them, before the stream ends. The
	// session itself goes on.
	SessionErrorCodeSaveRefused SessionErrorCode = "session.save-refused"
)

// Why a person could not be signed in at the issuer a knowledge base trusts,
// or a session could not be renewed there. Over the authorization-code grant,
// the device grant, the refresh grant and revocation alike.
type SignInErrorCode string

const (
	// The knowledge base trusts no external issuer: there is nowhere to sign in.
	SignInErrorCodeNoIssuer SignInErrorCode = "no-issuer"
	// The knowledge base did not say which issuer it trusts, or the issuer did
	// not describe itself, or described another issuer, or offers no endpoint
	// the grant needs.
	SignInErrorCodeDiscovery SignInErrorCode = "discovery"
	// A sign-in response arrived and no sign-in is pending here: it was
	// completed already, or begun somewhere else.
	SignInErrorCodeNoPending SignInErrorCode = "no-pending"
	// The sign-in response does not belong to the pending sign-in.
	SignInErrorCodeState SignInErrorCode = "state"
	// The person, or the issuer, refused the sign-in.
	SignInErrorCodeDenied SignInErrorCode = "denied"
	// The device code ran out before it was approved.
	SignInErrorCodeExpired SignInErrorCode = "expired"
	// The sign-in was abandoned by whoever began it.
	SignInErrorCodeAborted SignInErrorCode = "aborted"
	// The issuer refused a token request, a device authorization or a
	// revocation, or answered without what was asked for.
	SignInErrorCodeExchange SignInErrorCode = "exchange"
)

// Why a knowledge base that was reached with a fresh sign-in could not be
// registered: it has to say who it is, and nothing stands in for its answer.
type IdentityUnverifiableReason string

const (
	// The knowledge base was not reached, so it said nothing.
	IdentityUnverifiableReasonUnreachable IdentityUnverifiableReason = "unreachable"
	// The knowledge base answered that it cannot say what it is.
	IdentityUnverifiableReasonNotReported IdentityUnverifiableReason = "not-reported"
)

// Why no annotation was built of a span: the span is not the text's, or, for
// a PDF, is nowhere on its pages, or the PDF's anchored text does not hold
// together. The last is also why no text was found under a rectangle.
// definitions/tables/annotations/builder_cases.ml holds when each is given,
// and definitions/tables/annotations/text_under_cases.ml when that one is
// given of a rectangle.
type SpanRefusal string

const (
	// The span's offsets are not two whole numbers from 0, the second no less
	// than the first, within the text.
	SpanRefusalSpanOutOfRange SpanRefusal = "span-out-of-range"
	// The words the span states are not the text between its offsets.
	SpanRefusalExactMismatch SpanRefusal = "exact-mismatch"
	// The prefix the span states is not the text just before it.
	SpanRefusalPrefixMismatch SpanRefusal = "prefix-mismatch"
	// The suffix the span states is not the text just after it.
	SpanRefusalSuffixMismatch SpanRefusal = "suffix-mismatch"
	// No item of the PDF's anchored text holds any of the span, so it is nowhere
	// on a page.
	SpanRefusalNothingLocated SpanRefusal = "nothing-located"
	// The items of the PDF's anchored text that hold the span do not have its
	// words.
	SpanRefusalExactNotCovered SpanRefusal = "exact-not-covered"
	// An item of the PDF's anchored text is no stretch of that text: its offsets
	// are not two whole numbers from 0, the second no less than the first,
	// within the text. This one is said of the anchored text and not of the
	// span: the items are what say where the text is on a page, and on an
	// anchored text one of whose items cannot be, no span is built and no text
	// is found under a rectangle.
	SpanRefusalItemOutOfRange SpanRefusal = "item-out-of-range"
)

// Why a request of the launcher's control API (`xynolog control`,
// contract/LAUNCHER-CONTROL.md) failed. The launcher sends one in each
// error's data, and Desktop reads it. A knowledge base never sends one.
type ControlErrorCode string

const (
	// The request's params are not what its method's schema admits. The error's
	// fields name each fault.
	ControlErrorCodeInvalidParams ControlErrorCode = "control.invalid-params"
	// The request is written to a version of the control API this launcher does
	// not speak. The error's supported field names the ones it does.
	ControlErrorCodeUnsupportedApiVersion ControlErrorCode = "control.unsupported-api-version"
	// The launcher refuses the request as the command line refuses the same
	// options: they contradict each other, or do not apply to what they name.
	ControlErrorCodeInvalidRequest ControlErrorCode = "control.invalid-request"
	// The request names a service or a group the launcher has none of.
	ControlErrorCodeInvalidService ControlErrorCode = "control.invalid-service"
	// The launcher refuses a setting's value, as a start would refuse it. The
	// previous value is kept.
	ControlErrorCodeInvalidValue ControlErrorCode = "control.invalid-value"
	// The request names a setting the launcher does not keep.
	ControlErrorCodeUnknownSetting ControlErrorCode = "control.unknown-setting"
	// The request names a worker there is none of: on this machine, or, for
	// identity.workers.revoke, among those the knowledge base lets in. Nothing
	// was done.
	ControlErrorCodeUnknownWorker ControlErrorCode = "control.unknown-worker"
	// The request would call a worker by a name another has: on this machine, in
	// a knowledge base's documents, or at the knowledge base's issuer. Nothing
	// was done.
	ControlErrorCodeWorkerNameTaken ControlErrorCode = "control.worker-name-taken"
	// Several stacks could be meant and the request names none of them. The
	// error's choices name each; nothing was done.
	ControlErrorCodeTargetRequired ControlErrorCode = "control.target-required"
	// The root the request names is the basename of several registered roots.
	// The error's choices name each by its path; nothing was done.
	ControlErrorCodeTargetAmbiguous ControlErrorCode = "control.target-ambiguous"
	// The root the request names is not a knowledge base's clone: no such
	// directory, no knowledge base's folder in it, or a project file the
	// launcher refuses.
	ControlErrorCodeRootNotFound ControlErrorCode = "control.root-not-found"
	// The root the request names is not in the registry.
	ControlErrorCodeRootNotRegistered ControlErrorCode = "control.root-not-registered"
	// The request needs a stack of its target recorded on this machine, and none
	// is.
	ControlErrorCodeStackNotRecorded ControlErrorCode = "control.stack-not-recorded"
	// The request would change what a recorded stack depends on: stop the stack
	// first.
	ControlErrorCodeStackRecorded ControlErrorCode = "control.stack-recorded"
	// Another xynolog start of the same knowledge base holds its start lock.
	ControlErrorCodeStartInProgress ControlErrorCode = "control.start-in-progress"
	// No container runtime the request can use is on the launcher's PATH.
	ControlErrorCodeRuntimeUnavailable ControlErrorCode = "control.runtime-unavailable"
	// The container runtime the request needs is on the launcher's PATH, and
	// refuses: its service or daemon is not running. Nothing was read or
	// started. The message names the command that starts it, which runtime.start
	// runs.
	ControlErrorCodeRuntimeNotRunning ControlErrorCode = "control.runtime-not-running"
	// The container runtime the request needs did not answer within the
	// launcher's bound. Nothing was read or started.
	ControlErrorCodeRuntimeNotAnswering ControlErrorCode = "control.runtime-not-answering"
	// The launcher cannot start the runtime runtime.start names: another
	// vendor's docker, or a daemon the system's service manager runs. Its
	// message says how to start it.
	ControlErrorCodeRuntimeNotStartable ControlErrorCode = "control.runtime-not-startable"
	// An image the stack's documents name as built on this machine is not here.
	// Nothing was read or started. The message names each image missing and how
	// to build it.
	ControlErrorCodeImageMissing ControlErrorCode = "control.image-missing"
	// A program the request needs besides a container runtime (gh, for a
	// codespace) is not on the launcher's PATH.
	ControlErrorCodeDependencyUnavailable ControlErrorCode = "control.dependency-unavailable"
	// What the request needs to reach did not answer: the knowledge base, its
	// issuer, or a codespace's forward.
	ControlErrorCodeUnreachable ControlErrorCode = "control.unreachable"
	// An instance of the name the run gives already runs on this machine for its
	// target, whichever control server or command started it. Nothing was
	// started.
	ControlErrorCodeInstanceInUse ControlErrorCode = "control.instance-in-use"
	// No run of an instance of the name the request gives is in flight on this
	// machine for its target: none was started, or its run has been answered.
	ControlErrorCodeInstanceNotFound ControlErrorCode = "control.instance-not-found"
	// The request would destroy something, and does not state that a person
	// confirmed it.
	ControlErrorCodeConfirmationRequired ControlErrorCode = "control.confirmation-required"
	// The launcher's own record of this machine (the stack record, the registry,
	// the sign-in store) cannot be read. Nothing was assumed in its place.
	ControlErrorCodeUnreadableState ControlErrorCode = "control.unreadable-state"
	// The launcher's stored session for the target is valid: there is nothing to
	// sign in to.
	ControlErrorCodeAlreadySignedIn ControlErrorCode = "control.already-signed-in"
	// The person was not signed in: the issuer refused or the code expired, the
	// gateway refused the token, or the session could not be kept. Nothing was
	// stored.
	ControlErrorCodeSignInFailed ControlErrorCode = "control.sign-in-failed"
	// The client cancelled the request before it ended.
	ControlErrorCodeCancelled ControlErrorCode = "control.cancelled"
	// The request failed for a reason no other code names. Its message says why,
	// as the command line would.
	ControlErrorCodeFailed ControlErrorCode = "control.failed"
)

// ControlRpcCode is a JSON-RPC error code the launcher's control API answers
// with (control/rpc-codes.json).
type ControlRpcCode int

const (
	// The line is not JSON, or holds more than one JSON value. Answered under a
	// null id (F2).
	ControlRpcCodeParseError ControlRpcCode = -32700
	// The message is a batch, does not state `"jsonrpc": "2.0"` and a method,
	// has a member JSON-RPC does not define, or its id is null, a fraction or
	// one in flight. Answered under a null id (F2, F3).
	ControlRpcCodeInvalidRequest ControlRpcCode = -32600
	// The API has no method of the request's name (F4).
	ControlRpcCodeMethodNotFound ControlRpcCode = -32601
	// The request's params are not what its method's schema admits, or are
	// written to a version of the API this launcher does not speak (V1, P1).
	ControlRpcCodeInvalidParams ControlRpcCode = -32602
	// The launcher would send a result or error data that does not hold to its
	// schema, or the handler panicked. Never retryable: the same request fails
	// the same way (E4).
	ControlRpcCodeInternalError ControlRpcCode = -32603
	// The operation the request ran failed. The data's code says why, and
	// whether the request is retryable (E2).
	ControlRpcCodeOperationFailed ControlRpcCode = -32000
)

// Rpc is the JSON-RPC code an answer carries the code under.
func (c ControlErrorCode) Rpc() ControlRpcCode {
	switch c {
	case ControlErrorCodeInvalidParams, ControlErrorCodeUnsupportedApiVersion:
		return ControlRpcCodeInvalidParams
	case ControlErrorCodeInvalidRequest, ControlErrorCodeInvalidService, ControlErrorCodeInvalidValue, ControlErrorCodeUnknownSetting, ControlErrorCodeUnknownWorker, ControlErrorCodeWorkerNameTaken, ControlErrorCodeTargetRequired, ControlErrorCodeTargetAmbiguous, ControlErrorCodeRootNotFound, ControlErrorCodeRootNotRegistered, ControlErrorCodeStackNotRecorded, ControlErrorCodeStackRecorded, ControlErrorCodeStartInProgress, ControlErrorCodeRuntimeUnavailable, ControlErrorCodeRuntimeNotRunning, ControlErrorCodeRuntimeNotAnswering, ControlErrorCodeRuntimeNotStartable, ControlErrorCodeImageMissing, ControlErrorCodeDependencyUnavailable, ControlErrorCodeUnreachable, ControlErrorCodeInstanceInUse, ControlErrorCodeInstanceNotFound, ControlErrorCodeConfirmationRequired, ControlErrorCodeUnreadableState, ControlErrorCodeAlreadySignedIn, ControlErrorCodeSignInFailed, ControlErrorCodeCancelled, ControlErrorCodeFailed:
		return ControlRpcCodeOperationFailed
	default:
		panic("a control code \"" + string(c) + "\" is none of ControlErrorCode's")
	}
}

// Retryable is whether the same request can succeed sent again unchanged,
// once something outside it changes: what ErrorData's retryable says of the
// code.
func (c ControlErrorCode) Retryable() bool {
	switch c {
	case ControlErrorCodeInvalidParams, ControlErrorCodeUnsupportedApiVersion, ControlErrorCodeInvalidRequest, ControlErrorCodeInvalidService, ControlErrorCodeInvalidValue, ControlErrorCodeUnknownSetting, ControlErrorCodeUnknownWorker, ControlErrorCodeWorkerNameTaken, ControlErrorCodeTargetRequired, ControlErrorCodeTargetAmbiguous, ControlErrorCodeRootNotFound, ControlErrorCodeRootNotRegistered, ControlErrorCodeRuntimeNotStartable, ControlErrorCodeInstanceInUse, ControlErrorCodeInstanceNotFound, ControlErrorCodeConfirmationRequired, ControlErrorCodeAlreadySignedIn, ControlErrorCodeCancelled:
		return false
	case ControlErrorCodeStackNotRecorded, ControlErrorCodeStackRecorded, ControlErrorCodeStartInProgress, ControlErrorCodeRuntimeUnavailable, ControlErrorCodeRuntimeNotRunning, ControlErrorCodeRuntimeNotAnswering, ControlErrorCodeImageMissing, ControlErrorCodeDependencyUnavailable, ControlErrorCodeUnreachable, ControlErrorCodeUnreadableState, ControlErrorCodeSignInFailed, ControlErrorCodeFailed:
		return true
	default:
		panic("a control code \"" + string(c) + "\" is none of ControlErrorCode's")
	}
}

// CodeVocabularies is each vocabulary of
// protocol/specs/src/errors/codes.json, by the name a schema's
// x-xynolog-codes names it by, with its codes in its order: a text a schema
// states is a code of the vocabularies it names is one of their codes.
var CodeVocabularies = map[string][]string{
	"busRequest": {
		"bus.timeout",
		"bus.rejected",
		"bus.closed",
		"bus.not-found",
		"bus.unsubscribed",
		"bus.peer-unavailable",
		"bus.not-registered",
		"bus.none-pending",
	},
	"transport": {
		"unauthorized",
		"forbidden",
		"not-found",
		"conflict",
		"bad-request",
		"unprocessable",
		"rate-limited",
		"unavailable",
		"error",
	},
	"job": {
		"job.failed",
		"job.cancelled",
	},
	"session": {
		"session.construct-failed",
		"session.auth-failed",
		"session.refresh-exhausted",
		"session.credential-refused",
		"session.keep-failed",
		"session.save-refused",
	},
	"signIn": {
		"no-issuer",
		"discovery",
		"no-pending",
		"state",
		"denied",
		"expired",
		"aborted",
		"exchange",
	},
	"kbIdentity": {
		"unreachable",
		"not-reported",
	},
	"spanRefusal": {
		"span-out-of-range",
		"exact-mismatch",
		"prefix-mismatch",
		"suffix-mismatch",
		"nothing-located",
		"exact-not-covered",
		"item-out-of-range",
	},
	"control": {
		"control.invalid-params",
		"control.unsupported-api-version",
		"control.invalid-request",
		"control.invalid-service",
		"control.invalid-value",
		"control.unknown-setting",
		"control.unknown-worker",
		"control.worker-name-taken",
		"control.target-required",
		"control.target-ambiguous",
		"control.root-not-found",
		"control.root-not-registered",
		"control.stack-not-recorded",
		"control.stack-recorded",
		"control.start-in-progress",
		"control.runtime-unavailable",
		"control.runtime-not-running",
		"control.runtime-not-answering",
		"control.runtime-not-startable",
		"control.image-missing",
		"control.dependency-unavailable",
		"control.unreachable",
		"control.instance-in-use",
		"control.instance-not-found",
		"control.confirmation-required",
		"control.unreadable-state",
		"control.already-signed-in",
		"control.sign-in-failed",
		"control.cancelled",
		"control.failed",
	},
}
