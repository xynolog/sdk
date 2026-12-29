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
import kotlinx.serialization.KSerializer
import kotlinx.serialization.builtins.ListSerializer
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
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.identity.encodeUriComponent
import xynolog.resources.unpackAnchoredText
import xynolog.telemetry.Telemetry
import xynolog.telemetry.callersTrace
import xynolog.telemetry.futureOf
import xynolog.transport.ContentTransport
import xynolog.transport.Events
import xynolog.transport.Upload
import xynolog.types.AddRepresentationResponse
import xynolog.types.AnchoredTextAbsent
import xynolog.types.AnchoredTextAbsentKind
import xynolog.types.AnchoredTextAnswer
import xynolog.types.AnchoredTextFieldsFormat
import xynolog.types.AnchoredTextFieldsRel
import xynolog.types.AnchoredTextUpload
import xynolog.types.Binary
import xynolog.types.ByteSource
import xynolog.types.Conversation
import xynolog.types.ConversationRunDetail
import xynolog.types.CreateResourceResponse
import xynolog.types.ExtractedText
import xynolog.types.ExtractionDeclined
import xynolog.types.GetAnnotationsResponse
import xynolog.types.GetResourceResponse
import xynolog.types.GivenTextUpload
import xynolog.types.Instrument
import xynolog.types.MessageUpload
import xynolog.types.Opening
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.RepresentationFields
import xynolog.types.RepresentationNotAcceptable
import xynolog.types.RepresentationNotAcceptableCode
import xynolog.types.RepresentationNotFound
import xynolog.types.RepresentationNotFoundCode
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
import xynolog.types.totalOf
import xynolog.types.wireJson
import xynolog.types.wireText
import java.io.IOException
import java.net.HttpURLConnection
import java.util.UUID
import java.util.concurrent.CompletableFuture
import java.util.concurrent.atomic.AtomicReference

/** Where the route reads a resource: its `{id}`, the id as it is, which the rule an id is held to keeps a segment. */
internal fun GatewayRoute.pathOf(resourceId: ResourceId): String = path.replace("{id}", resourceId.value)

/** Where the route reads the file of a resource that has `checksum`. */
internal fun GatewayRoute.pathOf(resourceId: ResourceId, checksum: String): String = "${pathOf(resourceId)}?$QUERY_CHECKSUM=${encodeUriComponent(checksum)}"

/** Where the route is of a conversation: its `{conversationId}`, as it is. */
private fun GatewayRoute.pathOf(conversationId: ConversationId): String = path.replace("{conversationId}", conversationId.value)

/** Where the route is of a turn: its conversation's `{conversationId}` and its own `{turnId}`, as they are. */
private fun GatewayRoute.pathOf(conversationId: ConversationId, turnId: TurnId): String = pathOf(conversationId).replace("{turnId}", turnId.value)

/** Where the route is of a run: its conversation's `{conversationId}` and its own `{runId}`, as they are. */
private fun GatewayRoute.pathOf(conversationId: ConversationId, runId: RunId): String = pathOf(conversationId).replace("{runId}", runId.value)

/** `text` as a part's header states it: what would end the value, or the line, written as `%XX`. */
private fun quoted(text: String): String = text.replace("\"", "%22").replace("\r", "%0D").replace("\n", "%0A")

/** One file of an upload: the form's part `name`, which states its `filename` and its media type, `format`, and carries `source`'s bytes. */
private class FilePart(val name: String, val filename: String, val format: String, val source: ByteSource) {
    /** Its one length for the whole upload, null where its source states none: a held file's size as the upload begins. */
    var length: Long? = null
}

/** The part `name` that carries `request`'s file: `request` gives the file no name, so its filename is the last segment of where it goes. */
private fun partOf(name: String, request: PutRepresentationRequest): FilePart =
    FilePart(name, request.storageUri.substringAfterLast('/'), request.format, request.file)

/** What a file was made with, as the field that states it holds it. */
private fun textOf(instrument: List<Instrument>): String = wireText(ListSerializer(Instrument.serializer()), instrument)

