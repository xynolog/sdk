import Foundation
import Synchronization
import Testing
import XynologProtocolData
import XynologTesting

@testable import Xynolog

// The shared cases of what a client keeps, each run through a client's own persisters over a
// storage in memory, under the keys session/stored.json gives, for each query
// client/refresh.json marks `persisted`.

/// The knowledge base the runner keeps for, and the person whose key, with it, is the runner's
/// prefix.
private let kbId = "kb"
private let did = "did:web:kb.example.org:users:jo%40example.org"

private struct StoredKeys {
  let person: String
  let documents: String
  let places: String
  let whole: String

  init() throws {
    let stored = try ProtocolData.sessionStored(Checkout.tree)
    person = personKey(try UserId(did))
    let keyPrefix = "\(kbId).\(person)"
    documents = stored.cacheKeyPrefix.prefix + keyPrefix
    places = stored.lastEventIdKeyPrefix.prefix + keyPrefix
    whole = stored.wholeKey.key
  }

  func document(_ query: KeptQuery) -> String { "\(documents).\(query.rawValue)" }
}

/// A case's text: `storedText` as it is, or `stored` as JSON.
private func caseText(_ stored: JSONValue?, _ storedText: String?) throws -> String {
  if let storedText { return storedText }
  let stored = try #require(stored, "a case states stored or storedText")
  return String(decoding: try JSONEncoder().encode(stored), as: UTF8.self)
}

/// Each of a case's entries as its key and its value, the value as JSON.
private func keyed<Entry, Value: Encodable>(
  _ entries: [Entry], _ key: KeyPath<Entry, String>, _ value: KeyPath<Entry, Value>
) throws -> [(String, JSONValue)] {
  try entries.map { ($0[keyPath: key], try encoded($0[keyPath: value])) }
}

/// A case's entries as a map from each key, as a document writes it, to its value.
private func entryMap<Entry, Value: Encodable>(
  _ entries: [Entry], _ key: KeyPath<Entry, String>, _ value: KeyPath<Entry, Value>
) throws -> [String: JSONValue] {
  Dictionary(try keyed(entries, key, value), uniquingKeysWith: { _, last in last })
}

/// A document's entries as a map from each key, as the document writes it, to its value.
private func documentEntryMap(_ entries: JSONValue) throws -> [String: JSONValue] {
  var map: [String: JSONValue] = [:]
  for entry in try entries.array {
    let parts = try entry.array
    guard parts.count >= 2 else { throw ShapeFailure.shape("an entry with no key and value") }
    map[try parts[0].text] = parts[1]
  }
  return map
}

/// A case of `cases`: the text its query's document is stored as, and what a load keeps of it.
private struct LoadCase {
  let name: String
  let query: KeptQuery
  let text: String
  let kept: [String: JSONValue]
}

extension LoadCase {
  init(_ row: ProtocolData.SessionCacheCasesCasesItem) throws {
    switch row {
    case .resource(let row):
      try self.init(
        name: row.name, query: .resource, text: caseText(row.stored, row.storedText),
        kept: entryMap(row.kept, \.key, \.value))
    case .annotations(let row):
      try self.init(
        name: row.name, query: .annotations, text: caseText(row.stored, row.storedText),
        kept: entryMap(row.kept, \.key, \.value))
    case .annotation(let row):
      try self.init(
        name: row.name, query: .annotation, text: caseText(row.stored, row.storedText),
        kept: entryMap(row.kept, \.key, \.value))
    case .entityTypes(let row):
      try self.init(
        name: row.name, query: .entityTypes, text: caseText(row.stored, row.storedText),
        kept: entryMap(row.kept, \.key, \.value))
    case .tagSchemas(let row):
      try self.init(
        name: row.name, query: .tagSchemas, text: caseText(row.stored, row.storedText),
        kept: entryMap(row.kept, \.key, \.value))
    }
  }
}

/// A case of `writes` or of `refusedWrites`: what its query's cache holds, each key and value, and
/// what a save of it writes: the document's members, its version, and its entries by key.
private struct SaveCase {
  let name: String
  let query: KeptQuery
  let held: [(String, JSONValue)]
  let members: Set<String>
  let version: Int
  let written: [String: JSONValue]
}

extension SaveCase {
  init(_ row: ProtocolData.SessionCacheCasesWritesItem) throws {
    switch row {
    case .resource(let row):
      try self.init(
        name: row.name, query: .resource, held: keyed(row.held, \.key, \.value),
        members: Set(encoded(row.written).object.keys), version: row.written.version,
        written: entryMap(row.written.entries, \.key, \.value))
    case .annotations(let row):
      try self.init(
        name: row.name, query: .annotations, held: keyed(row.held, \.key, \.value),
        members: Set(encoded(row.written).object.keys), version: row.written.version,
        written: entryMap(row.written.entries, \.key, \.value))
    case .annotation(let row):
      try self.init(
        name: row.name, query: .annotation, held: keyed(row.held, \.key, \.value),
        members: Set(encoded(row.written).object.keys), version: row.written.version,
        written: entryMap(row.written.entries, \.key, \.value))
    case .entityTypes(let row):
      try self.init(
        name: row.name, query: .entityTypes, held: keyed(row.held, \.key, \.value),
        members: Set(encoded(row.written).object.keys), version: row.written.version,
        written: entryMap(row.written.entries, \.key, \.value))
    case .tagSchemas(let row):
      try self.init(
        name: row.name, query: .tagSchemas, held: keyed(row.held, \.key, \.value),
        members: Set(encoded(row.written).object.keys), version: row.written.version,
        written: entryMap(row.written.entries, \.key, \.value))
    }
  }

