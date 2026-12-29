// Generated from the tables of protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/service_tables.ml)

package xynolog

import xynolog.types.ControlServiceGroups
import xynolog.types.LocalesRegistry
import xynolog.types.RetryRules
import xynolog.types.wireJson

/** The clients' tables, each read as its schema's type: the languages Xynolog supports, and what each retry rule retries. `TABLES` holds each by its file. */
@Generated
public object Tables {
    /** protocol/specs/src/locales/registry.json, read as `LocalesRegistry`. */
    @Generated
    @JvmField
    public val LOCALES_REGISTRY: LocalesRegistry =
        wireJson.decodeFromString(
            LocalesRegistry.serializer(),
            "{\"\$comment\":\"The languages Xynolog supports. A person reads the interface in one of them, and a resource is written in one of them; the two are chosen independently, from this one list. `code` is the language's code, which names its translation files and its place in a URL. `nativeName` is what the language calls itself: it is what a person chooses from, whatever language the interface is in. `englishName` is what a model is told a text is written in. A tag that says more than a code (`en-US`) names one of them as definitions/tables/locales/tag_cases.ml says. Every language here has a translation file in the TypeScript SDK's React UI, which holds none for a language this list does not name. @xynolog/core generates its table from this one.\",\"locales\":[{\"code\":\"ar\",\"nativeName\":\"العربية\",\"englishName\":\"Arabic\"},{\"code\":\"bn\",\"nativeName\":\"বাংলা\",\"englishName\":\"Bengali\"},{\"code\":\"cs\",\"nativeName\":\"Čeština\",\"englishName\":\"Czech\"},{\"code\":\"da\",\"nativeName\":\"Dansk\",\"englishName\":\"Danish\"},{\"code\":\"de\",\"nativeName\":\"Deutsch\",\"englishName\":\"German\"},{\"code\":\"el\",\"nativeName\":\"Ελληνικά\",\"englishName\":\"Greek\"},{\"code\":\"en\",\"nativeName\":\"English\",\"englishName\":\"English\"},{\"code\":\"es\",\"nativeName\":\"Español\",\"englishName\":\"Spanish\"},{\"code\":\"fa\",\"nativeName\":\"فارسی\",\"englishName\":\"Persian\"},{\"code\":\"fi\",\"nativeName\":\"Suomi\",\"englishName\":\"Finnish\"},{\"code\":\"fr\",\"nativeName\":\"Français\",\"englishName\":\"French\"},{\"code\":\"he\",\"nativeName\":\"עברית\",\"englishName\":\"Hebrew\"},{\"code\":\"hi\",\"nativeName\":\"हिन्दी\",\"englishName\":\"Hindi\"},{\"code\":\"id\",\"nativeName\":\"Bahasa Indonesia\",\"englishName\":\"Indonesian\"},{\"code\":\"it\",\"nativeName\":\"Italiano\",\"englishName\":\"Italian\"},{\"code\":\"ja\",\"nativeName\":\"日本語\",\"englishName\":\"Japanese\"},{\"code\":\"ko\",\"nativeName\":\"한국어\",\"englishName\":\"Korean\"},{\"code\":\"ms\",\"nativeName\":\"Bahasa Melayu\",\"englishName\":\"Malay\"},{\"code\":\"nl\",\"nativeName\":\"Nederlands\",\"englishName\":\"Dutch\"},{\"code\":\"no\",\"nativeName\":\"Norsk\",\"englishName\":\"Norwegian\"},{\"code\":\"pl\",\"nativeName\":\"Polski\",\"englishName\":\"Polish\"},{\"code\":\"pt\",\"nativeName\":\"Português\",\"englishName\":\"Portuguese\"},{\"code\":\"ro\",\"nativeName\":\"Română\",\"englishName\":\"Romanian\"},{\"code\":\"sv\",\"nativeName\":\"Svenska\",\"englishName\":\"Swedish\"},{\"code\":\"th\",\"nativeName\":\"ไทย\",\"englishName\":\"Thai\"},{\"code\":\"tr\",\"nativeName\":\"Türkçe\",\"englishName\":\"Turkish\"},{\"code\":\"uk\",\"nativeName\":\"Українська\",\"englishName\":\"Ukrainian\"},{\"code\":\"vi\",\"nativeName\":\"Tiếng Việt\",\"englishName\":\"Vietnamese\"},{\"code\":\"zh\",\"nativeName\":\"中文\",\"englishName\":\"Chinese\"}]}",
        )

