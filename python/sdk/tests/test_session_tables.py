"""How a token is held, as every SDK must compute it (`protocol/specs/src/session/cases.json`).

`refreshSchedule`: how long to wait before renewing a token, from its own
claims. `tokenExpiry`: reading `exp` out of one. The session's own conduct,
`startup` and `refusal`, is `test_session.py`'s.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from tokens import jwt
from xynolog_protocol_data import SessionCasesRefreshScheduleItem, SessionCasesTokenExpiryItem

from xynolog.model import written
from xynolog.session import refresh_delay, token_expiry

TABLE: Final = xynolog_protocol_data.session_cases(PROTOCOL)


def token_of(row: SessionCasesRefreshScheduleItem) -> str:
    """The token a row states: as it is, or as any JWT that carries its claims."""
    if row.token is not None:
        return row.token
    assert row.claims is not None, f"{row.why}: states neither a token nor its claims"
    return jwt(written(row.claims))


@pytest.mark.parametrize("row", TABLE.refresh_schedule, ids=lambda row: row.why)
def test_a_token_is_renewed_when_the_table_says(row: SessionCasesRefreshScheduleItem) -> None:
    assert refresh_delay(token_of(row), now=row.now) == row.delay


@pytest.mark.parametrize("row", TABLE.token_expiry, ids=lambda row: row.why)
def test_a_token_expires_when_the_table_says(row: SessionCasesTokenExpiryItem) -> None:
    assert token_expiry(row.token) == row.exp


def test_the_table_was_read() -> None:
    assert len(TABLE.refresh_schedule) >= 12
    assert len(TABLE.token_expiry) >= 7
