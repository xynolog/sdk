import Foundation
import Synchronization

/// Each wait a claiming keeps: the one its options name, else client/timing.json's of that name.
extension ClaimOptions {
  var claimTimeoutMs: Int { jobClaimTimeoutMs ?? Timings.jobClaimTimeoutMs }
  var stallMs: Int { heldJobStallMs ?? Timings.heldJobStallMs }
  var stallCheckMs: Int { max(1, heldJobStallCheckMs ?? Timings.heldJobStallCheckMs) }
  var commitTimeoutMs: Int { markCommitTimeoutMs ?? Timings.markCommitTimeoutMs }
  var commitAgainMs: Int { markCommitAgainMs ?? Timings.markCommitAgainMs }
}

/// A worker's claims, from `job.claim`: each job the worker comes to hold, one at a time. The next is
/// claimed when the end of the one held is answered.
///
/// Claiming begins when the claims are first iterated. It ends when ``stop()`` is called, when the
/// worker is given to another client, or when the client closes. Once nothing holds the claims, the
/// worker takes no more jobs, and the one its code has is left to it: the claiming ends as the end of
/// that job is answered.
///
/// The claiming runs apart from whoever reads the claims. So a stop reaches the held job, a stall is
/// looked for, and every announcement is read, while the reader is busy with its job.
public final class Claims: AsyncSequence, Sendable {
  public typealias Element = any HeldJob
  private let worker: Worker
  private let roster: Roster
  private let options: ClaimOptions
  private let handing = Handing()
  private let refusals = Broadcast<ClaimRefusal>(keepingForFirst: true)
  private let stalls = Broadcast<HeldJobStall>(keepingForFirst: true)
  private let happens: AsyncStream<Happening>.Continuation
  /// What the claiming is told, until it begins: nil once it has begun, or never will.
  private let toldToClaiming: Mutex<AsyncStream<Happening>?>
  private let isOver = Watched(false)
  private let isIterated = Mutex(false)

  init(_ worker: Worker, at roster: Roster, options: ClaimOptions) {
    self.worker = worker
    self.roster = roster
    self.options = options
    let (told, happens) = AsyncStream<Happening>.makeStream()
    self.happens = happens
    toldToClaiming = Mutex(told)
  }

  deinit { happens.yield(.wanted(.noMore)) }

  /// The first iterator is given the jobs; each later one, nothing.
  public func makeAsyncIterator() -> AsyncIterator {
    let isFirst = isIterated.withLock { isIterated in
      let isFirst = !isIterated
      isIterated = true
      return isFirst
    }
    return AsyncIterator(claims: isFirst ? self : nil)
  }

  public struct AsyncIterator: AsyncIteratorProtocol, Sendable {
    fileprivate let claims: Claims?
    /// The next job the worker holds, or nil once the claiming has ended.
    public func next() async -> (any HeldJob)? {
      guard let claims, !Task.isCancelled else { return nil }
      claims.begin()
      return await claims.handing.next()
    }
  }

  /// Each claim, and each list of the client's workers, that was refused, but for a claim that found
  /// no job. A refusal ends nothing: the worker waits for its next idle moment, and what the refusal
  /// means is its host's to judge. The first listener is given first the latest
  /// `Timings.errorsKeptForFirstReaderCount` refused before it listened; one who comes after the
  /// claims have ended, nothing.
  public func refused() -> Events<ClaimRefusal> { refusals.listen() }

  /// Each held job that showed no activity for longer than `ClaimOptions.heldJobStallMs`, once for each
  /// job. The first listener is given first the latest `Timings.errorsKeptForFirstReaderCount`
  /// stalled before it listened; one who comes after the claims have ended, nothing.
  public func stalled() -> Events<HeldJobStall> { stalls.listen() }

  /// What the worker can say of itself now.
  public var vitals: WorkerVitals { worker.vitals }

  /// Takes no more jobs, and lets go of the one in hand. The client says so, and gives back what the
  /// answer shows the worker to hold. An end that is being said is waited for instead. This returns
  /// once each has been answered, or has waited as long as a claim does.
  public func stop() async {
    // Claiming that never began never will.
    if takeWhatIsTold() != nil {
      end()
    } else {
      happens.yield(.wanted(.stop))
    }
    for await isOver in isOver where isOver { return }
  }

  private func takeWhatIsTold() -> AsyncStream<Happening>? {
    toldToClaiming.withLock { told in
      let taken = told
      told = nil
      return taken
    }
  }

