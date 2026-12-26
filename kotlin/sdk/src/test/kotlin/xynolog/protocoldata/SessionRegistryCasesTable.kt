// Generated from the model of specs/src/session/registry-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `cases_item` of the model of SessionRegistryCases. */
@Generated
@Serializable
public data class SessionRegistryCasesCasesItem(
    public val why: String,
    public val one: JsonElement,
    public val other: JsonElement,
    public val samePlace: Boolean,
)

/** `open_resource_order_item` of the model of SessionRegistryCases. */
@Generated
@Serializable
public data class SessionRegistryCasesOpenResourceOrderItem(
    public val why: String,
    public val open: List<JsonElement>,
    public val shown: List<String>,
)

/** `activations_item` of the model of SessionRegistryCases. */
@Generated
@Serializable
public data class SessionRegistryCasesActivationsItem(
    public val why: String,
    public val registered: List<String>,
    public val active: String?,
    public val activates: String,
    public val refused: Boolean,
    public val activeAfter: String?,
)

/** `by` of the model of SessionRegistryCases. */
@Generated
@Serializable
public enum class SessionRegistryCasesBy(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("signOut")
    SignOut("signOut"),

    @SerialName("removal")
    Removal("removal"),
}

/** `forgets_item` of the model of SessionRegistryCases. */
@Generated
@Serializable
public data class SessionRegistryCasesForgetsItem(
    public val why: String,
    public val by: SessionRegistryCasesBy,
    public val registered: List<String>,
    public val stored: List<String>,
    public val active: String?,
    public val forgets: String,
    public val refused: Boolean,
    public val registeredAfter: List<String>,
    public val storedAfter: List<String>,
    public val activeAfter: String?,
)

/** `written_elsewhere_item` of the model of SessionRegistryCases. */
@Generated
@Serializable
public data class SessionRegistryCasesWrittenElsewhereItem(
    public val why: String,
    public val registered: List<String>,
    public val stored: List<String>,
    public val active: String?,
    public val registeredThen: List<String>,
    public val storedThen: List<String>,
    public val activeThen: String?,
    public val rewritten: List<String>,
    public val registeredAfter: List<String>,
    public val activeAfter: String?,
    public val sessionAfter: Boolean,
)

/** `open_written_elsewhere_item` of the model of SessionRegistryCases. */
@Generated
@Serializable
public data class SessionRegistryCasesOpenWrittenElsewhereItem(
    public val why: String,
    public val open: List<JsonElement>,
    public val written: String?,
    public val shown: List<String>,
)

/** `viewed_written_elsewhere_item` of the model of SessionRegistryCases. */
@Generated
@Serializable
public data class SessionRegistryCasesViewedWrittenElsewhereItem(
    public val why: String,
    public val viewed: String?,
    public val written: String?,
    public val viewedAfter: String?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SessionRegistryCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<SessionRegistryCasesCasesItem>,
    public val openResourceOrder: List<SessionRegistryCasesOpenResourceOrderItem>,
    public val activations: List<SessionRegistryCasesActivationsItem>,
    public val forgets: List<SessionRegistryCasesForgetsItem>,
    public val writtenElsewhere: List<SessionRegistryCasesWrittenElsewhereItem>,
    public val openWrittenElsewhere: List<SessionRegistryCasesOpenWrittenElsewhereItem>,
    public val viewedWrittenElsewhere: List<SessionRegistryCasesViewedWrittenElsewhereItem>,
)
