struct JobNamespace: JobNamespaceProtocol {
  let wire: Bus
  let bus: EventBus
  let roster: Roster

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
  /// Asks for a job, of `askedOf` when somebody is named, and of whoever takes it otherwise: the job
  /// as the queue has it.
  func create(_ job: JobDescription, askedOf: UserId?) async throws -> Job {
    try await wire.request(Operations.jobCreate, asking(for: job, of: askedOf)).response
  }
  /// Takes `job`, as the caller saw it: they hold it from then on, when the answer is that it was
  /// accepted, with the context a resource is made from and what an earlier attempt made. Whoever
  /// holds a job already takes it again, and is answered the same.
  func take(_ job: Job, instrument: [Instrument]?) async throws -> JobTakeReply {
    let command = JobTakeCommand(
      instrument: instrument, jobId: job.metadata.id, lastAttempt: job.lastAttemptNumber)
    return try await wire.request(Operations.jobTake, command).response
  }
  /// Says that `job`, which the caller holds, is done, with its result where there is one to give.
  func complete(_ job: JobRunning, result: JobResult?, instrument: [Instrument]?) async throws
    -> JobReply
  {
    try await settle(
      .completedJobSettleCommand(
        CompletedJobSettleCommand(
          instrument: instrument, jobId: job.metadata.id, attempt: job.attempt, result: result)))
  }
  /// Lets go of `job`, which the caller holds, with what it `reached`. It waits for somebody again,
  /// or is cancelled when a stop was asked for.
  func release(_ job: JobRunning, reached: JobReached?, instrument: [Instrument]?) async throws
    -> JobReply
  {
    try await settle(
      .releasedJobSettleCommand(
        ReleasedJobSettleCommand(
          instrument: instrument, jobId: job.metadata.id, attempt: job.attempt,
          completedUnits: reached?.completedUnits, unitCursors: reached?.unitCursors)))
  }
  private func settle(_ command: JobSettleCommand) async throws -> JobReply {
    try await wire.request(Operations.jobSettle, command).response
  }
  /// Asks for the job to stop. One that nobody holds is cancelled at once, and whoever holds one is
  /// told, and lets go of it once their work has stopped.
  func cancel(_ jobId: JobId, instrument: [Instrument]?) async throws -> JobReply {
    try await wire.request(
      Operations.jobCancelRequested, JobCancelRequest(instrument: instrument, jobId: jobId)
    ).response
  }
  /// Which workers run, by the account they run as.
  func workers() async throws -> [JobWorkersOfAccount] {
    try await wire.request(Operations.jobWorkersRequested, JobWorkersRequest()).response.accounts
  }
  /// The claims of `worker`, which takes jobs here from the first read of them.
  func claim(_ worker: Worker, options: ClaimOptions?) -> Claims {
    Claims(worker, at: roster, options: options ?? ClaimOptions())
  }
}

extension Job {
  /// The number of its last attempt, by which one who takes it says how they saw it: 0 for a job
  /// that nobody has held.
  fileprivate var lastAttemptNumber: Int {
    switch self {
    case .jobPending(let job): job.lastAttempt?.attempt.value ?? 0
    case .jobRunning(let job): job.lastAttempt?.attempt.value ?? 0
    // One that has ended is taken by nobody.
    case .jobComplete, .jobFailed, .jobCancelled: 0
    }
  }
}
