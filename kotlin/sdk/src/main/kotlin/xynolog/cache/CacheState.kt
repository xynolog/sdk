package xynolog.cache

import xynolog.types.CacheState
import xynolog.types.CacheStatus

/** Which state it is, as every SDK spells it. */
public val CacheState<*>.status: CacheStatus
    get() = when (this) {
        CacheState.Pending -> CacheStatus.Pending
        is CacheState.Ready -> CacheStatus.Ready
        is CacheState.Failed -> CacheStatus.Failed
    }