/** The fields of `form`, one of the spec's: each member it states but `file`, whose bytes are sent as a part of their own. */
private fun <T> fieldsBeside(file: String, serializer: KSerializer<T>, form: T): JsonObject = JsonObject(wireJson.encodeToJsonElement(serializer, form).jsonObject - file)

/** What an upload states of a file it adds to a resource. */
private fun fieldsOf(request: PutRepresentationRequest): RepresentationFields = RepresentationFields(
    format = request.format,
    rel = request.rel,
    storageUri = request.storageUri,
    language = request.language?.takeIf { it.isNotEmpty() },
    instrument = request.instrument?.let(::textOf),
)

/** The form of [UPLOAD_RESOURCE]: the resource's display as the part [ResourceUploadField.File], then each further file as a part [ResourceUploadField.Representation]. */
private fun formOf(request: PutBinaryRequest, unreleased: (Throwable) -> Unit): Form {
    val further = request.representations.orEmpty()
    // Every field the spec's form states, made from the request through the generated form: a field the
    // request has no value for is left out, and one the form gains fails HttpContentTransportTest until it is set here.
    val form = ResourceUpload(
        name = request.name,
        file = Binary(ByteArray(0)),
        representationFields = further.takeIf { it.isNotEmpty() }?.let { wireText(ListSerializer(RepresentationFields.serializer()), it.map(::fieldsOf)) },
        format = request.format,
        storageUri = request.storageUri,
        language = request.language?.takeIf { it.isNotEmpty() },
        entityTypes = request.entityTypes?.takeIf { it.isNotEmpty() }?.let { names -> JsonArray(names.map(::JsonPrimitive)).toString() },
        sourceAnnotationId = request.sourceAnnotationId,
        sourceResourceId = request.sourceResourceId,
        generationPrompt = request.generationPrompt?.takeIf { it.isNotEmpty() },
        originatedFrom = request.originatedFrom?.let { wireText(ResourceOrigin.serializer(), it) },
        instrument = request.instrument?.let(::textOf),
        jobId = request.jobId,
        attempt = request.attempt?.value?.toString(),
        isDraft = request.isDraft?.toString(),
        cloneToken = request.cloneToken?.takeIf { it.isNotEmpty() },
        archiveOriginal = request.archiveOriginal?.toString(),
    )
    return Form(
        fieldsBeside(ResourceUploadField.File.wire, ResourceUpload.serializer(), form),
        listOf(FilePart(ResourceUploadField.File.wire, request.name, request.format, request.file)) + further.map { partOf(ResourceUploadField.Representation.wire, it) },
        unreleased,
    )
}

/** The form of [UPLOAD_REPRESENTATION]: what is stated of the file, and the file as the part [RepresentationUploadField.File]. */
private fun formOf(request: PutRepresentationRequest, unreleased: (Throwable) -> Unit): Form =
    Form(
        wireJson.encodeToJsonElement(RepresentationFields.serializer(), fieldsOf(request)).jsonObject,
        listOf(partOf(RepresentationUploadField.File.wire, request)),
        unreleased,
    )

/** The form of [UPLOAD_REPRESENTATION] an anchored text is sent as: what is stated of it, and the text as the part [AnchoredTextUploadField.File]. Its caller names no file, so its filename is what it is of its resource. */
private fun formOf(request: PutAnchoredTextRequest, unreleased: (Throwable) -> Unit): Form {
    val form = AnchoredTextUpload(
        contentChecksum = request.contentChecksum,
        replaces = request.replaces,
        jobId = request.jobId,
        attempt = request.attempt?.value?.toString(),
        language = request.language?.takeIf { it.isNotEmpty() },
        instrument = request.instrument?.let(::textOf),
        file = Binary(ByteArray(0)),
    )
    return Form(
        fieldsBeside(AnchoredTextUploadField.File.wire, AnchoredTextUpload.serializer(), form),
        listOf(FilePart(AnchoredTextUploadField.File.wire, form.rel.value, form.format.value, request.file)),
        unreleased,
    )
}

