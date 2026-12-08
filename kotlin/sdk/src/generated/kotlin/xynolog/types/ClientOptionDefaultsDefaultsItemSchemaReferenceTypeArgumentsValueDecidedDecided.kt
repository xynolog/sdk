// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a value decides: the schema a table names for it. */
@Generated
@Serializable
public data class ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided(
    /** What decides it. */
    public val by: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy,
    /** The table that names the schema: `takes`, the member's own, by each of the enum's values in its order; `channels`, what definitions/tables/bus/registry.ml states a channel carries; `request` and `result`, what it states an operation's request or its result carries. */
    public val `in`: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn,
) {
    /** How Java makes a `ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val by: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy,
        private val `in`: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn,
    ) {
        public fun build(): ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided = ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided(by = by, `in` = `in`)
    }

    public companion object {
        /** A builder of a `ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(by: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy, `in`: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn): Builder = Builder(by, `in`)
    }
}
