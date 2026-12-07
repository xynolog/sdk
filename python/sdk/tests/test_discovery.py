"""The knowledge bases a launcher manages: what its document says, what changed between two readings of it, and reading it over HTTP."""

import asyncio
from collections.abc import Sequence
from typing import Final, final, override

import httpx
import pytest
from aio import pass_time, run, run_still, soon
from gateway_server import Answer, GatewayServer
from json_values import JsonObject
from pydantic import JsonValue, TypeAdapter

from xynolog.discovery import (
    DISCOVERY_INTERVAL_MS,
    DISCOVERY_URL_PATH,
    DiscoveryAbsentReason,
    DiscoveryTransport,
    parse_discovery_document,
    subscribe_discovery,
    text_discovery,
)
from xynolog.http.discovery import http_discovery
from xynolog.timing import TransportTiming
from xynolog.types import (
    DiscoveredKB,
    DiscoveryAbsent,
    DiscoveryDiff,
    DiscoveryManaged,
    DiscoveryRead,
    DiscoveryState,
    DiscoveryUnchanged,
)

_JSON: Final = TypeAdapter[JsonValue](JsonValue)

A: Final = "did:web:example.org:kb-a"
B: Final = "did:web:example.org:kb-b"


def entry(host: str, port: int, did: str) -> JsonObject:
    return {"host": host, "port": port, "placement": "local", "managedBy": "xynolog-launcher", "did": did}


def written(value: JsonValue) -> str:
    return _JSON.dump_json(value).decode()


def document(*kbs: JsonValue) -> str:
    return written({"version": 1, "kbs": list(kbs)})


def kb(value: JsonObject) -> DiscoveredKB:
    return DiscoveredKB.model_validate(value)


CODESPACE: Final[JsonObject] = {
    "host": "localhost",
    "port": 4100,
    "placement": "codespace",
    "managedBy": "xynolog-launcher",
    "did": B,
    "repo": "owner/name",
    "siteName": "A site",
}


# ── What the document says ──────────────────────────────────────────────


def test_a_document_of_knowledge_bases_is_managed_and_one_of_none_is_managed_too() -> None:
    assert parse_discovery_document(document(entry("localhost", 4000, A), CODESPACE)) == DiscoveryManaged(
        kind="managed", kbs=[kb(entry("localhost", 4000, A)), kb(CODESPACE)]
    )
    # A launcher that manages nothing is there. It is not absent.
    assert parse_discovery_document(document()) == DiscoveryManaged(kind="managed", kbs=[])


@pytest.mark.parametrize(
    ("text", "expected"),
    [
        ("<!doctype html><html></html>", "not-json"),
        # A bare NaN or infinity is no JSON (RFC 8259 § 6), in a member the document does not name too.
        ('{"version":1,"kbs":[],"later":NaN}', "not-json"),
        ('{"version":1,"kbs":[],"later":Infinity}', "not-json"),
        ('{"version":1,"kbs":[],"later":-Infinity}', "not-json"),
        ("[]", "invalid"),
        (written({"kbs": []}), "invalid"),
        (written({"version": "1", "kbs": []}), "invalid"),
        (written({"version": True, "kbs": []}), "invalid"),
        (written({"version": 2, "kbs": []}), "unsupported-version"),
        (written({"version": 1}), "invalid"),
        (written({"version": 1, "kbs": ["localhost"]}), "invalid"),
        (document({"host": "localhost", "port": 4000, "placement": "elsewhere", "managedBy": "x", "did": A}), "invalid"),
        (document({"host": "localhost", "port": "4000", "placement": "local", "managedBy": "x", "did": A}), "invalid"),
        (document(entry("localhost", 0, A)), "invalid"),
        (document({"host": "localhost", "port": 70000, "placement": "local", "managedBy": "x", "did": A}), "invalid"),
        # A null where an entry allows none is refused, not read as absent.
        (document({**entry("localhost", 4000, A), "siteName": None}), "invalid"),
    ],
)
def test_what_is_not_a_document_is_absent_and_says_why(text: str, expected: DiscoveryAbsentReason) -> None:
    state = parse_discovery_document(text)
    assert isinstance(state, DiscoveryAbsent), f"read {state}"
    assert state.reason == expected
    assert state.diagnostic


