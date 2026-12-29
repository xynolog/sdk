// Generated from protocol/specs/src/errors/codes.json; do not edit.
// Regenerate: make generate (codegen/lib/error_codes/kotlin.ml)

package xynolog.errors

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.types.CommandErrorCode

/** Why a delegated job's follower ended without its result: how the job ended (`job`, contract/JOBS.md § Following a job), or why a request of the follower failed (`busRequest`, `transport`). Each SDK's errors of those vocabularies carry it, as each states them. */
@Generated
@Serializable(with = DelegationFailureCodeSerializer::class)
public sealed interface DelegationFailureCode {
    /** The code as the wire and every SDK spell it. */
    public val code: String
}

/** How a `DelegationFailureCode` reads and writes: as the code's text, which is one of its vocabularies' codes. */
internal object DelegationFailureCodeSerializer : CodeTextSerializer<DelegationFailureCode>(DelegationFailureCode::class, JobErrorCode.entries + BusRequestErrorCode.entries + TransportErrorCode.entries, DelegationFailureCode::code)

/** Why a request of a client failed: a live query, a cache's load, or a read asked afresh. A request over the bus fails with a code of `busRequest`; one its transport could not carry, or one over HTTP, with a code of `transport`. Each SDK's errors of those two vocabularies carry it, as each states them. */
@Generated
@Serializable(with = RequestFailureCodeSerializer::class)
public sealed interface RequestFailureCode {
    /** The code as the wire and every SDK spell it. */
    public val code: String
}

/** How a `RequestFailureCode` reads and writes: as the code's text, which is one of its vocabularies' codes. */
internal object RequestFailureCodeSerializer : CodeTextSerializer<RequestFailureCode>(RequestFailureCode::class, BusRequestErrorCode.entries + TransportErrorCode.entries, RequestFailureCode::code)

/** Why a transport failed a request: what a server refused, or that none answered. */
@Generated
@Serializable
public enum class TransportErrorCode(
    /** The code as the wire and every SDK spell it. */
    override val code: String,
) : DelegationFailureCode,
    RequestFailureCode {
    /**
     * Authentication is required: the token is missing, expired, or refused. A refusal of `limitRefusals` refuses the token too (contract/TRANSPORT-CONTRACT.md § A refused credential), and is reported as this code with its own status.
     */
    @SerialName("unauthorized")
    Unauthorized("unauthorized"),

    /**
     * Authenticated, and lacking permission.
     */
    @SerialName("forbidden")
    Forbidden("forbidden"),

    /**
     * The resource is missing.
     */
    @SerialName("not-found")
    NotFound("not-found"),

    /**
     * A concurrent modification, a duplicate, or another conflict with current state.
     */
    @SerialName("conflict")
    Conflict("conflict"),

    /**
     * The request is malformed.
     */
    @SerialName("bad-request")
    BadRequest("bad-request"),

    /**
     * The request is well formed and cannot be carried out as it stands: an `Idempotency-Key` used for two different requests. Sent again, it is refused again.
     */
    @SerialName("unprocessable")
    Unprocessable("unprocessable"),

    /**
     * A limit refused it; the refusal's `Retry-After` says when to return.
     */
    @SerialName("rate-limited")
    RateLimited("rate-limited"),

    /**
     * The gateway is unreachable, the network failed, or the server answered 5xx.
     */
    @SerialName("unavailable")
    Unavailable("unavailable"),

    /**
     * A failure no other member names.
     */
    @SerialName("error")
    Error("error"),
}

