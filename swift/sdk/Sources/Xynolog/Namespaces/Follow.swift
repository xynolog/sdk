import Foundation

extension RequestFailure {
  /// Whether the `follow` rule names the code it failed with, so that the request is asked again.
  var isAskedAgain: Bool {
    RetryContext.follow.retryable(
      status: nil, method: nil, keyed: false, code: requestFailureCode)
  }
}

/// The asking for `job`, of `askedOf` when somebody is named. Its key is made once, so that one
/// asking is one job however often it is sent.
func asking(for job: JobDescription, of askedOf: UserId?) -> JobCreateCommand {
  JobCreateCommand(key: UUID().uuidString, askedOf: askedOf, job: job)
}

/// What a follower goes by at its client.
struct Following: Sendable {
  let wire: Bus
  let bus: EventBus
  let transport: any Transport
  let lifetime: Lifetime
  let timing: ClientTiming
  let clock: any Clock<Duration>

  /// Asks for `job` and follows it to its end (protocol/contract/JOBS.md, Following a job).
  ///
  /// It is told how its job goes by the queue's announcements, each the whole job as it is after a
  /// change, and gives each copy that is later than the last it gave. It listens before it asks for
  /// the job, so an announcement that comes before the reply that names the job waits for that reply.
  ///
  /// It asks for the job's status only when it may have missed something: its stream opened again
  /// after a drop, an announcement was refused, or the queue let go of the job. It has one ask
  /// unanswered at a time, and what has it ask meanwhile has it ask once more. How long the job takes
  /// is nothing to it.
  func follow(_ job: JobDescription, askedOf: UserId?) -> Delegation {
    let create = asking(for: job, of: askedOf)
    return Delegation(Running(lifetime: lifetime) { try await followed(create, report: $0) })
  }

  private enum Wake: Sendable {
    case announced(Heard<JobAnnouncement>)
    case reopened
    case closed
    case came(Int, Outcome)
  }
  private enum Outcome: Sendable {
    case status(Result<Job, any Error>)
    case askAgain
  }

  private func followed(
    _ create: JobCreateCommand, report: @escaping @Sendable (Job) -> Void
  ) async throws -> Job {
    let source = bus.listen([Channels.jobAnnounce.name])
    // Every state from here on, however short, so that no drop is missed.
    let connection = transport.state.observations()
    let (wakes, send) = AsyncStream<Wake>.makeStream(bufferingPolicy: .unbounded)
    let arriving = spawn {
      do {
        for try await carried in source {
          send.yield(
            .announced(heard(JobAnnouncement.self, on: Channels.jobAnnounce.name, carried)))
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
    var underway = Underway<Outcome> { send.yield(.came($0, $1)) }
    defer {
      arriving.cancel()
      watching.cancel()
      underway.giveUpAll()
      source.dispose()
      send.finish()
    }
    let created = try await wire.request(Operations.jobCreate, create).response
    let jobId = created.metadata.id
    var followed = Followed(jobId: jobId, report: report)
    if let ended = try followed.give(created) { return ended }
    // Whether something may have been missed that no ask has been made for since.
    var mayHaveMissed = false
    var asking: Int?
    var askAgain: Int?
    for await wake in wakes {
      switch wake {
      case .closed:
        throw BusRequestError(.busClosed, "The client closed while it was following a job")
      case .reopened: mayHaveMissed = true
      // One that was refused may be of this job.
      case .announced(.refused): mayHaveMissed = true
      case .announced(.delivered(let announced)):
        guard announced.payload.jobId == jobId else { continue }
        if let job = announced.payload.job {
          if let ended = try followed.give(job) { return ended }
        } else {
          // The queue let go of the job: an ask for its status fails, which ends the follower.
          mayHaveMissed = true
        }
      case .came(let number, let outcome):
        guard underway.ended(number) else { continue }
        switch outcome {
        case .askAgain:
          askAgain = nil
          mayHaveMissed = true
        case .status(.success(let job)):
          asking = nil
          if let ended = try followed.give(job) { return ended }
        case .status(.failure(let failure as any RequestFailure)) where failure.isAskedAgain:
          asking = nil
          askAgain = underway.after(timing.jobAskAgainMs, on: clock, .askAgain)
        // The follower ends with it, and the job goes on.
        case .status(.failure(let failure)): throw failure
        }
      }
      if mayHaveMissed, asking == nil {
        mayHaveMissed = false
        underway.giveUp(askAgain)
        askAgain = nil
        let wire = wire
        asking = underway.begin {
          do {
            return .status(
              .success(
                try await wire.request(
                  Operations.jobStatusRequested, JobStatusRequest(jobId: jobId)
                ).response))
          } catch { return .status(.failure(error)) }
        }
      }
    }
    throw CancellationError()
  }

  /// The job followed, by the last copy given of it.
  private struct Followed {
    let jobId: JobId
    let report: @Sendable (Job) -> Void
    var revision: Int?

    /// Gives `job`, unless it is no later than the last given. One that completed is returned, as
    /// the last its follower gives; one that ended otherwise is given, and its end thrown.
    mutating func give(_ job: Job) throws(DelegatedJobError) -> Job? {
      if let revision, job.metadata.revision <= revision { return nil }
      revision = job.metadata.revision
      switch job {
      case .jobPending, .jobRunning: report(job)
      case .jobComplete: return job
      case .jobFailed(let failed):
        report(job)
        throw DelegatedJobError(
          reason: .jobFailed, description: failed.error.value, jobId: jobId,
          failureClass: failed.failureClass)
      case .jobCancelled:
        report(job)
        throw DelegatedJobError(
          reason: .jobCancelled, description: "The job was cancelled", jobId: jobId,
          failureClass: nil)
      }
      return nil
    }
  }
}