def test_a_document_of_another_version_is_not_read_in_part() -> None:
    state = parse_discovery_document(written({"version": 2, "kbs": [entry("localhost", 4000, A)]}))
    assert isinstance(state, DiscoveryAbsent)
    assert state.reason == "unsupported-version"
    assert state.diagnostic is not None
    assert "version 2" in state.diagnostic


def test_one_entry_that_is_not_one_makes_the_whole_document_absent() -> None:
    # A reading of the good entry alone would hide a running knowledge base.
    without_a_did: JsonObject = {"host": "localhost", "port": 4100, "placement": "local", "managedBy": "x"}
    state = parse_discovery_document(document(entry("localhost", 4000, A), without_a_did))
    assert isinstance(state, DiscoveryAbsent)
    assert state.reason == "invalid"
    assert state.diagnostic is not None
    assert "did" in state.diagnostic


# ── Reading it as text ──────────────────────────────────────────────────


def read_of(text: str | None = None, failure: OSError | None = None) -> DiscoveryRead:
    async def reading() -> str:
        if failure is not None:
            raise failure
        assert text is not None
        return text

    return run(text_discovery(reading).read())


def test_text_is_read_through_the_one_validator() -> None:
    assert read_of(document(entry("localhost", 4000, A))) == DiscoveryManaged(kind="managed", kbs=[kb(entry("localhost", 4000, A))])
    assert read_of(failure=FileNotFoundError("no such file")) == DiscoveryAbsent(kind="absent", reason="not-found")
    assert read_of(failure=PermissionError("permission denied")) == DiscoveryAbsent(
        kind="absent", reason="unreadable", diagnostic="permission denied"
    )


# ── What changed ────────────────────────────────────────────────────────


@final
class Script(DiscoveryTransport):
    """A transport that gives what it was scripted to, in order, and then says nothing has changed."""

    def __init__(self, *reads: DiscoveryRead) -> None:
        self._reads = list(reads)
        self.asked = 0

    @override
    async def read(self) -> DiscoveryRead:
        self.asked += 1
        return self._reads.pop(0) if self._reads else DiscoveryUnchanged(kind="unchanged")


async def changes(script: Script, polls: int) -> list[DiscoveryDiff]:
    """Every change told of in `polls` readings."""
    told: list[DiscoveryDiff] = []

    async def listen() -> None:
        async for diff in subscribe_discovery(script, DISCOVERY_INTERVAL_MS):
            told.append(diff)

    listening = asyncio.create_task(listen())
    await pass_time(DISCOVERY_INTERVAL_MS * polls / 1000 - 0.001)
    listening.cancel()
    await asyncio.gather(listening, return_exceptions=True)
    return told


def addresses(kbs: Sequence[DiscoveredKB]) -> list[str]:
    return [f"{found.host}:{found.port}" for found in kbs]


type Summary = tuple[list[str], list[str], list[str]]
"""A diff as what it added, changed and removed, by address."""


def summary(diff: DiscoveryDiff) -> Summary:
    return addresses(diff.added), addresses(diff.updated), addresses(diff.removed)


def reason(state: DiscoveryState) -> DiscoveryAbsentReason | None:
    return state.reason if isinstance(state, DiscoveryAbsent) else None


def test_the_first_reading_is_told_whole_and_each_one_after_by_what_changed() -> None:
    renamed: JsonObject = {**entry("localhost", 4000, A), "siteName": "Renamed"}
    script = Script(
        parse_discovery_document(document(entry("localhost", 4000, A))),
        parse_discovery_document(document(renamed, entry("localhost", 4100, B))),
        parse_discovery_document(document(entry("localhost", 4100, B))),
    )
    told = run_still(changes(script, 4))

    assert [summary(diff) for diff in told] == [
        (["localhost:4000"], [], []),
        (["localhost:4100"], ["localhost:4000"], []),
        ([], [], ["localhost:4000"]),
    ]
    assert told[1].updated[0].site_name == "Renamed"
    assert script.asked == 4


def test_a_knowledge_base_that_moves_port_is_removed_and_added() -> None:
    script = Script(
        parse_discovery_document(document(entry("localhost", 4000, A))),
        parse_discovery_document(document(entry("localhost", 4001, A))),
    )
    told = run_still(changes(script, 2))

    assert len(told) == 2
    assert summary(told[1]) == (["localhost:4001"], [], ["localhost:4000"])


