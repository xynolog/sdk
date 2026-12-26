// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/retry/rules.ml: what each of the five retry rules retries, as sets. definitions/tables/retry/cases.ml's rows are examples of them. */
@Generated
@Serializable
public data class RetryRules(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** A boot pass or a bus request, asked about a response's status. */
    public val boot: RetryRulesBoot,
    /** A job's retry budget, asked about a response's status. */
    public val job: RetryRulesJob,
    /** An HTTP client's request, asked about a response's status, the request's method, and whether it carries an `Idempotency-Key`. It is retried at one of `statuses` when it carries a key or its method is one of `idempotentMethods`, and at no other status. */
    public val transport: RetryRulesTransport,
    /** Exchanging a refresh token at its issuer, asked about the issuer's answer. */
    public val refresh: RetryRulesRefresh,
    /** A request its sender sends again itself, asked about the code it failed with: a job's follower's ask for the job's status (`job:status-requested`, contract/JOBS.md § Following a job), and a held job's commit (`mark:commit`, contract/WORKER-CONTRACT.md § Committing annotations). */
    public val follow: RetryRulesFollow,
) {
    /** How Java makes a `RetryRules`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val boot: RetryRulesBoot,
        private val job: RetryRulesJob,
        private val transport: RetryRulesTransport,
        private val refresh: RetryRulesRefresh,
        private val follow: RetryRulesFollow,
    ) {
        public fun build(): RetryRules = RetryRules(comment = comment, boot = boot, job = job, transport = transport, refresh = refresh, follow = follow)
    }

    public companion object {
        /** A builder of a `RetryRules` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, boot: RetryRulesBoot, job: RetryRulesJob, transport: RetryRulesTransport, refresh: RetryRulesRefresh, follow: RetryRulesFollow): Builder = Builder(comment, boot, job, transport, refresh, follow)
    }
}
