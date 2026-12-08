// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonPrimitive
import xynolog.Generated

/** Its answers are kept across a client's lives. */
@Generated
@Serializable(with = ClientRefreshQueriesItemReadsPersisted.Serializer::class)
public data object ClientRefreshQueriesItemReadsPersisted {
    internal object Serializer : ConstantSerializer<ClientRefreshQueriesItemReadsPersisted>(ClientRefreshQueriesItemReadsPersisted, JsonPrimitive(true))
}
