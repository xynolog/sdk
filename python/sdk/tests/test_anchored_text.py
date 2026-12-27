"""A resource's anchored text, unpacked, quoted from, and read.

The three tables every SDK keeps to, `protocol/specs/src/text/unpack-cases.json`,
`protocol/specs/src/text/anchored-text-cases.json` and
`protocol/specs/src/annotations/text-under-cases.json`, and what a read does when
the file a description names is not there, or holds other bytes.
"""

import hashlib
from collections import deque
from collections.abc import Iterable
from typing import Final, final, override

import pytest
import xynolog_protocol_data
from aio import run, soon
from checkout import PROTOCOL
from kb import RefusingContent, refusing
from pydantic import JsonValue
from xynolog_protocol_data import (
    AnnotationsTextUnderCasesAnswered,
    AnnotationsTextUnderCasesCasesItem,
    TextAnchoredTextCasesCasesItem,
    TextAnchoredTextCasesTaken,
    TextUnpackCasesCasesItem,
    TextUnpackCasesUnpacked,
)

from xynolog.anchored_text import anchored_text_checksum, text_under, unpack_anchored_text
from xynolog.channels import BRIDGED_CHANNELS
from xynolog.client import XynologClient
from xynolog.error_codes import TransportErrorCode
from xynolog.errors import BusRequestError, SpanRefusedError, TransportError
from xynolog.identifiers import ResourceId
from xynolog.model import written
from xynolog.testing import FaultyTransport, StubGateway, create_test_client
from xynolog.timing import ClientTiming
from xynolog.types import (
    AnchoredText,
    AnchoredTextAbsent,
    AnchoredTextAnswer,
    ExtractionDeclined,
    PdfCoordinate,
    ResourceDescriptor,
    ResourceRepresentation,
)

UNPACK: Final = xynolog_protocol_data.text_unpack_cases(PROTOCOL)
TAKEN: Final = xynolog_protocol_data.text_anchored_text_cases(PROTOCOL)
UNDER: Final = xynolog_protocol_data.annotations_text_under_cases(PROTOCOL)

RESOURCE: Final = ResourceId("res-1")
PACKED: Final = "application/vnd.xynolog.anchored-text+json"
DECLINED: Final = b'{"declined":"no-text-layer"}'
"""An anchored text."""
ENCRYPTED: Final = b'{"declined":"encrypted"}'
"""Another."""


def test_the_runner_found_each_table_s_cases_of_both_answers() -> None:
    assert {type(case) for case in UNPACK.cases} == {TextUnpackCasesUnpacked, xynolog_protocol_data.TextUnpackCasesRefused}
    assert {type(case) for case in TAKEN.cases} == {TextAnchoredTextCasesTaken, xynolog_protocol_data.TextAnchoredTextCasesAbsent}
    assert {type(case) for case in UNDER.cases} == {
        AnnotationsTextUnderCasesAnswered,
        xynolog_protocol_data.AnnotationsTextUnderCasesRefused,
    }


# ── The bytes, unpacked ─────────────────────────────────────────────────


@pytest.mark.parametrize("case", UNPACK.cases, ids=lambda case: case.why)
def test_a_file_is_unpacked_whole_or_refused_whole_as_the_table_says(case: TextUnpackCasesCasesItem) -> None:
    if isinstance(case, TextUnpackCasesUnpacked):
        # What the file does not say is absent from what is written.
        assert written(unpack_anchored_text(case.packed.encode())) == case.unpacked
        return
    with pytest.raises(TransportError, match=r"^The file is not an anchored text: ") as refused:
        unpack_anchored_text(case.packed.encode())
    assert (refused.value.code, refused.value.status) == ("error", None)


def test_a_refusal_says_what_the_file_is_and_shows_nothing_of_what_it_holds() -> None:
    told: list[str] = []
    for packed in (
        b"no text at all",
        b'{"text": "Hello", "lines": []}',
        b'{"text":"Hello","method":"ocr","lines":[{"p":1,"y":7,"h":2,"words":[[1,2,0,5]]},{"p":1,"y":5,"h":2,"words":[[1,2,0,5],[1,2,3,9]]}]}',
    ):
        with pytest.raises(TransportError) as refused:
            unpack_anchored_text(packed)
        told.append(refused.value.message)
    assert told == [
        "The file is not an anchored text: it is no JSON",
        "The file is not an anchored text: it has no `method`",
        "The file is not an anchored text: its `lines[1].words[1]` is no stretch of its text",
    ]


# ── The text under a rectangle ──────────────────────────────────────────


@pytest.mark.parametrize("case", UNDER.cases, ids=lambda case: case.why)
def test_the_text_under_a_rectangle_is_what_the_table_says(case: AnnotationsTextUnderCasesCasesItem) -> None:
    anchored = AnchoredText.model_validate(case.anchored)
    rectangle = PdfCoordinate.model_validate(case.rect.model_dump())
    if isinstance(case, AnnotationsTextUnderCasesAnswered):
        assert text_under(anchored, rectangle) == case.under
        return
    with pytest.raises(SpanRefusedError) as refused:
        text_under(anchored, rectangle)
    assert refused.value.code == case.refused


# ── A read ──────────────────────────────────────────────────────────────

type Given = bytes | TransportErrorCode
"""What one read of a file gives: bytes, or its failure."""


