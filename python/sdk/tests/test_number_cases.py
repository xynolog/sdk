"""Every number `protocol/specs/src/json/number-cases.json` states, read off the wire two ways and written back onto it.

Each case's `read` is first the text of the `percentage`, a `number` member,
of a `job:report-progress` frame a gateway's stream carries. The transport
reads the frame, and the channel's typed read reads its payload as
`JobReportProgressCommand`. That payload is emitted again, and the text the
emit's body writes the member as is held to the case's `written`, byte for
byte. Then it is the text of `carried`, a member no shape names, of a
frame's payload as the transport delivers it, and that payload is emitted
again as it was delivered and held to `written` the same way.

A NaN or an infinity has no text in JSON (RFC 8785 § 3.2.2.3): writing one
raises, as a `number` member emitted, inside a payload's open members, in a
signal to the client's own bus, where the signal's call raises, in a value put
in a cache that keeps its values, where the call that puts it in raises, and in
what a file of an upload was made with, where the upload raises.
"""

import math
import re
from dataclasses import replace
from typing import Final

import pytest
import xynolog_protocol_data
from aio import run, soon
from checkout import PROTOCOL
from gateway_server import GatewayServer
from kb import NothingRuns, nothing_fetched
from xynolog_protocol_data import JsonNumberCasesCasesItem

from xynolog.bus import Bus
from xynolog.cache import Cache
from xynolog.channels import BROWSE_CLICK, JOB_REPORT_PROGRESS
from xynolog.http import HttpTransport, TransportTiming
from xynolog.identifiers import AnnotationId, JobId, ResourceId
from xynolog.storage import MemoryStorage, StoragePersister
from xynolog.testing import create_test_client
from xynolog.timing import ClientTiming
from xynolog.transport import Frame, Upload, byte_source_of
from xynolog.types import (
    AddRepresentationResponse,
    AnchorRect,
    BrowseClickEvent,
    CreateResourceResponse,
    Delivered,
    Instrument,
    JobProgress,
    JobReportProgressCommand,
    PutBinaryRequest,
    PutRepresentationRequest,
    RetryBudget,
)
from xynolog.watched import Variable, reached

TABLE: Final = xynolog_protocol_data.json_number_cases(PROTOCOL)

QUICK: Final = TransportTiming(
    reconnect_ms=10, lazy_remove_ms=10, linger_ms=10, emit_retry=RetryBudget(attempts=2, initial_delay_ms=1, max_delay_ms=1)
)
WRITTEN: Final = re.compile(r'"percentage":([^,}]*)')
"""The text the emit's body writes the member as."""
CARRIED: Final = re.compile(r'"carried":([^,}]*)')
"""The text the emit's body writes the member its payload carries without naming it as."""
NON_FINITE: Final = (math.nan, math.inf, -math.inf)
REFUSED: Final = "is no number JSON writes"
"""What `number_text` refuses a NaN or an infinity with."""
KEPT: Final = "xynolog.cache.job-progress"


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_number_member_is_written_as_the_table_states(case: JsonNumberCasesCasesItem) -> None:
    async def scenario() -> str:
        async with (
            GatewayServer() as gateway,
            HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=(JOB_REPORT_PROGRESS.name,), timing=QUICK) as transport,
        ):
            await soon(reached(transport.state, lambda state: state == "open"))
            bus = Bus(transport, ClientTiming())
            frames = bus.frames(JOB_REPORT_PROGRESS)
            # Written as text, so the member reaches the transport as the case spells it.
            gateway.write(
                f'id: e-case\nevent: bus-event\ndata: {{"channel":"{JOB_REPORT_PROGRESS.name}","payload":'
                f'{{"resourceId":"res-1","jobId":"job-1","jobType":"mark","percentage":{case.read}}}}}\n\n'
            )
            heard = await soon(anext(frames))
            assert isinstance(heard, Delivered), heard
            await soon(bus.emit(JOB_REPORT_PROGRESS, heard.payload))
            (emitted,) = gateway.of("POST", "/bus/emit")
            return emitted.body.decode()

    body = run(scenario())
    found = WRITTEN.search(body)
    assert found is not None, body
    assert found[1] == case.written


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_number_a_payload_carries_without_naming_it_is_written_as_the_table_states(case: JsonNumberCasesCasesItem) -> None:
    async def scenario() -> str:
        async with (
            GatewayServer() as gateway,
            HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=(JOB_REPORT_PROGRESS.name,), timing=QUICK) as transport,
        ):
            await soon(reached(transport.state, lambda state: state == "open"))
            frames = transport.frames(JOB_REPORT_PROGRESS.name)
            # Written as text, so the member reaches the transport as the case spells it.
            gateway.write(
                f'id: e-case\nevent: bus-event\ndata: {{"channel":"{JOB_REPORT_PROGRESS.name}","payload":{{"carried":{case.read}}}}}\n\n'
            )
            heard = await soon(anext(frames))
            assert isinstance(heard, Frame), heard
            await soon(transport.emit(JOB_REPORT_PROGRESS.name, heard.payload))
            (emitted,) = gateway.of("POST", "/bus/emit")
            return emitted.body.decode()

    body = run(scenario())
    found = CARRIED.search(body)
    assert found is not None, body
    assert found[1] == case.written


