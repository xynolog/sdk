import Foundation

/// What is said of a job: by its worker, and by the dispatcher where it concludes the job itself.
private enum Word: Sendable {
  case progress(JobReportProgressCommand)
  case failed(JobFailCommand)
  case complete(JobCompleteCommand)
  case cancelled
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
    default: return nil
    }
  }
}
private enum FollowWake: Sendable {
  case created(Result<JobCreatedResultResponse, any Error>)
  case frame(Lifecycle)
  case closed
  case status(UUID, Result<Job, any Error>)
  case due(UUID)
}
/// How the follower of a cancelled job ends, whether it heard so or learned it from the status.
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
func follow<Completion: FollowedCompletion, Timer: Clock>(
  create: JobCreateCommand, wire: Bus, bus: EventBus,
  lifetime: Lifetime, timing: ClientTiming, stallMs: Int? = nil,
  clock: Timer, completion: Completion.Type
) -> Delegation<Completion> where Timer.Duration == Duration {
  Delegation(
    Running(lifetime: lifetime) { report in
      let source = bus.listen([
        Channels.jobReportProgress.name, Channels.jobComplete.name, Channels.jobFail.name,
        Channels.jobConclude.name,
      ])
      let (wakes, send) = AsyncStream<FollowWake>.makeStream(bufferingPolicy: .unbounded)
      let arriving = spawn {
        do {
          for try await carried in source {
            if let event = Lifecycle(carried) { send.yield(.frame(event)) }
          }
        } catch {}
        send.yield(.closed)
      }
      let creating = spawn {
        do {
          send.yield(
            .created(.success(try await wire.request(Operations.jobCreate, create).response)))
        } catch { send.yield(.created(.failure(error))) }
      }
      var timer: Task<Void, Never>?
      var timerID: UUID?
      var asking: (UUID, Task<Void, Never>)?
      defer {
        arriving.cancel()
        creating.cancel()
        timer?.cancel()
        asking?.1.cancel()
        source.dispose()
        send.finish()
      }
      var job: JobCreatedResultResponse?
      var held: [Lifecycle] = []
      var askAt: Timer.Instant?
      var stallAt = stallMs.map { clock.now.advanced(by: .milliseconds($0)) }
      var iterator = wakes.makeAsyncIterator()
      while true {
        try Task.checkCancellation()
        if let deadline = stallAt, clock.now >= deadline {
          if let job { cancelStalled(job.jobId, wire: wire, lifetime: lifetime) }
          throw JobError(
            reason: .jobStalled, description: "The job stalled without an update",
            jobId: job?.jobId, failureClass: nil)
        }
        timer?.cancel()
        timerID = nil
        if let due = [askAt, stallAt].compactMap({ $0 }).min() {
          let id = UUID()
          timerID = id
          timer = spawn {
            do {
              try await clock.sleep(until: due, tolerance: nil)
              send.yield(.due(id))
            } catch {}
          }
        }
        guard let wake = await iterator.next() else { throw CancellationError() }
        try Task.checkCancellation()
        var heard: [Lifecycle] = []
        switch wake {
        case .created(let answer):
          job = try answer.get()
          if let job { report(.created(data: job)) }
          askAt = clock.now.advanced(by: .milliseconds(timing.jobSilenceMs))
          heard = held
          held.removeAll()
        case .frame(let event):
          if job == nil { held.append(event) } else { heard.append(event) }
        case .closed: throw BusRequestError(.busClosed, "The client closed while following a job")
        case .due(let id): if id != timerID { continue }
        case .status(let id, let result):
          guard asking?.0 == id else { continue }
          asking = nil
          let status: Job?
          switch result {
          case .success(let answer): status = answer
          // An ask that failed with a code the `follow` rule names is asked again at the next poll;
          // any other failure ends the follower with it, and the job goes on.
          case .failure(let error as any RequestFailure)
          where error.isAskedAgain:
            status = nil
          case .failure(let error): throw error
          }
          if let status {
            guard status.metadata.id == job?.jobId else {
              throw TransportError(.error, "The status is not the followed job's")
            }
            switch status {
            case .jobComplete(let ended): return .complete(data: try Completion.learned(ended))
            case .jobFailed(let ended):
              throw JobError(
                reason: .jobFailed, description: ended.error, jobId: ended.metadata.id,
                failureClass: ended.failureClass)
            case .jobCancelled(let ended): throw cancelled(ended.metadata.id)
            case .jobPending, .jobRunning: break
            }
          }
        }
        for event in heard {
          switch event {
          case .refused(let refusal):
            // It may be this job's or another's, and it is no word of the job: it answers no status
            // asked, and starts neither the silence nor the stall deadline again.
            report(
              .refused(
                data: JobEventRefusedData(
                  channel: refusal.channel, member: refusal.member, reason: refusal.reason)))
          case .said(let named, let word) where named == job?.jobId:
            asking?.1.cancel()
            asking = nil
            switch word {
            case .progress(let value):
              if let progress = value.progress { report(.progress(data: progress)) }
              askAt = clock.now.advanced(by: .milliseconds(timing.jobSilenceMs))
            case .failed(let value):
              guard value.willRetry == true else {
                throw JobError(
                  reason: .jobFailed, description: value.error, jobId: value.jobId,
                  failureClass: value.failureClass)
              }
              report(.failed(data: value))
              askAt = nil
            case .complete(let value): return .complete(data: try Completion.matching(value))
            case .cancelled: throw cancelled(named)
            }
            stallAt = stallMs.map { clock.now.advanced(by: .milliseconds($0)) }
          case .said:
            // Another job's word.
            break
          }
        }
        if let deadline = askAt, clock.now >= deadline, let job {
          askAt = clock.now.advanced(by: .milliseconds(timing.jobStatusPollMs))
          if asking == nil {
            let id = UUID()
            asking = (
              id,
              spawn {
                do {
                  send.yield(
                    .status(
                      id,
                      .success(
                        try await wire.request(
                          Operations.jobStatusRequested, JobStatusRequest(jobId: job.jobId)
                        ).response)))
                } catch { send.yield(.status(id, .failure(error))) }
              }
            )
          }
        }
      }
    })
}
private func cancelStalled(_ job: JobId, wire: Bus, lifetime: Lifetime) {
  lifetime.start {
    _ = try? await wire.request(Operations.jobCancelRequested, JobCancelRequest(jobId: job))
  }
}
