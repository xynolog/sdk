// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.identifiers

import kotlinx.serialization.KSerializer
import kotlinx.serialization.Serializable
import kotlinx.serialization.SerializationException
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.PrimitiveSerialDescriptor
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import xynolog.Generated
import xynolog.bus.isId

/** An annotation's id: a name, never the annotation's URI. 1 to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. It is one segment of a URL and one name in a file system, and it is held to that wherever it enters: a gateway refuses a payload that carries anything else. How one is made is no part of the rule. */
@Generated
@Serializable(with = AnnotationId.Serializer::class)
@JvmExposeBoxed
@JvmInline
public value class AnnotationId(
    /** The id as text. */
    public val value: String,
) {
    init {
        if (!admits(value)) throw InvalidIdentifier("AnnotationId", PATTERN, value)
    }

    override fun toString(): String = value

    /** The id as a JSON string; text its rule refuses fails as a decoder's failures do. */
    internal object Serializer : KSerializer<AnnotationId> {
        override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.identifiers.AnnotationId", PrimitiveKind.STRING)

        override fun serialize(encoder: Encoder, value: AnnotationId) {
            encoder.encodeString(value.value)
        }

        override fun deserialize(decoder: Decoder): AnnotationId =
            try {
                AnnotationId(decoder.decodeInline(descriptor).decodeString())
            } catch (refused: InvalidIdentifier) {
                throw SerializationException(refused.message, refused)
            }
    }

    public companion object {
        /** The rule a value is held to, as the spec writes it. */
        public const val PATTERN: String = "^[A-Za-z0-9_-]{1,128}\$"

        /** `value` as a `AnnotationId`, or null when it is not one. */
        @JvmStatic
        @JvmExposeBoxed
        public fun parse(value: String): AnnotationId? = if (admits(value)) AnnotationId(value) else null

        private fun admits(value: String): Boolean = isId("AnnotationId", value)
    }
}

/** The id of a tool call, which is its own within its run. 1 to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever records the call chooses it. A model's own id for a call may be one, where it is of this form. */
@Generated
@Serializable(with = CallId.Serializer::class)
@JvmExposeBoxed
@JvmInline
public value class CallId(
    /** The id as text. */
    public val value: String,
) {
    init {
        if (!admits(value)) throw InvalidIdentifier("CallId", PATTERN, value)
    }

    override fun toString(): String = value

    /** The id as a JSON string; text its rule refuses fails as a decoder's failures do. */
    internal object Serializer : KSerializer<CallId> {
        override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.identifiers.CallId", PrimitiveKind.STRING)

        override fun serialize(encoder: Encoder, value: CallId) {
            encoder.encodeString(value.value)
        }

        override fun deserialize(decoder: Decoder): CallId =
            try {
                CallId(decoder.decodeInline(descriptor).decodeString())
            } catch (refused: InvalidIdentifier) {
                throw SerializationException(refused.message, refused)
            }
    }

    public companion object {
        /** The rule a value is held to, as the spec writes it. */
        public const val PATTERN: String = "^[A-Za-z0-9_-]{1,128}\$"

        /** `value` as a `CallId`, or null when it is not one. */
        @JvmStatic
        @JvmExposeBoxed
        public fun parse(value: String): CallId? = if (admits(value)) CallId(value) else null

        private fun admits(value: String): Boolean = isId("CallId", value)
    }
}

