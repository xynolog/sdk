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
import xynolog.Spec
import xynolog.types.wireJson

/** Every vocabulary of protocol/specs/src/errors/codes.json, and its enum here, code for code, in the table's order. A vocabulary the table gains fails until it has one. */
class ErrorCodesTest {
    @Test
    fun everyVocabularyIsAnEnumOfItsCodes() {
        val table = Spec.read("errors/codes.json").jsonObject
        assertEquals(table.keys - "\$comment", VOCABULARIES.keys)
        VOCABULARIES.forEach { (vocabulary, codes) ->
            val stated = table.getValue(vocabulary).jsonObject.getValue("codes").jsonArray.map { it.jsonObject.getValue("code").jsonPrimitive.content }
            assertEquals(stated, codes, vocabulary)
        }
    }

    @Test
    fun aCodeOfSeveralVocabulariesIsTheirCodesReadAndWrittenAsTheText() {
        roundTrips("RequestFailureCode", RequestFailureCode.serializer())
        roundTrips("DelegationFailureCode", DelegationFailureCode.serializer())
    }

    /** Every code of the vocabularies `name`'s schema names reads as `name` and is written back as its text; any other vocabulary's code that is none of them is refused. */
    private fun <T> roundTrips(name: String, serializer: KSerializer<T>) {
        val vocabularies = Spec.read("client/types/$name.json").jsonObject.getValue("x-xynolog-codes").jsonArray.map { it.jsonPrimitive.content }
        val codes = vocabularies.flatMap { VOCABULARIES.getValue(it) }
        for (code in codes) {
            val read = wireJson.decodeFromJsonElement(serializer, JsonPrimitive(code))
            assertEquals(JsonPrimitive(code), wireJson.encodeToJsonElement(serializer, read), "$name $code")
        }
        for (code in VOCABULARIES.values.flatten() - codes.toSet()) {
            assertThrows(SerializationException::class.java, { wireJson.decodeFromJsonElement(serializer, JsonPrimitive(code)) }, "$name $code")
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