/** Why a bus request did not resolve. */
@Generated
@Serializable
public enum class BusRequestErrorCode(
    /** The code as the wire and every SDK spell it. */
    override val code: String,
) : DelegationFailureCode,
    RequestFailureCode {
    /**
     * No reply arrived within the time the request allowed.
     */
    @SerialName("bus.timeout")
    Timeout("bus.timeout"),

    /**
     * The peer answered with a failure that states no code, or one CommandError does not list, which is read as none.
     */
    @SerialName("bus.rejected")
    Rejected("bus.rejected"),

    /**
     * The bus stopped before a reply came: its client was disposed, or its transport closed. A held job's commit fails so too, when its attempt is over or its worker stops before the record has answered.
     */
    @SerialName("bus.closed")
    Closed("bus.closed"),

    /**
     * The peer says that what it was asked for is not there: a resource, or an annotation, its knowledge base does not have, or a job the queue has no record of.
     */
    @SerialName("bus.not-found")
    NotFound("bus.not-found"),

    /**
     * THIS transport is not subscribed to the reply channel: a local misconfiguration, caught before emitting. Not to be confused with `bus.peer-unavailable`, which is the opposite end.
     */
    @SerialName("bus.unsubscribed")
    Unsubscribed("bus.unsubscribed"),

    /**
     * The service that answers this channel is not connected, or could not reach or write what it needs for an answer. Transient by nature, and therefore the one failure on this list worth retrying.
     */
    @SerialName("bus.peer-unavailable")
    PeerUnavailable("bus.peer-unavailable"),

    /**
     * The dispatcher has no such worker of this account: a `job:claim` named one that the account's registration does not have. A client that registers its workers again is given jobs again.
     */
    @SerialName("bus.not-registered")
    NotRegistered("bus.not-registered"),

    /**
     * The peer declined and nothing went wrong: a `job:claim` found no job that the worker takes. The one member a consumer parks on.
     */
    @SerialName("bus.none-pending")
    NonePending("bus.none-pending"),
}

/** Why a job its client follows ended without a result. A failure after which the job waits again is not one of these: the job goes on, and its follower is told of the setback and keeps following. */
@Generated
@Serializable
public enum class JobErrorCode(
    /** The code as the wire and every SDK spell it. */
    override val code: String,
) : DelegationFailureCode {
    /**
     * The job failed and is not tried again. The failure is the one the job states.
     */
    @SerialName("job.failed")
    Failed("job.failed"),

    /**
     * The job stopped before it was done, as somebody asked.
     */
    @SerialName("job.cancelled")
    Cancelled("job.cancelled"),
}

/** Why a session itself is unusable, or what its client keeps could not be kept or written. Per-request failures stay with their caller. */
@Generated
@Serializable
public enum class SessionErrorCode(
    /** The code as the wire and every SDK spell it. */
    public val code: String,
) {
    /**
     * A session for the knowledge base could not be built or made ready.
     */
    @SerialName("session.construct-failed")
    ConstructFailed("session.construct-failed"),

    /**
     * The stored credential could not be validated at startup, for a reason other than the gateway refusing it.
     */
    @SerialName("session.auth-failed")
    AuthFailed("session.auth-failed"),

    /**
     * The session could not be renewed: the issuer refused, or stayed unreachable until the retry budget was spent. Not a prompt to retry: retrying already happened.
     */
    @SerialName("session.refresh-exhausted")
    RefreshExhausted("session.refresh-exhausted"),

    /**
     * The gateway refused a token the issuer had just issued. The two disagree about who may sign in, and renewing again cannot change the answer: the session is over, and signing in again is what is left.
     */
    @SerialName("session.credential-refused")
    CredentialRefused("session.credential-refused"),

    /**
     * The sign-in the session holds could not be read before its client saved what it keeps, or could not record the person the gateway named, so it is not known to name the person that is kept for: the client keeps nothing more for the rest of its life. The session itself goes on, and says so once on its errors stream.
     */
    @SerialName("session.keep-failed")
    KeepFailed("session.keep-failed"),

    /**
     * The storage refused a write of what the session's client keeps. The save stays owed: the client's next change, or its closing, writes it again, and what its closing cannot write is lost. The session says so on its errors stream once for each write the storage refuses, with what the storage said, a refusal of its closing among them, before the stream ends. The session itself goes on.
     */
    @SerialName("session.save-refused")
    SaveRefused("session.save-refused"),
}

/** Why a person could not be signed in at the issuer a knowledge base trusts, or a session could not be renewed there. Over the authorization-code grant, the device grant, the refresh grant and revocation alike. */
@Generated
@Serializable
public enum class SignInErrorCode(
    /** The code as the wire and every SDK spell it. */
    public val code: String,
) {
    /**
     * The knowledge base trusts no external issuer: there is nowhere to sign in.
     */
    @SerialName("no-issuer")
    NoIssuer("no-issuer"),

    /**
     * The knowledge base did not say which issuer it trusts, or the issuer did not describe itself, or described another issuer, or offers no endpoint the grant needs.
     */
    @SerialName("discovery")
    Discovery("discovery"),

    /**
     * A sign-in response arrived and no sign-in is pending here: it was completed already, or begun somewhere else.
     */
    @SerialName("no-pending")
    NoPending("no-pending"),

    /**
     * The sign-in response does not belong to the pending sign-in.
     */
    @SerialName("state")
    State("state"),

    /**
     * The person, or the issuer, refused the sign-in.
     */
    @SerialName("denied")
    Denied("denied"),

    /**
     * The device code ran out before it was approved.
     */
    @SerialName("expired")
    Expired("expired"),

    /**
     * The sign-in was abandoned by whoever began it.
     */
    @SerialName("aborted")
    Aborted("aborted"),

    /**
     * The issuer refused a token request, a device authorization or a revocation, or answered without what was asked for.
     */
    @SerialName("exchange")
    Exchange("exchange"),
}

