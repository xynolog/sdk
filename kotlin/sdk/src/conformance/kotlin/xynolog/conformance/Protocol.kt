package xynolog.conformance

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.future.await
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.booleanOrNull
import kotlinx.serialization.json.longOrNull
import kotlinx.serialization.serializer
import xynolog.errors.BusRequestError
import xynolog.errors.IdentityUnverifiableError
import xynolog.errors.JobError
import xynolog.errors.SessionError
import xynolog.errors.SignInError
import xynolog.errors.SpanRefusedError
import xynolog.errors.TransportError
import xynolog.errors.UnknownKbError
import xynolog.errors.XynologError
import xynolog.types.ConformanceDriverLine
import xynolog.types.ConformanceDriverLineAbandoned
import xynolog.types.ConformanceDriverLineFailed
import xynolog.types.ConformanceDriverLineMisuse
import xynolog.types.ConformanceDriverLineOk
import xynolog.types.ConformanceDriverLineReady
import xynolog.types.ConformanceDriverLineUnsupported
import xynolog.types.ConformanceFailure
import xynolog.types.HttpStatus
import xynolog.types.jsonOf
import java.io.FileDescriptor
import java.io.FileOutputStream
import java.io.PrintStream
import java.util.concurrent.CompletableFuture

/** The suite's arguments made no sense: its mistake, never the SDK's. */
public class Misuse(message: String) : RuntimeException(message)

/** Every line out, one at a time and in UTF-8 whatever the locale: what settles an operation and what the client observes. */
public object Say {
    private val out = PrintStream(FileOutputStream(FileDescriptor.out), false, Charsets.UTF_8)

    @Synchronized
    @JvmStatic
    public fun line(line: ConformanceDriverLine) {
        out.println(wire.encodeToString(serializer<ConformanceDriverLine>(), line))
        out.flush()
    }
}

/** A failure as the suite reads one: the SDK's code, the status a server stated and what kind of failure a job's worker said it was, each where there is one, and its words. */
public fun failure(error: Exception): ConformanceFailure = ConformanceFailure(
    code = (error as? XynologError)?.let(::codeOf),
    status = (error as? TransportError)?.status?.let { HttpStatus(it.toLong()) },
    failureClass = (error as? JobError)?.failureClass,
    detail = error.message ?: "",
)

/** The code `error` carries, or none for a caller's mistake, which carries none. */
private fun codeOf(error: XynologError): String? = when (error) {
    is TransportError -> error.code
    is BusRequestError -> error.code
    is SignInError -> error.code
    is SessionError -> error.code
    is JobError -> error.code
    is IdentityUnverifiableError -> error.code
    is SpanRefusedError -> error.code
    is UnknownKbError -> null
}

internal fun JsonObject.text(name: String): String =
    (this[name] as? JsonPrimitive)?.takeIf { it.isString }?.content ?: throw Misuse("$name must be text")

internal fun JsonObject.optionalText(name: String): String? =
    if (name !in this || this[name] is JsonNull) null else text(name)

internal fun JsonObject.texts(name: String): List<String> =
    (this[name] as? JsonArray)?.map { (it as? JsonPrimitive)?.takeIf { p -> p.isString }?.content ?: throw Misuse("$name must be a list of text") }
        ?: throw Misuse("$name must be a list of text")

internal fun JsonObject.objects(name: String): List<JsonObject> =
    (this[name] as? JsonArray)?.map { it as? JsonObject ?: throw Misuse("$name must be a list of objects") }
        ?: throw Misuse("$name must be a list of objects")

internal fun JsonObject.count(name: String): Long =
    (this[name] as? JsonPrimitive)?.takeIf { !it.isString }?.longOrNull?.takeIf { it >= 0 } ?: throw Misuse("$name must be a whole number")

internal fun JsonObject.flag(name: String): Boolean =
    if (name !in this) false else (this[name] as? JsonPrimitive)?.takeIf { !it.isString }?.booleanOrNull ?: throw Misuse("$name must be true or false")