/** The form of [UPLOAD_MESSAGE]: what is stated of the turn, and the message as the part [MessageUploadField.File], under its name. */
private fun formOf(request: PutMessageRequest, unreleased: (Throwable) -> Unit): Form {
    val form = MessageUpload(
        name = request.name,
        file = Binary(ByteArray(0)),
        format = request.format,
        priorTurnId = request.priorTurnId,
        runId = request.runId,
        instrument = request.instrument?.let(::textOf),
    )
    return Form(
        fieldsBeside(MessageUploadField.File.wire, MessageUpload.serializer(), form),
        listOf(FilePart(MessageUploadField.File.wire, request.name, request.format, request.file)),
        unreleased,
    )
}

/** The form of [UPLOAD_GIVEN_TEXT]: which text it is, and the text as the part [GivenTextUploadField.File]. The upload gives the text no name, so its filename is which text it is. */
private fun formOf(request: PutGivenTextRequest, unreleased: (Throwable) -> Unit): Form =
    Form(
        fieldsBeside(GivenTextUploadField.File.wire, GivenTextUpload.serializer(), GivenTextUpload(madeAs = request.madeAs, file = Binary(ByteArray(0)))),
        listOf(FilePart(GivenTextUploadField.File.wire, request.madeAs.value, givenTextFormat(request.madeAs), request.file)),
        unreleased,
    )

private val LINE_END = "\r\n".toByteArray()

/**
 * An upload's body: each field of `text` as a part under its own name, and
 * then `files`, in order, so whatever reads the form knows what each file is
 * before it meets its bytes.
 */
private class Form(text: JsonObject, private val files: List<FilePart>, private val unreleased: (Throwable) -> Unit) {
    val boundary = "xynolog-${UUID.randomUUID().toString().replace("-", "")}"
    private val fields = text.entries.joinToString("") { (name, value) ->
        "--$boundary\r\nContent-Disposition: form-data; name=\"${quoted(name)}\"\r\n\r\n${(value as JsonPrimitive).content}\r\n"
    }.toByteArray()

    /** What each file's bytes follow, in the files' order. */
    private val heads = files.map { file ->
        "--$boundary\r\nContent-Disposition: form-data; name=\"${quoted(file.name)}\"; filename=\"${quoted(file.filename)}\"\r\nContent-Type: ${file.format}\r\n\r\n".toByteArray()
    }
    private val end = "--$boundary--\r\n".toByteArray()

    /** How many bytes the upload's files are together, null where one's source states none. */
    private var length: Long? = null

    /** The openings the next sending reads, made before that sending is: none of a file whose opening a sending has taken. */
    private val unread = AtomicReference(emptyMap<FilePart, Opening>())

    /**
     * Begin the upload, and give the one length its files have together: of
     * each, what produced bytes state, or the size of a held file's first
     * opening, which its first sending reads. A held file that cannot be
     * opened has none, and has failed: the upload ends with it. A `format`
     * that holds a line break would write a header of its own in its file's
     * part: it is refused, and no source is opened.
     */
    fun begin(): Long? {
        files.firstOrNull { '\r' in it.format || '\n' in it.format }?.let {
            throw TransportError(TransportErrorCode.Error, "the format of an upload's file holds a line break: ${JsonPrimitive(it.format)}")
        }
        val measured = mutableMapOf<FilePart, Opening>()
        try {
            for (file in files) {
                file.length = when (val source = file.source) {
                    is ByteSource.Produced -> source.length
                    is ByteSource.Held -> source.opening().also { measured[file] = it }.stated
                }
            }
            length = totalOf(files.map { it.length })
        } catch (failed: SourceFailed) {
            kept(failed)
        }
        unread.set(measured)
        return length
    }

