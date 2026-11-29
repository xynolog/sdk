// Generated from protocol/specs/src/retry/rules.json; do not edit.
// Regenerate: make generate (codegen/lib/retry_rules/kotlin.ml)

package xynolog.retry

import xynolog.Generated

/**
 * The boot rule of retry/rules.json.
 */
@Generated
public val BOOT: RetryRule = RetryRule(name = "boot", statuses = setOf(429, 503, 504), statusFrom = null, idempotentMethods = null, noResponse = false)

/**
 * The job rule of retry/rules.json.
 */
@Generated
public val JOB: RetryRule = RetryRule(name = "job", statuses = setOf(408, 429), statusFrom = 500, idempotentMethods = null, noResponse = false)

/**
 * The transport rule of retry/rules.json.
 */
@Generated
public val TRANSPORT: RetryRule = RetryRule(name = "transport", statuses = setOf(408, 413, 429, 500, 502, 503, 504), statusFrom = null, idempotentMethods = setOf("GET", "HEAD", "PUT", "DELETE", "OPTIONS", "TRACE"), noResponse = false)

/**
 * The refresh rule of retry/rules.json.
 */
@Generated
public val REFRESH: RetryRule = RetryRule(name = "refresh", statuses = setOf(408, 429), statusFrom = 500, idempotentMethods = null, noResponse = true)

/**
 * Every rule of retry/rules.json, by its name.
 */
@Generated
public val RETRY_RULES: Map<String, RetryRule> = mapOf("boot" to BOOT, "job" to JOB, "transport" to TRANSPORT, "refresh" to REFRESH)
