package xynolog

import kotlinx.serialization.json.JsonElement
import xynolog.protocoldata.ProtocolData
import java.nio.file.Path

/** Protocol's printed tree, laid by scripts/print-protocol.sh, from the directory the tests run in. */
internal val PROTOCOL: Path = Path.of("../../protocol")

/** The schema of the tree whose file is `name.json`: the one `$id` that names it. */
internal fun schemaNamed(name: String): JsonElement =
    ProtocolData.schema(PROTOCOL, ProtocolData.SCHEMA_IDS.single { it.endsWith("/$name.json") })
