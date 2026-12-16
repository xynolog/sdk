package xynolog.errors

import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Test
import xynolog.schemaNamed
import xynolog.types.wireJson

/** A code of several vocabularies of protocol/specs/src/errors/codes.json: every code of those its schema names is read and written back as its text, and every other vocabulary's code is refused. */
class ErrorCodesTest {
    @Test
    fun aCodeOfSeveralVocabulariesIsTheirCodesReadAndWrittenAsTheText() {
        roundTrips("RequestFailureCode", RequestFailureCode.serializer())
        roundTrips("DelegationFailureCode", DelegationFailureCode.serializer())
    }

    /** Every code of the vocabularies `name`'s schema names reads as `name` and is written back as its text; any other vocabulary's code that is none of them is refused. */
    private fun <T> roundTrips(name: String, serializer: KSerializer<T>) {
        val vocabularies = schemaNamed(name).jsonObject.getValue("x-xynolog-codes").jsonArray.map { it.jsonPrimitive.content }
        val codes = vocabularies.flatMap { VOCABULARIES.getValue(it) }
        for (code in codes) {
            val read = wireJson.decodeFromJsonElement(serializer, JsonPrimitive(code))
            assertEquals(JsonPrimitive(code), wireJson.encodeToJsonElement(serializer, read), "$name $code")
        }
        for (code in VOCABULARIES.values.flatten() - codes.toSet()) {
            assertThrows(SerializationException::class.java, { val _ = wireJson.decodeFromJsonElement(serializer, JsonPrimitive(code)) }, "$name $code")
        }
    }

    private companion object {
        val VOCABULARIES: Map<String, List<String>> = mapOf(
            "busRequest" to BusRequestErrorCode.entries.map { it.code },
            "transport" to TransportErrorCode.entries.map { it.code },
            "job" to JobErrorCode.entries.map { it.code },
            "session" to SessionErrorCode.entries.map { it.code },
            "signIn" to SignInErrorCode.entries.map { it.code },
            "kbIdentity" to IdentityUnverifiableReason.entries.map { it.code },
            "spanRefusal" to SpanRefusal.entries.map { it.code },
            "control" to ControlErrorCode.entries.map { it.code },
        )
    }
}