/** A conversation's id: a name, never a path. 1 to 128 of the letters `a`–`z`, the digits, `_` and `-`. It names the folder the conversation is kept in, and has no capital, since a file system may ignore case: two ids that differed in nothing else would name one folder. Nor is it `aux`, `con`, `nul`, `prn`, `com1` to `com9` or `lpt0` to `lpt9`: a knowledge base with a folder of such a name cannot be checked out on Windows. A longer id may begin with one. Whoever begins a conversation chooses its id, and another conversation of the knowledge base has another. */
@Generated
@Serializable(with = ConversationId.Serializer::class)
@JvmExposeBoxed
@JvmInline
public value class ConversationId(
    /** The id as text. */
    public val value: String,
) {
    init {
        if (!admits(value)) throw InvalidIdentifier("ConversationId", PATTERN, value)
    }

    override fun toString(): String = value

    /** The id as a JSON string; text its rule refuses fails as a decoder's failures do. */
    internal object Serializer : KSerializer<ConversationId> {
        override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.identifiers.ConversationId", PrimitiveKind.STRING)

        override fun serialize(encoder: Encoder, value: ConversationId) {
            encoder.encodeString(value.value)
        }

        override fun deserialize(decoder: Decoder): ConversationId =
            try {
                ConversationId(decoder.decodeInline(descriptor).decodeString())
            } catch (refused: InvalidIdentifier) {
                throw SerializationException(refused.message, refused)
            }
    }

    public companion object {
        /** The rule a value is held to, as the spec writes it. */
        public const val PATTERN: String = "^([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128})\$"

        /** `value` as a `ConversationId`, or null when it is not one. */
        @JvmStatic
        @JvmExposeBoxed
        public fun parse(value: String): ConversationId? = if (admits(value)) ConversationId(value) else null

        private fun admits(value: String): Boolean = isId("ConversationId", value)
    }
}

/** A job's id. 1 to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. It is one segment of a URL and one name in a file system, and it is held to that wherever it enters: a gateway refuses a payload that carries anything else. How one is made is no part of the rule. */
@Generated
@Serializable(with = JobId.Serializer::class)
@JvmExposeBoxed
@JvmInline
public value class JobId(
    /** The id as text. */
    public val value: String,
) {
    init {
        if (!admits(value)) throw InvalidIdentifier("JobId", PATTERN, value)
    }

    override fun toString(): String = value

    /** The id as a JSON string; text its rule refuses fails as a decoder's failures do. */
    internal object Serializer : KSerializer<JobId> {
        override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.identifiers.JobId", PrimitiveKind.STRING)

        override fun serialize(encoder: Encoder, value: JobId) {
            encoder.encodeString(value.value)
        }

        override fun deserialize(decoder: Decoder): JobId =
            try {
                JobId(decoder.decodeInline(descriptor).decodeString())
            } catch (refused: InvalidIdentifier) {
                throw SerializationException(refused.message, refused)
            }
    }

    public companion object {
        /** The rule a value is held to, as the spec writes it. */
        public const val PATTERN: String = "^[A-Za-z0-9_-]{1,128}\$"

        /** `value` as a `JobId`, or null when it is not one. */
        @JvmStatic
        @JvmExposeBoxed
        public fun parse(value: String): JobId? = if (admits(value)) JobId(value) else null

        private fun admits(value: String): Boolean = isId("JobId", value)
    }
}

/** A knowledge base's DID: `did:web:` and its domain, whose parts `:` separates. What a knowledge base reports of itself: the knowledge base a service's health names, and the one a client connected to. It has one spelling. A part is ASCII letters, digits, `.`, `-` and `_`, written as themselves, and any other code point percent-encoded in upper case, but for `~`, which no DID holds; and none is empty, `.` or `..`. So nothing that normalizes a URL changes one, and two are the same knowledge base's only when they are the same code points. */
@Generated
@Serializable(with = KbDid.Serializer::class)
@JvmExposeBoxed
@JvmInline
public value class KbDid(
    /** The id as text. */
    public val value: String,
) {
    init {
        if (!admits(value)) throw InvalidIdentifier("KbDid", PATTERN, value)
    }

    override fun toString(): String = value

    /** The id as a JSON string; text its rule refuses fails as a decoder's failures do. */
    internal object Serializer : KSerializer<KbDid> {
        override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.identifiers.KbDid", PrimitiveKind.STRING)

        override fun serialize(encoder: Encoder, value: KbDid) {
            encoder.encodeString(value.value)
        }

        override fun deserialize(decoder: Decoder): KbDid =
            try {
                KbDid(decoder.decodeInline(descriptor).decodeString())
            } catch (refused: InvalidIdentifier) {
                throw SerializationException(refused.message, refused)
            }
    }

    public companion object {
        /** The rule a value is held to, as the spec writes it. */
        public const val PATTERN: String = "^did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+\$"

        /** `value` as a `KbDid`, or null when it is not one. */
        @JvmStatic
        @JvmExposeBoxed
        public fun parse(value: String): KbDid? = if (admits(value)) KbDid(value) else null

        private fun admits(value: String): Boolean = isId("KbDid", value)
    }
}

