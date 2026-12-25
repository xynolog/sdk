struct FrameNamespace: FrameNamespaceProtocol {
  let wire: Bus
  func addEntityType(_ type: String, instrument: [Instrument]?) async throws {
    _ = try await wire.request(
      Operations.frameAddEntityType, FrameAddEntityTypeCommand(tag: type, instrument: instrument))
  }
  func addEntityTypes(_ types: [String], instrument: [Instrument]?) async throws {
    for type in types { try await addEntityType(type, instrument: instrument) }
  }
  func addTagSchema(_ schema: TagSchema, instrument: [Instrument]?) async throws {
    _ = try await wire.request(
      Operations.frameAddTagSchema,
      FrameAddTagSchemaCommand(schema: schema, instrument: instrument))
  }
}
