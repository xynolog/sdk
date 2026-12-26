// Code generated from protocol/specs/src/client/timing.json; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/timing/go.ml)
// The TypeScript, Python and Rust constants are generated from the same table.

package timing

import (
	"time"

	"github.com/xynolog/sdk/go/api"
)

// EmitTimeout is emitTimeoutMs: The deadline on one POST /bus/emit. The
// gateway accepts an emit promptly; one still unanswered here means the
// gateway is unresponsive, and the emit is rejected rather than awaited
// forever. Without it a worker's emit to a wedged gateway hangs its loop.
const EmitTimeout = 30000 * time.Millisecond

// RequestRetryPause is requestRetryPauseMs: The wait before an HTTP request
// that is neither the stream nor an emit is made a second time. It is made
// again when the gateway answered it with a status that promises recovery, or
// did not answer at all, and a repeat cannot cause a second effect: its
// method cannot, or it carries an `Idempotency-Key`, as an upload does
// (`transport` in definitions/tables/retry/rules.ml); once, after this wait,
// or after a refusal's `Retry-After` when that is longer. A request whose
// credential was refused is renewed and sent again at once, without this
// wait, and one unanswered at its deadline (`httpRequestTimeoutMs`) is not
// made again. The naming request of an agent's sign-in is made once, and is
// not made again (contract/TRANSPORT-HTTP.md § An agent's sign-in).
const RequestRetryPause = 300 * time.Millisecond

// MaxReconnect is maxReconnectMs: The ceiling of the reconnect backoff: a
// long outage settles at about one attempt a minute instead of growing
// without bound.
const MaxReconnect = 60000 * time.Millisecond

// DegradedThreshold is degradedThresholdMs: How long a stream may be
// reconnecting before its state becomes degraded.
const DegradedThreshold = 3000 * time.Millisecond

// ReconnectDebounce is reconnectDebounceMs: How long additions to the
// subscription are gathered before the stream is reopened with them. Short,
// because a new scope needs to be live now.
const ReconnectDebounce = 100 * time.Millisecond

// RefreshRetry is refreshRetry: The retry budget of one token renewal: long
// enough to ride out a gateway restart or a rolling deploy, short enough that
// a user with no connectivity is told within seconds rather than a minute.
var RefreshRetry = api.RetryBudget{Attempts: 4, InitialDelayMs: 500, MaxDelayMs: 4000}

// RefreshBeforeExp is refreshBeforeExpMs: The LARGEST margin before expiry at
// which a token is proactively renewed. A ceiling, not the margin: the margin
// is half the token's own lifetime, capped here. A fixed margin can equal the
// lifetime an issuer mints (Keycloak's default is five minutes), which makes
// every renewal already due: an idle signed-in page then sends over a hundred
// token requests a second.
const RefreshBeforeExp = 300000 * time.Millisecond

// MinRefreshDelay is minRefreshDelayMs: The shortest the proactive renewal
// ever waits. A timer due now that reschedules itself on arrival is a closed
// loop; a floor makes that impossible, so even an issuer minting expired
// tokens gets one attempt per interval. Waiting is cheap here: a 401 still
// drives a renewal.
const MinRefreshDelay = 10000 * time.Millisecond

// DevicePoll is devicePollMs: How long a sign-in by the device grant (RFC
// 8628) waits before each time it asks the token endpoint whether the person
// has approved the code, when the issuer's answer states no `interval`. RFC
// 8628 §3.2 names five seconds: an issuer that wants a client to ask less
// often says so.
const DevicePoll = 5000 * time.Millisecond

// DeviceSlowDown is deviceSlowDownMs: How much longer a sign-in by the device
// grant waits between its asks, for that ask and every one after it, each
// time the issuer answers `slow_down`. RFC 8628 §3.5 names five seconds, so
// an issuer that says it again is given more time again.
const DeviceSlowDown = 5000 * time.Millisecond

// DevicePollFloor is devicePollFloorMs: The shortest a sign-in by the device
// grant ever waits between its asks of the token endpoint, whatever
// `interval` the issuer states. An issuer that states zero, or a fraction of
// a second, would otherwise be asked again at once for as long as the code
// lives; a floor makes that impossible, as `minRefreshDelayMs` does for
// renewals. RFC 8628 sets no lower bound, and a second is not long enough for
// a person who has approved the code to notice.
const DevicePollFloor = 1000 * time.Millisecond

// SaveDebounce is saveDebounceMs: How long a cache that keeps its values
// waits, after they last changed, before it saves them (CACHE-SEMANTICS B17):
// a burst of changes is one save. Disposing the cache makes a save it owes at
// once.
const SaveDebounce = 50 * time.Millisecond

