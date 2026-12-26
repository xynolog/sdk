"""How a knowledge base and its principals are named, held to the tables every implementation runs.

`protocol/specs/src/principals/cases.json` for a person and an agent, and
`protocol/specs/src/kb-identity/cases.json` for the knowledge base itself, of which this
SDK runs every case that states a domain: reading a knowledge base's own
configuration is the launcher's and the gateway's.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from xynolog_protocol_data import KbIdentityCasesCasesItem, PrincipalsCasesPeopleItem

from xynolog.identifiers import UserId
from xynolog.identity import agent_did, kb_did, kb_resource, person_did

PRINCIPALS: Final = xynolog_protocol_data.principals_cases(PROTOCOL)
KNOWLEDGE_BASES: Final = [case for case in xynolog_protocol_data.kb_identity_cases(PROTOCOL).cases if case.domain is not None]


@pytest.mark.parametrize("case", PRINCIPALS.people, ids=lambda case: case.why)
def test_a_person_is_named_as_the_table_names_one(case: PrincipalsCasesPeopleItem) -> None:
    did = person_did(case.domain, case.subject)
    assert type(did) is UserId
    assert did == case.did


@pytest.mark.parametrize("case", PRINCIPALS.agents, ids=lambda case: case.why)
def test_an_agent_is_named_as_the_table_names_one(case: PrincipalsCasesPeopleItem) -> None:
    did = agent_did(case.domain, case.subject)
    assert type(did) is UserId
    assert did == case.did


@pytest.mark.parametrize("case", KNOWLEDGE_BASES, ids=lambda case: case.why)
def test_a_knowledge_base_is_named_by_its_domain(case: KbIdentityCasesCasesItem) -> None:
    domain = case.domain
    assert domain is not None, "only a case that states a domain is run"
    assert (kb_did(domain), kb_resource(domain)) == (case.did, case.resource)


def test_the_tables_were_read() -> None:
    assert len(PRINCIPALS.people) >= 8
    assert len(PRINCIPALS.agents) >= 5
    assert len(KNOWLEDGE_BASES) >= 5
