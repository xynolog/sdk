struct SystemNamespace: SystemNamespaceProtocol {
  let gateway: any GatewayOperations
  func healthCheck() async throws -> HealthResponse { try await gateway.healthCheck() }
  func status() async throws -> StatusResponse { try await gateway.getStatus() }
}
