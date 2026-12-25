package xynolog.namespaces

import xynolog.bus.Operations
import xynolog.types.FrameAddEntityTypeCommand
import xynolog.types.FrameAddTagSchemaCommand
import xynolog.types.Instrument
import xynolog.types.TagSchema
import java.util.concurrent.CompletableFuture

/** The vocabulary: what kinds of things exist. Each call sends the `instrument` it is given, what it was done with, as it is given. */
public class FrameNamespaceImpl internal constructor(private val links: Links) : FrameNamespace {
    /** Add an entity type: it resolves once the knowledge base has it. */
    override suspend fun addEntityType(type: String, instrument: List<Instrument>?) {
        links.request(Operations.FRAME_ADD_ENTITY_TYPE, FrameAddEntityTypeCommand(tag = type, instrument = instrument))
    }

    /** `addEntityType`, for Java. */
    override fun addEntityTypeFuture(type: String, instrument: List<Instrument>?): CompletableFuture<Unit> = links.future { addEntityType(type, instrument) }

    /** Add entity types, one after another, each with the same `instrument`. */
    override suspend fun addEntityTypes(types: List<String>, instrument: List<Instrument>?) {
        for (type in types) addEntityType(type, instrument)
    }

    /** `addEntityTypes`, for Java. */
    override fun addEntityTypesFuture(types: List<String>, instrument: List<Instrument>?): CompletableFuture<Unit> = links.future { addEntityTypes(types, instrument) }

    /** Add a tag schema: it resolves once the knowledge base has it. */
    override suspend fun addTagSchema(schema: TagSchema, instrument: List<Instrument>?) {
        links.request(Operations.FRAME_ADD_TAG_SCHEMA, FrameAddTagSchemaCommand(schema = schema, instrument = instrument))
    }

    /** `addTagSchema`, for Java. */
    override fun addTagSchemaFuture(schema: TagSchema, instrument: List<Instrument>?): CompletableFuture<Unit> = links.future { addTagSchema(schema, instrument) }
}