    /**
     * The body, a piece at a time, each file's source opened afresh each time
     * it is sent, before it is, and closed once it is sent, refused or given
     * up. Its length is the upload's; with none, the body is sent chunked. A
     * source that failed, or a held file opened at another size than its
     * length, throws its failure, and nothing is sent. `sent` is told how
     * many of the files' bytes have been taken to be sent, of how many they
     * state: a body sent again counts from its first byte again.
     */
    fun body(sent: (Long, Long?) -> Unit): RequestBody {
        failure?.let { throw it }
        unread.set(openings())
        val stated = length
        return object : RequestBody() {
            override fun contentType(): MediaType? = null

            override fun contentLength(): Long = stated?.let { it + fields.size + heads.sumOf { head -> head.size + LINE_END.size } + end.size } ?: -1

            // Each sending is made by the SDK, which makes the body afresh for it.
            override fun isOneShot(): Boolean = true

            override fun writeTo(sink: BufferedSink) {
                // A source that failed is not opened again: the upload ends with it.
                failure?.let { throw IOException(it.why, it) }
                val opened = try {
                    openings()
                } catch (failed: SourceFailed) {
                    throw IOException(failed.why, failed)
                }
                try {
                    var taken = 0L
                    sink.write(fields)
                    for ((file, head) in files.zip(heads)) {
                        val opening = opened.getValue(file)
                        sink.write(head)
                        while (true) {
                            val bytes = try {
                                opening.next()
                            } catch (failed: SourceFailed) {
                                throw IOException(failed.why, kept(failed))
                            } ?: break
                            sink.write(bytes)
                            taken += bytes.size
                            sent(taken, stated)
                        }
                        sink.write(LINE_END)
                    }
                    // Said once the files' bytes are all read, so files of none say all of it, none, was sent.
                    sent(taken, stated)
                    sink.write(end)
                } finally {
                    opened.values.forEach { it.release(unreleased) }
                }
            }
        }
    }

    /** Close the openings no sending took. */
    fun close(): Unit = unread.getAndSet(emptyMap()).values.forEach { it.release(unreleased) }

    /** An opening of each file for one sending, those no sending took among them. One that cannot be had closes the rest. */
    private fun openings(): Map<FilePart, Opening> {
        val opened = unread.getAndSet(emptyMap()).toMutableMap()
        try {
            for (file in files) opened.getOrPut(file) { open(file) }
        } catch (failed: SourceFailed) {
            opened.values.forEach { it.release(unreleased) }
            throw failed
        }
        return opened
    }

    /** An opening of `file`'s source for one sending, which states the file's length or has failed. */
    private fun open(file: FilePart): Opening {
        val opened = try {
            file.source.opening()
        } catch (failed: SourceFailed) {
            throw kept(failed)
        }
        if (opened.stated == file.length) return opened
        opened.release(unreleased)
        throw kept(SourceFailed("the upload's source is ${opened.stated} bytes, not the ${file.length} it states", null))
    }

    /** How a source failed, once one has: the upload ends with it, never sent again. */
    @Volatile
    var failure: SourceFailed? = null
        private set

    /** The first failure of a source, which every later one is taken as. */
    private fun kept(failed: SourceFailed): SourceFailed = failure ?: failed.also { failure = it }
}

/** Where a resource's bytes are read: its display's, or, given `checksum`, those of its representation that has it. */
private fun bytesPathOf(resourceId: ResourceId, checksum: String?): String =
    if (checksum == null) GET_RESOURCE_REPRESENTATION.pathOf(resourceId) else GET_RESOURCE_REPRESENTATION.pathOf(resourceId, checksum)

/** What a read asks, as its bus log line shows it: the resource, the checksum of the representation asked for by it, and which of the resource's parts when not its bytes whole. */
private fun asked(resourceId: ResourceId, checksum: String?, part: String?): JsonObject = JsonObject(
    buildMap {
        put("resourceId", JsonPrimitive(resourceId.value))
        checksum?.let { put("checksum", JsonPrimitive(it)) }
        part?.let { put(it, JsonPrimitive(true)) }
    },
)

/** The media type of a packed anchored text: what one is uploaded as, and asked for by. */
private val ANCHORED_TEXT = AnchoredTextFieldsFormat.ApplicationVndXynologAnchoredTextPlusJson.value

/** Why a resource has no anchored text to give, where a refusal says so; null where it says something else. */
private fun whyAbsent(refused: Begun.Refused): AnchoredTextAbsent? = when (refused.failure.status) {
    HttpURLConnection.HTTP_NOT_ACCEPTABLE -> when (refusalOf(RepresentationNotAcceptable.serializer(), refused.body)?.code) {
        RepresentationNotAcceptableCode.NotYet -> AnchoredTextAbsent(AnchoredTextAbsentKind.NotYet)
        RepresentationNotAcceptableCode.NoSuchType -> AnchoredTextAbsent(AnchoredTextAbsentKind.NoMap)
        null -> null
    }
    HttpURLConnection.HTTP_NOT_FOUND -> when (refusalOf(RepresentationNotFound.serializer(), refused.body)?.code) {
        RepresentationNotFoundCode.Representation -> AnchoredTextAbsent(AnchoredTextAbsentKind.NoMap)
        RepresentationNotFoundCode.Resource, null -> null
    }
    else -> null
}