internal fun JsonObject.obj(name: String): JsonObject = this[name] as? JsonObject ?: throw Misuse("$name must be an object")

/** A driver: its operations, by name, those it answers before it reads the next line, and what it does when its input ends. */
internal interface Driver {
    val operations: Set<String>

    /** The operations answered in turn: each settles before the next line is read. The rest run beside what follows them. */
    val inTurn: Set<String>

    suspend fun run(id: Long, op: String, args: JsonObject): JsonElement

    fun finish()
}

/**
 * Serve the driver protocol (protocol/conformance/sdk/README.md, The driver
 * protocol): say ready, run each operation as it comes, and answer each once:
 * one the driver answers in turn before the next line is read, any other
 * beside what follows it. An operation the driver does not have is answered
 * at once, before the next is read. `abandon` ends the operation it names,
 * which then settles as abandoned.
 */
internal fun serve(make: (abandon: (Long) -> Boolean) -> Driver) {
    val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    val running = mutableMapOf<Long, Job>()
    val abandoned = mutableSetOf<Long>()
    val driver = make { id ->
        synchronized(running) {
            val job = running[id] ?: return@make false
            abandoned += id
            job.cancel()
            true
        }
    }
    Say.line(ConformanceDriverLineReady())
    val input = System.`in`.bufferedReader(Charsets.UTF_8)
    while (true) {
        val line = input.readLine() ?: break
        if (line.isBlank()) continue
        val request = try {
            jsonOf(line) as JsonObject
        } catch (_: Exception) {
            System.err.println("not an operation: $line")
            continue
        }
        val id = (request["id"] as? JsonPrimitive)?.longOrNull
        val op = (request["op"] as? JsonPrimitive)?.content
        if (id == null || op == null) {
            System.err.println("an operation with no id or op: $line")
            continue
        }
        if (op !in driver.operations) {
            Say.line(ConformanceDriverLineUnsupported(id))
            continue
        }
        if (op in driver.inTurn) {
            Say.line(runBlocking { answered(id, op) { driver.run(id, op, request) } })
            continue
        }
        synchronized(running) {
            running[id] = scope.launch {
                val answer = answered(id, op) { driver.run(id, op, request) }
                synchronized(running) {
                    running.remove(id)
                    if (answer is ConformanceDriverLineAbandoned && id !in abandoned) return@launch
                }
                Say.line(answer)
            }
        }
    }
    runBlocking {
        synchronized(running) { running.values.toList() }.forEach { it.cancel() }
    }
    driver.finish()
}

/** What settles an operation: its value, or why it has none. */
private suspend fun answered(id: Long, op: String, run: suspend () -> JsonElement): ConformanceDriverLine = try {
    ConformanceDriverLineOk(id, run())
} catch (_: CancellationException) {
    ConformanceDriverLineAbandoned(id)
} catch (misuse: Misuse) {
    ConformanceDriverLineMisuse(id, misuse.message ?: "misuse")
} catch (error: XynologError) {
    ConformanceDriverLineFailed(id, failure(error))
} catch (error: Exception) {
    System.err.println("$op failed: $error")
    error.printStackTrace()
    ConformanceDriverLineFailed(id, ConformanceFailure(code = "error", detail = error.toString()))
}

/** One operation of a driver written in Java: its answer, as a future the protocol awaits. */
public fun interface JavaOperation {
    public fun run(args: JsonObject): CompletableFuture<JsonElement>
}

/**
 * Serve the driver protocol for a driver written in Java: `operations` by
 * name, those `inTurn` answered before the next line is read, and `finish`
 * run when its input ends. An abandoned operation's future is cancelled.
 */
public fun serveJava(operations: Map<String, JavaOperation>, inTurn: Set<String>, finish: Runnable) {
    serve { _ ->
        object : Driver {
            override val operations: Set<String> = operations.keys
            override val inTurn: Set<String> = inTurn

            override suspend fun run(id: Long, op: String, args: JsonObject): JsonElement = operations.getValue(op).run(args).await()

            override fun finish() = finish.run()
        }
    }
}
