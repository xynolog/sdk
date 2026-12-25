package xynolog.namespaces

import xynolog.bus.Operations
import xynolog.types.FrameAddEntityTypeCommand
import xynolog.types.FrameAddTagSchemaCommand
import xynolog.types.Instrument
import xynolog.types.TagSchema
import java.util.concurrent.CompletableFuture

/** The vocabulary: what kinds of things exist. Each call sends the `instrument` it is given, what it was done with, as it is given. */
public class FrameNamespaceImpl internal constructor(private val links: Links) : FrameNamespace {
    /** Add an entity type: whether the vocabulary changed, once the knowledge base has it. One that was there changes nothing. */
    override suspend fun addEntityType(type: String, instrument: List<Instrument>?): Boolean =
        links.request(Operations.FRAME_ADD_ENTITY_TYPE, FrameAddEntityTypeCommand(tag = type, instrument = instrument)).response.changed

    /** `addEntityType`, for Java. */
    override fun addEntityTypeFuture(type: String, instrument: List<Instrument>?): CompletableFuture<Boolean> = links.future { addEntityType(type, instrument) }

    /** Add entity types, one after another, each with the same `instrument`: those that were new, in that order. The first that fails ends it. */
    override suspend fun addEntityTypes(types: List<String>, instrument: List<Instrument>?): List<String> = types.filter { addEntityType(it, instrument) }

    /** `addEntityTypes`, for Java. */
    override fun addEntityTypesFuture(types: List<String>, instrument: List<Instrument>?): CompletableFuture<List<String>> = links.future { addEntityTypes(types, instrument) }

    /** Add a tag schema: whether the vocabulary changed, once the knowledge base has it. One equal to the one under its id changes nothing, and one that differs replaces it. */
    override suspend fun addTagSchema(schema: TagSchema, instrument: List<Instrument>?): Boolean =
        links.request(Operations.FRAME_ADD_TAG_SCHEMA, FrameAddTagSchemaCommand(schema = schema, instrument = instrument)).response.changed

    /** `addTagSchema`, for Java. */
    override fun addTagSchemaFuture(schema: TagSchema, instrument: List<Instrument>?): CompletableFuture<Boolean> = links.future { addTagSchema(schema, instrument) }
}
