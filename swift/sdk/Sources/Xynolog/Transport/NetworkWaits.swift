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

  @TaskLocal package static var bound: NetworkWaits?

  private let tallies = Mutex<[NetworkWait: Tally]>([:])

  package init() {}

  package func tally(_ wait: NetworkWait) -> Tally { tallies.withLock { $0[wait] ?? Tally() } }

  fileprivate func began(_ wait: NetworkWait) {
    tallies.withLock { $0[wait, default: Tally()].begun += 1 }
  }

  fileprivate func ended(_ wait: NetworkWait, met: Bool) {
    tallies.withLock { tallies in
      if met { tallies[wait, default: Tally()].met += 1 } else { tallies[wait, default: Tally()].unmet += 1 }
    }
  }
}

/// `operation`, a wait on the network of kind `wait`, counted by the waits bound for its caller.
func waitingOnNetwork<Value>(
  _ wait: NetworkWait, _ operation: () async throws -> Value
) async throws -> Value {
  guard let waits = NetworkWaits.bound else { return try await operation() }
  waits.began(wait)
  do {
    let value = try await operation()
    waits.ended(wait, met: true)
    return value
  } catch {
    waits.ended(wait, met: false)
    throw error
  }
}
