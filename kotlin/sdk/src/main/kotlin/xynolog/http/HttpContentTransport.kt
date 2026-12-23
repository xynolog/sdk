@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.http

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.cancel
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.flow.consumeAsFlow
import kotlinx.coroutines.flow.flow
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import okhttp3.MediaType
import okhttp3.RequestBody
import okio.BufferedSink
import xynolog.bus.BusLog
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.identifiers.ResourceId
import xynolog.telemetry.Telemetry
import xynolog.telemetry.callersTrace
import xynolog.telemetry.futureOf
import xynolog.transport.ContentTransport
import xynolog.transport.Events
import xynolog.transport.Upload
import xynolog.types.AnchoredTextAnswer
import xynolog.types.Binary
import xynolog.types.ByteSource
import xynolog.types.CreateResourceResponse
import xynolog.types.GetAnnotationsResponse
import xynolog.types.GetResourceResponse
import xynolog.types.OneOrMoreAgents
import xynolog.types.Opening
import xynolog.types.PutBinaryRequest
import xynolog.types.ResourceOrigin
import xynolog.types.ResourceRepresentation
import xynolog.types.ResourceRepresentationStream
import xynolog.types.ResourceUpload
import xynolog.types.ServiceTelemetryLogLinesBusOpsItem
import xynolog.types.SourceFailed
import xynolog.types.UploadProgress
import xynolog.types.UploadProgressFinished
import xynolog.types.UploadProgressProgress
import xynolog.types.UploadProgressStarted
import xynolog.types.opening
import xynolog.types.wireJson
import xynolog.types.wireText
import java.io.IOException
import java.util.UUID
import java.util.concurrent.CompletableFuture
import java.util.concurrent.atomic.AtomicReference

/** Where the route reads a resource: its `{id}`, the id as it is, which the rule an id is held to keeps a segment. */
private fun GatewayRoute.pathOf(resourceId: ResourceId): String = path.replace("{id}", resourceId.value)

/** `text` as a part's header states it: what would end the value, or the line, written as `%XX`. */
private fun quoted(text: String): String = text.replace("\"", "%22").replace("\r", "%0D").replace("\n", "%0A")

/** An upload's body, as [UPLOAD_RESOURCE] sends it: each field under its own name, in the order the spec's form states them, and the bytes as the part [UploadField.File]. */
private class Form(request: PutBinaryRequest, private val unreleased: (Throwable) -> Unit) {
    val boundary = "xynolog-${UUID.randomUUID().toString().replace("-", "")}"
    private val file: ByteSource = request.file
    private val before: ByteArray
    private val after: ByteArray

    init {
        // Every field the spec's form states, made from the request through the generated form: a field the
        // request has no value for is left out, and one the form gains fails HttpContentTransportTest until it is set here.
        val form = wireJson.encodeToJsonElement(
            ResourceUpload.serializer(),
            ResourceUpload(
                name = request.name,
                file = Binary(ByteArray(0)),
                format = request.format,
                storageUri = request.storageUri,
                language = request.language?.takeIf { it.isNotEmpty() },
                entityTypes = request.entityTypes?.takeIf { it.isNotEmpty() }?.let { names -> JsonArray(names.map(::JsonPrimitive)).toString() },
                sourceAnnotationId = request.sourceAnnotationId,
                sourceResourceId = request.sourceResourceId,
                generationPrompt = request.generationPrompt?.takeIf { it.isNotEmpty() },
                originatedFrom = request.originatedFrom?.let { wireText(ResourceOrigin.serializer(), it) },
                generator = request.generator?.let { wireText(OneOrMoreAgents.serializer(), it) },
                jobId = request.jobId,
                isDraft = request.isDraft?.toString(),
                cloneToken = request.cloneToken?.takeIf { it.isNotEmpty() },
                archiveOriginal = request.archiveOriginal?.toString(),
            ),
        ).jsonObject
        val before = StringBuilder()
        val after = StringBuilder()
        for ((field, stated) in form) {
            val member = UploadField.entries.single { it.wire == field }
            if (member == UploadField.File) continue
            val value = (stated as JsonPrimitive).content
            val part = "--$boundary\r\nContent-Disposition: form-data; name=\"${quoted(field)}\"\r\n\r\n$value\r\n"
            // The fields every upload sends come before the bytes, so whatever reads the form knows what the bytes are before it meets them.
            if (member.required) before.append(part) else after.append(part)
        }
        before.append("--$boundary\r\nContent-Disposition: form-data; name=\"${UploadField.File.wire}\"; filename=\"${quoted(request.name)}\"\r\nContent-Type: ${request.format}\r\n\r\n")
        this.before = before.toString().toByteArray()
        this.after = "\r\n$after--$boundary--\r\n".toByteArray()
    }

