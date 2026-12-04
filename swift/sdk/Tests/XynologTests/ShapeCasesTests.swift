import Foundation
import Testing

@testable import Xynolog

// The reading of a value, held to protocol/specs/src/client/shape-cases.json, the table every
// SDK's reading of a value runs. Each case's value is held to the schema it names, and its first
// fault is the one the case states, or none.

@Test func everyValueHasTheFirstFaultItsCaseStates() throws {
  let cases = try required(Spec.read("client/shape-cases.json").object, "cases").array
  #expect(!cases.isEmpty, "shape-cases.json states no case")
  for value in cases {
    let row = try value.object
    let why = try required(row, "why").text
    let schema = try required(row, "schema").text
    try #require(requiredSchemas[schema] != nil, "the table has no schema \(schema): \(why)")
    var stated: Fault?
    if row["refused"] == .bool(true) {
      let reason = try required(row, "reason").text
      stated = Fault(
        member: try required(row, "member").text,
        reason: try #require(FrameRefusalReason(rawValue: reason), "no reason is \(reason)"))
    }
    #expect(faultOf(schema, try required(row, "value")) == stated, "\(why)")
  }
}

/// What the schema `schema`, its file under specs/src, states is a code (`x-xynolog-codes`): each
/// vocabulary it names, by its member, empty for the value itself.
func codedMembers(_ schema: String) throws -> [(member: String, names: [String])] {
  let files = try Spec.jsonFiles("protocol/specs/src").filter {
    $0.lastPathComponent == schema + ".json"
  }
  guard files.count == 1 else {
    throw SpecFailure.shape("the schema \(schema) is the file of \(files.count) files, not one")
  }
  let stated = try JSONDecoder().decode(JSONValue.self, from: Data(contentsOf: files[0])).object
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
  for value in try required(Spec.read("client/shape-cases.json").object, "cases").array {
    let row = try value.object
    let why = try required(row, "why").text
    let stated = try required(row, "value")
    let refusedAt = try row["refused"] == .bool(true) ? required(row, "member").text : nil
    for (member, names) in try codedMembers(try required(row, "schema").text) {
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
