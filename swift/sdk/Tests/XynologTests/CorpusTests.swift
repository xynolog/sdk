import Foundation
import Testing

@testable import Xynolog

/// `value`, a part of a conformance case, with each `$var` the case has bound in `names` and each
/// `$join` resolved: none where it names one unbound, or a `_`.
func resolvedInCase(_ value: JSONValue, names: [String: JSONValue]) throws -> JSONValue? {
  switch value {
  case .object(let object):
    if let key = object["$var"] { return names[try key.text] }
    if let joined = object["$join"] {
      var text = ""
      for item in try joined.array {
        guard let value = try resolvedInCase(item, names: names) else { return nil }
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
      guard let value = try resolvedInCase(member, names: names) else { return nil }
      result[key] = value
    }
    return .object(result)
  case .array(let list):
    var result: [JSONValue] = []
    for item in list {
      guard let value = try resolvedInCase(item, names: names) else { return nil }
      result.append(value)
    }
    return .array(result)
  case .string("_"): return nil
  default: return value
  }
}
/// A frame a case states, and how the corpus says a client reads its payload.
private struct Found {
  let channel: String
  let payload: JSONValue
  let reading: Reading
}
/// How a client reads a payload, as the `turnedAway` of the step that carries it says: whole when
/// it says nothing; refused; or read without the members at the paths it names, each relative to
/// the payload, the names of the members it is within and its own joined by dots.
private enum Reading: Equatable {
  case whole
  case refused
  case readWithout(Set<String>)

  init(_ marker: ConformanceStepBackendTurnedAway?) throws {
    switch marker {
    case nil: self = .whole
    case .text("refused"): self = .refused
    case .text(let other): throw SpecFailure.shape("a payload turned away as \(other)")
    case .object(let object): self = .readWithout(Set(object.readWithout))
    }
  }
}
private func frames(
  _ value: JSONValue, names: inout [String: JSONValue], found: inout [Found],
  reading: Reading = .whole
) throws {
  switch value {
  case .object(let object):
    // A frame a carry step writes is one the gateway never sends: it is written for a client to
    // refuse, and its case holds the refusal.
    if case .string("carry")? = object["backend"] { return }
    var reading = reading
    if object["backend"] != nil {
      reading = try Reading(decoded(ConformanceStepBackend.self, value).turnedAway)
    }
    if let bindings = object["let"] {
      for (key, value) in try bindings.object {
        if let resolved = try resolvedInCase(value, names: names) { names[key] = resolved }
      }
    }
    if let channel = object["channel"], let raw = object["payload"],
      let payload = try resolvedInCase(raw, names: names)
    {
      found.append(Found(channel: try channel.text, payload: payload, reading: reading))
    }
    // Steps are arrays. An object's members do not impose another execution order.
    for key in object.keys.sorted() {
      if let value = object[key] {
        try frames(value, names: &names, found: &found, reading: reading)
      }
    }
  case .array(let list):
    for item in list { try frames(item, names: &names, found: &found, reading: reading) }
  default: break
  }
}
/// The members of `read` that `written` leaves out, each by the names of the members it is within
/// and its own, joined by dots, from `path`.
private func leftOut(_ read: JSONValue, _ written: JSONValue, at path: [String]) -> [String] {
  switch (read, written) {
  case (.object(let before), .object(let after)):
    return before.keys.sorted().flatMap { key -> [String] in
      guard let kept = after[key], let value = before[key] else {
        return [(path + [key]).joined(separator: ".")]
      }
      return leftOut(value, kept, at: path + [key])
    }
  case (.array(let before), .array(let after)) where before.count == after.count:
    return before.indices.flatMap { leftOut(before[$0], after[$0], at: path) }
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
  var held = 0
  var turnedAway = 0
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
      var found: [Found] = []
      try frames(value, names: &names, found: &found)
      for frame in found {
        let stated = "\(file.lastPathComponent) \(frame.channel)"
        guard let (schema, enveloped) = payloads[frame.channel] else {
          if frame.reading != .whole {
            Issue.record("\(stated): a payload turned away on a channel with no payload")
          }
          continue
        }
        let input: JSONValue
        if enveloped {
          guard let response = try frame.payload.object["response"] else { continue }
          input = response
        } else {
          input = frame.payload
        }
        if frame.reading != .whole { turnedAway += 1 }
        let sent = try unstamped(input, schema)
        guard let asRead = read(sent, as: Shape(ref: schema)) else {
          #expect(frame.reading == .refused, "\(stated): \(sent) was refused as a \(schema)")
          continue
        }
        if frame.reading == .refused {
          Issue.record("\(stated): \(sent) is said to be refused, and was read as a \(schema)")
          continue
        }
        var readWithout: Set<String> = []
        if case .readWithout(let paths) = frame.reading { readWithout = paths }
        #expect(
          Set(leftOut(sent, asRead, at: enveloped ? ["response"] : [])) == readWithout,
          "\(stated): \(sent) read as \(asRead)")
        held += 1
        do {
          let back = try roundTripModel(schema, asRead)
          #expect(back == asRead, "\(stated): \(asRead) was written back as \(back)")
        } catch { Issue.record("\(stated) as \(schema): \(error)") }
      }
    }
  }
  #expect(turnedAway > 0, "the corpus walk met no payload a client turns away")
  #expect(held >= 150, "corpus walk checked only \(held) payloads")
}