/** What a read of a conversation asks, as its bus log line shows it: the conversation, and which run over it when it is a run that is read. */
private fun asked(conversationId: ConversationId, runId: RunId?): JsonObject = JsonObject(
    buildMap {
        put("conversationId", JsonPrimitive(conversationId.value))
        runId?.let { put("runId", JsonPrimitive(it.value)) }
    },
)

/** Content over the gateway an `HttpTransport` speaks to: its work runs on the transport's context. */
public class HttpContentTransport(private val transport: HttpTransport) : ContentTransport {
    private val exchange = transport.exchange
    private val scope = CoroutineScope(transport.context + SupervisorJob(transport.context[Job]))

    /** A source that could not be closed is reported, and the upload ends as its sending does. */
    private fun unreleased(error: Throwable) {
        exchange.failed(TransportError(TransportErrorCode.Error, "the upload's source could not be closed").apply { initCause(error) })
    }

    override fun putBinary(request: PutBinaryRequest): Upload<CreateResourceResponse> = upload(
        UPLOAD_RESOURCE,
        UPLOAD_RESOURCE.path,
        UPLOAD_RESOURCE_SENDS,
        CreateResourceResponse.serializer(),
        formOf(request, ::unreleased),
        request.format,
        mapOf("name" to request.name, "format" to request.format, "storageUri" to request.storageUri),
    ) { it.resourceId }

    @JvmExposeBoxed
    override fun putRepresentation(resourceId: ResourceId, request: PutRepresentationRequest): Upload<AddRepresentationResponse> = upload(
        UPLOAD_REPRESENTATION,
        UPLOAD_REPRESENTATION.pathOf(resourceId),
        UPLOAD_REPRESENTATION_SENDS,
        AddRepresentationResponse.serializer(),
        formOf(request, ::unreleased),
        request.format,
        mapOf("resourceId" to resourceId.value, "format" to request.format, "rel" to request.rel.value, "storageUri" to request.storageUri),
    ) { resourceId }

    @JvmExposeBoxed
    override fun putAnchoredText(resourceId: ResourceId, request: PutAnchoredTextRequest): Upload<AddRepresentationResponse> = upload(
        UPLOAD_REPRESENTATION,
        UPLOAD_REPRESENTATION.pathOf(resourceId),
        UPLOAD_REPRESENTATION_SENDS,
        AddRepresentationResponse.serializer(),
        formOf(request, ::unreleased),
        ANCHORED_TEXT,
        mapOf("resourceId" to resourceId.value, "format" to ANCHORED_TEXT, "rel" to AnchoredTextFieldsRel.AnchoredText.value, "contentChecksum" to request.contentChecksum),
    ) { resourceId }

    @JvmExposeBoxed
    override fun putMessage(conversationId: ConversationId, turnId: TurnId, request: PutMessageRequest): Upload<CreateResourceResponse> = upload(
        UPLOAD_MESSAGE,
        UPLOAD_MESSAGE.pathOf(conversationId, turnId),
        UPLOAD_MESSAGE_SENDS,
        CreateResourceResponse.serializer(),
        formOf(request, ::unreleased),
        request.format,
        mapOf("conversationId" to conversationId.value, "turnId" to turnId.value, "name" to request.name, "format" to request.format),
    ) { it.resourceId }

    override fun putGivenText(request: PutGivenTextRequest): Upload<CreateResourceResponse> {
        val format = givenTextFormat(request.madeAs)
        return upload(
            UPLOAD_GIVEN_TEXT,
            UPLOAD_GIVEN_TEXT.path,
            UPLOAD_GIVEN_TEXT_SENDS,
            CreateResourceResponse.serializer(),
            formOf(request, ::unreleased),
            format,
            mapOf("madeAs" to request.madeAs.value, "format" to format),
        ) { it.resourceId }
    }

