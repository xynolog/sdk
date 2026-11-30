"""When a registry takes two endpoints for one place, the order it shows what is open in, and what activating a knowledge base does.

The three tables of protocol/specs/src/session/registry-cases.json, run by every SDK.
"""

from typing import Final

import pytest
from aio import run, settle
from pydantic import BaseModel, Field
from spec import SPEC

from xynolog._endpoints import same_place
from xynolog.errors import UnknownKbError
from xynolog.identifiers import ResourceId
from xynolog.registry import XynologBrowser, XynologBrowserConfig, save_knowledge_bases, sort_open_resources
from xynolog.storage import MemoryStorage
from xynolog.stored import ACTIVE_KEY, KNOWLEDGE_BASES_KEY
from xynolog.testing import ScriptedSessions
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.types import HttpEndpoint, KbEndpoint, KnowledgeBase, OpenResource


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


class Table(BaseModel, frozen=True):
    cases: list[Case]
    open_resource_order: list[OrderCase] = Field(alias="openResourceOrder")
    activations: list[ActivationCase]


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


def test_the_table_was_read() -> None:
    assert TABLE.cases
    assert TABLE.open_resource_order
    assert TABLE.activations