  init(_ row: ProtocolData.SessionCacheCasesRefusedWritesItem) throws {
    switch row {
    case .resource(let row):
      try self.init(
        name: row.name, query: .resource, held: keyed(row.held, \.key, \.value),
        members: Set(encoded(row.written).object.keys), version: row.written.version,
        written: entryMap(row.written.entries, \.key, \.value))
    case .annotations(let row):
      try self.init(
        name: row.name, query: .annotations, held: keyed(row.held, \.key, \.value),
        members: Set(encoded(row.written).object.keys), version: row.written.version,
        written: entryMap(row.written.entries, \.key, \.value))
    case .annotation(let row):
      try self.init(
        name: row.name, query: .annotation, held: keyed(row.held, \.key, \.value),
        members: Set(encoded(row.written).object.keys), version: row.written.version,
        written: entryMap(row.written.entries, \.key, \.value))
    case .entityTypes(let row):
      try self.init(
        name: row.name, query: .entityTypes, held: keyed(row.held, \.key, \.value),
        members: Set(encoded(row.written).object.keys), version: row.written.version,
        written: entryMap(row.written.entries, \.key, \.value))
    case .tagSchemas(let row):
      try self.init(
        name: row.name, query: .tagSchemas, held: keyed(row.held, \.key, \.value),
        members: Set(encoded(row.written).object.keys), version: row.written.version,
        written: entryMap(row.written.entries, \.key, \.value))
    }
  }
}

private func keepingClient(
  over storage: any SessionStorage, keys: StoredKeys,
  clock: any Clock<Duration> = ContinuousClock()
) async throws -> XynologClient {
  try await XynologClient(
    transport: ProbeTransport(channels: bridgedChannels),
    timing: ClientTiming(),
    persistence: CachePersistence(storage: storage, kbId: kbId, personKey: keys.person),
    clock: clock)
}

/// What a new client over `storage` holds of `query`: each key as its document writes it, and
/// the value.
private func loaded(
  _ query: KeptQuery, from storage: MemorySessionStorage, keys: StoredKeys, _ name: String
) async throws -> [String: JSONValue] {
  let client = try await keepingClient(over: storage, keys: keys)
  defer { client.dispose() }
  let live = client.live
  var held: [String: JSONValue] = [:]
  switch query {
  case .resource:
    for key in await live.resources.keys() {
      held[key.value] = try encoded(try #require(await live.resources.get(key)))
    }
  case .annotations:
    for key in await live.annotations.keys() {
      held[key.value] = try encoded(try #require(await live.annotations.get(key)))
    }
  case .annotation:
    for key in await live.details.keys() {
      let annotation = try #require(await live.details.get(key))
      #expect(
        key.resource == targetSource(annotation.target),
        "\(name): a kept annotation is of the resource its target is")
      held[key.annotation.value] = try encoded(annotation)
    }
  case .entityTypes:
    if let value = await live.entityTypes.snapshot() { held[keys.whole] = try encoded(value) }
  case .tagSchemas:
    if let value = await live.tagSchemas.snapshot() { held[keys.whole] = try encoded(value) }
  }
  return held
}

/// Hold `value` as `key`'s in `query`'s cache, as its answer would.
private func hold(
  _ query: KeptQuery, _ key: String, _ value: JSONValue, in live: LiveQueries, keys: StoredKeys
) async throws {
  switch query {
  case .resource:
    try await live.resources.set(
      try decoded(ResourceId.self, encoded(key)), value: try decoded(KeptResource.self, value))
  case .annotations:
    try await live.annotations.set(
      try decoded(ResourceId.self, encoded(key)), value: try decoded(KeptAnnotations.self, value))
  case .annotation:
    let annotation = try decoded(KeptAnnotation.self, value)
    try await live.details.set(
      LiveQueries.AnnotationKey(
        resource: targetSource(annotation.target),
        annotation: try decoded(AnnotationId.self, encoded(key))),
      value: annotation)
  case .entityTypes:
    #expect(key == keys.whole)
    try await live.entityTypes.replace(.ready(value: decoded(KeptEntityTypes.self, value)))
  case .tagSchemas:
    #expect(key == keys.whole)
    try await live.tagSchemas.replace(.ready(value: decoded(KeptTagSchemas.self, value)))
  }
}

/// Hold each of a case's `held` entries in its query's cache.
private func holdAll(_ save: SaveCase, in live: LiveQueries, keys: StoredKeys) async throws {
  for (key, value) in save.held {
    try await hold(save.query, key, value, in: live, keys: keys)
  }
}

/// Whether `text`, the document a save wrote, is a case's `written`: its entries compared as a
/// map, and each stamp a whole number of at least 0.
private func expectWritten(_ text: String, _ save: SaveCase) throws {
  let name = save.name
  let document = try JSONDecoder().decode(JSONValue.self, from: Data(text.utf8)).object
  #expect(Set(document.keys) == save.members, "\(name)")
  #expect(try required(document, "version") == .number(Double(save.version)), "\(name)")
  let entries = try required(document, "entries")
  #expect(try documentEntryMap(entries) == save.written, "\(name)")
  for entry in try entries.array {
    let parts = try entry.array
    guard parts.count == 3, case .number(let stamp) = parts[2] else {
      Issue.record("\(name): an entry is a key, a value and a stamp")
      continue
    }
    #expect(
      stamp >= 0 && stamp.rounded() == stamp, "\(name): a stamp is a whole number of at least 0")
  }
}

