import Synchronization

/// The job a unit delegated last, as state: whether it is under way, the job as it stands and then
/// as it ended, and why it ended without completing. `UnderWay` is what the unit says of the job that
/// is under way.
///
/// The job is held from the queue's answer to the asking for it, and stays once it has ended, until
/// it is dismissed or the next is asked for. A job asked for before the last goes on, and is shown no
/// more.
final class Delegated<UnderWay: Sendable>: Sendable {
  let underWay: Watched<UnderWay>
  let job = Watched<Job?>(nil)
  let failure = Watched<(any Error)?>(nil)
  private let idle: UnderWay
  private let life = Lifetime()
  /// How many were asked for: the last is the one shown. Held while what is shown changes, so that
  /// no other changes it.
  private let asked = Mutex(0)

  init(idle: UnderWay) {
    self.idle = idle
    underWay = Watched(idle)
  }

  /// Shows the job `delegate` asks for from now on, as `underWay` until it ends.
  func show(_ underWay: UnderWay, _ delegate: @escaping @Sendable () throws -> Delegation) {
    let turn = asked.withLock { asked in
      asked += 1
      job.set(nil)
      failure.set(nil)
      self.underWay.set(underWay)
      return asked
    }
    life.start { [self] in
      do {
        for try await copy in try delegate() { whileLast(turn) { job.set(copy) } }
      } catch {
        whileLast(turn) { failure.set(error) }
      }
      whileLast(turn) { self.underWay.set(idle) }
    }
  }

  private func whileLast(_ turn: Int, _ change: () -> Void) {
    asked.withLock { asked in
      if asked == turn { change() }
    }
  }

  /// Shows the job no more, nor why it ended.
  func dismiss() {
    asked.withLock { _ in
      job.set(nil)
      failure.set(nil)
    }
  }

  /// Nothing is under way here any more. The job is left as it was seen last.
  func end() {
    life.end()
    underWay.finish(with: idle)
    job.finish()
    failure.finish()
  }
}
