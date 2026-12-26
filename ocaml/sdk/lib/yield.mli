include Namespace_types.Yield

val stall_deadline_ms : int option -> int
(** How long a followed generation asked for [maxTokens] may run and say
    nothing, in milliseconds, before its follower gives up on it: the
    [generationStall] timings' floor, or their wait per token when that is
    longer, for the tokens asked for, or for the tokens assumed when none are. A
    generation says nothing while its model writes, so the silence it is allowed
    grows with how much it was asked to write. The time its job waits for a
    worker is not counted (contract/JOBS.md). *)
