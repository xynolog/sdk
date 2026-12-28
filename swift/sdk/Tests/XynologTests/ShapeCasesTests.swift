import Foundation
import Testing
import XynologProtocolData

@testable import Xynolog

// The reading of a value, held to protocol/specs/src/client/shape-cases.json, the table every
// SDK's reading of a value runs. Each case's value is held to the schema it names, and its first
// fault is the one the case states, or none.

/// What a case states: why, the schema it holds its value to, its value, and the first fault of
/// that value, none where it accepts it.
private func statement(
  of row: ProtocolData.ClientShapeCasesCasesItem
) throws -> (why: String, schema: String, value: JSONValue, fault: Fault?) {
  switch row {
  case .shapeAccepted(let accepted): return (accepted.why, accepted.schema, accepted.value, nil)
  case .shapeRefused(let refused):
    let reason = try decoded(FrameRefusalReason.self, encoded(refused.reason))
    let fault = Fault(member: refused.member, reason: reason)
    return (refused.why, refused.schema, refused.value, fault)
  }
}

@Test func everyValueHasTheFirstFaultItsCaseStates() throws {
  let cases = try ProtocolData.clientShapeCases(Checkout.tree).cases
  #expect(!cases.isEmpty, "the table states no case")
  for row in cases {
    let (why, schema, value, fault) = try statement(of: row)
    try #require(requiredSchemas[schema] != nil, "the table has no schema \(schema): \(why)")
    #expect(faultOf(schema, value) == fault, "\(why)")
  }
}

/// What the schema `schema`, the one $id that names it, states is a code (`x-xynolog-codes`):
/// each vocabulary it names, by its member, empty for the value itself.
func codedMembers(_ schema: String) throws -> [(member: String, names: [String])] {
  let ids = ProtocolData.schemaIds.filter {
    URL(string: $0)?.deletingPathExtension().lastPathComponent == schema
  }
  guard ids.count == 1 else {
    throw ShapeFailure.shape("the schema \(schema) is named by \(ids.count) $ids, not one")
  }
  let stated = try ProtocolData.schema(Checkout.tree, ids[0]).object
  let properties = try stated["properties"].map { try $0.object } ?? [:]
  let members = [("", JSONValue.object(stated))] + properties.map { ($0.key, $0.value) }
  return try members.compactMap { member, held in
    guard case .object(let fields) = held, let names = fields["x-xynolog-codes"] else {
      return nil
    }
    let vocabularies = try names.array.map { try $0.text }
    return (member, vocabularies)
  }
}

/// Each case's text that its schema states is a code (`x-xynolog-codes`) is one of the codes
/// `codeVocabularies` gives the vocabularies the keyword names, unless the case refuses it there.
@Test func everyCodeIsOneOfTheCodesOfTheVocabulariesItsSchemaNames() throws {
  var held = 0
  for row in try ProtocolData.clientShapeCases(Checkout.tree).cases {
    let (why, schema, stated, fault) = try statement(of: row)
    let refusedAt = fault?.member
    for (member, names) in try codedMembers(schema) {
      let at: JSONValue? = member.isEmpty ? stated : (try? stated.object)?[member]
      guard case .string(let code)? = at else { continue }
      held += 1
      let isCode = try names.contains { name in
        let codes = try #require(codeVocabularies[name], "no vocabulary is \(name)")
        return codes.contains(code)
      }
      #expect(isCode != (refusedAt == member), "\(why): \(code) is a code of \(names)")
    }
  }
  #expect(held > 0, "no case's schema states x-xynolog-codes")
}
