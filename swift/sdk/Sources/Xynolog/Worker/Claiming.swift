/// One worker's claiming at one client, from the first read of its claims until it stops, or its
/// client's stream has ended.
///
/// A worker asks the queue for a job at each moment it becomes idle, and never otherwise: when its
/// client's list of workers is answered and it holds nothing, when the end of its attempt is
/// answered, and when an announcement wakes it. An announcement is a wake-up with no memory. While
/// the worker holds nothing it causes a claim; while a claim is under way it earns one more, so that
/// no wake-up is lost in that window; and while a job is held it causes none, because the end of the
/// attempt does.
struct Claiming {
  private let worker: Worker
  private let run: ClaimRun
  /// What the worker accepts, as a job is compared with it.
  private let filters: [JSONValue]
  private let handing: Handing
  private let refusals: Broadcast<ClaimRefusal>
  private let stalls: Broadcast<HeldJobStall>
  private var underway: Underway<ClaimOutcome>

  /// Whether the client's list was ever answered, and whether it is now: a drop takes it back.
  private var isKnown = false
  private var isListed = false
  private var takesJobs = true
  /// Whether an idle moment has asked for a claim. While one is under way it earns one more.
  private var wants = false
  private var claim: Int?
  private var claimAgain: Int?
  /// Whether the client says its list again because the queue did not know the worker, and whether
  /// the claim under way is the first after that.
  private var isUnknown = false
  private var isFirstSince = false
  /// What was heard since the reply to the claim under way passed: nil until it has. It is of the
  /// job that reply gives, and is taken in after it.
  private var heardSince: [Carried]?

  private var saying: Int?
  /// Whether the end of the attempt in hand went unanswered, and is said here no more: it is the
  /// worker's to say at its next client.
  private var isUnanswered = false

  /// Whether the job held may have changed unheard since it was last asked for. What an earlier
  /// client missed of a job in hand is not known.
  private var missed = true
  private var asking: Int?
  private var askAgain: Int?

  /// Whether an end is said once more and no longer.
  private let stopping = Watched(false)
  /// Since the worker takes no more, until its client's last list is answered: how long that is
  /// waited for, and the attempt that was in hand when it was asked for. That may have ended before
  /// the answer came, and is let go of then.
  private var lastList: (late: Int, inHand: Holding?)?
  private var unread: Handed?
  /// The attempts being given back that nobody here has the job of.
  private var givingBack = 0

  init(
    worker: Worker, run: ClaimRun, filters: [JSONValue], handing: Handing,
    refusals: Broadcast<ClaimRefusal>, stalls: Broadcast<HeldJobStall>
  ) {
    self.worker = worker
    self.run = run
    self.filters = filters
    self.handing = handing
    self.refusals = refusals
    self.stalls = stalls
    underway = Underway { run.tell(.came($0, $1)) }
  }

  mutating func go(on told: AsyncStream<Happening>) async {
    checkForStallLater()
    var isElsewhere = false
    for await happening in told {
      if case .displaced = happening {
        isElsewhere = true
        break
      }
      if case .closed = happening { break }
      take(happening)
      begin()
      if isDone { break }
    }
    underway.giveUpAll()
    if !isElsewhere { isElsewhere = !worker.detach(run) }
    run.roster.leave(run, elsewhere: isElsewhere)
  }

  /// Whether the worker takes no more, and has nothing left to say here. An attempt that could not
  /// be ended as it stopped is the worker's still.
  private var isDone: Bool {
    guard !takesJobs, lastList == nil, givingBack == 0 else { return false }
    return worker.held == nil || (stopping.value && saying == nil)
  }

  private mutating func take(_ happening: Happening) {
    switch happening {
    case .dropped:
      isListed = false
      missed = true
    case .listed:
      isKnown = true
      isListed = true
      wants = true
    case .unlisted(let refusal): refusals.yield(refusal)
    case .lastListed(let held): lastListed(held)
    case .wanted(let wanted): noMore(wanted)
    case .heard(let carried): heard(carried)
    case .ended, .closed, .displaced: break
    case .came(let number, let outcome):
      if underway.ended(number) { came(outcome) }
    }
  }