    /** The one length of the whole upload, null where its source states none: a held file's size as the upload begins. */
    private var length: Long? = null

    /** The opening the next sending reads, made before that sending is: none once one has taken it. */
    private val unread = AtomicReference<Opening?>(null)

    /**
     * Begin the upload, and give the one length it has: what produced bytes
     * state, or the size of a held file's first opening, which its first
     * sending reads. A held file that cannot be opened has none, and has
     * failed: the upload ends with it.
     */
    fun begin(): Long? {
        length = when (file) {
            is ByteSource.Produced -> file.length
            is ByteSource.Held -> try {
                file.opening().also { unread.set(it) }.stated
            } catch (failed: SourceFailed) {
                kept(failed)
                null
            }
        }
        return length
    }

    /**
     * The body, a piece at a time, its source opened afresh each time it is
     * sent, before it is, and closed once it is sent, refused or given up.
     * Its length is the upload's; with none, the body is sent chunked. A
     * source that failed, or a held file opened at another size than the
     * upload's, throws its failure, and nothing is sent. `sent` is told how
     * many of the source's bytes have been taken to be sent, of how many it
     * states: a body sent again counts from its first byte again.
     */
    fun body(sent: (Long, Long?) -> Unit): RequestBody {
        failure?.let { throw it }
        if (unread.get() == null) unread.set(open())
        val stated = length
        return object : RequestBody() {
            override fun contentType(): MediaType? = null

            override fun contentLength(): Long = stated?.let { before.size + it + after.size } ?: -1

            // Each sending is made by the SDK, which makes the body afresh for it.
            override fun isOneShot(): Boolean = true

            override fun writeTo(sink: BufferedSink) {
                // A source that failed is not opened again: the upload ends with it.
                failure?.let { throw IOException(it.why, it) }
                val opened = try {
                    unread.getAndSet(null) ?: open()
                } catch (failed: SourceFailed) {
                    throw IOException(failed.why, failed)
                }
                try {
                    sink.write(before)
                    while (true) {
                        val bytes = try {
                            opened.next()
                        } catch (failed: SourceFailed) {
                            throw IOException(failed.why, kept(failed))
                        } ?: break
                        sink.write(bytes)
                        sent(opened.read, stated)
                    }
                    // Said once its bytes are all read, so a source of none says all of it, none, was sent.
                    sent(opened.read, stated)
                    sink.write(after)
                } finally {
                    opened.release(unreleased)
                }
            }
        }
    }

    /** Close the opening no sending took, if one is left. */
    fun close() {
        unread.getAndSet(null)?.release(unreleased)
    }

    /** An opening of the source for one sending, which states the upload's length or has failed. */
    private fun open(): Opening {
        val opened = try {
            file.opening()
        } catch (failed: SourceFailed) {
            throw kept(failed)
        }
        if (opened.stated == length) return opened
        opened.release(unreleased)
        throw kept(SourceFailed("the upload's source is ${opened.stated} bytes, not the $length it states", null))
    }

    /** How the source failed, once it has: the upload ends with it, never sent again. */
    @Volatile
    var failure: SourceFailed? = null
        private set