  private func end() { Self.end(handing, refusals, stalls, isOver) }

  private static func end(
    _ handing: Handing, _ refusals: Broadcast<ClaimRefusal>, _ stalls: Broadcast<HeldJobStall>,
    _ isOver: Watched<Bool>
  ) {
    refusals.finish()
    stalls.finish()
    handing.end()
    isOver.finish(with: true)
  }

  /// Begins the claiming, once. Its task holds nothing of the claims themselves, which end it as
  /// they are let go of.
  private func begin() {
    guard let told = takeWhatIsTold() else { return }
    let (worker, roster, options) = (worker, roster, options)
    let (handing, refusals, stalls, isOver) = (handing, refusals, stalls, isOver)
    let happens = happens
    spawn {
      defer { Self.end(handing, refusals, stalls, isOver) }
      let filters: [JSONValue]
      let frames: Events<Carried>
      do {
        filters = try worker.accepts.map { .object(try wirePayload($0)) }
        frames = try await roster.transport.frames(jobClaimChannels)
      } catch {
        refusals.yield(notClaiming(error))
        return
      }
      defer { frames.dispose() }
      let hearing = spawn {
        let announce = Channels.jobAnnounce.name
        let claimed = Channels.jobClaimed.name
        do {
          for try await carried in frames
          where carried.channel == announce || carried.channel == claimed {
            happens.yield(.heard(carried))
          }
        } catch {}
        happens.yield(.closed)
      }
      defer { hearing.cancel() }
      let run = ClaimRun(roster: roster, waits: options, happens: happens)
      worker.attach(run)
      roster.join(worker, run)
      var claiming = Claiming(
        worker: worker, run: run, filters: filters, handing: handing, refusals: refusals,
        stalls: stalls)
      await claiming.go(on: told)
    }
  }
}

/// Why a worker that was to claim over a transport does not. On a stream that does not name each of
/// the channels it would never be answered, woken or told of a stop, with nothing to show for it.
private func notClaiming(_ error: any Error) -> ClaimRefusal {
  var refusal = refusal(of: error)
  if refusal.code == .busUnsubscribed {
    refusal.message +=
      ": a worker on it would never be answered, woken or told of a stop. Give the transport jobClaimChannels."
  }
  return refusal
}

/// A job for its code, and the attempt it is held in.
struct Handed: Sendable {
  let job: any HeldJob
  let holding: Holding
}

/// Where a worker's claims leave the job they were given until its code asks for it: at most one.
final class Handing: Sendable {
  private struct State: Sendable {
    var waiting: Handed?
    var isOver = false
    var readers: [(id: UUID, resume: CheckedContinuation<Handed?, Never>)] = []
  }
  private let state = Mutex(State())

  func hand(_ handed: Handed) {
    let reader: CheckedContinuation<Handed?, Never>? = state.withLock { state in
      if state.readers.isEmpty {
        state.waiting = handed
        return nil
      }
      return state.readers.removeFirst().resume
    }
    reader?.resume(returning: handed)
  }

  /// Takes back the one that no code has asked for, if any.
  func takeBack() -> Handed? {
    state.withLock { state in
      let waiting = state.waiting
      state.waiting = nil
      return waiting
    }
  }

  /// Nothing more is handed out. What was, and was not read, still is.
  func end() {
    let readers = state.withLock { state in
      state.isOver = true
      let readers = state.readers
      state.readers.removeAll()
      return readers
    }
    for reader in readers { reader.resume.resume(returning: nil) }
  }

  /// The next one, once there is one. Nil after the end, and where its caller was cancelled.
  func next() async -> (any HeldJob)? {
    while let handed = await read() {
      // One its worker gave back meanwhile is nobody's.
      if handed.holding.hand() { return handed.job }
    }
    return nil
  }

  private func read() async -> Handed? {
    let id = UUID()
    return await withTaskCancellationHandler {
      await withCheckedContinuation { continuation in
        let handed: Handed?? = state.withLock { state in
          if let waiting = state.waiting {
            state.waiting = nil
            return .some(waiting)
          }
          if state.isOver || Task.isCancelled { return .some(nil) }
          state.readers.append((id, continuation))
          return nil
        }
        if let handed { continuation.resume(returning: handed) }
      }
    } onCancel: {
      let reader = state.withLock { state in
        state.readers.firstIndex { $0.id == id }.map { state.readers.remove(at: $0) }
      }
      reader?.resume.resume(returning: nil)
    }
  }
}
