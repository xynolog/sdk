// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/worker/generation_choices.ml: the values of a generation's `task` and `structure` a worker has words of its own for. */
@Generated
@Serializable
public data class WorkerGenerationChoices(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** The values of GenerationJobRequest's `task`, in order. */
    public val tasks: kotlin.collections.List<WorkerGenerationChoicesTasksItem>,
    /** The one of `tasks` a job that states no `task` is given. */
    public val unsetTask: String,
    /** The values of GenerationJobRequest's `structure`, in order. A job that states none is asked for none. */
    public val structures: kotlin.collections.List<WorkerGenerationChoicesStructuresItem>,
) {
    /** How Java makes a `WorkerGenerationChoices`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val tasks: kotlin.collections.List<WorkerGenerationChoicesTasksItem>,
        private val unsetTask: String,
        private val structures: kotlin.collections.List<WorkerGenerationChoicesStructuresItem>,
    ) {
        public fun build(): WorkerGenerationChoices = WorkerGenerationChoices(comment = comment, tasks = tasks, unsetTask = unsetTask, structures = structures)
    }

    public companion object {
        /** A builder of a `WorkerGenerationChoices` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, tasks: kotlin.collections.List<WorkerGenerationChoicesTasksItem>, unsetTask: String, structures: kotlin.collections.List<WorkerGenerationChoicesStructuresItem>): Builder = Builder(comment, tasks, unsetTask, structures)
    }
}
