import Synchronization

/// What the SDK waits on the network for: an answer's head, once its request is sent, or an
/// answer's body, read to its end or until its reader stops.
package enum NetworkWait: Sendable, Hashable {
  case head
  case body
}

/// The SDK's waits on the network, counted. An application binds none, and each wait is only the
/// wait. A test that runs a case's work on one executor binds one: a wait the network has yet to
/// end runs on no executor, so only this count shows the test what the network still owes it.
/// Every task `spawn` starts carries the binding, as a plain `Task` does; `spawnDetached` takes it
/// no more than it takes the caller's other task-locals.
package final class NetworkWaits: Sendable {
  /// How many waits of a kind have begun, how many ended with what they waited for, and how many
  /// ended without it: cancelled, or failed.
  package struct Tally: Sendable, Equatable {
    package var begun = 0
    package var met = 0
    package var unmet = 0
  }

  private struct Waits {
    var tallies: [NetworkWait: Tally] = [:]
    /// Each wait still open, by the number it began as, and whether its task was cancelled.
    var open: [Int: Bool] = [:]
    var begun = 0
  }

  @TaskLocal package static var bound: NetworkWaits?

  private let waits = Mutex(Waits())

  package init() {}

  package func tally(_ wait: NetworkWait) -> Tally {
    waits.withLock { $0.tallies[wait] ?? Tally() }
  }

  /// How many waits are still open though their task was cancelled: the network's own stack has
  /// yet to hand the cancellation back, off every executor.
  package var cancelledOpen: Int { waits.withLock { $0.open.values.filter { $0 }.count } }

  fileprivate func began(_ wait: NetworkWait) -> Int {
    waits.withLock { waits in
      waits.tallies[wait, default: Tally()].begun += 1
      waits.begun += 1
      waits.open[waits.begun] = false
      return waits.begun
    }
  }

  fileprivate func cancelled(_ number: Int) {
    waits.withLock { waits in
      if waits.open[number] != nil { waits.open[number] = true }
    }
  }

  fileprivate func ended(_ wait: NetworkWait, _ number: Int, met: Bool) {
    waits.withLock { waits in
      waits.open[number] = nil
      if met {
        waits.tallies[wait, default: Tally()].met += 1
      } else {
        waits.tallies[wait, default: Tally()].unmet += 1
      }
    }
  }
}

/// `operation`, a wait on the network of kind `wait`, counted by the waits bound for its caller.
func waitingOnNetwork<Value>(
  _ wait: NetworkWait, _ operation: () async throws -> Value
) async throws -> Value {
  guard let waits = NetworkWaits.bound else { return try await operation() }
  let number = waits.began(wait)
  do {
    let value = try await withTaskCancellationHandler {
      try await operation()
    } onCancel: {
      waits.cancelled(number)
    }
    waits.ended(wait, number, met: true)
    return value
  } catch {
    waits.ended(wait, number, met: false)
    throw error
  }
}
