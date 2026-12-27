"""The worker driver: a worker written on this SDK, as `protocol/conformance/worker` drives it.

It reaches the worker's surface only as a worker's author does: `job.claim`
on the SDK's client, the claims it returns, and the held jobs they hand out.

As a worker's code does, it runs each job it is handed in a span of its own,
`job:{jobType}` carrying the job's id as `job.id`: opened in the trace the
job states, where the job is handed to it, and ended once it has settled the
job. Everything it does for the job it does in that span, but an operation
the suite gives `continuing`, a W3C `traceparent`: that one it runs as a
worker's code serving something else runs it, in a span `elsewhere` whose
parent is that trace, carrying no `job.id`. The suite's operations for one
job arrive one at a time, each in a task of its own, so no `async with job`
block can hold them: the span is opened in `job.trace`, the value, as work
outside such a block is.

Started with `OTEL_EXPORTER_OTLP_ENDPOINT` in its environment, it exports its
telemetry there over OTLP/HTTP, and has exported all of it by the time it
exits.
"""

import asyncio
import sys
from collections.abc import Awaitable, Callable, Generator
from contextlib import AsyncExitStack, contextmanager
from typing import Final, final

from opentelemetry import context as otel_context
from opentelemetry import trace as otel_trace
from opentelemetry.context import Context
from opentelemetry.trace import Span, SpanKind
from protocol import (
    CLIENT_ROWS,
    DRIVER_TRACER,
    TRANSPORT_ROWS,
    Arguments,
    Misuse,
    Operation,
    client_timing,
    continued,
    count,
    exporting,
    failure,
    instrument_of,
    object_of,
    say,
    serve,
    text,
    texts,
    timing_of,
    transport_timing,
)
from pydantic import JsonValue, TypeAdapter, ValidationError

from xynolog import telemetry
from xynolog.claims import JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, Claims, HeldJob, Worker
from xynolog.client import XynologClient
from xynolog.errors import TransportError
from xynolog.events import Events
from xynolog.http import HttpTransport
from xynolog.identifiers import InvalidIdentifier, ResourceId
from xynolog.model import stated, written
from xynolog.transport import ConnectionState, ResourceHold
from xynolog.types import (
    Annotation,
    ClaimOptions,
    ClaimRefusal,
    ConformanceDriverLineClaimed,
    ConformanceDriverLineErrorStream,
    ConformanceDriverLineRefused,
    ConformanceDriverLineSignalled,
    ConformanceDriverLineStalled,
    ConformanceDriverLineState,
    ConformanceFailure,
    ConformanceHeldJob,
    Engine,
    FailureClass,
    HeldJobStall,
    InferenceLimits,
    JobCheckpoint,
    JobFailure,
    JobFilter,
    JobProgress,
    JobReached,
    JobReply,
    MarkJobResult,
    UnitCursor,
    YieldJobResult,
)
from xynolog.watched import Variable

_ACCEPTS: Final = TypeAdapter[list[JobFilter]](list[JobFilter])
_ENGINE: Final = TypeAdapter[Engine](Engine)
_LIMITS: Final = TypeAdapter[InferenceLimits](InferenceLimits)
_CURSORS: Final = TypeAdapter[dict[str, UnitCursor]](dict[str, UnitCursor])
_CLASS: Final = TypeAdapter[FailureClass](FailureClass)
_PROGRESS: Final = TypeAdapter[JobProgress](JobProgress)
_MARK_RESULT: Final = TypeAdapter[MarkJobResult](MarkJobResult)
_YIELD_RESULT: Final = TypeAdapter[YieldJobResult](YieldJobResult)
_ANNOTATIONS: Final = TypeAdapter[list[Annotation]](list[Annotation])

CLAIM_ROWS: Final = {field.alias or name: name for name, field in ClaimOptions.model_fields.items()}
"""Each row a worker's claiming is told, and its member of `ClaimOptions`."""


def _as_the_suite_wrote_it[T](shape: TypeAdapter[T], value: object, name: str) -> T:
    """What a case states as the wire carries it, as the SDK's type for it. One the type refuses is the suite's mistake."""
    try:
        return shape.validate_python(value)
    except ValidationError as error:
        raise Misuse(f"{name}: {error}") from error


