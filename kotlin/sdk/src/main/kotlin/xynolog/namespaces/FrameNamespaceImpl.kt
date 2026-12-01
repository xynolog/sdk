package xynolog.namespaces

import xynolog.bus.Operations
import xynolog.types.FrameAddEntityTypeCommand
import xynolog.types.FrameAddTagSchemaCommand
import xynolog.types.TagSchema
import java.util.concurrent.CompletableFuture

/** The vocabulary: what kinds of things exist. */
public class FrameNamespaceImpl internal constructor(private val links: Links) : FrameNamespace {
    /** Add an entity type: it resolves once the knowledge base has it. */
    override suspend fun addEntityType(type: String) {
        links.request(Operations.FRAME_ADD_ENTITY_TYPE, FrameAddEntityTypeCommand(tag = type))
    }

    /** `addEntityType`, for Java. */
    override fun addEntityTypeFuture(type: String): CompletableFuture<Unit> = links.future { addEntityType(type) }

    /** Add entity types, one after another. */
    override suspend fun addEntityTypes(types: List<String>) {
        for (type in types) addEntityType(type)
    }

    /** `addEntityTypes`, for Java. */
    override fun addEntityTypesFuture(types: List<String>): CompletableFuture<Unit> = links.future { addEntityTypes(types) }

    /** Add a tag schema: it resolves once the knowledge base has it. */
    override suspend fun addTagSchema(schema: TagSchema) {
        links.request(Operations.FRAME_ADD_TAG_SCHEMA, FrameAddTagSchemaCommand(schema = schema))
    }

    /** `addTagSchema`, for Java. */
    override fun addTagSchemaFuture(schema: TagSchema): CompletableFuture<Unit> = links.future { addTagSchema(schema) }
}
