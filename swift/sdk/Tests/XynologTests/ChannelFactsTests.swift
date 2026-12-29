import Foundation
import Testing
import XynologProtocolData

@testable import Xynolog

// What the SDK says of each channel, against protocol/specs/src/bus/registry.json: `channelFacts`
// holds what the registry states of every channel, how each is delivered
// (protocol/contract/TRANSPORT-CONTRACT.md § Delivery) and the stamps its payload's schema declares;
// and each set of channels names those the registry does, in its event map's order.

/// What of a component's schema says which stamps a payload declares.
private struct Declares: Decodable {
  let ref: String?
  let properties: [String: JSONValue]?
  let allOf: [Declares]?
  let anyOf: [Declares]?
  let oneOf: [Declares]?
  private enum CodingKeys: String, CodingKey {
    case ref = "$ref"
    case properties, allOf, anyOf, oneOf
  }
}

private struct Schemas: Decodable {
  let definitions: [String: Declares]

  /// The stamps `component` declares.
  func stamps(of component: String) throws -> Set<String> {
    try stamps(try #require(definitions[component], "\(component) is no component schema"))
  }
  /// The properties of `schema` whose names begin `_`, and those of each schema it refers to or is
  /// composed of.
  private func stamps(_ schema: Declares) throws -> Set<String> {
    if let ref = schema.ref {
      return try stamps(of: ref.replacingOccurrences(of: "#/definitions/", with: ""))
    }
    var declared = Set((schema.properties ?? [:]).keys.filter { $0.hasPrefix("_") })
    for part in [schema.allOf, schema.anyOf, schema.oneOf].compactMap({ $0 }).joined() {
      declared.formUnion(try stamps(part))
    }
    return declared
  }
}

/// What the registry states of a channel's payload.
private struct Stated {
  let channel: String
  let shape: ChannelShape
  let validate: String?
  /// The component a frame of it is read as, where it is one.
  let component: String?
}

private func stated(_ item: ProtocolData.BusRegistryChannelsItem) -> Stated {
  switch item {
  case .schema(let row):
    return Stated(
      channel: row.channel, shape: .schema(component: row.schema), validate: row.validate,
      component: row.schema)
  case .envelope(let row):
    return Stated(
      channel: row.channel, shape: .envelope(component: row.schema), validate: row.validate,
      component: nil)
  case .storedEvent(let row):
    let kind: RecordStreamKind =
      switch row.stream.kind {
      case .resource: .resource
      case .vocabulary: .vocabulary
      case .principal: .principal
      case .conversation: .conversation
      }
    return Stated(
      channel: row.channel,
      shape: .storedEvent(
        payload: row.payload, enriched: row.enriched,
        stream: RecordStream(kind: kind, namedBy: row.stream.namedBy)), validate: row.validate,
      component: row.enriched ? "EnrichedResourceEvent" : "StoredEventResponse")
  case .void(let row):
    return Stated(channel: row.channel, shape: .void, validate: row.validate, component: nil)
  case .empty(let row):
    return Stated(channel: row.channel, shape: .empty, validate: row.validate, component: nil)
  }
}

/// The value whose list names `channel`, where one does.
private func placed<Value>(_ channel: String, _ lists: [(Value, [String])]) -> Value? {
  lists.first { $0.1.contains(channel) }?.0
}

extension ProtocolData.BusRegistryTable {
  fileprivate var replies: [String] { operations.flatMap { [$0.result, $0.failure] } }

  /// Who may emit `channel`: whom `mayEmit` names, the role that answers for a reply no role lists,
  /// and nobody for one that never leaves a process.
  fileprivate func emitter(of channel: String) throws -> MayEmit {
    if mayEmit.anyone.contains(channel) { return .anyone }
    if mayEmit.nobody.contains(channel) || inProcess.channels.contains(channel) { return .nobody }
    if let listed = mayEmit.roles.first(where: { $0.channels.contains(channel) }) {
      return .role(listed.role)
    }
    try #require(replies.contains(channel), "mayEmit says nothing of \(channel)")
    return .role(mayEmit.replies)
  }
}

@Test func eachChannelsFactsAreTheRegistrys() throws {
  let registry = try ProtocolData.busRegistry(Checkout.tree)
  let schemas = try readJSON(Schemas.self, from: Data(SchemaTexts.serviceSchemas.utf8))
  let replies = Set(registry.replies)
  #expect(channelFacts.count == registry.channels.count)
  var stamped = false
  for item in registry.channels {
    let row = stated(item)
    let channel = row.channel
    let facts = try #require(channelFacts[channel], "\(channel) has no facts")
    #expect(facts.shape == row.shape, "\(channel)")
    #expect(facts.validate == row.validate, "\(channel)")
    #expect(
      facts.kind
        == placed(channel, [(.command, registry.kind.command), (.event, registry.kind.event)]),
      "\(channel)")
    let audience = registry.audience
    #expect(
      facts.audience
        == placed(
          channel,
          [
            (.everyone, audience.everyone), (.scoped, audience.scoped),
            (.declared, audience.declared),
          ]), "\(channel)")
    #expect(
      facts.effect
        == placed(channel, [(.writes, registry.effect.writes), (.reads, registry.effect.reads)]),
      "\(channel)")
    let inProcess = registry.inProcess.channels.contains(channel)
    #expect(facts.inProcess == inProcess, "\(channel)")
    #expect(try facts.mayEmit == registry.emitter(of: channel), "\(channel)")
    #expect(facts.instrument == registry.instrument.takes.contains(channel), "\(channel)")
    let delivery: ChannelDelivery? =
      if inProcess {
        nil
      } else if replies.contains(channel) {
        .correlated
      } else if case .storedEvent = row.shape, audience.scoped.contains(channel) {
        .positioned
      } else {
        .passing
      }
    #expect(facts.delivery == delivery, "\(channel)")
    let stamps = try row.component.map(schemas.stamps(of:)) ?? []
    #expect(facts.stamps == stamps, "\(channel)")
    stamped = stamped || stamps.contains(registry.stamps.emitter)
  }
  #expect(stamped, "no channel's payload declares who emitted it: no schema was read")
}

@Test func eachSetOfChannelsIsTheRegistrysInTheOrderOfItsEventMap() throws {
  let registry = try ProtocolData.busRegistry(Checkout.tree)
  let recorded = registry.channels.compactMap { item in
    if case .storedEvent(let row) = item { row.channel } else { nil }
  }
  for (name, listed, members) in [
    ("bridgedChannels", bridgedChannels, registry.replies + registry.audience.everyone),
    ("resourceScopedChannels", resourceScopedChannels, registry.audience.scoped),
    ("persistedEventTypes", persistedEventTypes, recorded),
  ] {
    #expect(!members.isEmpty, "\(name)")
    #expect(listed == registry.channelOrder.eventMap.filter(members.contains), "\(name)")
  }
  #expect(
    Operations.limits.map(\.request.name)
      == registry.operations.map(\.request).filter { $0.hasSuffix(":limits-requested") })
}
