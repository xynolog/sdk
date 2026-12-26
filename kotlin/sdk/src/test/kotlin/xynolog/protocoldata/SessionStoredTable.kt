// Generated from the model of specs/src/session/stored.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `keys_item` of the model of SessionStored. */
@Generated
@Serializable
public data class SessionStoredKeysItem(
    public val member: String,
    public val key: String,
    public val docs: String,
)

/** `session_key_prefix` of the model of SessionStored. */
@Generated
@Serializable
public data class SessionStoredSessionKeyPrefix(
    public val prefix: String,
    public val docs: String,
)

/** `example` of the model of SessionStored. */
@Generated
@Serializable
public data class SessionStoredExample(
    public val kbId: String,
    public val did: String,
    public val key: String,
)

/** `last_event_id_key_prefix` of the model of SessionStored. */
@Generated
@Serializable
public data class SessionStoredLastEventIdKeyPrefix(
    public val prefix: String,
    public val docs: String,
    public val example: SessionStoredExample,
)

/** `cache_key_prefix_example` of the model of SessionStored. */
@Generated
@Serializable
public data class SessionStoredCacheKeyPrefixExample(
    public val kbId: String,
    public val did: String,
    public val query: String,
    public val key: String,
)

/** `cache_key_prefix` of the model of SessionStored. */
@Generated
@Serializable
public data class SessionStoredCacheKeyPrefix(
    public val prefix: String,
    public val docs: String,
    public val example: SessionStoredCacheKeyPrefixExample,
)

/** `whole_key` of the model of SessionStored. */
@Generated
@Serializable
public data class SessionStoredWholeKey(
    public val key: String,
    public val docs: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SessionStoredTable(
    @SerialName("\$comment")
    public val comment: String,
    public val keys: List<SessionStoredKeysItem>,
    public val sessionKeyPrefix: SessionStoredSessionKeyPrefix,
    public val lastEventIdKeyPrefix: SessionStoredLastEventIdKeyPrefix,
    public val cacheKeyPrefix: SessionStoredCacheKeyPrefix,
    public val wholeKey: SessionStoredWholeKey,
    public val storedSession: JsonElement,
    public val pendingAuthorization: JsonElement,
    public val openResource: JsonElement,
    public val cacheDocument: JsonElement,
    public val lastEventIds: JsonElement,
)