    /**
     * Send `form` to `path`, as every upload is sent. `format` is the media
     * type its span states, `described` what its bus log line shows of it
     * beside its size, and `resourceOf` the resource its last report names.
     */
    private fun <T : Any> upload(
        route: GatewayRoute,
        path: String,
        sends: String,
        answers: KSerializer<T>,
        form: Form,
        format: String,
        described: Map<String, String>,
        resourceOf: (T) -> ResourceId,
    ): Upload<T> {
        // The upload's own name, the same on every attempt at it, where its route takes one.
        val key = if (route.keyed) mapOf(REQUEST_HEADER_IDEMPOTENCY_KEY to UUID.randomUUID().toString()) else emptyMap()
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
                val shown = buildMap {
                    described.forEach { (name, value) -> put(name, JsonPrimitive(value)) }
                    length?.let { put("sizeBytes", JsonPrimitive(it)) }
                }
                val answer = Telemetry.putting(format, length) {
                    BusLog.line(ServiceTelemetryLogLinesBusOpsItem.PUT, "content", JsonObject(shown), null, null, Telemetry.active())
                    // A held file that could not be opened ends the upload here, in its span, having begun stating no length.
                    form.failure?.let { throw it }
                    // No deadline: how long an upload takes is how large the resource is.
                    exchange.answer(
                        answers,
                        route.method,
                        path,
                        headers = mapOf("Content-Type" to "$sends; boundary=${form.boundary}") + key,
                        body = { form.body(report) },
                        atLength = true,
                    )
                }
                synchronized(progress) { progress.trySend(UploadProgressFinished(resourceId = resourceOf(answer))) }
                answer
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

    private suspend fun arriving(path: String, streamed: Boolean): Arriving =
        exchange.begin(GET_RESOURCE_REPRESENTATION.method, path, streamed = streamed)

    /** A read of `path` whose answer began and then stopped before its bytes did, reported. */
    private fun cutShort(path: String, error: IOException): TransportError =
        exchange.failed(TransportError.withoutResponse("${GET_RESOURCE_REPRESENTATION.method} $path ended before its bytes did: ${error.message}"))

    private fun Arriving.contentType(): String = header("content-type") ?: "application/octet-stream"

    override suspend fun getBinary(resourceId: ResourceId, checksum: String?): ResourceRepresentation = Telemetry.getting(resourceId, stream = false) {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(resourceId, checksum, null), null, null, Telemetry.active())
        whole(bytesPathOf(resourceId, checksum))
    }

    private suspend fun whole(path: String): ResourceRepresentation {
        val arrived = arriving(path, streamed = false)
        return ResourceRepresentation(data = Binary(allOf(path, arrived)), contentType = arrived.contentType())
    }

    private suspend fun allOf(path: String, arrived: Arriving): ByteArray = try {
        arrived.bytes()
    } catch (error: IOException) {
        throw cutShort(path, error)
    }

    @JvmExposeBoxed
    override fun getBinaryFuture(resourceId: ResourceId, checksum: String?): CompletableFuture<ResourceRepresentation> = scope.futureOf { getBinary(resourceId, checksum) }

