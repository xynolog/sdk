"""The origin of a knowledge base's gateway, from its HTTP endpoint.

One table, protocol/specs/src/session/gateway-url-cases.json, run by every SDK.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from xynolog_protocol_data import SessionGatewayUrlCasesCasesItem

from xynolog.http import gateway_url
from xynolog.types import HttpEndpoint

TABLE: Final = xynolog_protocol_data.session_gateway_url_cases(PROTOCOL)


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_gateways_origin_is_as_the_shared_table_states(case: SessionGatewayUrlCasesCasesItem) -> None:
    endpoint = HttpEndpoint.model_validate(case.endpoint)
    if case.origin is None:
        with pytest.raises(ValueError, match="Invalid KB hostname"):
            gateway_url(endpoint)
    else:
        assert gateway_url(endpoint) == case.origin


def test_the_table_was_read() -> None:
    assert TABLE.cases