// MaxStoredBytesCount is maxStoredBytesCount: The largest document, in bytes,
// a cache keeps of its values (CACHE-SEMANTICS B17). One larger loses the
// entries that have gone longest without a new value until it fits: what an
// origin may keep is a few megabytes, and the cache shares it with everything
// else the origin keeps.
const MaxStoredBytesCount = 2097152

// ErrorsKeptForFirstReaderCount is errorsKeptForFirstReaderCount: How many of
// what a stream says it keeps for its first reader while none has come: a
// session's errors, its own and its transport's failures, a transport's
// failures, a registry's own errors, and a worker's claim refusals and
// stalls. One more drops the oldest kept, so the first reader hears the
// latest this many, in the order they were said. A registry reads a session
// as soon as it is handed back, so it hears everything the opening said,
// which is a handful; the bound is for a stream nobody reads, which would
// otherwise keep everything it says until it ends.
const ErrorsKeptForFirstReaderCount = 100

// JobPoll is jobPollMs: How often a job's `pollUntilComplete` asks for its
// status (`job:status-requested`) until the status is an end, when its caller
// names no interval of its own.
const JobPoll = 1000 * time.Millisecond

// JobPollTimeout is jobPollTimeoutMs: How long a job's `pollUntilComplete`
// goes on asking for its status before it fails as timed out, when its caller
// names no limit of its own: from its first ask, its asks and the waits
// between them included.
const JobPollTimeout = 60000 * time.Millisecond

// GenerationStallFloor is generationStallFloorMs: The shortest a client
// waits, with a generation it follows saying nothing, before it asks for the
// job to be cancelled and gives up on it. A floor, so a job that never says
// anything at all is caught whatever its size.
const GenerationStallFloor = 120000 * time.Millisecond

// GenerationStallPerToken is generationStallPerTokenMs: How long a followed
// generation may be silent for each token it was asked for. A generation says
// nothing while its model writes, so the wait grows with the length of what
// was asked: four thousand tokens allow five minutes. The floor applies below
// it.
const GenerationStallPerToken = 75 * time.Millisecond

// GenerationStallAssumedTokensCount is generationStallAssumedTokensCount: The
// length assumed of a generation whose request states no `maxTokens`: the
// worker's own ceiling for one. At this length the floor decides the wait.
const GenerationStallAssumedTokensCount = 500

// DelegateSilence is delegateSilenceMs: How long a delegated job a client's
// state is following may say nothing before that state says the job has gone
// quiet (`mark:delegate-timeout`). Not a deadline on the job: the job goes
// on, the state keeps following it, and a completion that arrives later still
// ends it. Above `inferenceHeartbeatMs`, so reaching it means silence and not
// a long call.
const DelegateSilence = 180000 * time.Millisecond

// JobClaimTimeout is jobClaimTimeoutMs: How long a party that takes jobs
// waits for the answer to one claim (`job:claim`), from the call and its emit
// included, as `busRequestTimeoutMs` is for any request. A claim is answered
// at once, with a job or with nothing pending; one still unanswered here is
// given up and reported as a refusal, and the party asks again at its next
// idle moment.
const JobClaimTimeout = 10000 * time.Millisecond

// HeldJobStall is heldJobStallMs: How long a held job may show no activity
// (its claim, a progress report, its settle) before whoever holds it calls it
// stalled. Not a limit on how long a job runs: one that keeps reporting is
// never stalled. The dispatcher's own sweep of running jobs is the backstop
// for a holder too wedged to notice.
const HeldJobStall = 900000 * time.Millisecond

// HeldJobStallCheck is heldJobStallCheckMs: How often a party that holds a
// job looks at how long it has shown no activity.
const HeldJobStallCheck = 60000 * time.Millisecond

// MarkCommitTimeout is markCommitTimeoutMs: How long a worker waits for the
// record to acknowledge a commit of annotations (`mark:commit`) before it
// sends the batch again (WORKER-CONTRACT.md A5). The wait is from the
// request's call, its emit included, as `busRequestTimeoutMs` is for any
// request. A commit has twice this in all, from its call: two waits, when
// nothing answers. Generous beside an append, since a batch is a unit's
// annotations and the record may be catching up, and finite, since a wait on
// an acknowledgement that never comes would hold the job forever.
const MarkCommitTimeout = 60000 * time.Millisecond

// MarkCommitAgain is markCommitAgainMs: How long a worker waits before it
// sends a batch of annotations again, after a sending that failed otherwise
// than by `bus.timeout` and that another follows (WORKER-CONTRACT.md A5):
// nobody who records annotations was connected, the gateway could not be
// reached or said not now, or the reply could not be read. It is counted from
// that failure. An Archivist that is started again is back in seconds, and
// asking it more often would say nothing sooner. After a `bus.timeout`
// nothing more is waited.
const MarkCommitAgain = 5000 * time.Millisecond

