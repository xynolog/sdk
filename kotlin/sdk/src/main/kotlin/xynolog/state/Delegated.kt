package xynolog.state

import xynolog.Delegation
import xynolog.errors.BusRequestError
import xynolog.errors.DelegationFailure
import xynolog.errors.JobError
import xynolog.errors.TransportError
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.types.Job

/**
 * The job a unit delegated last, as state: whether it is under way, the job as
 * it stands and then as it ended, and why it ended without completing. `T` is
 * what the unit says of the job that is under way, and `idle` what it says
 * where none is.
 *
 * The job is held from the queue's answer to its creation, and stays once it
 * has ended, until it is dismissed or the next is asked for. A job asked for
 * before the last goes on, and is shown no more.
 */
internal class Delegated<T>(private val idle: T, private val tasks: Tasks) {
    private val runs = Variable(idle)
    private val shown = Variable<Job?>(null)
    private val failing = Variable<DelegationFailure?>(null)

    /** How many were asked for: the last is the one shown. */
    private var asked = 0L

    val underWay: Watched<T> = runs.reading()
    val job: Watched<Job?> = shown.reading()
    val failure: Watched<DelegationFailure?> = failing.reading()

    /** Show the job `delegation` asks for from now on, as `saying` until it ends. */
    fun show(saying: T, delegation: Delegation) {
        val turn = synchronized(this) {
            asked += 1
            shown.set(null)
            failing.set(null)
            runs.set(saying)
            asked
        }
        tasks.run { follow(turn, delegation) }
    }

    private suspend fun follow(turn: Long, delegation: Delegation) {
        try {
            delegation.collect { job -> whileLast(turn) { shown.set(job) } }
        } catch (failure: JobError) {
            ended(turn, failure)
        } catch (failure: BusRequestError) {
            ended(turn, failure)
        } catch (failure: TransportError) {
            ended(turn, failure)
        } finally {
            // An error that is no follower's is thrown on, and the job is under way here no more all the same.
            whileLast(turn) { runs.set(idle) }
        }
    }

    /** Why the job ended is said before the end itself. */
    private fun ended(turn: Long, failure: DelegationFailure): Unit = whileLast(turn) { failing.set(failure) }

    /** Do `change` while the job asked for `turn`th is the one shown. */
    private inline fun whileLast(turn: Long, change: () -> Unit): Unit = synchronized(this) {
        if (asked == turn) change()
    }

    /** Show the job no more, nor why it ended. */
    fun dismiss(): Unit = synchronized(this) {
        shown.set(null)
        failing.set(null)
    }

    /** Nothing is under way here any more, and every state ends. The job is left as it was seen last. */
    fun end() {
        runs.set(idle)
        runs.end()
        shown.end()
        failing.end()
    }
}
