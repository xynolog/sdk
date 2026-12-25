import Foundation
import Synchronization
import Testing
import XynologTesting

@testable import Xynolog

@Test func sessionSignalsDeliverRepeatedNotices() async throws {
  let signals = SessionSignals()
  var reader = signals.sessionEnded.makeAsyncIterator()
  _ = await reader.next()
  signals.notifySessionEnded(.expired)
  signals.notifySessionEnded(.expired)
  signals.dispose()
  #expect(await reader.next()??.reason == .expired)
  #expect(await reader.next()??.reason == .expired)
  if case .some = await reader.next() { Issue.record("Signal did not end") }
}

@Test func stateUnitsRunEverySharedCase() async throws {
  let table = try ProtocolData.clientStateUnits(Checkout.tree)
  let fixtures = try encoded(table.fixtures).object
  let surface = try ProtocolData.clientSurface(Checkout.tree)
  let swiftUnits = Set(surface.stateUnits.compactMap { $0.made["swift"] != nil ? $0.unit : nil })
  var run: Set<String> = []
  var ended: [(name: String, executor: CaseExecutor)] = []
  for value in table.cases {
    let row = try decoded(
      ProtocolData.ClientStateUnitsCasesItem.self, expanded(encoded(value), fixtures: fixtures))
    let kind = row.unit
    guard swiftUnits.contains(kind) else { continue }
    let name = row.case
    // Each case runs on a thread of its own, so its settle sees everything the case made ready.
    let executor = CaseExecutor()
    ended.append(("\(kind): \(name)", executor))
    defer { executor.stop() }
    do {
      try await executor.run {
        let harness = try await StateCase(row, executor: executor)
        var failure: (any Error)?
        do {
          for step in row.steps { try await harness.step(step) }
        } catch {
          failure = error
        }
        await harness.close()
        if let failure { throw failure }
      }
      run.insert(kind)
    } catch {
      Issue.record("\(kind): \(name) — \(error)")
    }
  }
  // A job is late only once its case's thread has ended, so each case is held to none once every
  // case has run: the longest any could take to come.
  for (name, executor) in ended {
    #expect(executor.late == 0, "\(name) — jobs made ready after the case ended")
  }
  // Cache and session are held by their own case tables.
  #expect(run == swiftUnits.subtracting(["cache", "session"]))
}

private final class StateCaseHeard: Sendable {
  private let frames = Mutex<[Carried]>([])

  func append(_ carried: Carried) { frames.withLock { $0.append(carried) } }

  func take() -> [Carried] {
    frames.withLock { frames in
      let taken = frames
      frames.removeAll()
      return taken
    }
  }
}

private final class StateCase {
  let name: String
  let client: XynologClient
  let wire: StateCaseWire
  let clock = TestClock()
  let search = StateCaseSearch()
  let units: [String: StateCaseUnit]
  let heard = StateCaseHeard()
  let listening: Task<Void, Never>
  let executor: CaseExecutor

  init(_ row: ProtocolData.ClientStateUnitsCasesItem, executor: CaseExecutor) async throws {
    self.name = "\(row.unit): \(row.case)"
    self.executor = executor
    let clock = clock
    let search = search
    let wire = try StateCaseWire(encoded(row.transport).object, clock: clock)
    self.wire = wire
    let client = try await XynologClient(
      transport: wire.transport, timing: ClientTiming(), clock: clock)
    self.client = client
    let heard = heard
    let frames = client.bus.listen(row.listen ?? [])
    listening = spawn {
      do {
        for try await carried in frames { heard.append(carried) }
      } catch {}
    }
    units = try row.made.mapValues {
      try StateCaseUnit(
        row.unit, options: encoded($0).object, client: client, clock: clock, search: search)
    }
  }

  /// Disposes the case and lets what that makes ready run, then holds it to having run all its
  /// work on its executor.
  func close() async {
    for subject in units.values { subject.unit.dispose() }
    listening.cancel()
    client.dispose()
    await settle()
    #expect(clock.strays == 0, "\(name) — sleeps begun off the case's executor")
    #expect(wire.transport.strays == 0, "\(name) — wire calls made off the case's executor")
    #expect(search.strays == 0, "\(name) — searches asked off the case's executor")
  }

  /// Lets what is ready run, and what that makes ready, until nothing more is. Time in the case
  /// moves only when the scripted clock does.
  private func settle() async { await executor.settle() }

  /// Settles, then moves the clock by `duration` to each instant a sleeper waits for in turn,
  /// settling after each, as what falls due runs to its end.
  private func pass(_ duration: Duration) async {
    let until = clock.now.advanced(by: duration)
    await settle()
    while clock.wakeNext(through: until) { await settle() }
  }

