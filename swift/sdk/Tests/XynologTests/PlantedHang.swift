import Testing

@testable import Xynolog

@Test func aPlantedWaitForATaskThatNeverEnds() async throws {
  let (never, holding) = AsyncStream<Void>.makeStream()
  defer { holding.finish() }
  let waitedFor = Task { for await _ in never {} }
  try await withinTestDeadline { await waitedFor.value }
}