    override suspend fun getBinaryStream(resourceId: ResourceId, checksum: String?): ResourceRepresentationStream = Telemetry.getting(resourceId, stream = true) {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(resourceId, checksum, "stream"), null, null, Telemetry.active())
        stream(bytesPathOf(resourceId, checksum))
    }

    private suspend fun stream(path: String): ResourceRepresentationStream {
        val arrived = arriving(path, streamed = true)
        val pieces = flow {
            arrived.use {
                while (true) {
                    val piece = try {
                        it.piece()
                    } catch (error: IOException) {
                        // Closed by its reader, it ends: nothing failed.
                        if (it.closed) break
                        throw cutShort(path, error)
                    } ?: break
                    emit(piece)
                }
            }
        }
        return ResourceRepresentationStream(stream = Events(pieces, arrived::close), contentType = arrived.contentType())
    }

    @JvmExposeBoxed
    override fun getBinaryStreamFuture(resourceId: ResourceId, checksum: String?): CompletableFuture<ResourceRepresentationStream> =
        scope.futureOf { getBinaryStream(resourceId, checksum) }

    // Which of the resource's files the text is, the knowledge base says.
    override suspend fun getAnchoredText(resourceId: ResourceId): AnchoredTextAnswer = Telemetry.getting(resourceId, stream = false) {
        val asked = JsonObject(mapOf("resourceId" to JsonPrimitive(resourceId.value), "accept" to JsonPrimitive(ANCHORED_TEXT)))
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked, null, null, Telemetry.active())
        val path = GET_RESOURCE_REPRESENTATION.pathOf(resourceId)
        when (val begun = exchange.begun(GET_RESOURCE_REPRESENTATION.method, path, headers = mapOf("Accept" to ANCHORED_TEXT))) {
            is Begun.Refused -> whyAbsent(begun) ?: throw exchange.failed(begun.failure)
            is Begun.Answered -> unpacked(allOf(path, begun.arriving))
        }
    }

    private fun unpacked(packed: ByteArray): AnchoredTextAnswer {
        val unpacked = try {
            unpackAnchoredText(packed)
        } catch (broken: TransportError) {
            throw exchange.failed(broken)
        }
        return when (unpacked) {
            is ExtractedText -> unpacked
            is ExtractionDeclined -> unpacked
        }
    }

    @JvmExposeBoxed
    override fun getAnchoredTextFuture(resourceId: ResourceId): CompletableFuture<AnchoredTextAnswer> = scope.futureOf { getAnchoredText(resourceId) }

    override suspend fun getResourceGraph(resourceId: ResourceId): GetResourceResponse = Telemetry.gettingGraph(resourceId) {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(resourceId, null, "graph"), null, null, Telemetry.active())
        exchange.answer(
            GetResourceResponse.serializer(),
            GET_RESOURCE_REPRESENTATION_AS_LD_JSON.method,
            GET_RESOURCE_REPRESENTATION_AS_LD_JSON.pathOf(resourceId),
            headers = mapOf("Accept" to GET_RESOURCE_REPRESENTATION_AS_LD_JSON_ANSWERS),
        )
    }

    @JvmExposeBoxed
    override fun getResourceGraphFuture(resourceId: ResourceId): CompletableFuture<GetResourceResponse> = scope.futureOf { getResourceGraph(resourceId) }

    override suspend fun getAnnotations(resourceId: ResourceId): GetAnnotationsResponse = Telemetry.gettingAnnotations(resourceId) {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(resourceId, null, "annotations"), null, null, Telemetry.active())
        exchange.answer(GetAnnotationsResponse.serializer(), GET_RESOURCE_ANNOTATIONS.method, GET_RESOURCE_ANNOTATIONS.pathOf(resourceId))
    }

    @JvmExposeBoxed
    override fun getAnnotationsFuture(resourceId: ResourceId): CompletableFuture<GetAnnotationsResponse> = scope.futureOf { getAnnotations(resourceId) }

    override suspend fun getConversation(conversationId: ConversationId): Conversation {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(conversationId, null), null, null, Telemetry.active())
        return exchange.answer(Conversation.serializer(), GET_CONVERSATION.method, GET_CONVERSATION.pathOf(conversationId))
    }

    @JvmExposeBoxed
    override fun getConversationFuture(conversationId: ConversationId): CompletableFuture<Conversation> = scope.futureOf { getConversation(conversationId) }

    override suspend fun getConversationRun(conversationId: ConversationId, runId: RunId): ConversationRunDetail {
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.GET, "content", asked(conversationId, runId), null, null, Telemetry.active())
        return exchange.answer(ConversationRunDetail.serializer(), GET_CONVERSATION_RUN.method, GET_CONVERSATION_RUN.pathOf(conversationId, runId))
    }

    @JvmExposeBoxed
    override fun getConversationRunFuture(conversationId: ConversationId, runId: RunId): CompletableFuture<ConversationRunDetail> =
        scope.futureOf { getConversationRun(conversationId, runId) }

    override fun close(): Unit = scope.cancel()
}