/** Why a knowledge base that was reached with a fresh sign-in could not be registered: it has to say who it is, and nothing stands in for its answer. */
@Generated
@Serializable
public enum class IdentityUnverifiableReason(
    /** The code as the wire and every SDK spell it. */
    public val code: String,
) {
    /**
     * The knowledge base was not reached, so it said nothing.
     */
    @SerialName("unreachable")
    Unreachable("unreachable"),

    /**
     * The knowledge base answered that it cannot say what it is.
     */
    @SerialName("not-reported")
    NotReported("not-reported"),
}

/** Why no annotation was built of a span: the span is not the text's, or, for a PDF, is nowhere on its pages, or the PDF's anchored text does not hold together. The last is also why no text was found under a rectangle. definitions/tables/annotations/builder_cases.ml holds when each is given, and definitions/tables/annotations/text_under_cases.ml when that one is given of a rectangle. */
@Generated
@Serializable
public enum class SpanRefusal(
    /** The code as the wire and every SDK spell it. */
    public val code: String,
) {
    /**
     * The span's offsets are not two whole numbers from 0, the second no less than the first, within the text.
     */
    @SerialName("span-out-of-range")
    SpanOutOfRange("span-out-of-range"),

    /**
     * The words the span states are not the text between its offsets.
     */
    @SerialName("exact-mismatch")
    ExactMismatch("exact-mismatch"),

    /**
     * The prefix the span states is not the text just before it.
     */
    @SerialName("prefix-mismatch")
    PrefixMismatch("prefix-mismatch"),

    /**
     * The suffix the span states is not the text just after it.
     */
    @SerialName("suffix-mismatch")
    SuffixMismatch("suffix-mismatch"),

    /**
     * No item of the PDF's anchored text holds any of the span, so it is nowhere on a page.
     */
    @SerialName("nothing-located")
    NothingLocated("nothing-located"),

    /**
     * The items of the PDF's anchored text that hold the span do not have its words.
     */
    @SerialName("exact-not-covered")
    ExactNotCovered("exact-not-covered"),

    /**
     * An item of the PDF's anchored text is no stretch of that text: its offsets are not two whole numbers from 0, the second no less than the first, within the text. This one is said of the anchored text and not of the span: the items are what say where the text is on a page, and on an anchored text one of whose items cannot be, no span is built and no text is found under a rectangle.
     */
    @SerialName("item-out-of-range")
    ItemOutOfRange("item-out-of-range"),
}

