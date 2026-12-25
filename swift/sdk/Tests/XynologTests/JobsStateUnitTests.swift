import Testing
import XynologTesting

@testable import Xynolog

/// What a test follows every job with: a client over a gateway that answers as the test says, and a
/// clock only the test moves.
private struct Following {
  let probe = ProbeTransport(channels: bridgedChannels)
  let clock = TestClock()
  let client: XynologClient
  private let executor: CaseExecutor

  init(timing: ClientTiming, executor: CaseExecutor) async throws {
    self.executor = executor
    client = try await XynologClient(transport: probe, timing: timing, clock: clock)
  }

  /// How many times the jobs have been asked for, once everything ready has run.
  func listings() async -> Int {
    await executor.settle()
    return probe.calls.filter { $0.name == Operations.jobListRequested.request.name }.count
  }

  func pass(_ duration: Duration) async {
    await executor.settle()
    clock.advance(by: duration)
    await executor.settle()
  }

  func answerNoJobs() {
    probe.handle { _, _ in
      try wirePayload(JobListResult(response: JobListResponse(jobs: [], total: 0, limit: 200)))
    }
  }

  func refuseForNow() {
    probe.handle { _, _ in throw BusRequestError(.busPeerUnavailable, "Nobody is there") }
  }
}

/// Runs `test` on a thread of its own, so that its settle sees everything it made ready.
private func following(
  timing: ClientTiming = ClientTiming(), _ test: (Following) async throws -> Void
) async throws {
  let executor = CaseExecutor()
  defer { executor.stop() }
  try await executor.run {
    let following = try await Following(timing: timing, executor: executor)
    defer { following.client.dispose() }
    try await test(following)
  }
}

@Test func aJobsUnitDisposedAsItListsEndsItsStateAndLeavesItsClientOpen() async throws {
  try await following { test in
    test.probe.handle { [clock = test.clock] _, _ in
      try await clock.sleep(for: .seconds(1))
      return try wirePayload(
        JobListResult(response: JobListResponse(jobs: [], total: 0, limit: 200)))
    }
    let unit = JobsStateUnit(client: test.client)
    #expect(await test.listings() == 1)
    unit.dispose()
    unit.dispose()
    #expect(try await StateReading(unit.state).ended())
    await test.pass(.seconds(1))
    #expect(!unit.state.value.isListed)
    #expect(unit.state.value.failure == nil)
    #expect(test.probe.disposals == 0)
    try test.client.bus.emit(Channels.yieldClone, BusEmptyPayload())
  }
}

@Test func theJobsAreListedOnceTheStreamOpens() async throws {
  try await following { test in
    test.answerNoJobs()
    test.probe.state.set(.reconnecting)
    let unit = JobsStateUnit(client: test.client)
    #expect(await test.listings() == 0)
    test.probe.state.set(.open)
    #expect(await test.listings() == 1)
    #expect(unit.state.value.isListed)
  }
}

@Test func theJobsAreListedAgainAfterTheClientsOwnPoll() async throws {
  try await following(timing: ClientTiming(jobStatusPollMs: 17_000)) { test in
    test.refuseForNow()
    let unit = JobsStateUnit(client: test.client)
    #expect(await test.listings() == 1)
    #expect(unit.state.value.failure is BusRequestError)
    await test.pass(.milliseconds(16_999))
    #expect(await test.listings() == 1)
    await test.pass(.milliseconds(1))
    #expect(await test.listings() == 2)
  }
}

@Test func aStreamThatOpensAgainEndsTheWaitToListTheJobs() async throws {
  try await following { test in
    test.refuseForNow()
    let unit = JobsStateUnit(client: test.client)
    await test.pass(.seconds(1))
    #expect(await test.listings() == 1)
    #expect(unit.state.value.failure != nil)
    test.answerNoJobs()
    test.probe.state.set(.reconnecting)
    test.probe.state.set(.open)
    #expect(await test.listings() == 2)
    #expect(unit.state.value.isListed)
    #expect(unit.state.value.failure == nil)
    await test.pass(.seconds(60))
    #expect(await test.listings() == 2)
  }
}
