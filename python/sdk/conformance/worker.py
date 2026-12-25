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
from collections.abc import Generator
from contextlib import AsyncExitStack, contextmanager
from typing import Final, final

from opentelemetry import context as otel_context
from opentelemetry import trace as otel_trace
from opentelemetry.context import Context
from opentelemetry.trace import Span, SpanKind
from protocol import (
    DRIVER_TRACER,
    TRANSPORT_ROWS,
    Arguments,
    Misuse,
    Operation,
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
from xynolog.claims import JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, Claims, HeldJob
from xynolog.client import XynologClient
from xynolog.errors import TransportError
from xynolog.events import Events
from xynolog.http import HttpTransport
from xynolog.identifiers import InvalidIdentifier, ResourceId
from xynolog.model import stated, written
from xynolog.timing import ClientTiming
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
    FailureClass,
    HeldJobStall,
    JobCheckpoint,
    JobFailure,
    JobProgress,
    JobReached,
    MarkJobResult,
    UnitCursor,
    YieldJobResult,
)
from xynolog.watched import Variable

_CLAIM_OPTIONS: Final = TypeAdapter[ClaimOptions](ClaimOptions)
_CURSORS: Final = TypeAdapter[dict[str, UnitCursor]](dict[str, UnitCursor])
_CLASS: Final = TypeAdapter[FailureClass](FailureClass)
_PROGRESS: Final = TypeAdapter[JobProgress](JobProgress)
_MARK_RESULT: Final = TypeAdapter[MarkJobResult](MarkJobResult)
_YIELD_RESULT: Final = TypeAdapter[YieldJobResult](YieldJobResult)
_ANNOTATIONS: Final = TypeAdapter[list[Annotation]](list[Annotation])


_CLAIM_WAITS: Final = frozenset(field.alias or name for name, field in ClaimOptions.model_fields.items() if name != "accepts")
"""The waits a worker's claiming is told, by their names in `protocol/specs/src/client/timing.json`."""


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
        completed_units=record.completed_units,
        unit_cursors=record.unit_cursors,
        retry_count=record.retry_count,
        max_retries=record.max_retries,
        description=job.description,
    )


