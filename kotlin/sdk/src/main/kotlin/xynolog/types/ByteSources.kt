@file:JvmName("ByteSources")

package xynolog.types

import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.InputStream
import java.nio.channels.Channels
import java.nio.channels.FileChannel
import java.nio.file.Files
import java.nio.file.StandardOpenOption
import java.nio.file.attribute.BasicFileAttributes

/** A source of `bytes`, held whole: each opening reads them all, and states their length. */
public fun byteSourceOf(bytes: ByteArray): ByteSource.Produced = ByteSource.Produced({ ByteArrayInputStream(bytes) }, bytes.size.toLong())

/** How many bytes the sources of `lengths` are together: null where one states none. */
internal fun totalOf(lengths: List<Long?>): Long? = if (null in lengths) null else lengths.filterNotNull().sum()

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
 * Opens the bytes afresh, at the first byte, whichever kind they are: whoever
 * opens them releases them. A held file's opening states the size of the file
 * it opened, produced bytes' what they state. One that cannot be opened, or
 * whose size cannot be read, has failed, as has a held file that opens and is
 * not a regular file, a directory among them. The JDK reads no file's kind
 * from a channel, so that is read from its path once it is open.
 */
internal fun ByteSource.opening(): Opening = when (this) {
    is ByteSource.Held -> {
        val channel = opened { FileChannel.open(path, StandardOpenOption.READ) }
        val regular = try {
            Files.readAttributes(path, BasicFileAttributes::class.java).isRegularFile
        } catch (error: Throwable) {
            channel.close()
            throw failed("could not be measured", error)
        }
        if (!regular) {
            channel.close()
            throw failed("could not be opened: it is not a regular file", null)
        }
        val size = try {
            channel.size()
        } catch (error: Throwable) {
            channel.close()
            throw failed("could not be measured", error)
        }
        Opening(Channels.newInputStream(channel), size)
    }
    is ByteSource.Produced -> Opening(opened(open), length)
}

private fun <T> opened(open: () -> T): T = try {
    open()
} catch (error: Throwable) {
    throw failed("could not be opened", error)
}

/** One opening of a source, read a piece at a time and held to the length it states. */
internal class Opening(private val opened: InputStream, val stated: Long?) {
    /** How many of its bytes have been read. */
    private var read = 0L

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