  private mutating func came(_ outcome: ClaimOutcome) {
    switch outcome {
    case .claimed(let answer):
      claim = nil
      claimed(answer)
      let since = heardSince
      heardSince = nil
      for carried in since ?? [] { heard(carried) }
    case .claimAgain:
      claimAgain = nil
      wants = true
    case .endSaid(let ended):
      saying = nil
      endSaid(ended)
    case .stands(let status):
      asking = nil
      stands(status)
    case .askAgain:
      askAgain = nil
      missed = true
    case .checkStall:
      if let stall = worker.stalled(after: run.waits.stallMs) { stalls.yield(stall) }
      checkForStallLater()
    case .lastListLate: lastListed(nil)
    case .gaveBack: givingBack -= 1
    }
  }

  private mutating func checkForStallLater() {
    _ = underway.after(run.waits.stallCheckMs, on: run.clock, .checkStall)
  }

  /// Begins what the state asks for: the end of the attempt in hand said, the job's status asked
  /// for, or a claim made.
  private mutating func begin() {
    guard let holding = worker.held else {
      if takesJobs, isListed, wants, claim == nil {
        wants = false
        underway.giveUp(claimAgain)
        claimAgain = nil
        isFirstSince = isUnknown
        isUnknown = false
        let command = JobClaimCommand(worker: worker.id)
        claim = asked(Operations.jobClaim, command, run.waits.claimTimeoutMs, in: nil) {
          .claimed($0)
        }
      }
      return
    }
    if let end = holding.end {
      underway.giveUp(asking)
      underway.giveUp(askAgain)
      asking = nil
      askAgain = nil
      if isKnown, !isUnanswered, saying == nil {
        let (run, stopping) = (run, stopping)
        saying = underway.begin {
          .endSaid(await end.say(over: run.transport, run.endWaits, stopping: stopping))
        }
      }
    } else if isListed, missed, asking == nil {
      missed = false
      underway.giveUp(askAgain)
      askAgain = nil
      let request = JobStatusRequest(jobId: holding.record.jobId)
      let status = Operations.jobStatusRequested
      asking = asked(
        status, request, run.roster.timing.busRequestTimeoutMs, in: holding.trace
      ) { answer in .stands(Result { try readAnswer(answer.get(), to: status).response }) }
    }
  }

  /// Asks `operation` for the outcome of its answer, in `trace`, or in none.
  private mutating func asked<Request, Answer, Failure>(
    _ operation: Operation<Request, Answer, Failure>, _ request: Request, _ timeoutMs: Int,
    in trace: TraceCarrier?,
    _ outcome: @escaping @Sendable (Result<ReceivedFrame, any Error>) -> ClaimOutcome
  ) -> Int {
    let run = run
    return underway.begin {
      do {
        return outcome(
          .success(
            try await resultOf(
              operation.request.name, wirePayload(request), over: run.transport,
              timeoutMs: timeoutMs, clock: run.clock, trace: trace, enqueued: nil)))
      } catch { return outcome(.failure(error)) }
    }
  }

  private mutating func claimed(_ answer: Result<ReceivedFrame, any Error>) {
    let failure: any RequestFailure
    do {
      let frame = try answer.get()
      try hold(
        readAnswer(frame, to: Operations.jobClaim).response, in: frame.trace ?? freshTrace())
      return
    } catch let failed as any RequestFailure {
      failure = failed
    } catch { return }
    // Where the client closes, the claims see that for themselves.
    if failure.isOfBus(.busNonePending) || failure.isOfBus(.busClosed) { return }
    if failure.isOfBus(.busNotRegistered), !isFirstSince {
      isUnknown = true
      isListed = false
      run.roster.ask()
      return
    }
    if failure.isAskedAgain {
      claimAgain = underway.after(run.roster.timing.jobAskAgainMs, on: run.clock, .claimAgain)
    }
    refusals.yield(refusal(of: failure))
  }