def test_a_reading_that_changed_nothing_is_not_told() -> None:
    same = parse_discovery_document(document(entry("localhost", 4000, A)))
    script = Script(same, DiscoveryUnchanged(kind="unchanged"), same, parse_discovery_document(document(entry("localhost", 4000, A))))
    told = run_still(changes(script, 5))

    assert len(told) == 1
    assert script.asked == 5


def test_an_entry_with_optional_members_read_again_unchanged_is_not_told() -> None:
    script = Script(parse_discovery_document(document(CODESPACE)), parse_discovery_document(document(CODESPACE)))
    assert len(run_still(changes(script, 2))) == 1


def test_a_launcher_that_goes_and_comes_back_is_told_with_what_it_took_and_brought() -> None:
    script = Script(
        parse_discovery_document("not json"),
        parse_discovery_document(document(entry("localhost", 4000, A))),
        parse_discovery_document("not json"),
        # Absent for another reason is a change too; for the same one it is not.
        parse_discovery_document("[]"),
        parse_discovery_document("{}"),
    )
    told = run_still(changes(script, 6))

    assert [(reason(diff.state), summary(diff)) for diff in told] == [
        ("not-json", ([], [], [])),
        (None, (["localhost:4000"], [], [])),
        ("not-json", ([], [], ["localhost:4000"])),
        ("invalid", ([], [], [])),
    ]


def test_one_knowledge_base_in_two_places_is_two_entries_and_each_is_its_own() -> None:
    both = parse_discovery_document(document(entry("localhost", 4000, A), entry("localhost", 4100, A)))
    script = Script(both, both, parse_discovery_document(document(entry("localhost", 4100, A))))
    told = run_still(changes(script, 4))

    # No change while both are there, and the one that stops is not hidden by the one that goes on.
    assert [summary(diff) for diff in told] == [
        (["localhost:4000", "localhost:4100"], [], []),
        ([], [], ["localhost:4000"]),
    ]
    assert [diff.duplicated for diff in told] == [[], []]


def test_two_entries_at_one_address_are_named_and_neither_is_dropped_from_the_state() -> None:
    script = Script(
        parse_discovery_document(document(entry("localhost", 4000, A), entry("localhost", 4000, B), entry("localhost", 4100, B)))
    )
    told = run_still(changes(script, 1))

    assert len(told) == 1
    assert told[0].duplicated == ["localhost:4000"]
    state = told[0].state
    assert isinstance(state, DiscoveryManaged)
    assert len(state.kbs) == 3


def test_reading_stops_when_nobody_listens() -> None:
    async def scenario() -> tuple[int, int]:
        script = Script(parse_discovery_document(document()))

        async def listen() -> None:
            async for _ in subscribe_discovery(script, DISCOVERY_INTERVAL_MS):
                pass

        listening = asyncio.create_task(listen())
        await pass_time(DISCOVERY_INTERVAL_MS * 2 / 1000)
        asked = script.asked
        listening.cancel()
        await asyncio.gather(listening, return_exceptions=True)
        await pass_time(DISCOVERY_INTERVAL_MS * 5 / 1000)
        return asked, script.asked

    asked, later = run_still(scenario())
    assert asked >= 2
    assert later == asked, f"asked {later} times after the reader left, not {asked}"


# ── Over HTTP ───────────────────────────────────────────────────────────


def served(body: str, *, content_type: str = "application/json", etag: str | None = None, status: int = 200) -> Answer:
    """What the launcher's stand-in answers one read with."""
    headers = {"Content-Type": content_type} if etag is None else {"Content-Type": content_type, "ETag": etag}
    return Answer(status=status, headers=headers, body=body.encode())