  func step(_ step: ProtocolData.ClientStateUnitsStepsItem) async throws {
    switch step {
    case .string:
      await settle()
    case .pass(let step):
      await pass(try stateCaseDuration(encoded(step.pass)))
    case .say(let step):
      client.bus.receive(
        try frame(on: step.say, correlationId: step.correlationId, payload: step.payload))
    case .deliver(let step):
      wire.transport.deliver(
        try frame(on: step.deliver, correlationId: step.correlationId, payload: step.payload))
    case .answer(let step):
      await settle()
      try await wire.reply(
        to: step.answer, nth: step.nth, on: step.reply, payload: step.payload.object,
        bus: client.bus)
    case .queueReply(let step):
      try wire.queue(step.queueReply, step.response.object)
    case .invoke(let step):
      try subject(step.of).invoke(step.invoke, args: step.args)
    case .expect(let step):
      try checkState(step.expect)
    case .ended(let step):
      for (unit, members) in step.ended {
        for member in members {
          let reading = try state(unit, member)
          #expect(try await reading.ended(), "\(name) — \(unit).\(member) should end")
        }
      }
    case .dispose(let step):
      try subject(step.dispose).unit.dispose()
    case .reopen:
      wire.transport.state.set(.reconnecting)
      wire.transport.state.set(.open)
    case .sentPayloads(let step):
      await settle()
      let requests = sentRequests(step.sent)
      check(.array(requests.map { .object($0.payload) }), .array(step.payloads), step.sent)
    case .sentCount(let step):
      await settle()
      #expect(sentRequests(step.sent).count == step.count, "\(name) — \(step.sent)")
    case .nothingSent:
      #expect(wire.transport.calls.isEmpty, "\(name) — nothing sent")
    case .heard(let step):
      await settle()
      checkHeard(step.heard)
    case .busDestroyed(let step):
      let open = (try? client.bus.emit(Channels.yieldClone, BusEmptyPayload())) != nil
      #expect(!open == step.busDestroyed, "\(name) — client bus")
    case .searched(let step):
      check(try encoded(search.queries), try encoded(step.searched), "search queries")
    case .answerSearch(let step):
      try search.answer(step.answerSearch, with: step.results)
    }
  }

  /// A frame on `channel`, as the case says it or delivers it.
  private func frame(on channel: String, correlationId: String?, payload: JSONValue) throws
    -> Carried
  {
    .frame(
      ReceivedFrame(channel: channel, correlationId: correlationId, payload: try payload.object))
  }

  /// The requests the case's client has sent on `channel`.
  private func sentRequests(_ channel: String) -> [Call] {
    wire.transport.calls.filter { $0.via == "request" && $0.name == channel }
  }

  private func checkState(_ expected: [String: [String: JSONValue]]) throws {
    for (unit, fields) in expected {
      for (member, expectation) in fields {
        check(try state(unit, member).value(), expectation, "\(unit).\(member)")
      }
    }
  }

  private func checkHeard(_ expected: [ProtocolData.ClientStateUnitsHeardItem]) {
    let actual = heard.take()
    #expect(actual.count == expected.count, "\(name) — heard \(actual.map(\.channel))")
    for (carried, fields) in zip(actual, expected) {
      guard case .frame(let frame) = carried else {
        Issue.record("\(name) — heard a refused frame on \(carried.channel)")
        continue
      }
      #expect(frame.channel == fields.channel, "\(name) — channel heard")
      check(.object(frame.payload), fields.payload, frame.channel)
      let id: String?
      switch fields.correlationId {
      case .string(let correlation)?: id = correlation
      case .object(let sent)?: id = stateCaseCorrelation(sent.sent, sent.nth)
      case nil: id = nil
      }
      #expect(frame.correlationId == id, "\(name) — \(frame.channel) correlation")
    }
  }

  private func subject(_ unit: String) throws -> StateCaseUnit {
    guard let subject = units[unit] else { throw ShapeFailure.shape("Unknown subject \(unit)") }
    return subject
  }

  private func state(_ unit: String, _ member: String) throws -> StateReading {
    guard let reading = try subject(unit).reading[member] else {
      throw ShapeFailure.shape("Unknown state \(unit).\(member)")
    }
    return reading
  }

  private func check(_ actual: JSONValue, _ expected: JSONValue, _ label: String) {
    #expect(
      stateCaseMatches(actual, expected), "\(name) — \(label) read \(actual), expected \(expected)")
  }
}

func stateCaseInteger(_ value: JSONValue) throws -> Int {
  guard case .number(let number) = value, let exact = Int(exactly: number) else {
    throw ShapeFailure.shape("Expected an integer")
  }
  return exact
}

func stateCaseDuration(_ value: JSONValue) throws -> Duration {
  if case .number = value { return .milliseconds(try stateCaseInteger(value)) }
  let expression = try value.object
  // A retry budget's member follows its budget and a `.`.
  let name = try required(expression, "timing").text.split(separator: ".").map(String.init)
  let timings = try ProtocolData.clientTiming(Checkout.tree).timing
  guard let row = timings.first(where: { $0.name == name[0] }) else {
    throw ShapeFailure.shape("Unknown timing \(name[0])")
  }
  var stated = try encoded(row.value)
  for member in name.dropFirst() { stated = try required(stated.object, member) }
  let base = try stateCaseInteger(stated)
  let factor = try expression["times"].map { try decoded(Double.self, $0) } ?? 1
  let extra = try expression["plusMs"].map(stateCaseInteger) ?? 0
  return .milliseconds(Double(base) * factor + Double(extra))
}

/// Whether `actual` is what `expected` states: exactly, but where `$has` asks only for some members,
/// and of an error, wherever it is, only what is stated.
private func stateCaseMatches(_ actual: JSONValue, _ expected: JSONValue) -> Bool {
  func holds(_ actual: [String: JSONValue], _ stated: [String: JSONValue]) -> Bool {
    stated.allSatisfy { key, value in
      actual[key].map { stateCaseMatches($0, value) } == true
    }
  }
  switch (actual, expected) {
  case (.object(let actual), .object(let expected)):
    if case .object(let error) = actual["$error"] { return holds(error, expected) }
    if case .object(let subset) = expected["$has"] { return holds(actual, subset) }
    return actual.count == expected.count && holds(actual, expected)
  case (.array(let actual), .array(let expected)):
    return actual.count == expected.count && zip(actual, expected).allSatisfy(stateCaseMatches)
  default: return actual == expected
  }
}
