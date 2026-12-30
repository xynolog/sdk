// Generated from the model of specs/src/steward/rule-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `steward_rule_part` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesStewardRulePart(
    public val not: Boolean? = null,
    public val word: String,
    public val of: List<String>,
) {
    init {
        require(not == null || not == true) { "StewardRuleCasesStewardRulePart states not as true" }
    }
}

/** `steward_rules_ways_item` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesStewardRulesWaysItem(
    public val name: String,
    public val where: List<StewardRuleCasesStewardRulePart>,
)

/** `steward_rules_definitions_item` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesStewardRulesDefinitionsItem(
    public val word: String,
    public val of: List<String>,
    public val ways: List<StewardRuleCasesStewardRulesWaysItem>,
)

/** `steward_rules_holds` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesStewardRulesHolds(
    public val word: String,
    public val of: List<String>,
)

/** `job_type` of the model of StewardRuleCases. */
@Generated
@Serializable
public enum class StewardRuleCasesJobType(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("mark")
    Mark("mark"),

    @SerialName("yield")
    Yield("yield"),
}

/** `job_yield` of the model of StewardRuleCases. */
@Generated
@Serializable
public enum class StewardRuleCasesJobYield(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resource")
    Resource("resource"),

    @SerialName("anchored-text")
    AnchoredText("anchored-text"),
}

/** `steward_rules_make` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesStewardRulesMake(
    public val jobType: StewardRuleCasesJobType,
    public val yields: StewardRuleCasesJobYield? = null,
    public val of: List<String>,
)

/** `steward_rules_for` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesStewardRulesFor(
    public val word: String,
    public val of: List<String>,
) {
    init {
        require(word == "creator") { "StewardRuleCasesStewardRulesFor states word as \"creator\"" }
    }
}

/** `steward_rules_retry` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesStewardRulesRetry(
    public val count: Long,
    public val everyMs: Long,
)

/** `steward_rules_rules_item` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesStewardRulesRulesItem(
    public val name: String,
    public val where: List<StewardRuleCasesStewardRulePart>,
    public val holds: StewardRuleCasesStewardRulesHolds,
    public val make: StewardRuleCasesStewardRulesMake,
    public val `for`: StewardRuleCasesStewardRulesFor,
    public val retry: StewardRuleCasesStewardRulesRetry,
)

/** `display` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesDisplay(
    public val mediaType: String,
    public val checksum: String,
)

/** `record_item` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesRecordItem(
    public val resourceId: String,
    public val archived: Boolean,
    public val creator: String,
    public val display: StewardRuleCasesDisplay? = null,
    public val texts: List<String>,
)

/** `lacks_item` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesLacksItem(
    public val rule: String,
    public val requester: String,
    public val contentChecksum: String,
    public val job: JsonElement,
)

/** `cases_item` of the model of StewardRuleCases. */
@Generated
@Serializable
public data class StewardRuleCasesCasesItem(
    public val why: String,
    public val record: List<StewardRuleCasesRecordItem>,
    public val lacks: List<StewardRuleCasesLacksItem>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class StewardRuleCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val definitions: List<StewardRuleCasesStewardRulesDefinitionsItem>,
    public val rules: List<StewardRuleCasesStewardRulesRulesItem>,
    public val cases: List<StewardRuleCasesCasesItem>,
)