def test_a_document_that_has_not_changed_is_not_read_again() -> None:
    async def scenario() -> tuple[DiscoveryRead, DiscoveryRead, DiscoveryRead, list[str | None]]:
        async with GatewayServer() as gateway:
            gateway.scripted[("GET", DISCOVERY_URL_PATH)] = [
                served(document(entry("localhost", 4000, A)), etag='"v1"'),
                Answer(status=304, body=b""),
                # A new document has a new tag, and is read.
                served(document(), content_type="application/json; charset=utf-8", etag='"v2"'),
            ]
            reader = http_discovery(f"{gateway.origin}{DISCOVERY_URL_PATH}", timing=TransportTiming())
            reads = await reader.read(), await reader.read(), await reader.read()
            return *reads, [asked.headers.get("if-none-match") for asked in gateway.of("GET", DISCOVERY_URL_PATH)]

    first, second, third, tags = run(scenario())
    assert first == DiscoveryManaged(kind="managed", kbs=[kb(entry("localhost", 4000, A))])
    assert second == DiscoveryUnchanged(kind="unchanged")
    assert third == DiscoveryManaged(kind="managed", kbs=[])
    assert tags == [None, '"v1"', '"v1"']


def test_what_is_not_a_document_at_the_address_is_absent() -> None:
    async def scenario() -> tuple[list[DiscoveryRead], list[str | None], DiscoveryRead]:
        async with GatewayServer() as gateway:
            gateway.scripted[("GET", DISCOVERY_URL_PATH)] = [
                # A server that answers every path with its own page.
                served("<!doctype html>", content_type="text/html", etag='"page"'),
                served("<!doctype html>", content_type="text/html", etag='"page"'),
                served("", content_type="text/plain", status=404),
                served("{", etag='"bad"'),
                served("{", etag='"bad"'),
            ]
            reader = http_discovery(f"{gateway.origin}{DISCOVERY_URL_PATH}", timing=TransportTiming())
            reads = [await reader.read() for _ in range(5)]
            tags = [asked.headers.get("if-none-match") for asked in gateway.of("GET", DISCOVERY_URL_PATH)]
        nowhere = await http_discovery(f"http://127.0.0.1:9{DISCOVERY_URL_PATH}", timing=TransportTiming()).read()
        return reads, tags, nowhere

    reads, tags, nowhere = run(scenario())
    assert [read.reason if isinstance(read, DiscoveryAbsent) else read for read in reads] == [
        "not-found",
        "not-found",
        "not-found",
        "not-json",
        "not-json",
    ]
    # The tag of a document that did not read was not kept: it is not believed the next time.
    assert tags == [None, None, None, None, None]
    assert isinstance(nowhere, DiscoveryAbsent)
    assert nowhere.reason == "unreadable"


def test_a_launchers_document_that_is_never_served_is_unreadable_at_its_callers_deadline_which_it_names() -> None:
    async def scenario() -> DiscoveryRead:
        async with GatewayServer() as gateway:
            gateway.scripted[("GET", DISCOVERY_URL_PATH)] = [Answer(hold=True)]
            reader = http_discovery(f"{gateway.origin}{DISCOVERY_URL_PATH}", timing=TransportTiming(http_request_timeout_ms=7250))
            reading = asyncio.ensure_future(reader.read())
            await soon(gateway.arrived("GET", DISCOVERY_URL_PATH))
            # Given up at the deadline, and not a moment before.
            await pass_time(7.25 - 0.001)
            assert not reading.done()
            await pass_time(0.001)
            return await soon(reading)

    read = run_still(scenario())
    assert read == DiscoveryAbsent(kind="absent", reason="unreadable", diagnostic="the document was not served within 7250ms")


def test_a_reader_given_a_client_reads_through_it_follows_a_redirect_whatever_the_client_says_and_leaves_it_open() -> None:
    asked: list[str] = []

    def launcher(request: httpx.Request) -> httpx.Response:
        asked.append(request.url.path)
        if request.url.path == "/moved":
            return httpx.Response(302, headers={"Location": DISCOVERY_URL_PATH})
        return httpx.Response(200, headers={"Content-Type": "application/json"}, text=document(entry("localhost", 4000, A)))

    async def scenario() -> tuple[DiscoveryRead, bool]:
        # A client that follows no redirect of its own accord, as an httpx client by default does not.
        async with httpx.AsyncClient(transport=httpx.MockTransport(launcher)) as http:
            read = await http_discovery("http://launcher.test/moved", http=http, timing=TransportTiming()).read()
            return read, http.is_closed

    read, closed = run(scenario())
    assert read == DiscoveryManaged(kind="managed", kbs=[kb(entry("localhost", 4000, A))])
    assert asked == ["/moved", DISCOVERY_URL_PATH]
    assert not closed