/** Why a request of the launcher's control API (`xynolog control`, contract/LAUNCHER-CONTROL.md) failed. The launcher sends one in each error's data, and Desktop reads it. A knowledge base never sends one. */
@Generated
@Serializable
public enum class ControlErrorCode(
    /** The code as the wire and every SDK spell it. */
    public val code: String,
) {
    /**
     * The request's params are not what its method's schema admits. The error's fields name each fault.
     */
    @SerialName("control.invalid-params")
    InvalidParams("control.invalid-params"),

    /**
     * The request is written to a version of the control API this launcher does not speak. The error's supported field names the ones it does.
     */
    @SerialName("control.unsupported-api-version")
    UnsupportedApiVersion("control.unsupported-api-version"),

    /**
     * The launcher refuses the request as the command line refuses the same options: they contradict each other, or do not apply to what they name.
     */
    @SerialName("control.invalid-request")
    InvalidRequest("control.invalid-request"),

    /**
     * The request names a service or a group the launcher has none of.
     */
    @SerialName("control.invalid-service")
    InvalidService("control.invalid-service"),

    /**
     * The launcher refuses a setting's value, as a start would refuse it. The previous value is kept.
     */
    @SerialName("control.invalid-value")
    InvalidValue("control.invalid-value"),

    /**
     * The request names a setting the launcher does not keep.
     */
    @SerialName("control.unknown-setting")
    UnknownSetting("control.unknown-setting"),

    /**
     * The request names a worker there is none of: on this machine, or, for identity.workers.revoke, among those the knowledge base lets in. Nothing was done.
     */
    @SerialName("control.unknown-worker")
    UnknownWorker("control.unknown-worker"),

    /**
     * The request would call a worker by a name another has: on this machine, in a knowledge base's documents, or at the knowledge base's issuer. Nothing was done.
     */
    @SerialName("control.worker-name-taken")
    WorkerNameTaken("control.worker-name-taken"),

    /**
     * Several stacks could be meant and the request names none of them. The error's choices name each; nothing was done.
     */
    @SerialName("control.target-required")
    TargetRequired("control.target-required"),

    /**
     * The root the request names is the basename of several registered roots. The error's choices name each by its path; nothing was done.
     */
    @SerialName("control.target-ambiguous")
    TargetAmbiguous("control.target-ambiguous"),

    /**
     * The root the request names is not a knowledge base's clone: no such directory, no knowledge base's folder in it, or a project file the launcher refuses.
     */
    @SerialName("control.root-not-found")
    RootNotFound("control.root-not-found"),

    /**
     * The root the request names is not in the registry.
     */
    @SerialName("control.root-not-registered")
    RootNotRegistered("control.root-not-registered"),

    /**
     * The request needs a stack of its target recorded on this machine, and none is.
     */
    @SerialName("control.stack-not-recorded")
    StackNotRecorded("control.stack-not-recorded"),

    /**
     * The request would change what a recorded stack depends on: stop the stack first.
     */
    @SerialName("control.stack-recorded")
    StackRecorded("control.stack-recorded"),

    /**
     * Another xynolog start of the same knowledge base holds its start lock.
     */
    @SerialName("control.start-in-progress")
    StartInProgress("control.start-in-progress"),

    /**
     * No container runtime the request can use is on the launcher's PATH.
     */
    @SerialName("control.runtime-unavailable")
    RuntimeUnavailable("control.runtime-unavailable"),

    /**
     * The container runtime the request needs is on the launcher's PATH, and refuses: its service or daemon is not running. Nothing was read or started. The message names the command that starts it, which runtime.start runs.
     */
    @SerialName("control.runtime-not-running")
    RuntimeNotRunning("control.runtime-not-running"),

    /**
     * The container runtime the request needs did not answer within the launcher's bound. Nothing was read or started.
     */
    @SerialName("control.runtime-not-answering")
    RuntimeNotAnswering("control.runtime-not-answering"),

    /**
     * The launcher cannot start the runtime runtime.start names: another vendor's docker, or a daemon the system's service manager runs. Its message says how to start it.
     */
    @SerialName("control.runtime-not-startable")
    RuntimeNotStartable("control.runtime-not-startable"),

    /**
     * An image the stack's documents name as built on this machine is not here. Nothing was read or started. The message names each image missing and how to build it.
     */
    @SerialName("control.image-missing")
    ImageMissing("control.image-missing"),

    /**
     * A program the request needs besides a container runtime (gh, for a codespace) is not on the launcher's PATH.
     */
    @SerialName("control.dependency-unavailable")
    DependencyUnavailable("control.dependency-unavailable"),

    /**
     * What the request needs to reach did not answer: the knowledge base, its issuer, or a codespace's forward.
     */
    @SerialName("control.unreachable")
    Unreachable("control.unreachable"),

    /**
     * An instance of the name the run gives already runs on this machine for its target, whichever control server or command started it. Nothing was started.
     */
    @SerialName("control.instance-in-use")
    InstanceInUse("control.instance-in-use"),

    /**
     * No run of an instance of the name the request gives is in flight on this machine for its target: none was started, or its run has been answered.
     */
    @SerialName("control.instance-not-found")
    InstanceNotFound("control.instance-not-found"),

    /**
     * The request would destroy something, and does not state that a person confirmed it.
     */
    @SerialName("control.confirmation-required")
    ConfirmationRequired("control.confirmation-required"),

    /**
     * The launcher's own record of this machine (the stack record, the registry, the sign-in store) cannot be read. Nothing was assumed in its place.
     */
    @SerialName("control.unreadable-state")
    UnreadableState("control.unreadable-state"),

    /**
     * The launcher's stored session for the target is valid: there is nothing to sign in to.
     */
    @SerialName("control.already-signed-in")
    AlreadySignedIn("control.already-signed-in"),

    /**
     * The person was not signed in: the issuer refused or the code expired, the gateway refused the token, or the session could not be kept. Nothing was stored.
     */
    @SerialName("control.sign-in-failed")
    SignInFailed("control.sign-in-failed"),

    /**
     * The client cancelled the request before it ended.
     */
    @SerialName("control.cancelled")
    Cancelled("control.cancelled"),

    /**
     * The request failed for a reason no other code names. Its message says why, as the command line would.
     */
    @SerialName("control.failed")
    Failed("control.failed"),
}

