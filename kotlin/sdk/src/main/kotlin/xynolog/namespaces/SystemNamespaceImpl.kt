package xynolog.namespaces

import xynolog.transport.GatewayOperations
import xynolog.types.HealthResponse
import xynolog.types.StatusResponse
import java.util.concurrent.CompletableFuture

/** What the knowledge base says about itself. */
public class SystemNamespaceImpl internal constructor(private val links: Links, private val gateway: GatewayOperations) : SystemNamespace {
    /** Whether the gateway is up. */
    override suspend fun healthCheck(): HealthResponse = gateway.healthCheck()

    /** `healthCheck`, for Java. */
    override fun healthCheckFuture(): CompletableFuture<HealthResponse> = links.future { healthCheck() }

    /** What the knowledge base reports of its own state. */
    override suspend fun status(): StatusResponse = gateway.getStatus()

    /** `status`, for Java. */
    override fun statusFuture(): CompletableFuture<StatusResponse> = links.future { status() }
}
