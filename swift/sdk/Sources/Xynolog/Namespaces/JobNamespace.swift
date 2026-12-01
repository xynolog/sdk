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
  func status(_ jobId: JobId) async throws -> JobStatusResponse {
    try await wire.request(Operations.jobStatusRequested, JobStatusRequest(jobId: jobId)).response
  }
  func cancel(_ jobId: JobId) async throws -> Bool {
    try await wire.request(Operations.jobCancelRequested, JobCancelRequest(jobId: jobId)).response
      .cancelled
  }
  func pollUntilComplete(
    _ jobId: JobId, options: JobPollOptions?, onStatus: (@Sendable (JobStatusResponse) -> Void)?
  ) async throws -> JobStatusResponse {
    let interval = Duration.milliseconds(options?.everyMs ?? Timings.jobPollMs)
    let timeout = Duration.milliseconds(options?.withinMs ?? Timings.jobPollTimeoutMs)
    let elapsed = stopwatch(clock)
    while true {
      try Task.checkCancellation()
      if elapsed() >= timeout { throw BusRequestError(.busTimeout, "Job polling timed out") }
      let answer: JobStatusResponse
      do {
        answer = try await within(timeout - elapsed(), on: clock) { try await status(jobId) }
      } catch is RequestDeadline { throw BusRequestError(.busTimeout, "Job polling timed out") }
      onStatus?(answer)
      switch answer.status {
      case .complete, .failed, .cancelled: return answer
      case .pending, .running: break
      }
      let left = timeout - elapsed()
      if left <= .zero { throw BusRequestError(.busTimeout, "Job polling timed out") }
      try await clock.sleep(for: min(left, interval))
    }
  }
}