// GeneratedTextAsksCount is generatedTextAsksCount: How many times a worker
// asks for the anchored text of a PDF it has just yielded (`GET
// /resources/{id}/anchored-text`) before it gives up on anchoring that PDF's
// citations. The text is the Smelter's to derive and is not there the moment
// the resource is. Each ask is answered at once when the text is stored, and
// otherwise waits at the Archivist for the Smelter to say it has settled the
// content (`smelt:settled`) before it is answered that the text is not there
// yet. So the count bounds the whole wait, and a worker that reaches it
// completes the job with the resource and without the citations.
const GeneratedTextAsksCount = 8

// PdfCompileTimeout is pdfCompileTimeoutMs: How long a worker lets one run of
// the `typst` program go on: a compile of the source its model wrote for a
// PDF, and the asking where that source's marks landed. One still running
// here is ended, and the source is as one the compiler refused
// (WORKER-SERVICE.md Y19). Typst is a language with loops, and a model can
// write one that runs for days. A source of 64000 tokens of prose compiles in
// under a fifth of a second, so one that reaches this is at fault, and is not
// only long.
const PdfCompileTimeout = 30000 * time.Millisecond

// InferenceTimeout is inferenceTimeoutMs: How long a worker gives one
// generation, from its request to the whole of its answer, with every asking
// again of it and the waits between them (WORKER-SERVICE.md F9). One not
// answered by then is ended. Without it a request its provider never answers
// holds its engine for good, since an engine that holds a job claims no
// other. A slow model on a long prompt writes for minutes, and not for tens
// of them: a detection asks for no more than is written in half of this
// (definitions/tables/worker/chunk_plan_cases.ml).
const InferenceTimeout = 600000 * time.Millisecond

// InferenceHeartbeat is inferenceHeartbeatMs: How often a worker says again
// where a job stands (`job:report-progress`) while a detection awaits a
// generation (WORKER-SERVICE.md F9), and while a commit of a job's
// annotations awaits the record's answer (F16). A text that is one piece
// crosses no boundary between pieces, so a job on it would otherwise say
// nothing from its first asking to its last, and whoever follows it would
// take minutes of silence for a job that died (`delegateSilenceMs`,
// `heldJobStallMs`).
const InferenceHeartbeat = 15000 * time.Millisecond

// AnchoredTextReask is anchoredTextReaskMs: How long a viewer waits before it
// asks again for a resource's anchored text (`GET
// /resources/{id}/anchored-text`), after an answer that the text is not there
// yet or an ask that got no answer. The Archivist holds an ask while the
// Smelter reads the content and answers as soon as it has, so this wait is
// only for the answers that come at once: a text that is not there and is not
// being read, and a failure. A viewer does not annotate a resource until it
// holds the resource's text.
const AnchoredTextReask = 5000 * time.Millisecond

// HoverDelay is hoverDelayMs: How long a pointer rests on an annotation
// before the viewer says it is hovered. Shorter, and a pointer crossing the
// page hovers everything on its way.
const HoverDelay = 150 * time.Millisecond

// SearchDebounce is searchDebounceMs: How long a search waits after its query
// last changed before it asks. A query still being typed is not asked for
// letter by letter.
const SearchDebounce = 250 * time.Millisecond

// DiscoveryInterval is discoveryIntervalMs: How often a launcher's discovery
// document is read again, unless a caller says otherwise. A launcher rewrites
// it on every change to its stack, so a list of the knowledge bases it
// manages is a few seconds behind at worst, and the document is not read
// without pause.
const DiscoveryInterval = 5000 * time.Millisecond

// ChecksAtOnceCount is checksAtOnceCount: How many of the resources open in a
// knowledge base a registry checks against it at once when its session comes
// up. A connection that has just opened is not handed every check together.
const ChecksAtOnceCount = 4

// InferenceLimitsTimeout is inferenceLimitsTimeoutMs: How long a service
// asked for its engines' limits waits for what a provider says of one
// (WORKER-SERVICE.md M4, LIBRARIAN.md § Limits). An engine not heard of by
// then is left out of the answer, so that one provider that is slow or gone
// does not keep back what the others said. Whoever asks is choosing a model,
// and is told of the rest at once.
const InferenceLimitsTimeout = 1500 * time.Millisecond

// InferenceSchemaTimeout is inferenceSchemaTimeoutMs: How long a Librarian
// that starts waits to learn whether each of its actors' models holds a reply
// to a schema (LIBRARIAN.md § Boot). A provider not heard of by then does not
// keep it from starting: it logs that it does not know, and starts.
const InferenceSchemaTimeout = 1500 * time.Millisecond