@pytest.mark.parametrize("value", NON_FINITE, ids=str)
def test_an_emit_holding_a_number_with_no_finite_value_is_refused_and_never_sent(value: float) -> None:
    async def scenario() -> None:
        async with (
            GatewayServer() as gateway,
            HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=(JOB_REPORT_PROGRESS.name,), timing=QUICK) as transport,
        ):
            bus = Bus(transport, ClientTiming())
            progress = JobReportProgressCommand(resource_id=ResourceId("res-1"), job_id=JobId("job-1"), job_type="mark", percentage=value)
            with pytest.raises(ValueError, match=REFUSED):
                await bus.emit(JOB_REPORT_PROGRESS, progress)
            with pytest.raises(ValueError, match=REFUSED):
                await transport.emit(JOB_REPORT_PROGRESS.name, {"resourceId": "res-1", "detail": {"readings": [1, value]}})
            assert gateway.of("POST", "/bus/emit") == []

    run(scenario())


@pytest.mark.parametrize("value", NON_FINITE, ids=str)
def test_an_upload_of_a_file_made_with_a_number_with_no_finite_value_is_refused_and_never_sent(value: float) -> None:
    made_with = [Instrument(name="gemma3:27b", settings={"temperature": value})]
    page = PutBinaryRequest(name="A page", file=byte_source_of(b"<p>"), format="text/html", storage_uri="file://page.html")
    words = PutRepresentationRequest(
        file=byte_source_of(b"words"), format="text/plain", rel="source", storage_uri="file://words.txt", instrument=made_with
    )

    async def scenario() -> None:
        async with (
            GatewayServer() as gateway,
            HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=(JOB_REPORT_PROGRESS.name,), timing=QUICK) as transport,
        ):
            uploads: list[Upload[CreateResourceResponse] | Upload[AddRepresentationResponse]] = [
                transport.content.put_binary(replace(page, instrument=made_with)),
                transport.content.put_binary(replace(page, representations=[words])),
                transport.content.put_representation(ResourceId("res-1"), words),
            ]
            for upload in uploads:
                with pytest.raises(ValueError, match=REFUSED):
                    await soon(upload)
            assert [*gateway.of("POST", "/resources"), *gateway.of("POST", "/resources/res-1/representations")] == []

    run(scenario())


def anchor_rect(x: float) -> AnchorRect:
    return AnchorRect(x=x, y=0, width=0, height=0, top=0, right=0, bottom=0, left=0)


@pytest.mark.parametrize("value", NON_FINITE, ids=str)
def test_a_signal_holding_a_number_with_no_finite_value_is_refused_by_its_call_and_never_delivered(value: float) -> None:
    async def scenario() -> None:
        client = create_test_client(timing=ClientTiming()).client
        clicked = client.bus.frames_on(BROWSE_CLICK.name)
        with pytest.raises(ValueError, match=REFUSED):
            client.browse.click(AnnotationId("ann-1"), anchor_rect(value))
        # A click with a finite rectangle is delivered: the first frame heard is it, so the refused one was never delivered.
        finite = BrowseClickEvent(annotation_id=AnnotationId("ann-1"), anchor_rect=anchor_rect(1))
        client.browse.click(AnnotationId("ann-1"), anchor_rect(1))
        heard = await soon(anext(clicked))
        assert isinstance(heard, Frame), heard
        assert dict(heard.payload) == BROWSE_CLICK.encode(finite)
        await client.close()

    run(scenario())


@pytest.mark.parametrize("value", NON_FINITE, ids=str)
def test_a_value_holding_a_number_with_no_finite_value_is_refused_by_the_call_that_puts_it_in_a_kept_cache(value: float) -> None:
    async def scenario() -> None:
        storage = MemoryStorage()
        kept = StoragePersister(storage, KEPT, key=JobId, value=JobProgress)
        cache = Cache[JobId, JobProgress](nothing_fetched, tasks=NothingRuns(), persister=kept)
        held = JobProgress(percentage=50)
        cache.set(JobId("job-1"), held)
        with pytest.raises(ValueError, match=REFUSED):
            cache.set(JobId("job-1"), JobProgress(percentage=value))
        with pytest.raises(ValueError, match=REFUSED):
            cache.patch(JobId("job-1"), lambda progress: progress.model_copy(update={"percentage": value}))
        with pytest.raises(ValueError, match=REFUSED):
            cache.set(JobId("job-2"), JobProgress(percentage=value))
        assert cache.get(JobId("job-1")) is held
        assert not cache.known(JobId("job-2"))
        # Disposed, the cache makes the save it owes: of what it holds.
        cache.dispose()
        assert kept.load() == {JobId("job-1"): held}

    run(scenario())
