@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.state

import xynolog.StateUnit
import xynolog.XynologClient
import xynolog.errors.DelegationFailure
import xynolog.identifiers.UserId
import xynolog.transport.Watched
import xynolog.types.GenerationJobParams
import xynolog.types.Job

/**
 * Generation, as state: whether a resource is being generated, the job, and
 * why it ended without a result.
 *
 * A generation is under way from when it is asked for to when its job ends, a
 * wait to be tried again among it. The job is held as the queue has it, from
 * its creation, and stays once it has ended, until it is dismissed or the next
 * is asked for: what it made is in the job that is complete, and how far it
 * came in the one that is not. Why it ended without a result is held with it.
 * `locale` is the language a generation is written in when its request states
 * none: BCP 47.
 */
public class YieldStateUnit(private val client: XynologClient, private val locale: String) : StateUnit {
    private val tasks = Tasks(client.links.scope.coroutineContext)
    private val delegated = Delegated(false, tasks)

    /** Whether a generation is under way. */
    public val isGenerating: Watched<Boolean> get() = delegated.underWay

    /** The job asked for last, as the queue has it and then as it ended. None before the queue has it, and once dismissed. */
    public val job: Watched<Job?> get() = delegated.job

    /**
     * Why the last job ended without a result: it failed or was cancelled, or
     * it could be followed no further. None while one is under way, after one
     * that completed, and once dismissed.
     */
    public val failure: Watched<DelegationFailure?> get() = delegated.failure

    /** Generate a resource from a gathered context, as `client.yield.delegate` does. It is written in this unit's locale when `params` states no language. */
    @JvmOverloads
    @JvmExposeBoxed
    public fun generate(params: GenerationJobParams, askedOf: UserId? = null) {
        val written = if (params.language.isNullOrEmpty()) params.copy(language = locale) else params
        delegated.show(true, client.yield.delegate(written, askedOf))
    }

    /** Show the last job no more, nor why it ended. */
    public fun dismissJob(): Unit = delegated.dismiss()

    /** Stop following: the job goes on, and every state ends. */
    override fun close() {
        tasks.stop()
        delegated.end()
    }
}
