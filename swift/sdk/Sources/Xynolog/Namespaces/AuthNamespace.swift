struct AuthNamespace: AuthNamespaceProtocol {
  let gateway: any GatewayOperations
  func me() async throws -> UserResponse { try await gateway.getCurrentUser() }
  func mediaUrl(resourceId: ResourceId, checksum: String) async throws -> MediaUrl {
    try await gateway.getMediaUrl(resourceId, checksum: checksum)
  }
  func protectedResourceMetadata() async throws -> ProtectedResourceMetadata {
    try await gateway.getProtectedResourceMetadata()
  }
}
