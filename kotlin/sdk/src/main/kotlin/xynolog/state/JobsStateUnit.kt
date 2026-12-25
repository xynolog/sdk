@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.state

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.ensureActive
import xynolog.StateUnit
import xynolog.XynologClient
import xynolog.errors.XynologError
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.namespaces.isAskedAgain
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.types.ConnectionState
import xynolog.types.Job
import xynolog.types.JobAnnouncement
import xynolog.types.JobListRequest
import xynolog.types.JobListResponse
import xynolog.types.JobPosition
import xynolog.types.JobsState

/** How many jobs each page is asked for. */
private const val JOBS_PER_PAGE = 200L

/** Oldest first, and by id among equals: the queue's own order, which compares both as text. */
private val QUEUE_ORDER: Comparator<Job> = compareBy({ it.metadata.created }, { it.metadata.id.value })

/**
 * Every job the queue of a knowledge base has, or, given a `resourceId`, those
 * of that resource, whoever asked for them: the open ones, and each that
 * ended, for as long as the queue keeps it. It rests on the queue's word
 * alone, the list and the announcements (protocol/contract/JOBS.md, Following
 * every job), and starts no job and cancels none. Its work runs in the
 * client's, and it never closes the client.
 */
public class JobsStateUnit
@JvmOverloads @JvmExposeBoxed
constructor(
    private val client: XynologClient,
    private val resourceId: ResourceId? = null,
) : StateUnit {
    private val following = Variable(JobsState(emptyList(), isListed = false))
    private val tasks = Tasks(client.links.scope.coroutineContext)
    private val held = HashMap<JobId, Job>()

    /** The jobs the listing under way has given, and those announced since it began; none when no listing is under way. */
    private var heardOf: MutableSet<JobId>? = null

    /** The listing under way, or its wait to begin another. */
    private var listing: kotlinx.coroutines.Job? = null

    /** The jobs, whether they have been listed yet, and why the last listing failed. */
    public val state: Watched<JobsState> = following.reading()

    init {
        // Taken now, so that a job announced from here on is heard.
        val announced = client.job.announce()
        tasks.run { announced.collect { heard(it) } }
        tasks.run {
            // A reader is given `Open` again only when the stream has left it, so each one is an opening.
            client.transport.state.collect { if (it == ConnectionState.Open) list() }
        }
    }

    /** Take one announcement, or list again in place of one refused, which may be of any job. */
    private fun heard(announcement: Heard<JobAnnouncement>): Unit = synchronized(this) {
        when (announcement) {
            is Heard.Delivered -> announced(announcement.frame.payload)
            is Refused -> list()
        }
    }

    private fun announced(announcement: JobAnnouncement) {
        val job = announcement.job
        if (job != null && resourceId != null && job.params.resourceId != resourceId) return
        heardOf?.add(announcement.jobId)
        val changed = if (job != null) take(job) else held.remove(announcement.jobId) != null
        if (changed) following.set(following.value.copy(jobs = inOrder()))
    }

    /** Hold `job`, unless the copy held is as late: whether it was taken. */
    private fun take(job: Job): Boolean {
        val before = held[job.metadata.id]
        if (before != null && before.metadata.revision >= job.metadata.revision) return false
        held[job.metadata.id] = job
        return true
    }

    private fun inOrder(): List<Job> = held.values.sortedWith(QUEUE_ORDER)

    /** Begin a listing, in place of the one under way or the wait for one. */
    private fun list(): Unit = synchronized(this) {
        listing?.cancel()
        heardOf = HashSet()
        listing = tasks.run { listEveryPage() }
    }

    private suspend fun CoroutineScope.listEveryPage() {
        try {
            var after: JobPosition? = null
            do {
                val page = client.job.list(JobListRequest(resourceId = resourceId, after = after, limit = JOBS_PER_PAGE))
                unlessGivenUp { take(page) }
                after = page.next
            } while (after != null)
        } catch (failure: XynologError) {
            unlessGivenUp { failed(failure) }
            if (!isAskedAgain(failure)) return
            delay(client.timing.jobStatusPollMs)
            unlessGivenUp { list() }
        }
    }

    /** Do `step`, the listing's next. One given up was cancelled under the same lock, and goes no further. */
    private fun CoroutineScope.unlessGivenUp(step: () -> Unit): Unit = synchronized(this@JobsStateUnit) {
        ensureActive()
        step()
    }

    private fun take(page: JobListResponse) {
        val heardOf = checkNotNull(heardOf) { "a page was taken with no listing under way" }
        for (job in page.jobs) {
            val id = job.metadata.id
            // The queue has let go of it since the page was read.
            if (id in heardOf && id !in held) continue
            heardOf += id
            take(job)
        }
        if (page.next == null) {
            held.keys.retainAll(heardOf)
            this.heardOf = null
            following.set(JobsState(inOrder(), isListed = true))
        } else {
            following.set(following.value.copy(jobs = inOrder()))
        }
    }

    private fun failed(failure: XynologError) {
        heardOf = null
        following.set(following.value.copy(failure = failure))
    }

    /** End the state for its readers, and give up the listing under way or the wait for one. Closing twice is closing once. */
    override fun close(): Unit = synchronized(this) {
        tasks.stop()
        following.end()
    }
}