    /** protocol/specs/src/retry/rules.json, read as `RetryRules`. */
    @Generated
    @JvmField
    public val RETRY_RULES: RetryRules =
        wireJson.decodeFromString(
            RetryRules.serializer(),
            "{\"\$comment\":\"What each retry rule retries, as sets: definitions/tables/retry/cases.ml's rows are examples of them, and its `\$comment` says what each rule is for. `boot` and `job` are asked only about a status, and retry one of `statuses` or, for `job`, one at or above `statusFrom`. `transport` retries one of `statuses` when the request carries an `Idempotency-Key` or its method is one of `idempotentMethods`, and nothing with no status: a request whose connection failed is the transport's to send again, not this rule's (contract/TRANSPORT-CONTRACT.md). A session's ask of who its token is, which `validate` makes, is no request this rule is asked about: it is sent again only for want of an answer, and never after a status, 503 among them (contract/TRANSPORT-CONTRACT.md § Failures; definitions/tables/session/cases.ml, `startup`). `refresh` retries one of `statuses`, one at or above `statusFrom`, and, as `noResponse` says, an exchange the issuer did not answer. `follow` is asked only about the code a request failed with, by whoever sends that request again itself. When the code is one of `codes`, a job's follower asks for the job's status again, a jobs unit lists the jobs again, and a worker says who works here, claims and ends a job again, each after `jobAskAgainMs`. A held job sends a batch of annotations again (contract/WORKER-CONTRACT.md A5, which also sends one again, once, after `error`). No rule retries 401: a refused credential is renewed before any rule is asked.\",\"boot\":{\"statuses\":[429,503,504]},\"job\":{\"statuses\":[408,409,429],\"statusFrom\":500},\"transport\":{\"statuses\":[408,413,429,500,502,503,504],\"idempotentMethods\":[\"GET\",\"HEAD\",\"PUT\",\"DELETE\",\"OPTIONS\",\"TRACE\"]},\"refresh\":{\"statuses\":[408,429],\"statusFrom\":500,\"noResponse\":true},\"follow\":{\"codes\":[\"bus.timeout\",\"bus.peer-unavailable\",\"rate-limited\",\"unavailable\"]}}",
        )

    /** protocol/specs/src/control/service-groups.json, read as `ControlServiceGroups`. */
    @Generated
    @JvmField
    public val CONTROL_SERVICE_GROUPS: ControlServiceGroups =
        wireJson.decodeFromString(
            ControlServiceGroups.serializer(),
            "{\"\$comment\":\"The group each service role is in (ServiceRole, ServiceGroup): what xynolog status shows together, and what --group starts or stops. Each group once, in ServiceGroup's order, and each role in exactly one group, in the order status reads them; read in order, the roles are ServiceRole's. A knowledge base is its record and its index. The issuer signs every knowledge base's accounts in. The knowledge workers do its jobs. The providers serve its models, and the telemetry watches them all.\",\"groups\":[{\"group\":\"record\",\"roles\":[\"gateway\",\"archivist\",\"dispatcher\",\"messaging\"]},{\"group\":\"index\",\"roles\":[\"librarian\",\"smelter\",\"weaver\",\"graph\",\"vectors\"]},{\"group\":\"issuer\",\"roles\":[\"identity\",\"identity-store\"]},{\"group\":\"knowledge-workers\",\"roles\":[\"worker\"]},{\"group\":\"providers\",\"roles\":[\"inference\",\"embedding\"]},{\"group\":\"telemetry\",\"roles\":[\"collector\",\"traces\",\"metrics\"]}]}",
        )

    /** Every table, by its file under protocol/specs/src. */
    @Generated
    @JvmField
    public val TABLES: Map<String, Any> =
        mapOf(
            "locales/registry.json" to LOCALES_REGISTRY,
            "retry/rules.json" to RETRY_RULES,
            "control/service-groups.json" to CONTROL_SERVICE_GROUPS,
        )
}
