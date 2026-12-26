// Generated from the model of specs/src/stack/cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `schema` of the model of StackCases. */
@Generated
@Serializable
public enum class StackCasesSchema(
    /** The value as the wire spells it. */
    public val value: String,
) {
    Browser("Browser"),
    Inference("Inference"),
    Issuer("Issuer"),
    KnowledgeIndex("KnowledgeIndex"),
    ProjectConfig("ProjectConfig"),
    StackKnowledgeBase("StackKnowledgeBase"),
    VectorStore("VectorStore"),
    WorkerPool("WorkerPool"),
}

/** `patch_accepted` of the model of StackCases. */
@Generated
@Serializable
public data class StackCasesPatchAccepted(
    public val why: String,
    public val schema: StackCasesSchema,
    public val base: String,
    public val patch: JsonElement,
    public val verdict: String,
) {
    init {
        require(verdict == "accepted") { "StackCasesPatchAccepted states verdict as \"accepted\"" }
    }
}

/** `reason` of the model of StackCases. */
@Generated
@Serializable
public enum class StackCasesReason(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("unknown-field")
    UnknownField("unknown-field"),

    @SerialName("missing-required")
    MissingRequired("missing-required"),

    @SerialName("wrong-type")
    WrongType("wrong-type"),

    @SerialName("not-allowed")
    NotAllowed("not-allowed"),

    @SerialName("exactly-one")
    ExactlyOne("exactly-one"),
}

/** `patch_refused` of the model of StackCases. */
@Generated
@Serializable
public data class StackCasesPatchRefused(
    public val why: String,
    public val schema: StackCasesSchema,
    public val base: String,
    public val patch: JsonElement,
    public val verdict: String,
    public val at: String,
    public val reason: StackCasesReason,
) {
    init {
        require(verdict == "refused") { "StackCasesPatchRefused states verdict as \"refused\"" }
    }
}

/** `document_accepted` of the model of StackCases. */
@Generated
@Serializable
public data class StackCasesDocumentAccepted(
    public val why: String,
    public val schema: StackCasesSchema,
    public val document: String,
    public val verdict: String,
) {
    init {
        require(verdict == "accepted") { "StackCasesDocumentAccepted states verdict as \"accepted\"" }
    }
}

/** `document_refused` of the model of StackCases. */
@Generated
@Serializable
public data class StackCasesDocumentRefused(
    public val why: String,
    public val schema: StackCasesSchema,
    public val document: String,
    public val verdict: String,
    public val at: String,
    public val reason: StackCasesReason,
) {
    init {
        require(verdict == "refused") { "StackCasesDocumentRefused states verdict as \"refused\"" }
    }
}

/** `cases_item` of the model of StackCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = StackCasesCasesItemSerializer::class)
public sealed interface StackCasesCasesItem {
    /** The case Patch_accepted: its payload, as `value`. */
    @Serializable(with = StackCasesCasesItem.PatchAccepted.Serializer::class)
    public data class PatchAccepted(public val value: StackCasesPatchAccepted) : StackCasesCasesItem {
        internal object Serializer : WrapperSerializer<StackCasesCasesItem.PatchAccepted, StackCasesPatchAccepted>(StackCasesCasesItem.PatchAccepted::class, StackCasesPatchAccepted.serializer(), { StackCasesCasesItem.PatchAccepted(it) }, StackCasesCasesItem.PatchAccepted::value)
    }

    /** The case Patch_refused: its payload, as `value`. */
    @Serializable(with = StackCasesCasesItem.PatchRefused.Serializer::class)
    public data class PatchRefused(public val value: StackCasesPatchRefused) : StackCasesCasesItem {
        internal object Serializer : WrapperSerializer<StackCasesCasesItem.PatchRefused, StackCasesPatchRefused>(StackCasesCasesItem.PatchRefused::class, StackCasesPatchRefused.serializer(), { StackCasesCasesItem.PatchRefused(it) }, StackCasesCasesItem.PatchRefused::value)
    }

    /** The case Document_accepted: its payload, as `value`. */
    @Serializable(with = StackCasesCasesItem.DocumentAccepted.Serializer::class)
    public data class DocumentAccepted(public val value: StackCasesDocumentAccepted) : StackCasesCasesItem {
        internal object Serializer : WrapperSerializer<StackCasesCasesItem.DocumentAccepted, StackCasesDocumentAccepted>(StackCasesCasesItem.DocumentAccepted::class, StackCasesDocumentAccepted.serializer(), { StackCasesCasesItem.DocumentAccepted(it) }, StackCasesCasesItem.DocumentAccepted::value)
    }

    /** The case Document_refused: its payload, as `value`. */
    @Serializable(with = StackCasesCasesItem.DocumentRefused.Serializer::class)
    public data class DocumentRefused(public val value: StackCasesDocumentRefused) : StackCasesCasesItem {
        internal object Serializer : WrapperSerializer<StackCasesCasesItem.DocumentRefused, StackCasesDocumentRefused>(StackCasesCasesItem.DocumentRefused::class, StackCasesDocumentRefused.serializer(), { StackCasesCasesItem.DocumentRefused(it) }, StackCasesCasesItem.DocumentRefused::value)
    }
}

internal object StackCasesCasesItemSerializer : SignatureUnionSerializer<StackCasesCasesItem>(
    StackCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "schema", "base", "patch", "verdict"),
                allowed = listOf("why", "schema", "base", "patch", "verdict"),
                fixed = listOf("verdict" to listOf(Literal.Text("accepted"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "schema", "base", "patch", "verdict", "at", "reason"),
                allowed = listOf("why", "schema", "base", "patch", "verdict", "at", "reason"),
                fixed = listOf("verdict" to listOf(Literal.Text("refused"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "schema", "document", "verdict"),
                allowed = listOf("why", "schema", "document", "verdict"),
                fixed = listOf("verdict" to listOf(Literal.Text("accepted"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "schema", "document", "verdict", "at", "reason"),
                allowed = listOf("why", "schema", "document", "verdict", "at", "reason"),
                fixed = listOf("verdict" to listOf(Literal.Text("refused"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            StackCasesCasesItem.PatchAccepted.serializer(),
            StackCasesCasesItem.PatchRefused.serializer(),
            StackCasesCasesItem.DocumentAccepted.serializer(),
            StackCasesCasesItem.DocumentRefused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class StackCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<StackCasesCasesItem>,
)
