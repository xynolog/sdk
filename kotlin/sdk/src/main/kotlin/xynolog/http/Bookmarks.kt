package xynolog.http

import xynolog.types.LastEventIds

/**
 * Where a stream's place in each scope is kept across a client's lives. A
 * client that starts with the places its last life reached is sent what was
 * recorded since, and what it kept of those scopes is brought up to date by
 * replay.
 *
 * `load` gives the value class `LastEventIds`, so Java can neither call it
 * through this interface nor implement it: Java hands an `HttpTransport` a
 * `CoupledBookmarks`, and reads the places through `CoupledBookmarks.load`.
 */
public interface Bookmarks {
    /** The id of the last recorded event delivered on each scope, as kept. */
    public fun load(): LastEventIds
}
