import Foundation
import Testing

@testable import Xynolog

private func resolved(_ value: JSONValue, names: [String: JSONValue]) throws -> JSONValue? {
  switch value {
  case .object(let object):
    if let key = object["$var"] { return names[try key.text] }
    if let joined = object["$join"] {
      var text = ""
      for item in try joined.array {
        guard let value = try resolved(item, names: names) else { return nil }
        switch value {
        case .string(let part): text += part
        case .number(let number):
          text += number.rounded() == number ? String(Int(number)) : String(number)
        default: throw SpecFailure.shape("join contains a non-scalar")
        }
      }
      return .string(text)
    }
    var result: [String: JSONValue] = [:]
    for (key, member) in object {
      guard let value = try resolved(member, names: names) else { return nil }
      result[key] = value
    }
    return .object(result)
  case .array(let list):
    var result: [JSONValue] = []
    for item in list {
      guard let value = try resolved(item, names: names) else { return nil }
      result.append(value)
    }
    return .array(result)
  case .string("_"): return nil
  default: return value
  }
}
private func frames(
  _ value: JSONValue, names: inout [String: JSONValue], found: inout [(String, JSONValue)]
) throws {
  switch value {
  case .object(let object):
    // A frame a carry step writes is one the gateway never sends: it is written for a client to
    // refuse, and its case holds the refusal.
    if case .string("carry")? = object["backend"] { return }
    if let bindings = object["let"] {
      for (key, value) in try bindings.object {
        if let resolved = try resolved(value, names: names) { names[key] = resolved }
      }
    }
    if let channel = object["channel"], let raw = object["payload"],
      let payload = try resolved(raw, names: names)
    {
      found.append((try channel.text, payload))
    }
    // Steps are arrays. An object's members do not impose another execution order.
    for key in object.keys.sorted() {
      if let value = object[key] { try frames(value, names: &names, found: &found) }
    }
  case .array(let list): for item in list { try frames(item, names: &names, found: &found) }
  default: break
  }
}
/// The members of `read` that `written` leaves out, by path.
private func leftOut(_ read: JSONValue, _ written: JSONValue, at path: String = "$") -> [String] {
  switch (read, written) {
  case (.object(let before), .object(let after)):
    return before.keys.sorted().flatMap { key -> [String] in
      guard let kept = after[key], let value = before[key] else { return ["\(path).\(key)"] }
      return leftOut(value, kept, at: "\(path).\(key)")
    }
  case (.array(let before), .array(let after)) where before.count == after.count:
    return before.indices.flatMap { leftOut(before[$0], after[$0], at: "\(path)[\($0)]") }
  default: return []
  }
}
/// `value` without each member a gateway stamps (its name begins `_`) that `schema` does not name,
/// as a bus leaves it out before it reads a payload.
private func unstamped(_ value: JSONValue, _ schema: String) throws -> JSONValue {
  guard let shape = requiredSchemas[schema] else {
    throw SpecFailure.shape("\(schema) is no schema of the table")
  }
  guard case .object(let members) = value else { return value }
  return .object(members.filter { !$0.key.hasPrefix("_") || shape.members?[$0.key] != nil })
}
/// What a payload the corpus states to see a client turn it away is read as: refused, or read
/// without the members at the paths named, a code it does not recognize, which a reader leaves out.
private enum TurnedAway: Equatable {
  case refused
  case readWithout(Set<String>)
}

@Test func corpusPayloadsRoundTripThroughGeneratedModels() throws {
  let channels = try required(Spec.read("bus/registry.json").object, "channels").array
  var payloads: [String: (String, Bool)] = [:]
  for raw in channels {
    let row = try raw.object
    let name = try required(row, "channel").text
    let shape = try required(row, "shape").text
    switch shape {
    case "schema", "envelope":
      payloads[name] = (try required(row, "schema").text, shape == "envelope")
    case "storedEvent": payloads[name] = (try required(row, "payload").text, false)
    case "empty", "void": break
    default: throw SpecFailure.shape("unknown channel shape \(shape)")
    }
  }
  // Each payload the corpus states to see a client turn it away, in the file it is in, and what it
  // is read as. Each must be found, and be read as it says.
  let turnedAway: [(file: String, payload: JSONValue, read: TurnedAway)] = [
    // A failure's code no client knows: the request is rejected (errors/codes.json, busRequest's
    // unrecognizedFailure), and the failure is its channel's.
    (
      "failure-codes.json",
      .object(["message": .string("a code from the future"), "code": .string("not-invented-yet")]),
      .readWithout(["$.code"])
    ),
    // A failure with no words, which the case expects every client to refuse.
    ("failure-codes.json", .object(["code": .string("not-found")]), .refused),
    // A reply missing what its schema requires, which the case expects a client to refuse.
    (
      "malformed-reply.json",
      .object([
        "response": .object([
          "status": .string("running"), "params": .object(["resourceId": .string("r1")]),
        ])
      ]),
      .refused
    ),
  ]
  var turned: Set<Int> = []
  var held = 0
  for directory in [
    "protocol/conformance/sdk/wire", "protocol/conformance/sdk/live", "protocol/conformance/worker",
  ] {
    for file in try Spec.jsonFiles(directory) {
      let value = try JSONDecoder().decode(JSONValue.self, from: Data(contentsOf: file))
      var names = Dictionary(
        uniqueKeysWithValues: ["r1", "r2", "r3", "a1", "a2"].map { ($0, JSONValue.string($0)) })
      for name in ["client", "participant"] {
        names[name] = .string("did:web:example.org:users:" + name)
      }
      var found: [(String, JSONValue)] = []
      try frames(value, names: &names, found: &found)
      for (channel, payload) in found {
        guard let (schema, enveloped) = payloads[channel] else { continue }
        let stated = "\(file.lastPathComponent) \(channel)"
        let input: JSONValue
        if enveloped {
          guard let response = try payload.object["response"] else { continue }
          input = response
        } else {
          input = payload
        }
        let index = turnedAway.firstIndex {
          $0.file == file.lastPathComponent && $0.payload == payload
        }
        if let index { turned.insert(index) }
        let expected = index.map { turnedAway[$0].read }
        let sent = try unstamped(input, schema)
        guard let asRead = read(sent, as: Shape(ref: schema)) else {
          #expect(expected == .refused, "\(stated): \(sent) was refused as a \(schema)")
          continue
        }
        if expected == .refused {
          Issue.record("\(stated): \(sent) is said to be refused, and was read as a \(schema)")
          continue
        }
        let readWithout: Set<String>
        if case .readWithout(let paths)? = expected { readWithout = paths } else { readWithout = [] }
        #expect(Set(leftOut(sent, asRead)) == readWithout, "\(stated): \(sent) read as \(asRead)")
        held += 1
        do {
          let back = try roundTripModel(schema, asRead)
          #expect(back == asRead, "\(stated): \(asRead) was written back as \(back)")
        } catch { Issue.record("\(stated) as \(schema): \(error)") }
      }
    }
  }
  #expect(turned == Set(turnedAway.indices), "a payload said to be turned away was not found")
  #expect(held >= 150, "corpus walk checked only \(held) payloads")
}
