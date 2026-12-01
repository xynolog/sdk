"""The seven tables of protocol/specs/src/session/registry-cases.json, run by every SDK.

When a registry takes two endpoints for one place, the order it shows what is
open in, what activating and forgetting do, and what it does when another
context writes what it keeps.
"""

import asyncio
import json
from collections.abc import AsyncGenerator
from contextlib import asynccontextmanager
from typing import Final, Literal

import pytest
from aio import run, settle, soon, turns
from pydantic import BaseModel, Field, JsonValue
from spec import SPEC
from tokens import token

from xynolog._endpoints import same_place
from xynolog.errors import UnknownKbError
from xynolog.identifiers import ResourceId
from xynolog.model import written
from xynolog.registry import XynologBrowser, XynologBrowserConfig, save_knowledge_bases, sort_open_resources, store_session
from xynolog.storage import MemoryStorage
from xynolog.storage_keys import session_key
from xynolog.stored import ACTIVE_KEY, KNOWLEDGE_BASES_KEY, LAST_VIEWED_RESOURCE_BY_KB_KEY, OPEN_RESOURCES_BY_KB_KEY
from xynolog.testing import ScriptedSessions, SharedStorage
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.types import AccessToken, HttpEndpoint, KbEndpoint, KnowledgeBase, OpenResource, StoredSession, UserResponse
from xynolog.watched import reached


class Case(BaseModel, frozen=True, extra="forbid"):
    why: str
    one: KbEndpoint
    other: KbEndpoint
    same_place: bool = Field(alias="samePlace")


class OrderCase(BaseModel, frozen=True, extra="forbid"):
    why: str
    open: list[OpenResource]
    shown: list[ResourceId]


class ActivationCase(BaseModel, frozen=True, extra="forbid"):
    why: str
    registered: list[str]
    active: str | None
    activates: str
    refused: bool
    active_after: str | None = Field(alias="activeAfter")


class ForgetCase(BaseModel, frozen=True, extra="forbid"):
    why: str
    by: Literal["signOut", "removal"]
    registered: list[str]
    stored: list[str]
    active: str | None
    forgets: str
    refused: bool
    registered_after: list[str] = Field(alias="registeredAfter")
    stored_after: list[str] = Field(alias="storedAfter")
    active_after: str | None = Field(alias="activeAfter")


class WrittenElsewhereCase(BaseModel, frozen=True, extra="forbid"):
    why: str
    registered: list[str]
    stored: list[str]
    active: str | None
    registered_then: list[str] = Field(alias="registeredThen")
    stored_then: list[str] = Field(alias="storedThen")
    active_then: str | None = Field(alias="activeThen")
    rewritten: list[str]
    registered_after: list[str] = Field(alias="registeredAfter")
    active_after: str | None = Field(alias="activeAfter")
    session_after: bool = Field(alias="sessionAfter")


class OpenWrittenElsewhereCase(BaseModel, frozen=True, extra="forbid"):
    why: str
    open: list[OpenResource]
    written: str | None
    shown: list[ResourceId]


class ViewedWrittenElsewhereCase(BaseModel, frozen=True, extra="forbid"):
    why: str
    viewed: ResourceId
    written: str | None
    viewed_after: ResourceId | None = Field(alias="viewedAfter")


class Table(BaseModel, frozen=True):
    cases: list[Case]
    open_resource_order: list[OrderCase] = Field(alias="openResourceOrder")
    activations: list[ActivationCase]
    forgets: list[ForgetCase]
    written_elsewhere: list[WrittenElsewhereCase] = Field(alias="writtenElsewhere")
    open_written_elsewhere: list[OpenWrittenElsewhereCase] = Field(alias="openWrittenElsewhere")
    viewed_written_elsewhere: list[ViewedWrittenElsewhereCase] = Field(alias="viewedWrittenElsewhere")


TABLE: Final = Table.model_validate_json((SPEC / "session/registry-cases.json").read_bytes())


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_one_place_is_as_the_shared_table_states(case: Case) -> None:
    assert same_place(case.one, case.other) is case.same_place
    assert same_place(case.other, case.one) is case.same_place


@pytest.mark.parametrize("case", TABLE.open_resource_order, ids=lambda case: case.why)
def test_what_is_open_is_shown_in_the_order_the_shared_table_states(case: OrderCase) -> None:
    assert [resource.id for resource in sort_open_resources(case.open)] == case.shown


def registered(kb_id: str) -> KnowledgeBase:
    return KnowledgeBase(
        id=kb_id,
        label=kb_id,
        did=f"did:web:example.org:{kb_id}",
        endpoint=HttpEndpoint(kind="http", host=f"{kb_id}.example.org", port=443, protocol="https"),
    )


