package xynolog

import kotlin.time.TimeSource

/** A moment `afterMs` from now, on `clock`. */
internal class Due(clock: TimeSource, private val afterMs: Long) {
    private val from = clock.markNow()

    /** How long until it comes: none once it has. */
    fun inMs(): Long = maxOf(afterMs - from.elapsedNow().inWholeMilliseconds, 0)

    /** Whether it has come. */
    fun isPast(): Boolean = inMs() == 0L
}
