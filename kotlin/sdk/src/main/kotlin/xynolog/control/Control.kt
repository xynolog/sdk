package xynolog.control

import kotlinx.serialization.KSerializer
import xynolog.types.ControlSender

/** A notification of the launcher's control API (protocol/specs/src/control/methods.json): its name, which side sends it, what its params are and the schema they are read against. [ControlMethods] holds each one. */
public class ControlNotification<P> internal constructor(
    public val name: String,
    public val sentBy: ControlSender,
    public val params: KSerializer<P>,
    /** The `$id` of the schema its params are read against: a key of [xynolog.SchemaTexts.CONTROL_SCHEMAS]. */
    public val paramsSchema: String,
) {
    override fun toString(): String = name
}

/** A method of the launcher's control API (protocol/specs/src/control/methods.json): its name, what its params and its result are and the schemas they are read against, whether it runs alone, and the notifications it sends besides notifications/progress. [ControlMethods] holds each one. */
public class ControlMethod<P, R> internal constructor(
    public val name: String,
    public val params: KSerializer<P>,
    public val result: KSerializer<R>,
    /** The `$id` of the schema a request's params are read against: a key of [xynolog.SchemaTexts.CONTROL_SCHEMAS]. */
    public val paramsSchema: String,
    /** The `$id` of the schema its result is read against. */
    public val resultSchema: String,
    public val exclusive: Boolean,
    public val sends: List<ControlNotification<*>>,
) {
    override fun toString(): String = name
}