@final
class Worker:
    """One worker, and what the suite asked it to report."""

    def __init__(self, held: AsyncExitStack, reporters: asyncio.TaskGroup) -> None:
        self._held: Final = held
        self._reporters: Final = reporters
        self._transport: HttpTransport | None = None
        self._client: XynologClient[HttpTransport] | None = None
        self._waits: dict[str, int] = {}
        self._claims: Claims | None = None
        self._job: HeldJob | None = None
        """The job the worker last came to hold, as its claims handed it out."""
        self._span: tuple[Span, Context] | None = None
        """The span the held job is run in, and the context in which that span is the current one."""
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

    def _hold(self, job: HeldJob) -> None:
        """Hold `job`, and open the span it is run in: in the trace the job states."""
        with telemetry.continuing(job.trace):
            span = DRIVER_TRACER.start_span(f"job:{job.job_type}", kind=SpanKind.CONSUMER, attributes={"job.id": job.job_id})
            self._job = job
            self._span = (span, otel_trace.set_span_in_context(span))

    @contextmanager
    def _working(self, args: Arguments) -> Generator[HeldJob]:
        """The held job, for something done for it: done in the job's span, or, given `continuing`, in a span `elsewhere` of that trace."""
        if self._job is None or self._span is None:
            raise Misuse("the worker has held no job")
        if "continuing" in args:
            with continued(args, "elsewhere"):
                yield self._job
            return
        current = otel_context.attach(self._span[1])
        try:
            yield self._job
        finally:
            otel_context.detach(current)

    @contextmanager
    def _settling(self, args: Arguments) -> Generator[HeldJob]:
        """The held job, to be settled: its span ends once that is done, however it went."""
        span = self._span
        try:
            with self._working(args) as job:
                yield job
        finally:
            if span is not None:
                span[0].end()

    async def _states(self, transport: HttpTransport) -> None:
        async for state in transport.state:
            if state != self._reported:
                self._reported = state
                say(ConformanceDriverLineState(state=state))

    async def _failures(self, failures: Events[TransportError]) -> None:
        async for error in failures:
            say(ConformanceDriverLineErrorStream(error=failure(error)))

    async def open(self, _: int, args: Arguments) -> JsonValue:
        if self._client is not None:
            raise Misuse("a transport is already open")
        # A worker case overrides only the transport's rows and the claim's waits (client/timing.json).
        timed = timing_of(args, TRANSPORT_ROWS, _CLAIM_WAITS)
        wire = transport_timing(timed)
        self._waits = {name: count(timed, name) for name in timed if name in _CLAIM_WAITS}
        commits = args.get("commits", False)
        if not isinstance(commits, bool):
            raise Misuse("commits must be a boolean")
        # What a worker's stream names for its claims, and for its commits when
        # it will make any, and no more: this worker awaits nothing else.
        channels = [*JOB_CLAIM_CHANNELS, *JOB_COMMIT_CHANNELS] if commits else list(JOB_CLAIM_CHANNELS)
        transport = HttpTransport(text(args, "baseUrl"), token=Variable[str | None](text(args, "token")), channels=channels, timing=wire)
        self._transport = await self._held.enter_async_context(transport)
        client = XynologClient(transport, transport.content, transport, timing=ClientTiming())
        self._client = await self._held.enter_async_context(client)
        self._reporters.create_task(self._states(transport))
        self._reporters.create_task(self._failures(transport.failures()))
        return None

    async def close(self, _: int, __: Arguments) -> JsonValue:
        """A worker that stops: a job it still holds is failed first."""
        client = self._opened()
        if self._claims is not None:
            await self._claims.aclose()
        await client.close()
        if self._transport is not None:
            await self._transport.close()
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
        """Begin claiming, and say what the claims hand out."""
        if self._claims is not None:
            raise Misuse("the worker is already claiming")
        options = _as_the_suite_wrote_it(_CLAIM_OPTIONS, {"accepts": args.get("accepts"), **self._waits}, "claim")
        claims = self._opened().job.claim(options)
        self._claims = claims
        self._telling.append(self._reporters.create_task(self._reading(claims)))
        self._telling.append(self._reporters.create_task(self._stalls(claims.stalled())))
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

    async def start(self, _: int, args: Arguments) -> JsonValue:
        with self._working(args) as job:
            await job.start(instrument_of(args))
        return None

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
        """The held job commits for itself: it cites its own id, and remembers what the commit observed for its settle.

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
        result = object_of(args, "result")
        with self._settling(args) as job:
            if job.job_type == "mark":
                await job.complete(_as_the_suite_wrote_it(_MARK_RESULT, result, "result"), instrument_of(args))
            else:
                await job.complete(_as_the_suite_wrote_it(_YIELD_RESULT, result, "result"), instrument_of(args))
        return None

    async def fail(self, _: int, args: Arguments) -> JsonValue:
        with self._settling(args) as job:
            await job.fail(
                text(args, "error"),
                JobFailure(
                    completed_units=texts(args, "completedUnits") if "completedUnits" in args else None,
                    unit_cursors=_cursors(args),
                    failure_class=_failure_class(args),
                ),
                instrument_of(args),
            )
        return None

    async def cancel(self, _: int, args: Arguments) -> JsonValue:
        with self._settling(args) as job:
            await job.cancel(
                JobReached(
                    completed_units=texts(args, "completedUnits") if "completedUnits" in args else None,
                    unit_cursors=_cursors(args),
                )
            )
        return None

    async def vitals(self, _: int, __: Arguments) -> JsonValue:
        return written(self._claiming().vitals())

    async def sync(self, _: int, __: Arguments) -> JsonValue:
        """Answers after everything the worker reported before it."""
        return None

    async def dispose(self) -> None:
        """The suite is done with this worker, and it ends as a worker that is killed ends.

        It says nothing more, of a job it holds or of anything else: only
        `close` stops the worker, and a job failed here would be one no case
        accounts for. So the claims are not stopped. The client's close ends
        their tasks, and what told the suite of them is ended here.
        """
        for telling in self._telling:
            telling.cancel()
        if self._client is not None:
            await self._client.close()
        if self._transport is not None:
            await self._transport.close()

    def operations(self) -> dict[str, Operation]:
        return {
            "open": Operation(self.open, in_turn=True),
            "close": Operation(self.close, in_turn=True),
            "subscribe-resource": Operation(self.subscribe_resource, in_turn=True),
            "claim": Operation(self.claim, in_turn=True),
            "start": Operation(self.start, in_turn=True),
            "progress": Operation(self.progress, in_turn=True),
            "checkpoint": Operation(self.checkpoint, in_turn=True),
            # Not in turn: a commit settles when the record answers it, and the suite asks other things of the worker until then.
            "commit": Operation(self.commit),
            "complete": Operation(self.complete, in_turn=True),
            "fail": Operation(self.fail, in_turn=True),
            "cancel": Operation(self.cancel, in_turn=True),
            "vitals": Operation(self.vitals, in_turn=True),
            "sync": Operation(self.sync, in_turn=True),
        }


async def main() -> int:
    flush = exporting()
    try:
        async with AsyncExitStack() as held, asyncio.TaskGroup() as reporters:
            worker = Worker(held, reporters)
            return await serve(worker.operations(), worker.dispose)
    finally:
        if flush is not None:
            flush()


if __name__ == "__main__":
    sys.exit(asyncio.run(main()))
