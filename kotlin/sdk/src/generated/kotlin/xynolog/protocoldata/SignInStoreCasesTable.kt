// Generated from the model of specs/src/sign-in-store/cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `system` of the model of SignInStoreCases. */
@Generated
@Serializable
public enum class SignInStoreCasesSystem(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("macos")
    Macos("macos"),

    @SerialName("windows")
    Windows("windows"),

    @SerialName("other")
    Other("other"),
}

/** `cases_item` of the model of SignInStoreCases. */
@Generated
@Serializable
public data class SignInStoreCasesCasesItem(
    public val why: String,
    public val os: SignInStoreCasesSystem,
    public val home: String?,
    public val xdgStateHome: String?,
    public val localAppData: String? = null,
    public val dir: String?,
)

/** `kept` of the model of SignInStoreCases. */
@Generated
@Serializable
public data class SignInStoreCasesKept(
    public val token: String,
    public val refreshToken: String,
)

/** `when_` of the model of SignInStoreCases. */
@Generated
@Serializable
public enum class SignInStoreCasesWhen(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("before")
    Before("before"),

    @SerialName("during")
    During("during"),
}

/** `does` of the model of SignInStoreCases. */
@Generated
@Serializable
public enum class SignInStoreCasesDoes(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("renews")
    Renews("renews"),

    @SerialName("signs-out")
    SignsOut("signs-out"),
}

/** `meanwhile` of the model of SignInStoreCases. */
@Generated
@Serializable
public data class SignInStoreCasesMeanwhile(
    public val `when`: SignInStoreCasesWhen,
    public val does: SignInStoreCasesDoes,
    public val theirs: SignInStoreCasesKept? = null,
)

/** `issues` of the model of SignInStoreCases. */
@Generated
@Serializable
public data class SignInStoreCasesIssues(
    public val token: String,
    public val refreshToken: String? = null,
)

/** `renewals_item` of the model of SignInStoreCases. */
@Generated
@Serializable
public data class SignInStoreCasesRenewalsItem(
    public val why: String,
    public val kept: SignInStoreCasesKept,
    public val holding: String?,
    public val meanwhile: SignInStoreCasesMeanwhile?,
    public val expired: List<String>,
    public val issues: SignInStoreCasesIssues,
    public val spends: String?,
    public val leaves: SignInStoreCasesKept?,
    public val gives: String?,
)

/** `layout_item` of the model of SignInStoreCases. */
@Generated
@Serializable
public data class SignInStoreCasesLayoutItem(
    public val why: String,
    public val read: String,
    public val written: String?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SignInStoreCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<SignInStoreCasesCasesItem>,
    public val renewals: List<SignInStoreCasesRenewalsItem>,
    public val layout: List<SignInStoreCasesLayoutItem>,
)