@pytest.mark.parametrize("case", TABLE.activations, ids=lambda case: case.why)
def test_activating_a_knowledge_base_is_as_the_shared_table_states(case: ActivationCase) -> None:
    async def scenario() -> None:
        storage = MemoryStorage()
        save_knowledge_bases(storage, [registered(kb_id) for kb_id in case.registered])
        if case.active is not None:
            storage.set(ACTIVE_KEY, case.active)
        # A factory that builds no session: the cases are of what is active, not of a session.
        sessions = ScriptedSessions(client_timing=ClientTiming(), transport_timing=TransportTiming())
        sessions.refuse_to_build("the cases build no session")
        async with XynologBrowser(XynologBrowserConfig(storage=storage, session_factory=sessions)) as browser:
            # The activation the registry begins as it is entered, done before the case's.
            await settle()
            if case.active is None:
                await browser.set_active_kb(None)
            assert browser.active_kb_id.value == case.active
            kbs = storage.get(KNOWLEDGE_BASES_KEY)

            if case.refused:
                with pytest.raises(UnknownKbError, match=case.activates) as refused:
                    await browser.set_active_kb(case.activates)
                assert refused.value.kb_id == case.activates
                assert storage.get(KNOWLEDGE_BASES_KEY) == kbs
            else:
                await browser.set_active_kb(case.activates)

            assert browser.active_kb_id.value == case.active_after
            assert storage.get(ACTIVE_KEY) == case.active_after
            assert [kb.id for kb in browser.kbs.value] == case.registered

    run(scenario())


def signed_in(kb_id: str) -> StoredSession:
    """A sign-in to `kb_id` whose token is good for an hour."""
    return StoredSession(
        access=AccessToken(token(3600, 1)),
        refresh=f"refresh-{kb_id}",
        client_id="xynolog-browser",
        token_endpoint="https://issuer.test/token",
    )


@pytest.mark.parametrize("case", TABLE.forgets, ids=lambda case: case.why)
def test_forgetting_a_knowledge_base_is_as_the_shared_table_states(case: ForgetCase) -> None:
    named = sorted({*case.registered, *case.stored, case.forgets})

    def kept(storage: MemoryStorage) -> dict[str, str | None]:
        return {key: storage.get(key) for key in (KNOWLEDGE_BASES_KEY, ACTIVE_KEY, *map(session_key, named))}

    async def scenario() -> None:
        storage = MemoryStorage()
        save_knowledge_bases(storage, [registered(kb_id) for kb_id in case.registered])
        for kb_id in case.stored:
            store_session(storage, kb_id, signed_in(kb_id))
        if case.active is not None:
            storage.set(ACTIVE_KEY, case.active)
        # A factory that builds no session: the cases are of what is held and kept, not of a session.
        sessions = ScriptedSessions(client_timing=ClientTiming(), transport_timing=TransportTiming())
        sessions.refuse_to_build("the cases build no session")
        async with XynologBrowser(XynologBrowserConfig(storage=storage, session_factory=sessions)) as browser:
            # The activation the registry begins as it is entered, done before the case's.
            await settle()
            assert browser.active_kb_id.value == case.active
            before = kept(storage)
            told: list[tuple[KnowledgeBase, ...]] = []

            async def listen() -> None:
                changes = aiter(browser.kbs)
                await anext(changes)
                async for kbs in changes:
                    told.append(kbs)

            listening = asyncio.create_task(listen())
            await settle()
            forget = browser.sign_out if case.by == "signOut" else browser.remove_kb
            if case.refused:
                with pytest.raises(UnknownKbError, match=case.forgets) as refused:
                    await forget(case.forgets)
                assert refused.value.kb_id == case.forgets
                await settle()
                assert kept(storage) == before
                assert told == []
            else:
                await forget(case.forgets)
                await settle()
            listening.cancel()
            await asyncio.gather(listening, return_exceptions=True)

            assert [kb.id for kb in browser.kbs.value] == case.registered_after
            assert [kb_id for kb_id in named if storage.get(session_key(kb_id)) is not None] == sorted(case.stored_after)
            assert browser.active_kb_id.value == case.active_after
            assert storage.get(ACTIVE_KEY) == case.active_after
            # A sign-out tells the issuer of the sign-in it forgets, whether or not the registry held an entry of it.
            revokes = case.by == "signOut" and not case.refused and case.forgets in case.stored
            assert [stored.refresh for stored in sessions.revoked] == ([f"refresh-{case.forgets}"] if revokes else [])

    run(scenario())


def sessions_that_come_up() -> ScriptedSessions:
    """A factory whose sessions come up: the gateway says who each token is, and answers nothing else."""
    sessions = ScriptedSessions(client_timing=ClientTiming(), transport_timing=TransportTiming())
    sessions.says_who(
        UserResponse.model_validate(
            {
                "did": "did:web:example.org:users:alice",
                "email": "alice@example.org",
                "name": "Alice",
                "image": None,
                "domain": "example.org",
            }
        )
    )
    return sessions


async def settled(browser: XynologBrowser) -> None:
    """Wait until what the registry began in answer to another context's writes is done.

    The storage tells it each write as it is made, so what it does in answer
    has begun by the time the writes are; a few turns let it start, and then
    no activation is under way.
    """
    await turns()
    await soon(reached(browser.session_activating, lambda activating: not activating))


