package xynolog

/**
 * What this SDK keeps for the row `name` of protocol/specs/src/client/timing.json: a row a caller may set is its
 * member of the default record, and any other row its constant.
 */
internal fun timingRow(name: String): Any {
    val getter = "get" + name.replaceFirstChar(Char::uppercaseChar)
    val record = listOf(ClientTiming(), TransportTiming()).firstOrNull { record -> record.javaClass.methods.any { it.name == getter && it.parameterCount == 0 } }
    if (record != null) return record.javaClass.getMethod(getter).invoke(record)
    val constant = name.replace(Regex("(?<=[a-z0-9])(?=[A-Z])"), "_").uppercase()
    return Timings::class.java.getDeclaredField(constant).apply { isAccessible = true }.get(null)
}
