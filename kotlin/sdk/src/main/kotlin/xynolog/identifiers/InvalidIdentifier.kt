package xynolog.identifiers

/** A string that is not an id of the kind it was to be. */
public class InvalidIdentifier(
    /** The kind it was to be. */
    public val kind: String,
    /** The rule of that kind, as the spec writes it. */
    public val pattern: String,
    /** What was refused. */
    public val value: String,
) : IllegalArgumentException("\"$value\" is not a $kind: it does not match $pattern")
