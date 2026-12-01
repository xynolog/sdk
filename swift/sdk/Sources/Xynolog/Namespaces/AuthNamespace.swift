struct AuthNamespace: AuthNamespaceProtocol {
  let gateway: any GatewayOperations
  func me() async throws -> UserResponse { try await gateway.getCurrentUser() }
  func mediaToken(_ resourceId: ResourceId) async throws -> MediaTokenResponse {
    try await gateway.getMediaToken(resourceId)
  }
  func protectedResourceMetadata() async throws -> ProtectedResourceMetadata {
    try await gateway.getProtectedResourceMetadata()
  }
}
