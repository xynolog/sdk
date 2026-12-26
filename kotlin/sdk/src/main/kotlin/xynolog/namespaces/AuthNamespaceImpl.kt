@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import xynolog.identifiers.ResourceId
import xynolog.transport.GatewayOperations
import xynolog.types.MediaUrl
import xynolog.types.ProtectedResourceMetadata
import xynolog.types.UserResponse
import java.util.concurrent.CompletableFuture

/** The gateway's view of who is signed in. */
public class AuthNamespaceImpl internal constructor(private val links: Links, private val gateway: GatewayOperations) : AuthNamespace {
    /** Who the gateway takes this client's token for. */
    override suspend fun me(): UserResponse = gateway.getCurrentUser()

    /** `me`, for Java. */
    override fun meFuture(): CompletableFuture<UserResponse> = links.future { me() }

    /** An address that opens the one file of a resource that has `checksum`, for a viewer that cannot send this client's token. Each call asks for a new one. */
    override suspend fun mediaUrl(resourceId: ResourceId, checksum: String): MediaUrl = gateway.getMediaUrl(resourceId, checksum)

    /** `mediaUrl`, for Java. */
    @JvmExposeBoxed
    override fun mediaUrlFuture(resourceId: ResourceId, checksum: String): CompletableFuture<MediaUrl> = links.future { mediaUrl(resourceId, checksum) }

    /** What the knowledge base says of how it is signed in to (RFC 9728). */
    override suspend fun protectedResourceMetadata(): ProtectedResourceMetadata = gateway.getProtectedResourceMetadata()

    /** `protectedResourceMetadata`, for Java. */
    override fun protectedResourceMetadataFuture(): CompletableFuture<ProtectedResourceMetadata> = links.future { protectedResourceMetadata() }
}
