/// A worker's claims at one client, as the worker, the job it holds and the client's list of its
/// workers know them.
final class ClaimRun: Sendable {
  let transport: any Transport
  let clock: any Clock<Duration>
  /// Its waits, each the one its claims were given or `timing.json`'s.
  let waits: ClaimOptions
  let roster: Roster
  /// Ends as the claims do.
  let open = Lifetime()
  private let happens: AsyncStream<Happening>.Continuation

  init(roster: Roster, waits: ClaimOptions, happens: AsyncStream<Happening>.Continuation) {
    transport = roster.transport
    clock = roster.clock
    self.roster = roster
    self.waits = waits
    self.happens = happens
  }

  /// What the claims do next is decided by what they are told, in the order they are told it.
  func tell(_ happening: Happening) { happens.yield(happening) }

  /// How long the end of an attempt waits for its answer, and until it is said again.
  var endWaits: EndWaits {
    EndWaits(answerMs: waits.claimTimeoutMs, againMs: roster.timing.jobAskAgainMs, clock: clock)
  }
}

/// What a worker's claims are told.
enum Happening: Sendable {
  /// The stream dropped: the client's list of workers is to be said again before the worker claims.
  case dropped
  /// The list was answered.
  case listed
  /// The list was not taken.
  case unlisted(ClaimRefusal)
  /// What the account's workers hold, by the answer to the list that said the worker takes no more:
  /// nil where that list got no answer.
  case lastListed([JobHeld]?)
  /// The client's stream has ended.
  case closed
  /// The worker was given to another client.
  case displaced
  /// The attempt in hand was given its end.
  case ended
  /// What the worker's code wants of its claims has changed.
  case wanted(Wanted)
  case heard(Carried)
  /// What was begun as the number came to this.
  case came(Int, ClaimOutcome)
}

/// What a worker's code wants of its claims, once it wants no more jobs.
enum Wanted: Sendable {
  /// The job its code has is left to it.
  case noMore
  case stop
}

/// What something the claims began came to.
enum ClaimOutcome: Sendable {
  case claimed(Result<ReceivedFrame, any Error>)
  case claimAgain
  /// The end of the attempt in hand was said. Nil when it went unanswered, and is said here no more.
  case endSaid(Ended?)
  case stands(Result<Job, any Error>)
  case askAgain
  case checkStall
  /// The last list has waited for its answer as long as a claim does.
  case lastListLate
  case gaveBack
}

extension ClaimRefusal: Error {}

/// What a worker's code is told of a request that failed. A failure that no peer stated, of a reply
/// that cannot be read among them, has no code.
func refusal(of failure: any Error) -> ClaimRefusal {
  ClaimRefusal(code: (failure as? BusRequestError)?.reason, message: String(describing: failure))
}
