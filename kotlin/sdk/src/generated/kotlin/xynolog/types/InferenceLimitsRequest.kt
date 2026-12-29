// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** Request for the inference limits of the engines the librarian holds a client for, on gather:limits-requested and match:limits-requested. Whoever runs a worker says the limits of its engine as it registers it (JobWorker). */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data object InferenceLimitsRequest
