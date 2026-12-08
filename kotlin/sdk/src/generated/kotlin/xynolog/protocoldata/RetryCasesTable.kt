// Generated from the model of specs/src/retry/cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `boot` of the model of RetryCases. */
@Generated
@Serializable
public data class RetryCasesBoot(
    public val why: String,
    public val rule: String,
    public val status: Long,
    public val retries: Boolean,
) {
    init {
        require(rule == "boot") { "RetryCasesBoot states rule as \"boot\"" }
    }
}

/** `job` of the model of RetryCases. */
@Generated
@Serializable
public data class RetryCasesJob(
    public val why: String,
    public val rule: String,
    public val status: Long,
    public val retries: Boolean,
) {
    init {
        require(rule == "job") { "RetryCasesJob states rule as \"job\"" }
    }
}

/** `transport` of the model of RetryCases. */
@Generated
@Serializable
public data class RetryCasesTransport(
    public val why: String,
    public val rule: String,
    public val status: Long? = null,
    public val method: String? = null,
    public val keyed: Boolean? = null,
    public val retries: Boolean,
) {
    init {
        require(rule == "transport") { "RetryCasesTransport states rule as \"transport\"" }
    }
}

/** `refresh` of the model of RetryCases. */
@Generated
@Serializable
public data class RetryCasesRefresh(
    public val why: String,
    public val rule: String,
    public val status: Long? = null,
    public val retries: Boolean,
) {
    init {
        require(rule == "refresh") { "RetryCasesRefresh states rule as \"refresh\"" }
    }
}

/** `follow` of the model of RetryCases. */
@Generated
@Serializable
public data class RetryCasesFollow(
    public val why: String,
    public val rule: String,
    public val code: String,
    public val retries: Boolean,
) {
    init {
        require(rule == "follow") { "RetryCasesFollow states rule as \"follow\"" }
    }
}

/** `rules_item` of the model of RetryCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = RetryCasesRulesItemSerializer::class)
public sealed interface RetryCasesRulesItem {
    /** The case Boot: its payload, as `value`. */
    @Serializable(with = RetryCasesRulesItem.Boot.Serializer::class)
    public data class Boot(public val value: RetryCasesBoot) : RetryCasesRulesItem {
        internal object Serializer : WrapperSerializer<RetryCasesRulesItem.Boot, RetryCasesBoot>(RetryCasesRulesItem.Boot::class, RetryCasesBoot.serializer(), { RetryCasesRulesItem.Boot(it) }, RetryCasesRulesItem.Boot::value)
    }

    /** The case Job: its payload, as `value`. */
    @Serializable(with = RetryCasesRulesItem.Job.Serializer::class)
    public data class Job(public val value: RetryCasesJob) : RetryCasesRulesItem {
        internal object Serializer : WrapperSerializer<RetryCasesRulesItem.Job, RetryCasesJob>(RetryCasesRulesItem.Job::class, RetryCasesJob.serializer(), { RetryCasesRulesItem.Job(it) }, RetryCasesRulesItem.Job::value)
    }

    /** The case Transport: its payload, as `value`. */
    @Serializable(with = RetryCasesRulesItem.Transport.Serializer::class)
    public data class Transport(public val value: RetryCasesTransport) : RetryCasesRulesItem {
        internal object Serializer : WrapperSerializer<RetryCasesRulesItem.Transport, RetryCasesTransport>(RetryCasesRulesItem.Transport::class, RetryCasesTransport.serializer(), { RetryCasesRulesItem.Transport(it) }, RetryCasesRulesItem.Transport::value)
    }

    /** The case Refresh: its payload, as `value`. */
    @Serializable(with = RetryCasesRulesItem.Refresh.Serializer::class)
    public data class Refresh(public val value: RetryCasesRefresh) : RetryCasesRulesItem {
        internal object Serializer : WrapperSerializer<RetryCasesRulesItem.Refresh, RetryCasesRefresh>(RetryCasesRulesItem.Refresh::class, RetryCasesRefresh.serializer(), { RetryCasesRulesItem.Refresh(it) }, RetryCasesRulesItem.Refresh::value)
    }

    /** The case Follow: its payload, as `value`. */
    @Serializable(with = RetryCasesRulesItem.Follow.Serializer::class)
    public data class Follow(public val value: RetryCasesFollow) : RetryCasesRulesItem {
        internal object Serializer : WrapperSerializer<RetryCasesRulesItem.Follow, RetryCasesFollow>(RetryCasesRulesItem.Follow::class, RetryCasesFollow.serializer(), { RetryCasesRulesItem.Follow(it) }, RetryCasesRulesItem.Follow::value)
    }
}

internal object RetryCasesRulesItemSerializer : SignatureUnionSerializer<RetryCasesRulesItem>(
    RetryCasesRulesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "rule", "status", "retries"),
                allowed = listOf("why", "rule", "status", "retries"),
                fixed = listOf("rule" to listOf(Literal.Text("boot"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "rule", "status", "retries"),
                allowed = listOf("why", "rule", "status", "retries"),
                fixed = listOf("rule" to listOf(Literal.Text("job"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "rule", "retries"),
                allowed = listOf("why", "rule", "status", "method", "keyed", "retries"),
                fixed = listOf("rule" to listOf(Literal.Text("transport"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "rule", "retries"),
                allowed = listOf("why", "rule", "status", "retries"),
                fixed = listOf("rule" to listOf(Literal.Text("refresh"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "rule", "code", "retries"),
                allowed = listOf("why", "rule", "code", "retries"),
                fixed = listOf("rule" to listOf(Literal.Text("follow"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            RetryCasesRulesItem.Boot.serializer(),
            RetryCasesRulesItem.Job.serializer(),
            RetryCasesRulesItem.Transport.serializer(),
            RetryCasesRulesItem.Refresh.serializer(),
            RetryCasesRulesItem.Follow.serializer(),
        )
    },
)

/** `retry_after_item` of the model of RetryCases. */
@Generated
@Serializable
public data class RetryCasesRetryAfterItem(
    public val why: String,
    public val header: String?,
    public val ms: Long?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class RetryCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val rules: List<RetryCasesRulesItem>,
    public val retryAfter: List<RetryCasesRetryAfterItem>,
)
