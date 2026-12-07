"""The origin of a knowledge base's gateway, from its HTTP endpoint.

One table, protocol/specs/src/session/gateway-url-cases.json, run by every SDK.
"""

from typing import Final

import pytest
from checkout import PROTOCOL

from xynolog import protocol_data
from xynolog.http import gateway_url
from xynolog.protocol_data import SessionGatewayUrlCasesCasesItem
from xynolog.types import HttpEndpoint

TABLE: Final = protocol_data.session_gateway_url_cases(PROTOCOL)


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