@pytest.mark.parametrize("case", TABLE.written_elsewhere, ids=lambda case: case.why)
def test_what_another_context_writes_is_followed_as_the_shared_table_states(case: WrittenElsewhereCase) -> None:
    async def scenario() -> None:
        here = SharedStorage()
        there = here.context()
        save_knowledge_bases(here, [registered(kb_id) for kb_id in case.registered])
        for kb_id in case.stored:
            store_session(here, kb_id, signed_in(kb_id))
        if case.active is not None:
            here.set(ACTIVE_KEY, case.active)
        async with XynologBrowser(XynologBrowserConfig(storage=here, session_factory=sessions_that_come_up())) as browser:
            await settled(browser)
            # Its session of `active` is open when a sign-in is stored for it: a
            # registry opens one at its start whether or not, and its own
            # sign-out leaves it active with none.
            if case.active is not None and case.active not in case.stored:
                await browser.sign_out(case.active)
            assert browser.active_kb_id.value == case.active
            assert (browser.active_session.value is not None) is (case.active is not None and case.active in case.stored)

            for kb_id in case.stored:
                if kb_id not in case.stored_then:
                    there.delete(session_key(kb_id))
            for kb_id in case.stored_then:
                if kb_id not in case.stored:
                    store_session(there, kb_id, signed_in(kb_id))
            if case.registered_then != case.registered:
                save_knowledge_bases(there, [registered(kb_id) for kb_id in case.registered_then])
            if case.active_then != case.active:
                if case.active_then is None:
                    there.delete(ACTIVE_KEY)
                else:
                    there.set(ACTIVE_KEY, case.active_then)
            for kb_id in case.rewritten:
                store_session(there, kb_id, signed_in(kb_id))
            await settled(browser)

            assert [kb.id for kb in browser.kbs.value] == case.registered_after
            assert browser.active_kb_id.value == case.active_after
            assert (browser.active_session.value is not None) is case.session_after
            # It keeps under `ACTIVE_KEY` only an activation of its own: another context's write of it stays.
            assert here.get(ACTIVE_KEY) == (case.active_after if case.active_after != case.active else case.active_then)

    run(scenario())


@asynccontextmanager
async def signed_in_to(key: str, kept: JsonValue) -> AsyncGenerator[tuple[XynologBrowser, SharedStorage]]:
    """The registry over storage holding kb-a registered, signed in to and active, and `key` holding `kept` for it.

    Given with another context's handle on the storage, once its session is
    open and what that began is done.
    """
    here = SharedStorage()
    save_knowledge_bases(here, [registered("kb-a")])
    store_session(here, "kb-a", signed_in("kb-a"))
    here.set(ACTIVE_KEY, "kb-a")
    here.set(key, json.dumps({"kb-a": kept}))
    async with XynologBrowser(XynologBrowserConfig(storage=here, session_factory=sessions_that_come_up())) as browser:
        await soon(reached(browser.active_session, lambda session: session is not None))
        # The checks of what is open that the session's arrival starts: the
        # gateway answers none, so each resource stays open, and they write
        # before the other context does.
        await turns(200)
        yield browser, here.context()


def written_elsewhere(there: SharedStorage, key: str, text: str | None) -> None:
    """Another context writing `text` under `key`, or deleting it for none."""
    if text is None:
        there.delete(key)
    else:
        there.set(key, text)


@pytest.mark.parametrize("case", TABLE.open_written_elsewhere, ids=lambda case: case.why)
def test_what_another_context_writes_open_is_shown_as_the_shared_table_states(case: OpenWrittenElsewhereCase) -> None:
    async def scenario() -> None:
        async with signed_in_to(OPEN_RESOURCES_BY_KB_KEY, [written(resource) for resource in case.open]) as (browser, there):
            assert [resource.id for resource in browser.open_resources.value] == [resource.id for resource in case.open]

            written_elsewhere(there, OPEN_RESOURCES_BY_KB_KEY, case.written)

            assert [resource.id for resource in browser.open_resources.value] == case.shown

    run(scenario())


@pytest.mark.parametrize("case", TABLE.viewed_written_elsewhere, ids=lambda case: case.why)
def test_what_another_context_writes_last_viewed_is_held_as_the_shared_table_states(case: ViewedWrittenElsewhereCase) -> None:
    async def scenario() -> None:
        async with signed_in_to(LAST_VIEWED_RESOURCE_BY_KB_KEY, case.viewed) as (browser, there):
            assert browser.last_viewed_resource.value == case.viewed

            written_elsewhere(there, LAST_VIEWED_RESOURCE_BY_KB_KEY, case.written)

            assert browser.last_viewed_resource.value == case.viewed_after

    run(scenario())


def test_the_table_was_read() -> None:
    assert TABLE.cases
    assert TABLE.open_resource_order
    assert TABLE.activations
    assert TABLE.forgets
    assert TABLE.written_elsewhere
    assert TABLE.open_written_elsewhere
    assert TABLE.viewed_written_elsewhere