private struct StorageRefusal: Error {}

/// A storage in memory that refuses the first write under `refusedKey`, and takes every other.
private final class RefusingFirstWrite: SessionStorage {
  private let kept = MemorySessionStorage()
  private let refusedKey: String
  private let refusal = Mutex(false)

  init(_ refusedKey: String) { self.refusedKey = refusedKey }

  /// Whether it has refused that write.
  var refused: Bool { refusal.withLock { $0 } }

  func get(_ key: String) throws -> String? { kept.get(key) }

  func set(_ key: String, _ value: String) throws {
    let refuse =
      key == refusedKey
      && refusal.withLock { done in
        defer { done = true }
        return !done
      }
    if refuse { throw StorageRefusal() }
    kept.set(key, value)
  }

  func delete(_ key: String) throws { kept.delete(key) }

  func update(_ key: String, _ change: @Sendable (String?) throws -> String?) throws {
    try kept.update(key, change)
  }

  func subscribe(_ key: String) -> AsyncStream<String?>? { kept.subscribe(key) }
}

@Test func aLoadKeepsWhatEverySharedCaseKeeps() async throws {
  let keys = try StoredKeys()
  let rows = try ProtocolData.sessionCacheCases(Checkout.tree).cases
  #expect(!rows.isEmpty, "the shared cache cases hold cases")
  for row in try rows.map(LoadCase.init) {
    let storage = MemorySessionStorage()
    storage.set(keys.document(row.query), row.text)
    let held = try await loaded(row.query, from: storage, keys: keys, row.name)
    #expect(held == row.kept, "\(row.name)")
  }
}

@Test func aSaveWritesWhatEverySharedCaseWrites() async throws {
  let keys = try StoredKeys()
  let rows = try ProtocolData.sessionCacheCases(Checkout.tree).writes
  #expect(!rows.isEmpty, "the shared cache cases hold writes")
  for row in try rows.map(SaveCase.init) {
    let storage = MemorySessionStorage()
    let client = try await keepingClient(over: storage, keys: keys)
    try await holdAll(row, in: client.live, keys: keys)
    client.dispose()
    let text = try #require(
      storage.get(keys.document(row.query)), "\(row.name): a document is written")
    try expectWritten(text, row)
  }
}

@Test func aRefusedSaveStaysOwedAndDisposalWritesWhatEverySharedCaseWrites() async throws {
  let keys = try StoredKeys()
  let rows = try ProtocolData.sessionCacheCases(Checkout.tree).refusedWrites
  #expect(!rows.isEmpty, "the shared cache cases hold refusedWrites")
  for row in try rows.map(SaveCase.init) {
    let storage = RefusingFirstWrite(keys.document(row.query))
    let clock = TestClock()
    let client = try await keepingClient(over: storage, keys: keys, clock: clock)
    try await holdAll(row, in: client.live, keys: keys)
    try await withinTestDeadline {
      while !storage.refused {
        clock.advance(by: .milliseconds(Timings.saveDebounceMs))
        await Task.yield()
      }
    }
    #expect(
      try storage.get(keys.document(row.query)) == nil, "\(row.name): the refusal wrote nothing")
    #expect(client.keeping?.pending == true, "\(row.name): the save is owed after the refusal")
    client.dispose()
    let text = try #require(
      try storage.get(keys.document(row.query)),
      "\(row.name): disposal's flush writes the document")
    try expectWritten(text, row)
  }
}

@Test func aLoadOfPlacesKeepsWhatEverySharedCaseKeeps() throws {
  let keys = try StoredKeys()
  let rows = try ProtocolData.sessionCacheCases(Checkout.tree).places
  #expect(!rows.isEmpty, "the shared cache cases hold places")
  for row in rows {
    let storage = MemorySessionStorage()
    storage.set(keys.places, try caseText(row.stored, row.storedText))
    let places = try #require(
      KeptQueries(
        CachePersistence(storage: storage, kbId: kbId, personKey: keys.person),
        clock: ContinuousClock()
      ).attach(keys.person))
    #expect(
      Dictionary(uniqueKeysWithValues: places.value.map { ($0.key.value, $0.value.value) })
        == row.kept, "\(row.name)")
  }
}
