// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A knowledge base's DID: `did:web:` and its domain. No API states one as such, so it is no component. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class KbDid(
    public val value: String,
)
