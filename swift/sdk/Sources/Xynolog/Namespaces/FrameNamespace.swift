struct FrameNamespace: FrameNamespaceProtocol {
  let wire: Bus
  /// Whether the vocabulary changed: not by a type that was there.
  func addEntityType(_ type: String, instrument: [Instrument]?) async throws -> Bool {
    try await wire.request(
      Operations.frameAddEntityType, FrameAddEntityTypeCommand(tag: type, instrument: instrument)
    ).response.changed
  }
  /// The types that were new, in the order they were given. The first that
  /// fails ends it.
  func addEntityTypes(_ types: [String], instrument: [Instrument]?) async throws -> [String] {
    var added: [String] = []
    for type in types where try await addEntityType(type, instrument: instrument) {
      added.append(type)
    }
    return added
  }
  /// Whether the vocabulary changed: not by a schema equal to the one under
  /// its id. One that differs replaces it.
  func addTagSchema(_ schema: TagSchema, instrument: [Instrument]?) async throws -> Bool {
    try await wire.request(
      Operations.frameAddTagSchema,
      FrameAddTagSchemaCommand(schema: schema, instrument: instrument)
    ).response.changed
  }
}
