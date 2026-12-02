"""Every number `protocol/specs/src/json/number-cases.json` states, read off the wire as a `number` member and written back onto it.

Each case's `read` is the text of the `percentage`, a `number` member, of a
`job:report-progress` frame a gateway's stream carries. The transport reads
the frame, and the channel's typed read reads its payload as
`JobReportProgressCommand`. That payload is emitted again, and the text the
emit's body writes the member as is held to the case's `written`, byte for
byte.
"""

import re
from typing import Final

import pytest
from aio import run, soon
from gateway_server import GatewayServer
from pydantic import BaseModel
from spec import SPEC

from xynolog.bus import Bus
from xynolog.channels import JOB_REPORT_PROGRESS
from xynolog.http import HttpTransport, TransportTiming
from xynolog.timing import ClientTiming
from xynolog.types import Delivered, RetryBudget
from xynolog.watched import Variable, reached


class Case(BaseModel, frozen=True, extra="forbid"):
    why: str
    read: str
    written: str


class Table(BaseModel, frozen=True):
    cases: list[Case]


TABLE: Final = Table.model_validate_json((SPEC / "json/number-cases.json").read_bytes())

QUICK: Final = TransportTiming(
    reconnect_ms=10, lazy_remove_ms=10, linger_ms=10, emit_retry=RetryBudget(attempts=2, initial_delay_ms=1, max_delay_ms=1)
)
WRITTEN: Final = re.compile(r'"percentage":([^,}]*)')
"""The text the emit's body writes the member as."""


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_number_member_is_written_as_the_table_states(case: Case) -> None:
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
                "id: e-case\nevent: bus-event\n"
                f'data: {{"channel":"{JOB_REPORT_PROGRESS.name}","payload":'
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