@final
class Scripted(RefusingContent):
    """Content whose reads by checksum give what a test queued for them, one each."""

    def __init__(self, reads: Iterable[Given]) -> None:
        self._reads: Final = deque(reads)
        self.files: Final[list[str | None]] = []
        """The checksum of each file that was read, in order."""

    @override
    async def get_binary(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentation:
        self.files.append(checksum)
        given = self._reads.popleft()
        if isinstance(given, bytes):
            return ResourceRepresentation(data=given, content_type=PACKED)
        raise TransportError(given, "scripted")


@final
class Read:
    """One read of `RESOURCE`'s anchored text: what it answered or failed with, and what it asked for."""

    def __init__(self, described: Iterable[JsonValue], reads: Iterable[Given] = ()) -> None:
        """Read it where its description is `described`, one each time it is asked for, and each file gives the next of `reads`."""
        self.answer: AnchoredTextAnswer | None = None
        self.failure: TransportError | None = None
        content = Scripted(reads)
        self.files: Final = content.files
        transport = FaultyTransport(channels=BRIDGED_CHANNELS)
        transport.queue_reply("browse:resource-requested", [{"resource": resource, "lastSequence": 1} for resource in described])
        run(self._of(transport, content))
        self.described: Final = len(transport.request_log)
        """How many times the description was asked for."""

    async def _of(self, transport: FaultyTransport, content: Scripted) -> None:
        async with XynologClient(transport, content, StubGateway(), timing=ClientTiming()) as client:
            try:
                self.answer = await soon(client.browse.resource_anchored_text(RESOURCE))
            except TransportError as failed:
                self.failure = failed

    @property
    def code(self) -> TransportErrorCode | None:
        return None if self.failure is None else self.failure.code


def checksum(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def paper(packed: bytes | None) -> JsonValue:
    """The description of a PDF whose anchored text is `packed`, or that has none."""
    display = checksum(b"the paper")
    text: list[JsonValue] = (
        [] if packed is None else [{"mediaType": PACKED, "rel": "anchored-text", "checksum": checksum(packed), "contentChecksum": display}]
    )
    return {
        "@context": "https://schema.org/",
        "@id": RESOURCE,
        "name": "A paper",
        "representations": [{"mediaType": "application/pdf", "rel": "display", "checksum": display}, *text],
    }


@pytest.mark.parametrize("case", TAKEN.cases, ids=lambda case: case.why)
def test_the_text_of_a_resource_is_the_one_the_table_says_and_a_read_takes_it_by_its_checksum(
    case: TextAnchoredTextCasesCasesItem,
) -> None:
    named = anchored_text_checksum(ResourceDescriptor.model_validate(case.resource))
    if isinstance(case, TextAnchoredTextCasesTaken):
        assert named == case.taken
        read = Read([case.resource], ["forbidden"])
        assert (read.code, read.files, read.described) == ("forbidden", [case.taken], 1)
        return
    # Where there is none to take, the answer says so, and no file is read.
    assert named == AnchoredTextAbsent(kind=case.absent)
    read = Read([case.resource])
    assert (read.answer, read.files) == (AnchoredTextAbsent(kind=case.absent), [])


@pytest.mark.parametrize("first", ["not-found", ENCRYPTED], ids=["it is gone", "it holds other bytes"])
def test_a_file_that_is_gone_or_is_another_is_read_once_more_as_a_new_description_names_it(first: Given) -> None:
    # The file may be written over between the description and the read. What is there now is what a new description names.
    read = Read([paper(DECLINED), paper(ENCRYPTED)], [first, ENCRYPTED])
    assert read.answer == ExtractionDeclined(kind="declined", declined="encrypted")
    assert (read.described, read.files) == (2, [checksum(DECLINED), checksum(ENCRYPTED)])
    # The new description may name no text, and that is the answer.
    read = Read([paper(DECLINED), paper(None)], [first])
    assert (read.answer, read.files) == (AnchoredTextAbsent(kind="not-yet"), [checksum(DECLINED)])


@pytest.mark.parametrize(
    ("reads", "code"),
    [
        (["not-found", "not-found"], "not-found"),
        ([ENCRYPTED, ENCRYPTED], "error"),
        (["not-found", ENCRYPTED], "error"),
        ([ENCRYPTED, "not-found"], "not-found"),
    ],
    ids=["gone twice", "another twice", "gone, then another", "another, then gone"],
)
def test_a_file_gone_or_another_twice_is_the_second_read_s_failure_and_is_not_asked_for_again(
    reads: list[Given], code: TransportErrorCode
) -> None:
    read = Read([paper(DECLINED), paper(DECLINED)], reads)
    assert (read.code, read.described, len(read.files)) == (code, 2, 2)


def test_a_file_that_is_no_anchored_text_and_a_read_that_is_refused_fail_at_once() -> None:
    # A file with the checksum its description says is the file: that it is no anchored text is not put right by another read.
    broken = Read([paper(b"no text at all")], [b"no text at all"])
    assert broken.failure is not None
    assert (broken.code, broken.failure.message) == ("error", "The file is not an anchored text: it is no JSON")
    assert (broken.described, len(broken.files)) == (1, 1)
    refused = Read([paper(DECLINED)], ["unauthorized"])
    assert (refused.code, refused.described, len(refused.files)) == ("unauthorized", 1, 1)


def test_a_resource_nobody_has_is_a_request_that_fails() -> None:
    async def scenario() -> None:
        made = create_test_client(timing=ClientTiming())
        made.transport.refuse_when(refusing("browse:resource-requested"))
        async with made.client as client:
            with pytest.raises(BusRequestError):
                await soon(client.browse.resource_anchored_text(RESOURCE))
        assert made.content.calls == []

    run(scenario())
