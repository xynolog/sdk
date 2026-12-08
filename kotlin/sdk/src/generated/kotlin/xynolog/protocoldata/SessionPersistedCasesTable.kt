// Generated from the model of specs/src/session/persisted-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `people_value` of the model of SessionPersistedCases. */
@Generated
@Serializable
public data class SessionPersistedCasesPeopleValue(
    public val did: String,
    public val personKey: String,
)

/** `keys_item` of the model of SessionPersistedCases. */
@Generated
@Serializable
public data class SessionPersistedCasesKeysItem(
    public val why: String,
    public val kbId: String,
    public val did: String,
    public val personKey: String,
    public val lastEventIdKey: String,
    public val cacheKeys: Map<String, String>,
)

/** `by` of the model of SessionPersistedCases. */
@Generated
@Serializable
public enum class SessionPersistedCasesBy(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("signOut")
    SignOut("signOut"),

    @SerialName("removal")
    Removal("removal"),

    @SerialName("signIn")
    SignIn("signIn"),

    @SerialName("expiry")
    Expiry("expiry"),

    @SerialName("refusal")
    Refusal("refusal"),
}

/** `stored` of the model of SessionPersistedCases. */
@Generated
@Serializable
public enum class SessionPersistedCasesStored(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("expired")
    Expired("expired"),

    @SerialName("unexpired")
    Unexpired("unexpired"),
}

/** `signed_in` of the model of SessionPersistedCases. */
@Generated
@Serializable
public enum class SessionPersistedCasesSignedIn(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("named")
    Named("named"),

    @SerialName("unnamed")
    Unnamed("unnamed"),

    @SerialName("none")
    None("none"),
}

/** `removes` of the model of SessionPersistedCases. */
@Generated
@Serializable
public enum class SessionPersistedCasesRemoves(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("person")
    Person("person"),

    @SerialName("nothing")
    Nothing("nothing"),
}

/** `forget_item` of the model of SessionPersistedCases. */
@Generated
@Serializable
public data class SessionPersistedCasesForgetItem(
    public val why: String,
    public val by: SessionPersistedCasesBy,
    public val stored: SessionPersistedCasesStored? = null,
    public val signedIn: SessionPersistedCasesSignedIn,
    public val open: Boolean,
    public val removes: SessionPersistedCasesRemoves,
)

/** `gateway` of the model of SessionPersistedCases. */
@Generated
@Serializable
public enum class SessionPersistedCasesGateway(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("names")
    Names("names"),

    @SerialName("unreachable")
    Unreachable("unreachable"),
}

/** `first` of the model of SessionPersistedCases. */
@Generated
@Serializable
public enum class SessionPersistedCasesFirst(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("kept")
    Kept("kept"),

    @SerialName("fresh")
    Fresh("fresh"),
}

/** `startup_item` of the model of SessionPersistedCases. */
@Generated
@Serializable
public data class SessionPersistedCasesStartupItem(
    public val why: String,
    public val signedIn: SessionPersistedCasesSignedIn,
    public val gateway: SessionPersistedCasesGateway,
    public val first: SessionPersistedCasesFirst,
    public val then: SessionPersistedCasesFirst,
    public val recorded: String?,
    public val place: String?,
    public val untouched: Boolean? = null,
)

/** `item_stored` of the model of SessionPersistedCases. */
@Generated
@Serializable
public data class SessionPersistedCasesItemStored(
    public val personKey: String?,
)

/** `cross_tab_item` of the model of SessionPersistedCases. */
@Generated
@Serializable
public data class SessionPersistedCasesCrossTabItem(
    public val why: String,
    public val stored: SessionPersistedCasesItemStored?,
    public val saved: Boolean,
)

/** `in_process_item_stored` of the model of SessionPersistedCases. */
@Generated
@Serializable
public data class SessionPersistedCasesInProcessItemStored(
    public val personKey: String?,
)

/** `in_process_item` of the model of SessionPersistedCases. */
@Generated
@Serializable
public data class SessionPersistedCasesInProcessItem(
    public val why: String,
    public val stored: SessionPersistedCasesInProcessItemStored?,
    public val saved: Boolean,
)

/** `resume_from_item` of the model of SessionPersistedCases. */
@Generated
@Serializable
public data class SessionPersistedCasesResumeFromItem(
    public val why: String,
    public val frames: List<String>,
    public val resumes: String?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SessionPersistedCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val people: Map<String, SessionPersistedCasesPeopleValue>,
    public val keys: List<SessionPersistedCasesKeysItem>,
    public val forgetStorage: Map<String, String>,
    public val forget: List<SessionPersistedCasesForgetItem>,
    public val whoAmI: JsonElement,
    public val startupStorage: Map<String, String>,
    public val startup: List<SessionPersistedCasesStartupItem>,
    public val crossTab: List<SessionPersistedCasesCrossTabItem>,
    public val inProcess: List<SessionPersistedCasesInProcessItem>,
    public val resumeFrom: List<SessionPersistedCasesResumeFromItem>,
)