def _cursors(args: Arguments) -> dict[str, UnitCursor] | None:
    """The cursors a case states for the units a job is part-way through, when it states any."""
    if "unitCursors" not in args:
        return None
    return _as_the_suite_wrote_it(_CURSORS, args["unitCursors"], "unitCursors")


def _failure_class(args: Arguments) -> FailureClass | None:
    """The class a case states for a failure, when it states one."""
    if "failureClass" not in args:
        return None
    return _as_the_suite_wrote_it(_CLASS, args["failureClass"], "failureClass")


def _held_job_of(job: HeldJob) -> ConformanceHeldJob:
    """The job as a claimed line reports it: its record, and its description as its verb's."""
    record = job.record
    return ConformanceHeldJob(
        job_id=record.job_id,
        job_type=record.job_type,
        resource_id=record.resource_id,
        params=record.params,
        attempt=record.attempt,
        completed_units=record.completed_units,
        unit_cursors=record.unit_cursors,
        retry_count=record.retry_count,
        max_retries=record.max_retries,
        description=job.description,
    )


def _reached(args: Arguments) -> JobReached:
    """What a case says the job had reached."""
    return JobReached(
        completed_units=texts(args, "completedUnits") if "completedUnits" in args else None,
        unit_cursors=_cursors(args),
    )