  /// Holds the attempt a claim was answered with, in `trace`, and hands its job over. One whose
  /// params are not its job type's is ended here and never run (WORKER-CONTRACT R3): params that are
  /// wrong are wrong at every attempt.
  private mutating func hold(_ reply: JobClaimReply, in trace: TraceCarrier) throws {
    let metadata = reply.job.metadata
    var params = reply.job.params
    // What a `yield` job is to make its resource from stands beside the job, and is held with the
    // rest of its params (WORKER-CONTRACT R1).
    if let context = reply.context { params.rest["context"] = .object(try wirePayload(context)) }
    let holding = Holding(
      HeldJobRecord(
        jobId: metadata.id, jobType: metadata.type, resourceId: params.resourceId, params: params,
        attempt: reply.job.attempt, completedUnits: metadata.completedUnits ?? [],
        unitCursors: metadata.unitCursors ?? [:], retryCount: metadata.retryCount,
        maxRetries: metadata.maxRetries),
      revision: metadata.revision, isCancelled: reply.job.cancelRequested != nil, trace: trace)
    // What was said of the job while the stream was down is not known.
    missed = !isListed
    worker.hold(holding, on: run.clock)
    do throws(NotItsParams) {
      handing.hand(Handed(job: try heldJob(holding, of: worker), holding: holding))
    } catch {
      _ = holding.settle(
        unasked(
          .failedJobSettleCommand(
            FailedJobSettleCommand(
              jobId: metadata.id, attempt: reply.job.attempt, error: jobError(error.error),
              failureClass: .deterministic)), in: trace))
    }
  }

  private mutating func endSaid(_ ended: Ended?) {
    guard let ended, let holding = worker.held else {
      isUnanswered = true
      return
    }
    let isAccepted = if case .success(let reply) = ended { reply.accepted } else { false }
    worker.finished(
      completed: isAccepted && holding.end?.completes == true, on: run.clock)
    holding.answered(ended)
    wants = true
  }

  private mutating func stands(_ status: Result<Job, any Error>) {
    guard let holding = worker.held else { return }
    switch status {
    case .success(let job): holding.stands(job)
    case .failure(let failure as any RequestFailure):
      if failure.isOfBus(.busNotFound) {
        holding.signal()
      } else if failure.isAskedAgain {
        askAgain = underway.after(run.roster.timing.jobAskAgainMs, on: run.clock, .askAgain)
      }
    case .failure: break
    }
  }

  private mutating func heard(_ carried: Carried) {
    if carried.channel == Channels.jobClaimed.name {
      if claim != nil, heardSince == nil { heardSince = [] }
    } else if heardSince != nil {
      heardSince?.append(carried)
    } else {
      announced(carried)
    }
  }

  /// An announcement, read as it came, and not as this SDK types it: the comparison of a job with a
  /// filter knows no member by name, so a job this SDK cannot type still wakes a worker that takes
  /// it. One that was refused was received all the same, and may have been of any job: of a job held
  /// it is asked how that job stands, and otherwise the queue is asked for one.
  private mutating func announced(_ carried: Carried) {
    guard case .frame(let frame) = carried else {
      worker.heard()
      if worker.held == nil { wants = true } else { missed = true }
      return
    }
    let job = member("job", of: .object(frame.payload))
    let isPending = member("status", of: job) == .string(JobPendingStatus.pending.rawValue)
    if isPending { worker.heard() }
    guard let holding = worker.held else {
      if isPending {
        let described = described(job)
        if filters.contains(where: { jobMatchesFilter($0, job: described) }) { wants = true }
      } else if member("status", of: job) == .string(JobRunningStatus.running.rawValue),
        member("worker", of: job) == .string(worker.id.value)
      {
        // The answer to its claim was lost.
        wants = true
      }
      return
    }
    guard holding.end == nil, frame.payload["jobId"] == .string(holding.record.jobId.value) else {
      return
    }
    switch Xynolog.heard(JobAnnouncement.self, on: Channels.jobAnnounce.name, carried) {
    case .refused: missed = true
    case .delivered(let announced):
      if let job = announced.payload.job { holding.stands(job) } else { holding.signal() }
    }
  }

