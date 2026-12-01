import Xynolog

// A case's `timing`, whose rows a driver reads by name into the records it builds: a name none of
// them holds is the suite's mistake.

extension Dictionary where Key == String, Value == JSONValue {
  /// The rows `timing` states: none when it is not stated.
  func timingRows() throws -> [String: JSONValue] {
    self["timing"] == nil ? [:] : try object("timing")
  }
  /// A whole number that is not negative.
  func amount(_ key: String) throws -> Int {
    let amount = try integer(key)
    guard amount >= 0 else { throw Misuse(description: "\(key) must not be negative") }
    return amount
  }
}

/// Sets each of `rows` that `table` holds, by its name, at the member of `holder` the table says;
/// the rows it does not hold.
func setting<Holder>(
  _ holder: inout Holder, _ table: [String: PartialKeyPath<Holder> & Sendable],
  from rows: [String: JSONValue]
) throws -> [String: JSONValue] {
  var rest: [String: JSONValue] = [:]
  for (name, row) in rows {
    guard let member = table[name] else {
      rest[name] = row
      continue
    }
    switch member {
    case let member as WritableKeyPath<Holder, Int>:
      holder[keyPath: member] = try rows.amount(name)
    case let member as WritableKeyPath<Holder, Int?>:
      holder[keyPath: member] = try rows.amount(name)
    case let member as WritableKeyPath<Holder, RetryBudget>:
      let budget = try rows.object(name)
      holder[keyPath: member] = RetryBudget(
        attempts: try budget.amount("attempts"),
        initialDelayMs: try budget.amount("initialDelayMs"),
        maxDelayMs: try budget.amount("maxDelayMs"))
    default: throw Misuse(description: "This driver reads no timing of \(name)'s kind")
    }
  }
  return rest
}

/// The client's and its transport's timing with each of `rows` that either holds, and the rows
/// neither holds.
func timings(_ rows: [String: JSONValue]) throws -> (
  client: ClientTiming, transport: TransportTiming, rest: [String: JSONValue]
) {
  var client = ClientTiming()
  var transport = TransportTiming()
  let rest = try setting(
    &transport, TransportTiming.timingRows,
    from: setting(&client, ClientTiming.timingRows, from: rows))
  return (client, transport, rest)
}

/// Refuses each of `rows`, a timing no record of the driver's holds, as the suite's mistake.
func refuseUnheld(_ rows: [String: JSONValue]) throws {
  if let name = rows.keys.sorted().first {
    throw Misuse(description: "Unknown timing override \(name)")
  }
}
