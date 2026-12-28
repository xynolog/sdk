import Foundation
import Testing
import XynologProtocolData

@testable import Xynolog

/// The name of the channel `row` of the bus registry registers.
private func channelName(_ row: ProtocolData.BusRegistryChannelsItem) -> String {
  switch row {
  case .schema(let row): row.channel
  case .envelope(let row): row.channel
  case .storedEvent(let row): row.channel
  case .void(let row): row.channel
  case .empty(let row): row.channel
  }
}

@Test func everyChannelARefreshIsOnIsABusChannel() throws {
  let channels = Set(try ProtocolData.busRegistry(Checkout.tree).channels.map(channelName))
  for row in try ProtocolData.clientRefresh(Checkout.tree).refresh {
    switch row {
    case .on(let row): #expect(channels.contains(row.on), "\(row.on)")
    case .stream: break
    }
  }
}

/// What a live query's cache holds, as client/refresh.json's `value` names it: a component, and
/// the members within it that the value is, outermost first.
private struct HeldValue: Equatable, CustomStringConvertible {
  let component: String
  let members: [String]

  var description: String { ([component] + members).joined(separator: ".") }
}

/// What `reference` names: the component of its file, and each member its pointer passes,
/// `#/properties/a/properties/b` passing a, then b.
private func heldValue(_ reference: String) throws -> HeldValue {
  let parts = reference.split(separator: "#", omittingEmptySubsequences: false).map(String.init)
  guard parts.count <= 2 else { throw ShapeFailure.shape("\(reference) is no reference") }
  let component = URL(fileURLWithPath: parts[0]).deletingPathExtension().lastPathComponent
  guard parts.count == 2 else { return HeldValue(component: component, members: []) }
  let way = parts[1].split(separator: "/", omittingEmptySubsequences: false).map(String.init)
  guard way.first == "", way.count % 2 == 1 else {
    throw ShapeFailure.shape("\(reference) is no way through members")
  }
  var members: [String] = []
  for index in stride(from: 1, to: way.count, by: 2) {
    guard way[index] == "properties" else {
      throw ShapeFailure.shape("\(reference) passes \(way[index]), which is no member")
    }
    members.append(way[index + 1])
  }
  return HeldValue(component: component, members: members)
}

/// The component `component`, held by the cache at `cache`: the compiler holds the cache to it.
private func held<Key, Value>(
  _ cache: KeyPath<LiveQueries, Cache<Key, Value>>, _ component: Value.Type
) -> HeldValue {
  HeldValue(component: String(describing: component), members: [])
}

/// The member of the component `Root` that `member` reads, named member by member, outermost
/// first, held by the cache at `cache`: the compiler holds the cache to the member's type.
private func held<Key, Root, Value>(
  _ cache: KeyPath<LiveQueries, Cache<Key, Value>>, _ member: KeyPath<Root, Value>,
  _ names: String...
) -> HeldValue {
  HeldValue(component: String(describing: Root.self), members: names)
}

/// The member of the component `Root` that `member` reads, named member by member, outermost
/// first, held by the query at `query`: the compiler holds the query to the member's type.
private func held<Root, Value>(
  _ query: KeyPath<LiveQueries, Cached<Value>>, _ member: KeyPath<Root, Value>,
  _ names: String...
) -> HeldValue {
  HeldValue(component: String(describing: Root.self), members: names)
}

@Test func everyLiveQueryHoldsTheValueTheRefreshTableNames() throws {
  // Each live query, by its name in client/refresh.json, and what its cache holds.
  let census: [String: HeldValue] = [
    "resource": held(\LiveQueries.resources, ResourceDescriptor.self),
    "annotations": held(\LiveQueries.annotations, GetAnnotationsResponse.self),
    "annotation": held(\LiveQueries.details, Annotation.self),
    "events": held(\LiveQueries.events, \GetEventsResponse.events, "events"),
    "referencedBy": held(\LiveQueries.referencedBy, GetReferencedByResponse.self),
    "conversations": held(\LiveQueries.conversations, ListConversationsResponse.self),
    "conversation": held(\LiveQueries.conversation, Conversation.self),
    "conversationRun": held(\LiveQueries.conversationRun, ConversationRunDetail.self),
    "resources": held(\LiveQueries.listedResources, ListResourcesResponse.self),
    "matchedResources": held(\LiveQueries.matchedResources, MatchResourcesResponse.self),
    "entityTypes": held(
      \LiveQueries.entityTypes, \GetEntityTypesResponse.entityTypes, "entityTypes"),
    "tagSchemas": held(\LiveQueries.tagSchemas, \GetTagSchemasResponse.tagSchemas, "tagSchemas"),
    "engines": held(
      \LiveQueries.engines, \BrowseEnginesResult.response.engines, "response", "engines"),
  ]
  var stated: [String: HeldValue] = [:]
  for row in try ProtocolData.clientRefresh(Checkout.tree).queries {
    switch row {
    case .asks(let row): stated[row.name] = try heldValue(row.value.ref)
    case .reads(let row): stated[row.name] = try heldValue(row.value.ref)
    }
  }
  #expect(Set(census.keys) == Set(stated.keys), "Every live query's value is held here")
  for (name, value) in census {
    #expect(stated[name] == value, "\(name)'s cache holds \(value)")
  }
}
