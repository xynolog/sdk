import Foundation
import Synchronization

/// The error of an attempt that an earlier run of the program left behind.
private let endedUnsaid = "The program that was doing this job ended without saying how it went."

/// Which workers a client's program runs, said to the queue (WORKER-CONTRACT § Saying who works
/// here).
///
/// A client says one list, of every worker it was given, and its answer says what the account's
/// workers hold. The list is the client's to say, and no worker says one of its own. One list is
/// unanswered at a time, and whatever asks for another meanwhile has one more said, as things are by
/// then.
final class Roster: Sendable {
  let transport: any Transport
  let timing: ClientTiming
  let clock: any Clock<Duration>
  /// The client's own id, made with it.
  private let client = UUID().uuidString
  private let list = Mutex(List())

  private struct List: Sendable {
    /// How many lists have been said.
    var number = 0
    var members: [Member] = []
    /// Whether a list is to be said.
    var asked = false
    /// The loop that says the lists, while it runs: while a worker's claims do.
    var speaker: AsyncStream<News>.Continuation?

    mutating func change(of run: ClaimRun, _ change: (inout Member) -> Void) {
      if let index = members.firstIndex(where: { $0.run === run }) { change(&members[index]) }
    }
  }

  /// A worker the client was given.
  private struct Member: Sendable {
    enum Standing {
      case takes
      /// It was told to stop, and is listed as one that takes none now.
      case stopped
      /// It was given to another client, which lists it.
      case elsewhere
    }
    let worker: Worker
    var standing = Standing.takes
    /// Its claims, until they end.
    var run: ClaimRun?
    /// Whether its stop waits for the next list's answer.
    var stops = false
  }

  /// What the loop that says the lists is told.
  private enum News: Sendable {
    /// Something asked for a list, or a worker's claims have ended.
    case changed
    case connection(ConnectionState)
    case came(Int, Outcome)
  }
  private enum Outcome: Sendable {
    case answered(Result<[JobHeld], any Error>)
    case leftBehindEnded
    case askAgain
  }

  /// A list as it was said.
  private struct Said {
    let command: JobRegisterWorkersCommand
    /// How long it waits for its answer.
    let timeoutMs: Int
    /// Whether it lists a worker that takes jobs.
    let takesJobs: Bool
    /// The claims whose stop waits for its answer.
    let stops: [ClaimRun]
  }

  init(transport: any Transport, timing: ClientTiming, clock: any Clock<Duration>) {
    self.transport = transport
    self.timing = timing
    self.clock = clock
  }

  /// Has a list said, or one more when one is unanswered.
  func ask() {
    list.withLock { list in
      list.asked = true
      list.speaker?.yield(.changed)
    }
  }

  /// `worker` takes jobs here, by the claims `run`, which are told what becomes of each list from
  /// now on.
  func join(_ worker: Worker, _ run: ClaimRun) {
    let loop = list.withLock { list -> (AsyncStream<News>, AsyncStream<News>.Continuation)? in
      list.members.removeAll { $0.worker === worker }
      list.members.append(Member(worker: worker, run: run))
      list.asked = true
      if let speaker = list.speaker {
        speaker.yield(.changed)
        return nil
      }
      let (news, speaker) = AsyncStream<News>.makeStream()
      list.speaker = speaker
      return (news, speaker)
    }
    if let (news, speaker) = loop { spawn { await self.speak(news, speaker) } }
  }

  /// The worker of the claims `run` takes no more jobs: a list says so at once, and `run` is told
  /// what the account's workers hold by its answer.
  func stop(_ run: ClaimRun) {
    list.withLock { list in
      list.change(of: run) {
        $0.standing = .stopped
        $0.stops = true
      }
      list.asked = true
      list.speaker?.yield(.changed)
    }
  }

  /// The claims `run` have ended: they are told nothing more. A worker that went `elsewhere` is on
  /// this client's list no more, of which nothing is said.
  func leave(_ run: ClaimRun, elsewhere: Bool) {
    list.withLock { list in
      list.change(of: run) {
        if elsewhere { $0.standing = .elsewhere }
        $0.run = nil
        $0.stops = false
      }
      list.speaker?.yield(.changed)
    }
  }

  /// Says the client's lists, while it has a worker's claims to say them for.
  private func speak(_ news: AsyncStream<News>, _ speaker: AsyncStream<News>.Continuation) async {
    let connection = transport.state
    let watching = spawn {
      for await state in connection { speaker.yield(.connection(state)) }
      speaker.yield(.connection(.closed))
    }
    defer { watching.cancel() }
    var speaking = Speaking(roster: self) { speaker.yield(.came($0, $1)) }
    for await piece in news {
      guard speaking.takes(piece), speaking.goesOn() else { break }
    }
    speaking.giveUp()
  }

  private struct Speaking {
    let roster: Roster
    var underway: Underway<Outcome>
    var connection: ConnectionState?
    var saying: (number: Int, said: Said)?
    var again: Int?
    /// The attempts of an earlier run that the last list showed, how many of their ends are being
    /// said, and whether that list is still to be told.
    var leftBehind: [JobHeld] = []
    var ending = 0
    var answered = false

    init(roster: Roster, tell: @escaping @Sendable (Int, Outcome) -> Void) {
      self.roster = roster
      underway = Underway(tell: tell)
    }

