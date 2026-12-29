import Synchronization
import Testing

@testable import Xynolog

// How long a test waits for what must happen before it calls the wait hung. Scripts/test.sh says
// how many tests run at once, and `swift test` alone runs them all; on a small CI runner a second
// can pass before a test's tasks are scheduled. A wait that passes returns as soon as its condition
// holds, so only a hung one waits this long. It is clear of every timer a test sets, so a bug fails
// the test one way, never by a race with it.
let testDeadlineMs = 15_000
/// How long a whole test on one thread may take, whose waits are few and on a clock it moves itself.
private let wholeTestDeadlineMs = 4 * testDeadlineMs

/// `operation`, failed as hung once testDeadlineMs of real time has passed.
func withinTestDeadline<Value: Sendable>(
  _ operation: @escaping @Sendable () async throws -> Value
) async throws -> Value {
  try await limited(to: .milliseconds(testDeadlineMs), operation)
}

/// `test`, failed as hung once it can only be waiting for what nobody will do.
func withinWholeTestDeadline<Value: Sendable>(
  _ test: @escaping @Sendable () async throws -> Value
) async throws -> Value {
  try await limited(to: .milliseconds(wholeTestDeadlineMs), test)
}

/// `operation`, failed once `limit` has passed, though it goes on: a wait for another task's value
/// lasts as long as that task, cancelled or not, and a task group would wait with it.
private func limited<Value: Sendable>(
  to limit: Duration, _ operation: @escaping @Sendable () async throws -> Value
) async throws -> Value {
  let running = spawn(operation)
  return try await withTaskCancellationHandler {
    try await withCheckedThrowingContinuation { continuation in
      let caller = Caller(continuation)
      let limiting = spawn {
        try await ContinuousClock().sleep(for: limit)
        caller.goOn(with: .failure(RequestDeadline()))
        running.cancel()
      }
      spawn {
        let result = await running.result
        // The limit has ended before the caller goes on, so a case that passes leaves no work behind.
        limiting.cancel()
        _ = await limiting.result
        caller.goOn(with: result)
      }
    }
  } onCancel: {
    running.cancel()
  }
}

/// The one who waits, who goes on with the first result there is.
private final class Caller<Value: Sendable>: Sendable {
  private let continuation: Mutex<CheckedContinuation<Value, any Error>?>
  init(_ continuation: CheckedContinuation<Value, any Error>) {
    self.continuation = Mutex(continuation)
  }
  func goOn(with result: Result<Value, any Error>) {
    continuation.withLock { $0.take() }?.resume(with: result)
  }
}

@Test func aWaitForATaskIsFailedAtItsLimitAndNotWhenTheTaskEnds() async {
  let waitedFor = Task { try await ContinuousClock().sleep(for: .milliseconds(testDeadlineMs)) }
  defer { waitedFor.cancel() }
  let waited = await ContinuousClock().measure {
    await #expect(throws: RequestDeadline.self) {
      try await limited(to: .milliseconds(1)) { try await waitedFor.value }
    }
  }
  #expect(waited < .milliseconds(testDeadlineMs))
}
