import Foundation
import Synchronization
import Xynolog

/// Storage contexts share atomic writes. A context only hears changes made by its peers, each of
/// its subscribers in the order they were made, and `settled()` says when it has handled them.
public final class SharedStorage: SessionStorage {
  /// One subscriber's changes: those not yet taken, and whether it is handling the one it took,
  /// from when it takes it until it asks for the next. `moved` is told each time it does either,
  /// or goes.
  private final class Listener: Sendable {
    struct State: Sendable {
      var pending: [String?] = []
      var waiting: CheckedContinuation<String??, Never>?
      var handling = false
      var ended = false
    }

    let context: UUID
    let state = Mutex(State())
    let moved: @Sendable () -> Void

    init(context: UUID, moved: @escaping @Sendable () -> Void) {
      self.context = context
      self.moved = moved
    }

    var settled: Bool { state.withLock { $0.ended || ($0.pending.isEmpty && !$0.handling) } }

    func deliver(_ value: String?) {
      state.withLock { state in
        guard !state.ended else { return }
        guard let waiting = state.waiting else {
          state.pending.append(value)
          return
        }
        state.waiting = nil
        state.handling = true
        waiting.resume(returning: .some(value))
      }
    }

    /// The next change, once there is one; nil once its subscriber has gone.
    func next() async -> String?? {
      await withCheckedContinuation { continuation in
        state.withLock { state in
          state.handling = false
          if state.ended {
            continuation.resume(returning: nil)
          } else if state.pending.isEmpty {
            state.waiting = continuation
          } else {
            state.handling = true
            continuation.resume(returning: .some(state.pending.removeFirst()))
          }
        }
        moved()
      }
    }

    func end() {
      state.withLock { state in
        state.ended = true
        state.pending = []
        state.handling = false
        state.waiting?.resume(returning: nil)
        state.waiting = nil
      }
      moved()
    }
  }

  /// What a subscription's stream reads its listener through: it ends the listener once the stream
  /// is gone, though its reader stopped between changes.
  private final class Reader: Sendable {
    let listener: Listener
    let end: @Sendable () -> Void

    init(_ listener: Listener, end: @escaping @Sendable () -> Void) {
      self.listener = listener
      self.end = end
    }

    deinit { end() }

    func next() async -> String?? { await listener.next() }
  }

  private final class Document: Sendable {
    struct State: Sendable {
      var values: [String: String] = [:]
      var listeners: [String: [UUID: Listener]] = [:]
      /// Those waiting for a context to settle, each told whenever a listener moves.
      var settling: [UUID: CheckedContinuation<Void, Never>] = [:]
    }

    let state = Mutex(State())

    func moved() {
      let settling = state.withLock { state in
        let settling = Array(state.settling.values)
        state.settling = [:]
        return settling
      }
      for waiter in settling { waiter.resume() }
    }
  }

  private let id = UUID()
  private let document: Document

  public convenience init() { self.init(document: Document()) }

  private init(document: Document) { self.document = document }

  public func context() -> SharedStorage { SharedStorage(document: document) }

  public func get(_ key: String) -> String? { document.state.withLock { $0.values[key] } }

  public func set(_ key: String, _ value: String) { update(key) { _ in value } }

  public func delete(_ key: String) { update(key) { _ in nil } }

  public func update(_ key: String, _ change: @Sendable (String?) throws -> String?) rethrows {
    try document.state.withLock { state in
      let old = state.values[key]
      let value = try change(old)
      guard old != value else { return }
      state.values[key] = value
      for listener in state.listeners[key]?.values ?? [:].values where listener.context != id {
        listener.deliver(value)
      }
    }
  }

  public func subscribe(_ key: String) -> AsyncStream<String?>? {
    let listener = Listener(context: id) { [weak document] in document?.moved() }
    let token = UUID()
    document.state.withLock { $0.listeners[key, default: [:]][token] = listener }
    let end: @Sendable () -> Void = { [weak document] in
      document?.state.withLock {
        $0.listeners[key]?.removeValue(forKey: token)
        if $0.listeners[key]?.isEmpty == true { $0.listeners.removeValue(forKey: key) }
      }
      listener.end()
    }
    let reader = Reader(listener, end: end)
    return AsyncStream(unfolding: { await reader.next() }, onCancel: end)
  }

  /// Waits until each of this context's subscribers has handled every change it heard: has asked
  /// for the next, or has gone.
  public func settled() async throws {
    let waiter = UUID()
    while !document.state.withLock({ handledAll($0) }) {
      try Task.checkCancellation()
      await withTaskCancellationHandler {
        await withCheckedContinuation { continuation in
          let waits = document.state.withLock { state in
            guard !handledAll(state), !Task.isCancelled else { return false }
            state.settling[waiter] = continuation
            return true
          }
          if !waits { continuation.resume() }
        }
      } onCancel: {
        document.state.withLock { $0.settling.removeValue(forKey: waiter) }?.resume()
      }
    }
  }

  private func handledAll(_ state: Document.State) -> Bool {
    state.listeners.values.allSatisfy { $0.values.allSatisfy { $0.context != id || $0.settled } }
  }
}
