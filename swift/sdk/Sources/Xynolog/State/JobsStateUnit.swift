import Synchronization

/// How many jobs each page is asked for.
private let jobsPerPage = 200

/// Every job the queue of a knowledge base has, or those of one of its resources, whoever asked for
/// them: the open ones, and each that ended, for as long as the queue keeps it. It rests on the
/// queue's word alone, the list and the announcements (protocol/contract/JOBS.md § Following every
/// job), and starts no job and cancels none.
public final class JobsStateUnit: StateUnit {
  private struct Work: Sendable {
    var held: [JobId: Job] = [:]
    /// The jobs the listing under way has given, and those announced since it began.
    var heardOf: Set<JobId>?
    /// The listing under way, or its wait to begin another. Whatever gives it up cancels it under the
    /// lock, and it takes each of its steps under the lock too, so one given up takes no other.
    var listing: Task<Void, Never>?

    /// Holds `job`, unless the copy held is as late: whether it was taken.
    mutating func take(_ job: Job) -> Bool {
      let metadata = job.metadata
      if let before = held[metadata.id], before.metadata.revision >= metadata.revision {
        return false
      }
      held[metadata.id] = job
      return true
    }

    /// Oldest first, and by id among equals: the queue's own order, which compares both as text.
    var inOrder: [Job] {
      held.values.sorted { left, right in
        let (left, right) = (left.metadata, right.metadata)
        return left.created == right.created
          ? byCodePoint(left.id.value, right.id.value) : byCodePoint(left.created, right.created)
      }
    }
  }

  /// The jobs, whether they have been listed yet, and why the last listing failed.
  public let state = Watched(JobsState(jobs: [], isListed: false))
  private let work = Mutex(Work())
  private let life = Lifetime()
  private let job: any JobNamespaceProtocol
  private let resourceId: ResourceId?
  private let clock: any Clock<Duration>
  private let wait: Duration

  /// Follows the jobs of `resourceId`, or, without one, every job of the knowledge base.
  public init(client: XynologClient, resourceId: ResourceId? = nil) {
    job = client.job
    self.resourceId = resourceId
    clock = client.clock
    wait = .milliseconds(client.timing.jobStatusPollMs)
    let announced = client.job.announce()
    life.onEnd { announced.dispose() }
    life.start { [weak self] in
      do {
        for try await one in announced { self?.hear(one) }
      } catch {}
    }
    let connection = client.state.observations()
    life.start { [weak self] in
      var wasOpen = false
      for await state in connection {
        let isOpen = state == .open
        if isOpen, !wasOpen { self?.reopened() }
        wasOpen = isOpen
      }
    }
  }

  private func reopened() { work.withLock { list(&$0) } }

  /// Takes one announcement, or lists again in place of one refused, which may be of any job.
  private func hear(_ announcement: Heard<JobAnnouncement>) {
    work.withLock { work in
      guard case .delivered(let delivered) = announcement else { return list(&work) }
      let announced = delivered.payload
      if let resourceId, let job = announced.job, job.params.resourceId != resourceId { return }
      work.heardOf?.insert(announced.jobId)
      let changed =
        if let job = announced.job { work.take(job) } else {
          work.held.removeValue(forKey: announced.jobId) != nil
        }
      if changed { show(work) }
    }
  }

  private func show(_ work: Work) {
    var shown = state.value
    shown.jobs = work.inOrder
    state.set(shown)
  }

  /// Begins a listing, in place of the one under way or the wait for one.
  private func list(_ work: inout Work) {
    work.listing?.cancel()
    guard !life.ended else { return }
    work.heardOf = []
    work.listing = spawn { [weak self, job, resourceId, clock, wait] in
      guard !Task.isCancelled else { return }
      do {
        var after: JobPosition?
        repeat {
          let page = try await job.list(
            JobListRequest(resourceId: resourceId, after: after, limit: jobsPerPage))
          after = self?.take(page)
        } while after != nil
      } catch {
        guard self?.failed(error) == true else { return }
        do { try await clock.sleep(for: wait) } catch { return }
        self?.waited()
      }
    }
  }

  /// Takes a page of the listing under way: where the next begins, when there is one to ask for.
  private func take(_ page: JobListResponse) -> JobPosition? {
    work.withLock { work in
      guard !Task.isCancelled, var heardOf = work.heardOf else { return nil }
      for job in page.jobs {
        let id = job.metadata.id
        // The queue has let go of it since the page was read.
        if heardOf.contains(id), work.held[id] == nil { continue }
        heardOf.insert(id)
        _ = work.take(job)
      }
      if let next = page.next {
        work.heardOf = heardOf
        show(work)
        return next
      }
      work.heardOf = nil
      work.held = work.held.filter { heardOf.contains($0.key) }
      state.set(JobsState(jobs: work.inOrder, isListed: true))
      return nil
    }
  }

  /// Says why the listing under way failed: whether it may yet succeed.
  private func failed(_ error: any Error) -> Bool {
    work.withLock { work in
      guard !Task.isCancelled else { return false }
      work.heardOf = nil
      var shown = state.value
      shown.failure = error
      state.set(shown)
      return (error as? any RequestFailure)?.isAskedAgain == true
    }
  }

  private func waited() {
    work.withLock { work in
      if !Task.isCancelled { list(&work) }
    }
  }

  public func dispose() {
    life.end()
    work.withLock { work in
      work.listing?.cancel()
      work.heardOf = nil
      state.finish()
    }
  }

  deinit { dispose() }
}
