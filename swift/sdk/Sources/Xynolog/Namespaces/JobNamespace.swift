struct JobNamespace: JobNamespaceProtocol {
  let wire: Bus
  let bus: EventBus
  let transport: any Transport
  let lifetime: Lifetime
  let clock: any Clock<Duration>

  func claim(_ options: ClaimOptions) -> Claims {
    Claims(options: options, transport: transport, lifetime: lifetime, clock: clock)
  }
  func queued() -> Typed<JobQueuedEvent> { bus.frames(Channels.jobQueued) }
  func progress() -> Typed<JobReportProgressCommand> {
    bus.frames(Channels.jobReportProgress)
  }
  func complete() -> Typed<JobCompleteCommand> { bus.frames(Channels.jobComplete) }
  func fail() -> Typed<JobFailCommand> { bus.frames(Channels.jobFail) }
  func conclude() -> Typed<JobConclusion> { bus.frames(Channels.jobConclude) }
  /// Every `job:announce` from now on: a job as the queue has it after a change, or, with no `job`,
  /// the queue's letting go of one.
  func announce() -> Typed<JobAnnouncement> { bus.frames(Channels.jobAnnounce) }
  func status(_ jobId: JobId) async throws -> Job {
    try await wire.request(Operations.jobStatusRequested, JobStatusRequest(jobId: jobId)).response
  }
  /// One page of the jobs the queue has, or of one resource's, oldest first: the open ones, and each
  /// that ended, for as long as the queue keeps it. A page begins `after` the `next` of the one
  /// before; an answer with no `next` is the last page, however many jobs it has.
  func list(_ page: JobListRequest) async throws -> JobListResponse {
    try await wire.request(Operations.jobListRequested, page).response
  }
  func cancel(_ jobId: JobId) async throws -> Bool {
    try await wire.request(Operations.jobCancelRequested, JobCancelRequest(jobId: jobId)).response
      .cancelled
  }
  func pollUntilComplete(
    _ jobId: JobId, options: JobPollOptions?, onStatus: (@Sendable (Job) -> Void)?
  ) async throws -> Job {
    let interval = Duration.milliseconds(options?.everyMs ?? Timings.jobPollMs)
    let timeout = Duration.milliseconds(options?.withinMs ?? Timings.jobPollTimeoutMs)
    let elapsed = stopwatch(clock)
    while true {
      try Task.checkCancellation()
      if elapsed() >= timeout { throw BusRequestError(.busTimeout, "Job polling timed out") }
      let job: Job
      do {
        job = try await within(timeout - elapsed(), on: clock) { try await status(jobId) }
      } catch is RequestDeadline { throw BusRequestError(.busTimeout, "Job polling timed out") }
      onStatus?(job)
      switch job {
      case .jobComplete, .jobFailed, .jobCancelled: return job
      case .jobPending, .jobRunning: break
      }
      let left = timeout - elapsed()
      if left <= .zero { throw BusRequestError(.busTimeout, "Job polling timed out") }
      try await clock.sleep(for: min(left, interval))
    }
  }
}