  /// The worker's code wants no more jobs. Its client says so, and what the answer shows the worker
  /// to hold is let go of, but for a job that its code goes on with.
  private mutating func noMore(_ wanted: Wanted) {
    if wanted == .stop { stopping.set(true) }
    guard takesJobs else {
      // Its client has said so before. What the answer shows is let go of as that comes, and what it
      // left to its code is let go of here.
      if lastList == nil, stopping.value { worker.held?.release() }
      return
    }
    takesJobs = false
    // What the claim under way is given, the list's answer shows.
    underway.giveUp(claim)
    underway.giveUp(claimAgain)
    claim = nil
    claimAgain = nil
    heardSince = nil
    unread = handing.takeBack()
    let late = underway.after(run.waits.claimTimeoutMs, on: run.clock, .lastListLate)
    lastList = (late, worker.held)
    run.roster.stop(run)
  }

  private mutating func lastListed(_ held: [JobHeld]?) {
    guard let (late, inHand) = lastList else { return }
    lastList = nil
    underway.giveUp(late)
    if held == nil {
      if stopping.value { isUnanswered = true }
    } else {
      isKnown = true
    }
    for job in held ?? [] where job.worker == worker.id {
      if let inHand, inHand.record.jobId == job.jobId, inHand.record.attempt == job.attempt {
        if stopping.value || unread != nil { inHand.release() }
      } else {
        givingBack += 1
        let run = run
        let end = unasked(givenBack(job.jobId, job.attempt), in: freshTrace())
        _ = underway.begin {
          _ = await end.say(over: run.transport, run.endWaits, stopping: Watched(true))
          return .gaveBack
        }
      }
    }
    // Not given back, it is the worker's still, and its end is owed.
    unread = nil
  }
}

/// The member `name` of `value`, or JSON null where it is no object, or one without that member.
private func member(_ name: String, of value: JSONValue) -> JSONValue {
  guard case .object(let members) = value, let member = members[name] else { return .null }
  return member
}

/// A job as a filter is compared with it: its type and its params.
private func described(_ job: JSONValue) -> JSONValue {
  .object([
    "jobType": member("type", of: member("metadata", of: job)), "params": member("params", of: job),
  ])
}

/// Whether `filter`, one of a worker's, accepts `job`: each member the filter states, the job states
/// the same, at every depth.
public func jobMatchesFilter(_ filter: JSONValue, job: JSONValue) -> Bool {
  guard case .object = filter else { return false }
  return jobStates(filter, actual: job)
}

private func jobStates(_ expected: JSONValue, actual: JSONValue) -> Bool {
  if case .object(let fields) = expected {
    guard case .object(let object) = actual else { return false }
    return fields.allSatisfy { key, value in
      guard let observed = object[key] else { return false }
      return jobStates(value, actual: observed)
    }
  }
  return expected == actual
}

/// What the end of a claimed job whose params are not its job type's says of them.
private struct NotItsParams: Error {
  let error: String
}

/// `sent` as `Params`, the schema of a job of `jobType`, or refused with what that job's end says of
/// its first fault.
private func params<Params: Held & Decodable>(
  _ type: Params.Type, _ sent: JSONValue, of jobType: JobType
) throws(NotItsParams) -> Params {
  do throws(Fault) {
    return try readAs(type, sent)
  } catch {
    throw NotItsParams(
      error:
        "the params of a `\(jobType.rawValue)` job are not `\(String(describing: type))`'s: \(error.said)"
    )
  }
}

/// The job of `holding`, for the code of `worker`: its params read as its job type's schema, with
/// what the dispatcher adds left out (WORKER-CONTRACT R3).
private func heldJob(_ holding: Holding, of worker: Worker) throws(NotItsParams) -> any HeldJob {
  let sent = JSONValue.object(holding.record.params.rest)
  switch holding.record.jobType {
  case .mark:
    return HeldWork(
      holding, of: worker, description: try params(MarkJobParams.self, sent, of: .mark))
  case .yield:
    return HeldWork(
      holding, of: worker, description: try params(YieldJobParams.self, sent, of: .yield))
  }
}