/** The code a refusal of `status` fails with. */
internal fun transportErrorCodeFor(status: Int): TransportErrorCode = when {
    status == 401 -> TransportErrorCode.Unauthorized
    status == 403 -> TransportErrorCode.Forbidden
    status == 404 -> TransportErrorCode.NotFound
    status == 409 -> TransportErrorCode.Conflict
    status == 400 -> TransportErrorCode.BadRequest
    status == 422 -> TransportErrorCode.Unprocessable
    status == 429 -> TransportErrorCode.RateLimited
    status >= 500 -> TransportErrorCode.Unavailable
    else -> TransportErrorCode.Error
}

/** The client code each of CommandError's codes, a failure's own code, becomes. */
internal fun busRequestCodeOf(code: CommandErrorCode): BusRequestErrorCode = when (code) {
    CommandErrorCode.PeerUnavailable -> BusRequestErrorCode.PeerUnavailable
    CommandErrorCode.NotFound -> BusRequestErrorCode.NotFound
    CommandErrorCode.NotRegistered -> BusRequestErrorCode.NotRegistered
    CommandErrorCode.NonePending -> BusRequestErrorCode.NonePending
}

/** The client code of a failure that states no code: one whose code the required table does not recognize is read as stating none. */
internal val UNRECOGNIZED_FAILURE: BusRequestErrorCode = BusRequestErrorCode.Rejected

/** A gateway refusal of a limit that is a transport code too: its status, its `LimitRefusal` code, and the transport code it is. */
@Generated
public data class LimitRefusalTransportCode(
    public val status: Int,
    public val code: String,
    public val transport: TransportErrorCode,
)

/** Each gateway refusal of a limit that is a transport code too. */
public val LIMIT_REFUSAL_TRANSPORT_CODES: List<LimitRefusalTransportCode> = listOf(LimitRefusalTransportCode(429, "refusal-rate", TransportErrorCode.Unauthorized))

/** The line is not JSON, or holds more than one JSON value. Answered under a null id (F2). */
public val CONTROL_RPC_PARSE_ERROR: Int = -32700

/** The message is a batch, does not state `"jsonrpc": "2.0"` and a method, has a member JSON-RPC does not define, or its id is null, a fraction or one in flight. Answered under a null id (F2, F3). */
public val CONTROL_RPC_INVALID_REQUEST: Int = -32600

/** The API has no method of the request's name (F4). */
public val CONTROL_RPC_METHOD_NOT_FOUND: Int = -32601

/** The request's params are not what its method's schema admits, or are written to a version of the API this launcher does not speak (V1, P1). */
public val CONTROL_RPC_INVALID_PARAMS: Int = -32602

/** The launcher would send a result or error data that does not hold to its schema, or the handler panicked. Never retryable: the same request fails the same way (E4). */
public val CONTROL_RPC_INTERNAL_ERROR: Int = -32603

/** The operation the request ran failed. The data's code says why, and whether the request is retryable (E2). */
public val CONTROL_RPC_OPERATION_FAILED: Int = -32000

