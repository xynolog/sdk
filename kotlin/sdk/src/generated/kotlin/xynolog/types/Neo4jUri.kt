// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Where a Neo4j listens, and how it is reached: the scheme picks the connection. `bolt://` is Bolt (`bolt://host:7687`); `bolt+s://` is Bolt encrypted, with the server's certificate verified. There is no `bolt+ssc://`: a server's certificate is verified or the connection is refused, since encryption to a server nobody verified proves nothing about who answers. A private certificate authority is trusted through the system certificates of the container that connects. `http://` or `https://` is the server's Query API (`http://host:7474`). The Python Weaver and Librarian speak Bolt only, and refuse an HTTP address when they start. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class Neo4jUri(
    public val value: String,
)