    /// Takes in `news`. False once the client's stream has ended.
    mutating func takes(_ news: News) -> Bool {
      switch news {
      case .changed: break
      case .connection(.closed):
        roster.close()
        return false
      case .connection(let state):
        if connection != nil {
          answered = false
          roster.tell(.dropped)
          roster.ask()
        }
        connection = state
      case .came(let number, let outcome):
        guard underway.ended(number) else { break }
        switch outcome {
        case .answered(let answer): self.answer(answer)
        case .leftBehindEnded: ending -= 1
        case .askAgain:
          again = nil
          roster.ask()
        }
      }
      return true
    }

    /// Says the list that is to be said now, if any. False once no worker's claims are left to say
    /// one for.
    mutating func goesOn() -> Bool {
      if answered, ending == 0 {
        answered = false
        leftBehind.removeAll()
        // One that comes after it is as things are by then, and is told when it is answered.
        if !roster.isAsked { roster.tell(.listed) }
      }
      if saying == nil, let said = roster.next(isOpen: connection == .open) {
        underway.giveUp(again)
        again = nil
        answered = false
        let roster = roster
        let number = underway.begin { .answered(await roster.say(said)) }
        saying = (number, said)
      }
      return saying != nil || ending > 0 || !roster.ends()
    }

    private mutating func answer(_ answer: Result<[JobHeld], any Error>) {
      guard let said = saying?.said else { return }
      saying = nil
      switch answer {
      case .success(let held):
        for run in said.stops { run.tell(.lastListed(held)) }
        for left in held where !roster.wasGiven(left.worker) && !leftBehind.contains(left) {
          leftBehind.append(left)
          ending += 1
          let roster = roster
          _ = underway.begin {
            await roster.endLeftBehind(left, answerMs: said.timeoutMs)
            return .leftBehindEnded
          }
        }
        answered = connection == .open
      case .failure(let failure):
        for run in said.stops { run.tell(.lastListed(nil)) }
        // Where the client closes, its claims see that for themselves. A list said for a stop alone
        // is said once, and nobody is told of its failure.
        guard said.takesJobs, let failure = failure as? any RequestFailure,
          !failure.isOfBus(.busClosed)
        else { return }
        if failure.isAskedAgain {
          again = underway.after(roster.timing.jobAskAgainMs, on: roster.clock, .askAgain)
        }
        roster.tell(.unlisted(refusal(of: failure)))
      }
    }

    mutating func giveUp() { underway.giveUpAll() }
  }

  private var isAsked: Bool { list.withLock { $0.asked } }

  /// Whether the client was ever given the worker `id`.
  private func wasGiven(_ id: JobWorkerId) -> Bool {
    list.withLock { $0.members.contains { $0.worker.id == id } }
  }

  /// Tells each worker's claims.
  private func tell(_ happening: Happening) {
    for run in list.withLock({ $0.members.compactMap(\.run) }) { run.tell(happening) }
  }

  /// The list to be said now, if any. One waits for the stream to be open, unless a worker is
  /// stopping: that is said at once, or not at all.
  private func next(isOpen: Bool) -> Said? {
    list.withLock { list in
      guard list.asked, isOpen || list.members.contains(where: \.stops),
        let timeoutMs = list.members.compactMap({ $0.run?.waits.claimTimeoutMs }).max()
      else { return nil }
      list.asked = false
      list.number += 1
      let listed = list.members.filter { $0.standing != .elsewhere }
      let stops = list.members.filter(\.stops).compactMap(\.run)
      for index in list.members.indices { list.members[index].stops = false }
      return Said(
        command: JobRegisterWorkersCommand(
          client: client, number: list.number,
          workers: listed.map { $0.worker.listed(takesJobs: $0.standing == .takes) }),
        timeoutMs: timeoutMs, takesJobs: listed.contains { $0.standing == .takes }, stops: stops)
    }
  }

  private func say(_ said: Said) async -> Result<[JobHeld], any Error> {
    let register = Operations.jobRegisterWorkers
    do {
      let answer = try await resultOf(
        register.request.name, wirePayload(said.command), over: transport,
        timeoutMs: said.timeoutMs, clock: clock, trace: nil, enqueued: nil)
      return .success(try readAnswer(answer, to: register).response.held)
    } catch { return .failure(error) }
  }

  /// Ends an attempt an earlier run of the program left behind. How that was answered is nobody's
  /// to act on: the attempt is over, or the next list shows it again.
  private func endLeftBehind(_ left: JobHeld, answerMs: Int) async {
    let end = unasked(
      .failedJobSettleCommand(
        FailedJobSettleCommand(
          jobId: left.jobId, attempt: left.attempt, error: jobError(endedUnsaid),
          failureClass: .transient)), in: freshTrace())
    let waits = EndWaits(answerMs: answerMs, againMs: timing.jobAskAgainMs, clock: clock)
    _ = await end.say(over: transport, waits, stopping: Watched(false))
  }

  /// Whether no worker's claims are left to say a list for. The loop ends then, and a worker given
  /// later begins it again.
  private func ends() -> Bool {
    list.withLock { list in
      guard list.members.allSatisfy({ $0.run == nil }) else { return false }
      list.speaker = nil
      return true
    }
  }

  /// The client's stream has ended, and with it each worker's claims.
  private func close() {
    let runs = list.withLock { list in
      list.speaker = nil
      let runs = list.members.compactMap(\.run)
      for index in list.members.indices {
        list.members[index].run = nil
        list.members[index].stops = false
      }
      return runs
    }
    for run in runs { run.tell(.closed) }
  }
}
