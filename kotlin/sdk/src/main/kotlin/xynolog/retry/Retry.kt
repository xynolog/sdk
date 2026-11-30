package xynolog.retry

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.future.await
import xynolog.Tables
import xynolog.errors.XynologError
import xynolog.telemetry.futureOf
import xynolog.types.HttpStatus
import xynolog.types.RetryBudget
import java.util.concurrent.CompletableFuture
import java.util.concurrent.CompletionStage
import java.util.function.Predicate
import java.util.function.Supplier
import kotlin.coroutines.CoroutineContext
import kotlin.random.Random

/**
 * What a retry rule is asked about a failure: the status its answer had, the
 * request's method, and whether the request carries an `Idempotency-Key`. A
 * status or method not stated is null.
 */
public data class RetryFacts(public val status: Int? = null, public val method: String? = null, public val keyed: Boolean)

/** Which failures one context tries again (protocol/specs/src/retry/cases.json). A 401 is in none: a refused credential is renewed, never retried. */
public class RetryRule internal constructor(
    /** The rule's name in the table. */
    public val name: String,
    private val rule: (RetryFacts) -> Boolean,
) {
    /** Whether a failure of these facts is worth another attempt. */
    public fun retryable(facts: RetryFacts): Boolean = rule(facts)

    override fun toString(): String = name
}

/**
 * A boot pass or a bus request, where the peer is usually seconds from ready:
 * the statuses that say "up, but not now". A 500 is not among them: replaying
 * it re-runs whatever broke it.
 */
public val BOOT: RetryRule = RetryRule("boot") { it.status != null && HttpStatus(it.status.toLong()) in Tables.RETRY_RULES.boot.statuses }

/**
 * An HTTP client's request: a retryable status, when a repeat cannot cause a
 * second effect. Its method cannot, or it carries an `Idempotency-Key`, whose
 * repeat the server answers as it answered the first. An unkeyed POST answered
 * 502 may already have been processed.
 */
public val TRANSPORT: RetryRule = RetryRule("transport") {
    val rule = Tables.RETRY_RULES.transport
    it.status != null && (it.keyed || it.method?.uppercase() in rule.idempotentMethods) && HttpStatus(it.status.toLong()) in rule.statuses
}

/**
 * Exchanging a refresh token at its issuer. Its answer is the verdict and its
 * absence never is: no answer, or one saying "not now", is transient; a
 * refused grant, and any fault this rule does not name, is final.
 */
public val REFRESH: RetryRule = RetryRule("refresh") {
    val rule = Tables.RETRY_RULES.refresh
    if (it.status == null) rule.noResponse else HttpStatus(it.status.toLong()) in rule.statuses || it.status >= rule.statusFrom.value
}

/** Every rule this SDK keeps, by its name in the table. */
public val RETRY_RULES: Map<String, RetryRule> = listOf(BOOT, REFRESH, TRANSPORT).associateBy { it.name }

private val wholeSeconds = Regex("[0-9]+")

/** The wait a `Retry-After` header states, when it gives whole seconds, the form the gateway sends. */
public fun retryAfterMs(header: String?): Long? {
    val stated = header?.trim() ?: return null
    return if (wholeSeconds.matches(stated)) stated.toLong() * 1000 else null
}

/** Half of `capMs`, and a share of the other half drawn from `random`: callers backing off on one schedule do not come back at one instant, and the wait never exceeds the cap. */
@JvmOverloads
public fun equalJitter(capMs: Long, random: Random = Random.Default): Long = capMs / 2 + (random.nextDouble() * (capMs / 2)).toLong()

/**
 * Run `attempt` until it succeeds, `policy`'s attempts are spent, or it fails
 * in a way `retryable` does not accept; the last failure is thrown as it was.
 * The wait before each further attempt is the policy's backoff, jittered by
 * `random`, and never less than the wait the failure itself stated (a
 * refusal's `Retry-After`). Cancelled, it gives up: no further attempt is
 * made, and a wait in progress ends.
 */
public suspend fun <T> retryWithBackoff(policy: RetryBudget, retryable: (XynologError) -> Boolean, random: Random = Random.Default, attempt: suspend () -> T): T {
    var capMs = policy.initialDelayMs
    var made = 1
    while (true) {
        try {
            return attempt()
        } catch (error: XynologError) {
            if (made >= policy.attempts || !retryable(error)) throw error
            delay(maxOf(equalJitter(capMs, random), error.retryAfterMs ?: 0))
        }
        capMs = minOf(capMs * 2, policy.maxDelayMs)
        made += 1
    }
}

/** `retryWithBackoff`, for Java, on `context`: cancelling the future gives up. */
@JvmOverloads
public fun <T> retryWithBackoffFuture(
    policy: RetryBudget,
    retryable: Predicate<XynologError>,
    attempt: Supplier<CompletionStage<T>>,
    context: CoroutineContext = Dispatchers.Default,
    random: Random = Random.Default,
): CompletableFuture<T> = CoroutineScope(context).futureOf { retryWithBackoff(policy, retryable::test, random) { attempt.get().await() } }
