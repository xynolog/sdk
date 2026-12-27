// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class StewardWordsPeopleItem(
    @EncodeDefault
    public val word: StewardWordsPeopleItemWord = StewardWordsPeopleItemWord.Creator,
    /** What each of its variables stands for, in order. */
    public val of: kotlin.collections.List<StewardWordsPeopleItemOfItem>,
    /** What it says, of the variables `r`, a resource, and `c`, a content. */
    public val means: String,
) {
    /** How Java makes a `StewardWordsPeopleItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val of: kotlin.collections.List<StewardWordsPeopleItemOfItem>,
        private val means: String,
    ) {
        public fun build(): StewardWordsPeopleItem = StewardWordsPeopleItem(of = of, means = means)
    }

    public companion object {
        /** A builder of a `StewardWordsPeopleItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(of: kotlin.collections.List<StewardWordsPeopleItemOfItem>, means: String): Builder = Builder(of, means)
    }
}
