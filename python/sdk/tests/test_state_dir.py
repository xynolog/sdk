"""Where the launcher's state home is, as every program that finds it computes it (`protocol/specs/src/sign-in-store/cases.json`)."""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from pydantic import TypeAdapter
from xynolog_protocol_data import SignInStoreCasesCasesItem

from xynolog.sign_in_store import state_dir
from xynolog.types import System

TABLE: Final = xynolog_protocol_data.sign_in_store_cases(PROTOCOL)
SYSTEM: TypeAdapter[System] = TypeAdapter[System](System)


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_the_state_home_is_where_the_table_says(case: SignInStoreCasesCasesItem) -> None:
    # A key a case leaves out is not set.
    found = state_dir(
        SYSTEM.validate_python(case.os), home=case.home, xdg_state_home=case.xdg_state_home, local_app_data=case.local_app_data
    )
    assert found == case.dir


def test_the_table_was_read() -> None:
    assert len(TABLE.cases) >= 15
