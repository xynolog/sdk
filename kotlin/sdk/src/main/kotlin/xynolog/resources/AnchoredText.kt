@file:JvmName("AnchoredTexts")

package xynolog.resources

import kotlinx.serialization.SerializationException
import xynolog.bus.UNDECODED
import xynolog.bus.readOf
import xynolog.bus.said
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.mediatypes.derivesTextOf
import xynolog.types.AnchoredTextAbsent
import xynolog.types.AnchoredTextAbsentKind
import xynolog.types.ExtractedText
import xynolog.types.ExtractionDeclined
import xynolog.types.ExtractionOutcome
import xynolog.types.PageAnchoredText
import xynolog.types.PageAnchoredTextDeclined
import xynolog.types.PageAnchoredTextExtracted
import xynolog.types.PageAnchoredTextExtractedLinesItem
import xynolog.types.PdfTextItem
import xynolog.types.RepresentationRel
import xynolog.types.ResourceDescriptor
import xynolog.types.jsonOf
import xynolog.types.wireJson
import java.security.MessageDigest

/*
 * A resource's anchored text: the text of a PDF, or of another file whose text
 * is not its bytes, with where each word is. It is one of the resource's
 * files. These say which (protocol/specs/src/text/anchored-text-cases.json), and read
 * that file's bytes (protocol/specs/src/text/unpack-cases.json), as every SDK does.
 * `browse.resourceAnchoredText` finds the file, reads it and unpacks it.
 */

/**
 * Which anchored text a reader of `resource` takes: what `taken` makes of its
 * checksum, or, where there is none to take, what `absent` makes of why. It is
 * the one that says it was read from the display's bytes, wherever it is
 * among the representations. One read from other bytes would put its words
 * where they are not, and is passed over. There is none to take of a display
 * whose media type has no anchored text (`no-map`), nor where none was read
 * from its bytes (`not-yet`).
 */
public fun <T> anchoredTextChecksum(resource: ResourceDescriptor, taken: (String) -> T, absent: (AnchoredTextAbsent) -> T): T {
    val display = primaryRepresentation(resource)
    if (display == null || !derivesTextOf(display.mediaType)) return absent(AnchoredTextAbsent(AnchoredTextAbsentKind.NoMap))
    val checksum = display.checksum?.let { read ->
        representationsOf(resource).firstNotNullOfOrNull { held -> held.checksum.takeIf { held.rel == RepresentationRel.AnchoredText && held.contentChecksum == read } }
    }
    return if (checksum == null) absent(AnchoredTextAbsent(AnchoredTextAbsentKind.NotYet)) else taken(checksum)
}

/**
 * The bytes of an anchored text unpacked: the text with an item for each word,
 * in the file's order, and what the file says of how it was read; or the
 * decline that says why there is none.
 *
 * A file is taken whole or refused whole. One that is no JSON, is not of the
 * shape `PageAnchoredText`, or has a word that is no stretch of its text
 * throws a `TransportError` whose code is `error`.
 */
public fun unpackAnchoredText(data: ByteArray): ExtractionOutcome = when (val packed = packedIn(data)) {
    is PageAnchoredTextDeclined -> ExtractionDeclined(declined = packed.declined)
    is PageAnchoredTextExtracted -> {
        val length = packed.text.codePointCount(0, packed.text.length)
        val items = packed.lines.flatMapIndexed { at, line ->
            line.words.mapIndexed { place, word -> itemOf(line, word, length) ?: throw noAnchoredText("its `lines[$at].words[$place]` is no stretch of its text") }
        }
        ExtractedText(
            text = packed.text,
            items = items,
            method = packed.method,
            pdfClass = packed.pdfClass,
            ocrConfidence = packed.ocrConfidence,
            unreadPages = packed.unreadPages,
        )
    }
}

/** What the bytes of an anchored text hold, or the refusal of ones that are none. */
private fun packedIn(data: ByteArray): PageAnchoredText {
    val value = try {
        jsonOf(data.decodeToString(throwOnInvalidSequence = true))
    } catch (_: CharacterCodingException) {
        throw noAnchoredText("it is no JSON")
    } catch (_: SerializationException) {
        throw noAnchoredText("it is no JSON")
    }
    val read = readOf(PageAnchoredText.serializer().descriptor, value)
    read.fault?.let { throw noAnchoredText(it.said()) }
    return try {
        wireJson.decodeFromJsonElement(PageAnchoredText.serializer(), read.value)
    } catch (_: IllegalArgumentException) {
        throw noAnchoredText(UNDECODED.said())
    }
}

/** A word of `line`, `[x, width, start, end]`, as an item; null where it is no stretch of a text of `length` code points. */
private fun itemOf(line: PageAnchoredTextExtractedLinesItem, word: List<Double>, length: Int): PdfTextItem? {
    if (word.size != 4) return null
    val (x, width, start, end) = word
    if (start % 1 != 0.0 || end % 1 != 0.0 || start < 0 || start >= end || end > length) return null
    return PdfTextItem(start = start.toLong(), end = end.toLong(), page = line.p, x = x, y = line.y, width = width, height = line.h)
}

private fun noAnchoredText(why: String) = TransportError(TransportErrorCode.Error, "The file is not an anchored text: $why")

/** The checksum a representation of `bytes` states: their SHA-256, in lowercase hexadecimal. */
internal fun checksumOf(bytes: ByteArray): String = MessageDigest.getInstance("SHA-256").digest(bytes).toHexString()
