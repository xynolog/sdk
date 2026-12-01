@file:JvmName("ByteSources")

package xynolog.types

import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.InputStream
import java.nio.file.Files

/** A source of `bytes`, held whole: each opening reads them all, and states their length. */
public fun ByteSource.Companion.of(bytes: ByteArray): ByteSource.Produced = ByteSource.Produced({ ByteArrayInputStream(bytes) }, bytes.size.toLong())

/** How many of a source's bytes an upload reads at a time. */
internal const val PIECE_BYTES = 64 * 1024

/** A source of an upload's bytes that failed: it could not be opened or read, or gave other than the length it states. */
internal class SourceFailed(val why: String, cause: Throwable?) : RuntimeException(why, cause) {
    /** What the upload ends with: an error of its own, the source's error as its cause where it had one. */
    fun transportError(): TransportError {
        val sources = cause
        return TransportError(TransportErrorCode.Error, why).apply { sources?.let { initCause(it) } }
    }
}

private fun failed(how: String, cause: Throwable?): SourceFailed = SourceFailed("the upload's source $how", cause)

/**
 * How many bytes an opening reads, as the source states it now: a held
 * file's size, or what produced bytes state, null where they state none. A
 * held file that cannot be measured has failed, as one that cannot be opened has.
 */
internal fun ByteSource.stated(): Long? = try {
    when (this) {
        is ByteSource.Held -> Files.size(path)
        is ByteSource.Produced -> length
    }
} catch (error: Throwable) {
    throw failed("could not be opened", error)
}

/** Opens the bytes afresh, at the first byte, whichever kind they are, held to `stated`: whoever opens them releases them. */
internal fun ByteSource.opening(stated: Long?): Opening = Opening(
    try {
        when (this) {
            is ByteSource.Held -> Files.newInputStream(path)
            is ByteSource.Produced -> open()
        }
    } catch (error: Throwable) {
        throw failed("could not be opened", error)
    },
    stated,
)

/** One opening of a source, read a piece at a time and held to the length it states. */
internal class Opening(private val opened: InputStream, private val stated: Long?) {
    /** How many of its bytes have been read. */
    var read = 0L
        private set

    /** Its next piece, or null once it has given all it has: a read that fails, or a length other than it states, fails as the source's. */
    fun next(): ByteArray? {
        val bytes = try {
            opened.readNBytes(PIECE_BYTES)
        } catch (error: Throwable) {
            throw failed("could not be read", error)
        }
        if (bytes.isNotEmpty()) {
            read += bytes.size
            if (stated != null && read > stated) throw failed("gave more than the $stated bytes it states", null)
            return bytes
        }
        if (stated != null && read != stated) throw failed("gave $read bytes, not the $stated it states", null)
        return null
    }

    /** Every byte it has left, read as [next] reads them. */
    fun whole(): ByteArray {
        val bytes = ByteArrayOutputStream()
        while (true) bytes.write(next() ?: return bytes.toByteArray())
    }

    /** Closes it; a close that fails is told to `unreleased`, and changes nothing else. */
    fun release(unreleased: (Throwable) -> Unit) {
        try {
            opened.close()
        } catch (error: Throwable) {
            unreleased(error)
        }
    }
}