/** The JSON-RPC code of control/rpc-codes.json an answer carries `code` under. */
public fun controlRpcCodeOf(code: ControlErrorCode): Int = when (code) {
    ControlErrorCode.InvalidParams, ControlErrorCode.UnsupportedApiVersion -> CONTROL_RPC_INVALID_PARAMS
    ControlErrorCode.InvalidRequest, ControlErrorCode.InvalidService, ControlErrorCode.InvalidValue, ControlErrorCode.UnknownSetting, ControlErrorCode.UnknownWorker, ControlErrorCode.WorkerNameTaken, ControlErrorCode.TargetRequired, ControlErrorCode.TargetAmbiguous, ControlErrorCode.RootNotFound, ControlErrorCode.RootNotRegistered, ControlErrorCode.StackNotRecorded, ControlErrorCode.StackRecorded, ControlErrorCode.StartInProgress, ControlErrorCode.RuntimeUnavailable, ControlErrorCode.RuntimeNotRunning, ControlErrorCode.RuntimeNotAnswering, ControlErrorCode.RuntimeNotStartable, ControlErrorCode.ImageMissing, ControlErrorCode.DependencyUnavailable, ControlErrorCode.Unreachable, ControlErrorCode.InstanceInUse, ControlErrorCode.InstanceNotFound, ControlErrorCode.ConfirmationRequired, ControlErrorCode.UnreadableState, ControlErrorCode.AlreadySignedIn, ControlErrorCode.SignInFailed, ControlErrorCode.Cancelled, ControlErrorCode.Failed -> CONTROL_RPC_OPERATION_FAILED
}

/** Whether the same request can succeed sent again unchanged, once something outside it changes: what `ErrorData.retryable` says of `code`. */
public fun controlCodeRetryable(code: ControlErrorCode): Boolean = when (code) {
    ControlErrorCode.InvalidParams, ControlErrorCode.UnsupportedApiVersion, ControlErrorCode.InvalidRequest, ControlErrorCode.InvalidService, ControlErrorCode.InvalidValue, ControlErrorCode.UnknownSetting, ControlErrorCode.UnknownWorker, ControlErrorCode.WorkerNameTaken, ControlErrorCode.TargetRequired, ControlErrorCode.TargetAmbiguous, ControlErrorCode.RootNotFound, ControlErrorCode.RootNotRegistered, ControlErrorCode.RuntimeNotStartable, ControlErrorCode.InstanceInUse, ControlErrorCode.InstanceNotFound, ControlErrorCode.ConfirmationRequired, ControlErrorCode.AlreadySignedIn, ControlErrorCode.Cancelled -> false
    ControlErrorCode.StackNotRecorded, ControlErrorCode.StackRecorded, ControlErrorCode.StartInProgress, ControlErrorCode.RuntimeUnavailable, ControlErrorCode.RuntimeNotRunning, ControlErrorCode.RuntimeNotAnswering, ControlErrorCode.ImageMissing, ControlErrorCode.DependencyUnavailable, ControlErrorCode.Unreachable, ControlErrorCode.UnreadableState, ControlErrorCode.SignInFailed, ControlErrorCode.Failed -> true
}

/** Each vocabulary of protocol/specs/src/errors/codes.json, by the name a schema's x-xynolog-codes names it by, with its codes in its order: a text a schema states is a code of the vocabularies it names is one of their codes. */
public val CODE_VOCABULARIES: Map<String, List<String>> =
    mapOf("busRequest" to listOf("bus.timeout", "bus.rejected", "bus.closed", "bus.not-found", "bus.unsubscribed", "bus.peer-unavailable", "bus.not-registered", "bus.none-pending"), "transport" to listOf("unauthorized", "forbidden", "not-found", "conflict", "bad-request", "unprocessable", "rate-limited", "unavailable", "error"), "job" to listOf("job.failed", "job.cancelled"), "session" to listOf("session.construct-failed", "session.auth-failed", "session.refresh-exhausted", "session.credential-refused", "session.keep-failed", "session.save-refused"), "signIn" to listOf("no-issuer", "discovery", "no-pending", "state", "denied", "expired", "aborted", "exchange"), "kbIdentity" to listOf("unreachable", "not-reported"), "spanRefusal" to listOf("span-out-of-range", "exact-mismatch", "prefix-mismatch", "suffix-mismatch", "nothing-located", "exact-not-covered", "item-out-of-range"), "control" to listOf("control.invalid-params", "control.unsupported-api-version", "control.invalid-request", "control.invalid-service", "control.invalid-value", "control.unknown-setting", "control.unknown-worker", "control.worker-name-taken", "control.target-required", "control.target-ambiguous", "control.root-not-found", "control.root-not-registered", "control.stack-not-recorded", "control.stack-recorded", "control.start-in-progress", "control.runtime-unavailable", "control.runtime-not-running", "control.runtime-not-answering", "control.runtime-not-startable", "control.image-missing", "control.dependency-unavailable", "control.unreachable", "control.instance-in-use", "control.instance-not-found", "control.confirmation-required", "control.unreadable-state", "control.already-signed-in", "control.sign-in-failed", "control.cancelled", "control.failed"))
