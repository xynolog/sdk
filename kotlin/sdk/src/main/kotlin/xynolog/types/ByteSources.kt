@file:JvmName("ByteSources")

package xynolog.types

import java.io.ByteArrayInputStream
import java.io.InputStream
import java.nio.file.Files

/** A source of `bytes`, held whole: each opening reads them all, and states their length. */
public fun ByteSource.Companion.of(bytes: ByteArray): ByteSource.Produced = ByteSource.Produced({ ByteArrayInputStream(bytes) }, bytes.size.toLong())

/** Opens the bytes afresh, at the first byte, whichever kind they are: whoever calls it closes what it returns. */
internal fun ByteSource.opening(): InputStream = when (this) {
    is ByteSource.Held -> Files.newInputStream(path)
    is ByteSource.Produced -> open()
}

/** How many bytes an opening reads, as the source states it now: a held file's size, or what produced bytes state, null where they state none. */
internal fun ByteSource.stated(): Long? = when (this) {
    is ByteSource.Held -> Files.size(path)
    is ByteSource.Produced -> length
}
