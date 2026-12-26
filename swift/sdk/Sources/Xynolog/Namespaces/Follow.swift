import Foundation

/// What is said of a job: by its worker, by the dispatcher where it concludes the job itself, and
/// the job as the queue has it after a change, or none once the queue let go of it.
private enum Word: Sendable {
  case progress(JobReportProgressCommand)
  case failed(JobFailCommand)
  case complete(JobCompleteCommand)
  case cancelled
  case announced(Job?)
}
/// A frame of some job's lifecycle, as its channel's typed read hears it: a word of the job it
/// names, or a refused frame, which names none.
private enum Lifecycle: Sendable {
  case said(JobId, Word)
  case refused(FrameRefusal)
  init?(_ carried: Carried) {
    func read<Payload>(_ channel: Channel<Payload>, _ said: (Payload) -> Self) -> Self {
      switch heard(Payload.self, on: channel.name, stamps: channel.stamps, carried) {
      case .delivered(let delivered): said(delivered.payload)
      case .refused(let refusal): .refused(refusal)
      }
    }
    func failure() -> Self { read(Channels.jobFail) { .said($0.jobId, .failed($0)) } }
    switch carried.channel {
    case Channels.jobReportProgress.name:
      self = read(Channels.jobReportProgress) { .said($0.jobId, .progress($0)) }
    case Channels.jobFail.name: self = failure()
    case Channels.jobComplete.name:
      self = read(Channels.jobComplete) { completion in
        switch completion {
        case .markJobCompleteCommand(let value): .said(value.jobId, .complete(completion))
        case .yieldJobCompleteCommand(let value): .said(value.jobId, .complete(completion))
        }
      }
    case Channels.jobConclude.name:
      self = read(Channels.jobConclude) { conclusion in
        switch conclusion {
        case .cancelledJobConclusion(let value): .said(value.jobId, .cancelled)
        // It is a job:fail that states more, which reading it as one leaves behind.
        case .failedJobConclusion: failure()
        }
      }
    case Channels.jobAnnounce.name:
      self = read(Channels.jobAnnounce) { .said($0.jobId, .announced($0.job)) }
    default: return nil
    }
  }
}
private enum FollowWake: Sendable {
  case frame(Lifecycle)
  case reopened
  case closed
  case status(Result<Job, any Error>)
  case due
}
/// How the follower of a cancelled job ends, whether it was concluded so or the queue has it so.
private func cancelled(_ job: JobId) -> JobError {
  JobError(
    reason: .jobCancelled, description: "The job was cancelled", jobId: job, failureClass: nil)
}
extension RequestFailure {
  /// Whether the `follow` rule names the code it failed with, so that the request is asked again.
  var isAskedAgain: Bool {
    RetryContext.follow.retryable(
      status: nil, method: nil, keyed: false, code: requestFailureCode)
  }
}
extension Job {
  /// What a job states of itself in every state.
  var metadata: JobMetadata {
    switch self {
    case .jobPending(let job): job.metadata
    case .jobRunning(let job): job.metadata
    case .jobComplete(let job): job.metadata
    case .jobFailed(let job): job.metadata
    case .jobCancelled(let job): job.metadata
    }
  }
  /// What a job was asked for with, in every state.
  var params: JobParams {
    switch self {
    case .jobPending(let job): job.params
    case .jobRunning(let job): job.params
    case .jobComplete(let job): job.params
    case .jobFailed(let job): job.params
    case .jobCancelled(let job): job.params
    }
  }
}
/// Creates a job and follows it to the completion its verb's jobs give (protocol/contract/JOBS.md,
/// Following a job). It listens before it creates the job, so what is said of the job before the
/// reply that names it waits for that reply, and is then handled in the order it came.
///
/// It is told how its job goes, and asks for the job's status only when it may have missed
/// something: its stream opened again after a drop, a frame was refused, or the queue let go of the
/// job. It has one ask unanswered at a time, and what has it ask meanwhile has it ask once more.
func follow<Completion: FollowedCompletion, Timer: Clock>(
  create: JobCreateCommand, wire: Bus, bus: EventBus, transport: any Transport,
  lifetime: Lifetime, timing: ClientTiming, stallMs: Int? = nil,
  clock: Timer, completion: Completion.Type
) -> Delegation<Completion> where Timer.Duration == Duration {
  Delegation(
    Running(lifetime: lifetime) { report in
      let source = bus.listen([
        Channels.jobReportProgress.name, Channels.jobComplete.name, Channels.jobFail.name,
        Channels.jobConclude.name, Channels.jobAnnounce.name,
      ])
      // Every state from here on, however short, so that no drop is missed.
      let connection = transport.state.observations()
      let (wakes, send) = AsyncStream<FollowWake>.makeStream(bufferingPolicy: .unbounded)
      let arriving = spawn {
        do {
          for try await carried in source {
            if let event = Lifecycle(carried) { send.yield(.frame(event)) }
          }
        } catch {}
        send.yield(.closed)
      }
      let watching = spawn {
        var seenOpen = false
        var wasOpen = false
        for await state in connection {
          let isOpen = state == .open
          if isOpen, seenOpen, !wasOpen { send.yield(.reopened) }
          seenOpen = seenOpen || isOpen
          wasOpen = isOpen
        }
      }
      var timer: Task<Void, Never>?
      var asking: Task<Void, Never>?
      defer {
        arriving.cancel()
        watching.cancel()
        timer?.cancel()
        asking?.cancel()
        source.dispose()
        send.finish()
      }
      let created = try await wire.request(Operations.jobCreate, create).response
      let jobId = created.jobId
      report(.created(data: created))
      // The revision of the latest copy of the job taken, announced or asked for.
      var revision = -1
      // Whether something may have been missed that no ask has been made for since.
      var mayHaveMissed = false
      // When an ask that failed is made again.
      var askAgainAt: Timer.Instant?
      // When the job is given up on: nil while it does not run.
      var stallAt: Timer.Instant?
      func stallDeadline() -> Timer.Instant? {
        stallMs.map { clock.now.advanced(by: .milliseconds($0)) }
      }
      /// Takes a copy of the job as the queue has it: the completion, when it says the job completed.
      /// An end that is no completion is thrown, and a copy no later than the latest changes nothing.
      func take(_ job: Job) throws -> Completion? {
        guard job.metadata.revision > revision else { return nil }
        revision = job.metadata.revision
        switch job {
        case .jobPending: stallAt = nil
        case .jobRunning: stallAt = stallDeadline()
        case .jobComplete(let ended): return try Completion.learned(ended)
        case .jobFailed(let ended):
          throw JobError(
            reason: .jobFailed, description: ended.error, jobId: jobId,
            failureClass: ended.failureClass)
        case .jobCancelled: throw cancelled(jobId)
        }
        return nil
      }
      var iterator = wakes.makeAsyncIterator()
      while true {
        if mayHaveMissed, asking == nil {
          mayHaveMissed = false
          askAgainAt = nil
          asking = spawn {
            do {
              let job = try await wire.request(
                Operations.jobStatusRequested, JobStatusRequest(jobId: jobId)
              ).response
              send.yield(.status(.success(job)))
            } catch { send.yield(.status(.failure(error))) }
          }
        }
        timer?.cancel()
        timer = [askAgainAt, stallAt].compactMap { $0 }.min().map { due in
          spawn {
            do {
              try await clock.sleep(until: due, tolerance: nil)
              send.yield(.due)
            } catch {}
          }
        }
        guard let wake = await iterator.next() else { throw CancellationError() }
        try Task.checkCancellation()
        switch wake {
        case .closed: throw BusRequestError(.busClosed, "The client closed while following a job")
        case .reopened: mayHaveMissed = true
        case .due:
          // One that was put off since it fell due is not due yet.
          let now = clock.now
          if let deadline = stallAt, now >= deadline {
            cancelStalled(jobId, wire: wire, lifetime: lifetime)
            throw JobError(
              reason: .jobStalled, description: "The job stalled without an update", jobId: jobId,
              failureClass: nil)
          }
          if let again = askAgainAt, now >= again { mayHaveMissed = true }
        case .status(let answer):
          asking = nil
          switch answer {
          case .success(let job):
            guard job.metadata.id == jobId else {
              throw TransportError(.error, "The status is not the followed job's")
            }
            if let completion = try take(job) { return .complete(data: completion) }
          case .failure(let error as any RequestFailure) where error.isAskedAgain:
            askAgainAt = clock.now.advanced(by: .milliseconds(timing.jobAskAgainMs))
          // The follower ends with it, and the job goes on.
          case .failure(let error): throw error
          }
        case .frame(.refused(let refusal)):
          // It may be this job's or another's, and it is no word of the job.
          report(
            .refused(
              data: JobEventRefusedData(
                channel: refusal.channel, member: refusal.member, reason: refusal.reason)))
          mayHaveMissed = true
        case .frame(.said(let named, let word)) where named == jobId:
          switch word {
          case .progress(let value):
            if let progress = value.progress { report(.progress(data: progress)) }
            // The channels have no order between them: a report may be of an attempt that is over,
            // and starts nothing.
            if stallAt != nil { stallAt = stallDeadline() }
          case .failed(let value):
            guard value.willRetry == true else {
              throw JobError(
                reason: .jobFailed, description: value.error, jobId: jobId,
                failureClass: value.failureClass)
            }
            stallAt = nil
            report(.failed(data: value))
          case .complete(let value): return .complete(data: try Completion.matching(value))
          case .cancelled: throw cancelled(jobId)
          case .announced(let job?):
            if let completion = try take(job) { return .complete(data: completion) }
          // The queue let go of the job, which its status says too, as the follower's end.
          case .announced(nil): mayHaveMissed = true
          }
        // Another job's word.
        case .frame(.said): break
        }
      }
    })
}
private func cancelStalled(_ job: JobId, wire: Bus, lifetime: Lifetime) {
  lifetime.start {
    _ = try? await wire.request(Operations.jobCancelRequested, JobCancelRequest(jobId: job))
  }
}