/** A principal's DID, a person's or an agent's: `did:web:`, the domain of the knowledge base that named them, `:users:` or `:agents:`, and their subject, percent-encoded. It is as the gateway writes it (definitions/tables/principals/cases.ml), so it has one spelling, and a link that ends in one has one too. A `UserId` is any DID that did something, and a knowledge base's own is one of those; this is the DID of somebody it has a log of. */
@Generated
@Serializable(with = PrincipalDid.Serializer::class)
@JvmExposeBoxed
@JvmInline
public value class PrincipalDid(
    /** The id as text. */
    public val value: String,
) {
    init {
        if (!admits(value)) throw InvalidIdentifier("PrincipalDid", PATTERN, value)
    }

    override fun toString(): String = value

    /** The id as a JSON string; text its rule refuses fails as a decoder's failures do. */
    internal object Serializer : KSerializer<PrincipalDid> {
        override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.identifiers.PrincipalDid", PrimitiveKind.STRING)

        override fun serialize(encoder: Encoder, value: PrincipalDid) {
            encoder.encodeString(value.value)
        }

        override fun deserialize(decoder: Decoder): PrincipalDid =
            try {
                PrincipalDid(decoder.decodeInline(descriptor).decodeString())
            } catch (refused: InvalidIdentifier) {
                throw SerializationException(refused.message, refused)
            }
    }

    public companion object {
        /** The rule a value is held to, as the spec writes it. */
        public const val PATTERN: String = "^did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*\$"

        /** `value` as a `PrincipalDid`, or null when it is not one. */
        @JvmStatic
        @JvmExposeBoxed
        public fun parse(value: String): PrincipalDid? = if (admits(value)) PrincipalDid(value) else null

        private fun admits(value: String): Boolean = isId("PrincipalDid", value)
    }
}

/** A resource's id: a name, never the resource's URI or a path. 1 to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. It is one segment of a URL and one name in a file system, and it is held to that wherever it enters: a gateway refuses a payload that carries anything else. How one is made is no part of the rule. */
@Generated
@Serializable(with = ResourceId.Serializer::class)
@JvmExposeBoxed
@JvmInline
public value class ResourceId(
    /** The id as text. */
    public val value: String,
) {
    init {
        if (!admits(value)) throw InvalidIdentifier("ResourceId", PATTERN, value)
    }

    override fun toString(): String = value

    /** The id as a JSON string; text its rule refuses fails as a decoder's failures do. */
    internal object Serializer : KSerializer<ResourceId> {
        override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.identifiers.ResourceId", PrimitiveKind.STRING)

        override fun serialize(encoder: Encoder, value: ResourceId) {
            encoder.encodeString(value.value)
        }

        override fun deserialize(decoder: Decoder): ResourceId =
            try {
                ResourceId(decoder.decodeInline(descriptor).decodeString())
            } catch (refused: InvalidIdentifier) {
                throw SerializationException(refused.message, refused)
            }
    }

    public companion object {
        /** The rule a value is held to, as the spec writes it. */
        public const val PATTERN: String = "^[A-Za-z0-9_-]{1,128}\$"

        /** `value` as a `ResourceId`, or null when it is not one. */
        @JvmStatic
        @JvmExposeBoxed
        public fun parse(value: String): ResourceId? = if (admits(value)) ResourceId(value) else null

        private fun admits(value: String): Boolean = isId("ResourceId", value)
    }
}

