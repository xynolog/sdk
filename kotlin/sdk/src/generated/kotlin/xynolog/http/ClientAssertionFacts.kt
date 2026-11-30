// Generated from protocol/specs/src/session/client-assertion-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/client_assertion.ml)

package xynolog.http

/**
 * The grant's client_assertion_type for an assertion that is a JWT.
 */
internal const val JWT_BEARER: String = "urn:ietf:params:oauth:client-assertion-type:jwt-bearer"

/**
 * How long after it is made an assertion is good for, in seconds.
 */
internal const val ASSERTION_LIFETIME_SECONDS: Long = 60
