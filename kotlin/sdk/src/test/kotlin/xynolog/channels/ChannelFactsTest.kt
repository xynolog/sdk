package xynolog.channels

import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.PROTOCOL
import xynolog.SchemaTexts
import xynolog.bus.PERSISTED_EVENT_TYPES
import xynolog.protocoldata.BusRegistryChannelsItem
import xynolog.protocoldata.BusRegistryKind
import xynolog.protocoldata.ProtocolData
import xynolog.types.jsonOf

/** What the SDK says of each channel, held to `protocol/specs/src/bus/registry.json`. */
class ChannelFactsTest {
    private val registry = ProtocolData.busRegistry(PROTOCOL)
    private val replies = registry.operations.flatMap { listOf(it.result, it.failure) }

    /** What a row of the registry's channels says of its channel's payload, and the component a frame of it is read as, where it is one. */
    private class Row(val channel: String, val shape: ChannelShape, val validate: String?, val component: String?)

    private fun row(item: BusRegistryChannelsItem): Row = when (item) {
        is BusRegistryChannelsItem.Schema -> item.value.let { Row(it.channel, ChannelShape.Schema(it.schema), it.validate, it.schema) }
        is BusRegistryChannelsItem.Envelope -> item.value.let { Row(it.channel, ChannelShape.Envelope(it.schema), it.validate, null) }
        is BusRegistryChannelsItem.StoredEvent -> item.value.let {
            val kind = when (it.stream.kind) {
                BusRegistryKind.Resource -> RecordStreamKind.Resource
                BusRegistryKind.Vocabulary -> RecordStreamKind.Vocabulary
                BusRegistryKind.Principal -> RecordStreamKind.Principal
                BusRegistryKind.Conversation -> RecordStreamKind.Conversation
            }
            val enriched = it.enriched == true
            Row(it.channel, ChannelShape.StoredEvent(it.payload, enriched, RecordStream(kind, it.stream.namedBy)), it.validate, if (enriched) "EnrichedResourceEvent" else "StoredEventResponse")
        }
        is BusRegistryChannelsItem.Void -> Row(item.value.channel, ChannelShape.Void, item.value.validate, null)
        is BusRegistryChannelsItem.Empty -> Row(item.value.channel, ChannelShape.Empty, item.value.validate, null)
    }

    /** Who the registry lets emit `channel`: whom `mayEmit` names, the role that answers for a reply no role lists, and nobody for one that never leaves a process. */
    private fun emitterOf(channel: String): MayEmit {
        val stated = registry.mayEmit
        val listed = stated.roles.singleOrNull { channel in it.channels }
        return when {
            channel in stated.anyone -> MayEmit.Anyone
            channel in stated.nobody || channel in registry.inProcess.channels -> MayEmit.Nobody
            listed != null -> MayEmit.Role(listed.role)
            else -> MayEmit.Role(stated.replies).also { assertTrue(channel in replies, "mayEmit says nothing of $channel") }
        }
    }

    /** The stamps `schema` declares: its properties whose names begin `_`, and those of each schema it refers to or is composed of. */
    private fun stampsOf(schema: JsonObject, definitions: JsonObject): Set<String> {
        schema["\$ref"]?.let { return stampsOf(definitions.getValue(it.jsonPrimitive.content.removePrefix("#/definitions/")).jsonObject, definitions) }
        val own = schema["properties"]?.jsonObject?.keys.orEmpty().filter { it.startsWith("_") }
        val parts = listOf("allOf", "anyOf", "oneOf").flatMap { schema[it]?.jsonArray.orEmpty() }
        return own.toSet() + parts.flatMap { stampsOf(it.jsonObject, definitions) }
    }

    @Test
    fun eachChannelsFactsAreTheRegistrys() {
        val definitions = jsonOf(SchemaTexts.SERVICE_SCHEMAS).jsonObject.getValue("definitions").jsonObject
        val stated = registry.channels.map(::row).associate { row ->
            val channel = row.channel
            val inProcess = channel in registry.inProcess.channels
            channel to ChannelFacts(
                shape = row.shape,
                validate = row.validate,
                kind = when (channel) {
                    in registry.kind.command -> ChannelKind.Command
                    in registry.kind.event -> ChannelKind.Event
                    else -> null
                },
                audience = when (channel) {
                    in registry.audience.everyone -> ChannelAudience.Everyone
                    in registry.audience.scoped -> ChannelAudience.Scoped
                    in registry.audience.declared -> ChannelAudience.Declared
                    else -> null
                },
                effect = when (channel) {
                    in registry.effect.writes -> ChannelEffect.Writes
                    in registry.effect.reads -> ChannelEffect.Reads
                    else -> null
                },
                inProcess = inProcess,
                mayEmit = emitterOf(channel),
                instrument = channel in registry.instrument.takes,
                delivery = when {
                    inProcess -> null
                    channel in replies -> ChannelDelivery.Correlated
                    row.shape is ChannelShape.StoredEvent && channel in registry.audience.scoped -> ChannelDelivery.Positioned
                    else -> ChannelDelivery.Passing
                },
                stamps = row.component?.let { stampsOf(definitions.getValue(it).jsonObject, definitions).sorted() }.orEmpty(),
            )
        }
        assertTrue(stated.values.any { registry.stamps.emitter in it.stamps }, "no channel's payload declares who emitted it: no schema was read")
        assertEquals(stated.keys, CHANNEL_FACTS.keys)
        for ((channel, facts) in stated) assertEquals(channel to facts, channel to CHANNEL_FACTS.getValue(channel))
    }

    @Test
    fun eachSetOfChannelsIsTheRegistrysInItsOrder() {
        val order = registry.channelOrder.eventMap
        val stored = registry.channels.filterIsInstance<BusRegistryChannelsItem.StoredEvent>().map { it.value.channel }
        assertEquals(order, CHANNEL_NAMES)
        assertEquals(order.filter { it in registry.audience.everyone || it in replies }, BRIDGED_CHANNELS)
        assertEquals(order.filter { it in registry.audience.scoped }, RESOURCE_SCOPED_CHANNELS)
        assertEquals(order.filter { it in stored }, PERSISTED_EVENT_TYPES)
    }
}