/** The id of a run of a model, which is its own within its conversation. 1 to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever starts the run chooses it. */
@Generated
@Serializable(with = RunId.Serializer::class)
@JvmExposeBoxed
@JvmInline
public value class RunId(
    /** The id as text. */
    public val value: String,
) {
    init {
        if (!admits(value)) throw InvalidIdentifier("RunId", PATTERN, value)
    }

    override fun toString(): String = value

    /** The id as a JSON string; text its rule refuses fails as a decoder's failures do. */
    internal object Serializer : KSerializer<RunId> {
        override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.identifiers.RunId", PrimitiveKind.STRING)

        override fun serialize(encoder: Encoder, value: RunId) {
            encoder.encodeString(value.value)
        }

        override fun deserialize(decoder: Decoder): RunId =
            try {
                RunId(decoder.decodeInline(descriptor).decodeString())
            } catch (refused: InvalidIdentifier) {
                throw SerializationException(refused.message, refused)
            }
    }

    public companion object {
        /** The rule a value is held to, as the spec writes it. */
        public const val PATTERN: String = "^[A-Za-z0-9_-]{1,128}\$"

        /** `value` as a `RunId`, or null when it is not one. */
        @JvmStatic
        @JvmExposeBoxed
        public fun parse(value: String): RunId? = if (admits(value)) RunId(value) else null

        private fun admits(value: String): Boolean = isId("RunId", value)
    }
}

/** A turn's id, which is its own within its conversation. 1 to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever adds the turn chooses it, and sends it again with every attempt at that turn. */
@Generated
@Serializable(with = TurnId.Serializer::class)
@JvmExposeBoxed
@JvmInline
public value class TurnId(
    /** The id as text. */
    public val value: String,
) {
    init {
        if (!admits(value)) throw InvalidIdentifier("TurnId", PATTERN, value)
    }

    override fun toString(): String = value

    /** The id as a JSON string; text its rule refuses fails as a decoder's failures do. */
    internal object Serializer : KSerializer<TurnId> {
        override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.identifiers.TurnId", PrimitiveKind.STRING)

        override fun serialize(encoder: Encoder, value: TurnId) {
            encoder.encodeString(value.value)
        }

        override fun deserialize(decoder: Decoder): TurnId =
            try {
                TurnId(decoder.decodeInline(descriptor).decodeString())
            } catch (refused: InvalidIdentifier) {
                throw SerializationException(refused.message, refused)
            }
    }

    public companion object {
        /** The rule a value is held to, as the spec writes it. */
        public const val PATTERN: String = "^[A-Za-z0-9_-]{1,128}\$"

        /** `value` as a `TurnId`, or null when it is not one. */
        @JvmStatic
        @JvmExposeBoxed
        public fun parse(value: String): TurnId? = if (admits(value)) TurnId(value) else null

        private fun admits(value: String): Boolean = isId("TurnId", value)
    }
}

/** The identity of whoever did something, a person or a software agent alike: a DID (`did:web:<domain>:users:<subject>`, `did:web:<domain>:agents:<subject>`), with no whitespace in it. Never a name, an address, or a row in a table. What follows `did:` is not constrained further: a subject is the issuer's, percent-encoded, and that encoding leaves some punctuation as it is. */
@Generated
@Serializable(with = UserId.Serializer::class)
@JvmExposeBoxed
@JvmInline
public value class UserId(
    /** The id as text. */
    public val value: String,
) {
    init {
        if (!admits(value)) throw InvalidIdentifier("UserId", PATTERN, value)
    }

    override fun toString(): String = value

    /** The id as a JSON string; text its rule refuses fails as a decoder's failures do. */
    internal object Serializer : KSerializer<UserId> {
        override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.identifiers.UserId", PrimitiveKind.STRING)

        override fun serialize(encoder: Encoder, value: UserId) {
            encoder.encodeString(value.value)
        }

        override fun deserialize(decoder: Decoder): UserId =
            try {
                UserId(decoder.decodeInline(descriptor).decodeString())
            } catch (refused: InvalidIdentifier) {
                throw SerializationException(refused.message, refused)
            }
    }

    public companion object {
        /** The rule a value is held to, as the spec writes it. */
        public const val PATTERN: String = "^did:\\S+\$"

        /** `value` as a `UserId`, or null when it is not one. */
        @JvmStatic
        @JvmExposeBoxed
        public fun parse(value: String): UserId? = if (admits(value)) UserId(value) else null

        private fun admits(value: String): Boolean = isId("UserId", value)
    }
}