@final
class Driven:
    """One worker, and what the suite asked it to report."""

    def __init__(self, held: AsyncExitStack, reporters: asyncio.TaskGroup) -> None:
        self._held: Final = held
        self._reporters: Final = reporters
        self._transport: HttpTransport | None = None
        self._client: XynologClient[HttpTransport] | None = None
        self._waits = ClaimOptions()
        """The waits its claiming is told, as `open` stated them."""
        self._worker: Worker | None = None
        """The worker, from the first `claim` on: a later client is given it too."""
        self._claims: Claims | None = None
        self._in_hand: tuple[HeldJob, Span, Context] | None = None
        """The job the worker holds, until an operation settles it, the span it is run in, and the context in which that span is
        the current one."""
        self._holds: Final[list[ResourceHold]] = []
        self._telling: Final[list[asyncio.Task[None]]] = []
        """The tasks that say what the worker's claims hand out and tell it: ended when the driver is done."""
        self._reported: ConnectionState | None = None

    def _opened(self) -> XynologClient[HttpTransport]:
        if self._client is None:
            raise Misuse("no transport is open")
        return self._client

    def _claiming(self) -> Claims:
        if self._claims is None:
            raise Misuse("the worker is not claiming")
        return self._claims

    def _made(self) -> Worker:
        if self._worker is None:
            raise Misuse("no worker was made")
        return self._worker

    def _hold(self, job: HeldJob) -> None:
        """Hold `job`, and open the span it is run in: in the trace the job states."""
        with telemetry.continuing(job.trace):
            span = DRIVER_TRACER.start_span(f"job:{job.job_type}", kind=SpanKind.CONSUMER, attributes={"job.id": job.job_id})
            self._in_hand = (job, span, otel_trace.set_span_in_context(span))

    def _held_job(self) -> tuple[HeldJob, Span, Context]:
        if self._in_hand is None:
            raise Misuse("the worker holds no job")
        return self._in_hand

    @contextmanager
    def _run_in(self, context: Context, args: Arguments) -> Generator[None]:
        """Where an operation on the held job runs: in the job's span, or, given `continuing`, in a span `elsewhere` of that trace."""
        if "continuing" in args:
            with continued(args, "elsewhere"):
                yield
            return
        current = otel_context.attach(context)
        try:
            yield
        finally:
            otel_context.detach(current)

    @contextmanager
    def _working(self, args: Arguments) -> Generator[HeldJob]:
        """The held job, for something done for it."""
        job, _, context = self._held_job()
        with self._run_in(context, args):
            yield job

    async def _settled(self, args: Arguments, settle: Callable[[HeldJob], Awaitable[JobReply]]) -> JsonValue:
        """End the held job as `settle` does, and its span once that is done, however it went: what the queue answered."""
        job, span, context = self._held_job()
        self._in_hand = None
        try:
            with self._run_in(context, args):
                return written(await settle(job))
        finally:
            span.end()

    async def _states(self, transport: HttpTransport) -> None:
        async for state in transport.state:
            if state != self._reported:
                self._reported = state
                say(ConformanceDriverLineState(state=state))

    async def _failures(self, failures: Events[TransportError]) -> None:
        async for error in failures:
            say(ConformanceDriverLineErrorStream(error=failure(error)))

    async def open(self, _: int, args: Arguments) -> JsonValue:
        """Open a client. One that was open is closed first, as the client of a worker whose token is gone: its claims go with it,
        and the worker, with the job it holds, does not."""
        # A worker case overrides only the transport's rows, the client's and the claim's waits (client/timing.json).
        timed = timing_of(args, TRANSPORT_ROWS, CLIENT_ROWS, CLAIM_ROWS)
        wire, timing = transport_timing(timed), client_timing(timed)
        self._waits = ClaimOptions.model_validate({name: count(timed, name) for name in timed if name in CLAIM_ROWS})
        commits = args.get("commits", False)
        if not isinstance(commits, bool):
            raise Misuse("commits must be a boolean")
        await self._closed()
        self._claims = None
        # What a worker's stream names for its claims, and for its commits when
        # it will make any, and no more: this worker awaits nothing else.
        channels = [*JOB_CLAIM_CHANNELS, *JOB_COMMIT_CHANNELS] if commits else list(JOB_CLAIM_CHANNELS)
        transport = HttpTransport(text(args, "baseUrl"), token=Variable[str | None](text(args, "token")), channels=channels, timing=wire)
        self._transport = await self._held.enter_async_context(transport)
        self._client = await self._held.enter_async_context(XynologClient(transport, transport.content, transport, timing=timing))
        self._reporters.create_task(self._states(transport))
        self._reporters.create_task(self._failures(transport.failures()))
        return None

    async def _closed(self) -> None:
        """Close the client that is open, if one is, and say nothing first."""
        if self._client is not None:
            await self._client.close()
        if self._transport is not None:
            await self._transport.close()

    async def close(self, _: int, __: Arguments) -> JsonValue:
        """A worker that stops: what it still holds is let go of first."""
        self._opened()
        if self._claims is not None:
            await self._claims.aclose()
        await self._closed()
        return None

    async def subscribe_resource(self, _: int, args: Arguments) -> JsonValue:
        try:
            resource = ResourceId(text(args, "resource"))
        except InvalidIdentifier as error:
            raise Misuse(f"resource is not a resource's id: {error}") from error
        transport = self._transport
        if transport is None:
            raise Misuse("no transport is open")
        self._holds.append(transport.subscribe_to_resource(resource))
        return None

    async def claim(self, _: int, args: Arguments) -> JsonValue:
        """Begin claiming, and say what the claims hand out. With `accepts` the worker is a new one, and without it the one made before."""
        if self._claims is not None:
            raise Misuse("the worker is already claiming")
        client = self._opened()
        if "accepts" in args:
            self._worker = Worker(
                _as_the_suite_wrote_it(_ACCEPTS, args["accepts"], "accepts"),
                _as_the_suite_wrote_it(_ENGINE, args["engine"], "engine") if "engine" in args else None,
                _as_the_suite_wrote_it(_LIMITS, args["limits"], "limits") if "limits" in args else None,
            )
        claims = client.job.claim(
            self._made(),
            job_claim_timeout_ms=self._waits.job_claim_timeout_ms,
            held_job_stall_ms=self._waits.held_job_stall_ms,
            held_job_stall_check_ms=self._waits.held_job_stall_check_ms,
            mark_commit_timeout_ms=self._waits.mark_commit_timeout_ms,
            mark_commit_again_ms=self._waits.mark_commit_again_ms,
        )
        self._claims = claims
        self._telling.append(self._reporters.create_task(self._reading(claims)))
        self._telling.append(self._reporters.create_task(self._stalls(claims.stalled())))
        return None

    async def limits(self, _: int, args: Arguments) -> JsonValue:
        self._made().set_limits(_as_the_suite_wrote_it(_LIMITS, args.get("limits"), "limits"))
        return None

    async def _reading(self, claims: Claims) -> None:
        async for handed in claims:
            if isinstance(handed, ClaimRefusal):
                say(ConformanceDriverLineRefused(refused=stated(ConformanceFailure(code=handed.code, detail=handed.message))))
                continue
            self._hold(handed)
            self._telling.append(self._reporters.create_task(self._signalled(handed)))
            say(ConformanceDriverLineClaimed(claimed=_held_job_of(handed)))

    async def _signalled(self, job: HeldJob) -> None:
        async for cancelled in job.cancelled:
            if cancelled:
                say(ConformanceDriverLineSignalled(signalled=job.job_id))
                return

    async def _stalls(self, stalls: Events[HeldJobStall]) -> None:
        async for stall in stalls:
            say(ConformanceDriverLineStalled(stalled=stall.job_id))

    async def progress(self, _: int, args: Arguments) -> JsonValue:
        stated = {name: args[name] for name in ("percentage", "message") if name in args}
        with self._working(args) as job:
            await job.progress(_as_the_suite_wrote_it(_PROGRESS, stated, "progress"))
        return None

    async def checkpoint(self, _: int, args: Arguments) -> JsonValue:
        with self._working(args) as job:
            await job.checkpoint(JobCheckpoint(completed_units=texts(args, "completedUnits"), unit_cursors=_cursors(args)))
        return None

    async def commit(self, _: int, args: Arguments) -> JsonValue:
        """The held job commits for itself: it cites its own id, and sends the batch until the record answers for it.

        A case states an annotation as the wire carries one.
        """
        try:
            resource = ResourceId(text(args, "resourceId"))
        except InvalidIdentifier as error:
            raise Misuse(f"resourceId is not a resource's id: {error}") from error
        annotations = _as_the_suite_wrote_it(_ANNOTATIONS, args.get("annotations"), "annotations")
        with self._working(args) as job:
            await job.commit(resource, annotations, instrument_of(args))
        return None

    async def complete(self, _: int, args: Arguments) -> JsonValue:
        """A completion is its verb's, so the verb is read before the result is given.

        A case states a result as the wire carries one, and the gateway
        refuses one that is the other verb's.
        """
        result, instrument = object_of(args, "result"), instrument_of(args)

        async def completed(job: HeldJob) -> JobReply:
            if job.job_type == "mark":
                return await job.complete(_as_the_suite_wrote_it(_MARK_RESULT, result, "result"), instrument)
            return await job.complete(_as_the_suite_wrote_it(_YIELD_RESULT, result, "result"), instrument)

        return await self._settled(args, completed)

    async def fail(self, _: int, args: Arguments) -> JsonValue:
        error, reached, instrument = text(args, "error"), _reached(args), instrument_of(args)
        failed = JobFailure(completed_units=reached.completed_units, unit_cursors=reached.unit_cursors, failure_class=_failure_class(args))
        return await self._settled(args, lambda job: job.fail(error, failed, instrument))

    async def release(self, _: int, args: Arguments) -> JsonValue:
        reached, instrument = _reached(args), instrument_of(args)
        return await self._settled(args, lambda job: job.release(reached, instrument))

    async def vitals(self, _: int, __: Arguments) -> JsonValue:
        return written(self._claiming().vitals())

    async def sync(self, _: int, __: Arguments) -> JsonValue:
        """Answers after everything the worker reported before it."""
        return None

    async def dispose(self) -> None:
        """The suite is done with this worker, and it ends as a worker that is killed ends.

        It says nothing more, of a job it holds or of anything else: only
        `close` stops the worker, and a job let go of here would be one no
        case accounts for. So the claims are not stopped. The client's close
        ends their tasks, and what told the suite of them is ended here.
        """
        for telling in self._telling:
            telling.cancel()
        await self._closed()

    def operations(self) -> dict[str, Operation]:
        return {
            "open": Operation(self.open, in_turn=True),
            "close": Operation(self.close, in_turn=True),
            "subscribe-resource": Operation(self.subscribe_resource, in_turn=True),
            "claim": Operation(self.claim, in_turn=True),
            "limits": Operation(self.limits, in_turn=True),
            "progress": Operation(self.progress, in_turn=True),
            "checkpoint": Operation(self.checkpoint, in_turn=True),
            # Not in turn: each of these is done when it is answered, and the suite asks other things of the worker until then.
            "commit": Operation(self.commit),
            "complete": Operation(self.complete),
            "fail": Operation(self.fail),
            "release": Operation(self.release),
            "vitals": Operation(self.vitals, in_turn=True),
            "sync": Operation(self.sync, in_turn=True),
        }


async def main() -> int:
    flush = exporting()
    try:
        async with AsyncExitStack() as held, asyncio.TaskGroup() as reporters:
            driven = Driven(held, reporters)
            return await serve(driven.operations(), driven.dispose)
    finally:
        if flush is not None:
            flush()


if __name__ == "__main__":
    sys.exit(asyncio.run(main()))