    /** The source's first failure, which every later one is taken as. */
    private fun kept(failed: SourceFailed): SourceFailed = failure ?: failed.also { failure = it }
}

/** What a read asks, as its bus log line shows it: the resource, and which of its parts when not its bytes whole. */
private fun asked(resourceId: ResourceId, part: String?): JsonObject = JsonObject(
    buildMap {
        put("resourceId", JsonPrimitive(resourceId.value))
        part?.let { put(it, JsonPrimitive(true)) }
    },
)

/** Content over the gateway an `HttpTransport` speaks to: its work runs on the transport's context. */
public class HttpContentTransport(private val transport: HttpTransport) : ContentTransport {
    private val exchange = transport.exchange
    private val scope = CoroutineScope(transport.context + SupervisorJob(transport.context[Job]))

    override fun putBinary(request: PutBinaryRequest): Upload {
        // A source that could not be closed is reported, and the upload ends as its sending does.
        val unreleased = { error: Throwable ->
            exchange.failed(TransportError(TransportErrorCode.Error, "the upload's source could not be closed").apply { initCause(error) })
            Unit
        }
        val form = Form(request, unreleased)
        // The upload's own name, the same on every attempt at it.
        val key = UUID.randomUUID().toString()
        val progress = Channel<UploadProgress>(Channel.UNLIMITED)
        var said = -1L
        val report = { sent: Long, of: Long? ->
            // Never less than it last said: a body sent again, after a renewal or a failed attempt, counts from where it was.
            synchronized(progress) {
                if (sent > said) {
                    said = sent
                    progress.trySend(UploadProgressProgress(bytesUploaded = sent, totalBytes = of))
                }
            }
        }
        val sending = scope.async(callersTrace()) {
            try {
                val length = form.begin()
                progress.trySend(UploadProgressStarted(totalBytes = length))
                val described = buildMap {
                    put("name", JsonPrimitive(request.name))
                    put("format", JsonPrimitive(request.format))
                    put("storageUri", JsonPrimitive(request.storageUri))
                    length?.let { put("sizeBytes", JsonPrimitive(it)) }
                }
                val created = Telemetry.putting(request.format, length) {
                    BusLog.line(ServiceTelemetryLogLinesBusOpsItem.PUT, "content", JsonObject(described), null, null, Telemetry.active())
                    // A held file that could not be opened ends the upload here, in its span, having begun stating no length.
                    form.failure?.let { throw it }
                    // No deadline: how long an upload takes is how large the resource is.
                    exchange.answer(
                        CreateResourceResponse.serializer(),
                        UPLOAD_RESOURCE.method,
                        UPLOAD_RESOURCE.path,
                        headers = mapOf("Content-Type" to "$UPLOAD_RESOURCE_SENDS; boundary=${form.boundary}", REQUEST_HEADER_IDEMPOTENCY_KEY to key),
                        body = { form.body(report) },
                        atLength = true,
                    )
                }
                synchronized(progress) { progress.trySend(UploadProgressFinished(resourceId = created.resourceId)) }
                created
            } catch (failure: Throwable) {
                // A source that failed ends the upload as an error of its own, whatever the send failed with.
                val failed = form.failure ?: throw failure
                throw exchange.failed(failed.transportError())
            } finally {
                form.close()
                progress.close()
            }
        }
        return Upload(sending, Events(progress.consumeAsFlow()) { progress.close() })
    }

    private suspend fun arriving(resourceId: ResourceId, streamed: Boolean): Arriving =
        exchange.begin(GET_RESOURCE_REPRESENTATION.method, GET_RESOURCE_REPRESENTATION.pathOf(resourceId), streamed = streamed)

    private fun Arriving.contentType(): String = header("content-type") ?: "application/octet-stream"

    override suspend fun getBinary(resourceId: ResourceId): ResourceRepresentation = Telemetry.getting(resourceId, stream = false) {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(resourceId, null), null, null, Telemetry.active())
        whole(resourceId)
    }

    private suspend fun whole(resourceId: ResourceId): ResourceRepresentation {
        val arrived = arriving(resourceId, streamed = false)
        val bytes = try {
            arrived.bytes()
        } catch (error: IOException) {
            throw exchange.failed(TransportError.withoutResponse("${GET_RESOURCE_REPRESENTATION.method} ${GET_RESOURCE_REPRESENTATION.pathOf(resourceId)} ended before its bytes did: ${error.message}"))
        }
        return ResourceRepresentation(data = Binary(bytes), contentType = arrived.contentType())
    }

    @JvmExposeBoxed
    override fun getBinaryFuture(resourceId: ResourceId): CompletableFuture<ResourceRepresentation> = scope.futureOf { getBinary(resourceId) }

    override suspend fun getBinaryStream(resourceId: ResourceId): ResourceRepresentationStream = Telemetry.getting(resourceId, stream = true) {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(resourceId, "stream"), null, null, Telemetry.active())
        stream(resourceId)
    }

    private suspend fun stream(resourceId: ResourceId): ResourceRepresentationStream {
        val arrived = arriving(resourceId, streamed = true)
        val pieces = flow {
            arrived.use {
                while (true) {
                    val piece = try {
                        it.piece()
                    } catch (error: IOException) {
                        // Closed by its reader, it ends: nothing failed.
                        if (it.closed) break
                        throw exchange.failed(TransportError.withoutResponse("${GET_RESOURCE_REPRESENTATION.method} ${GET_RESOURCE_REPRESENTATION.pathOf(resourceId)} ended before its bytes did: ${error.message}"))
                    } ?: break
                    emit(piece)
                }
            }
        }
        return ResourceRepresentationStream(stream = Events(pieces, arrived::close), contentType = arrived.contentType())
    }

    @JvmExposeBoxed
    override fun getBinaryStreamFuture(resourceId: ResourceId): CompletableFuture<ResourceRepresentationStream> = scope.futureOf { getBinaryStream(resourceId) }

    override suspend fun getResourceGraph(resourceId: ResourceId): GetResourceResponse = Telemetry.gettingGraph(resourceId) {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(resourceId, "graph"), null, null, Telemetry.active())
        exchange.answer(GetResourceResponse.serializer(), GET_RESOURCE_JSON_LD.method, GET_RESOURCE_JSON_LD.pathOf(resourceId))
    }

    @JvmExposeBoxed
    override fun getResourceGraphFuture(resourceId: ResourceId): CompletableFuture<GetResourceResponse> = scope.futureOf { getResourceGraph(resourceId) }

    override suspend fun getAnnotations(resourceId: ResourceId): GetAnnotationsResponse = Telemetry.gettingAnnotations(resourceId) {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(resourceId, "annotations"), null, null, Telemetry.active())
        exchange.answer(GetAnnotationsResponse.serializer(), GET_RESOURCE_ANNOTATIONS.method, GET_RESOURCE_ANNOTATIONS.pathOf(resourceId))
    }

    @JvmExposeBoxed
    override fun getAnnotationsFuture(resourceId: ResourceId): CompletableFuture<GetAnnotationsResponse> = scope.futureOf { getAnnotations(resourceId) }

    override suspend fun getAnchoredText(resourceId: ResourceId): AnchoredTextAnswer = Telemetry.gettingAnchoredText(resourceId) {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(resourceId, "anchoredText"), null, null, Telemetry.active())
        exchange.answer(AnchoredTextAnswer.serializer(), GET_RESOURCE_ANCHORED_TEXT.method, GET_RESOURCE_ANCHORED_TEXT.pathOf(resourceId))
    }

    @JvmExposeBoxed
    override fun getAnchoredTextFuture(resourceId: ResourceId): CompletableFuture<AnchoredTextAnswer> = scope.futureOf { getAnchoredText(resourceId) }

    override fun close(): Unit = scope.cancel()
}
