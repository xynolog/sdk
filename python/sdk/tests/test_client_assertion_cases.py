"""A service account's assertion of itself, held to `protocol/specs/src/session/client-assertion-cases.json`.

The table states the shape: the thumbprint a key is named by, the header and
claims an assertion carries, and the grant's form. The signature over them,
and the form a grant posts, are held in `test_key_credential.py`, where a
grant's assertion is checked with the key's public half as an issuer checks it.
"""

import base64
from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from cryptography.hazmat.primitives.asymmetric.rsa import RSAPublicKey, RSAPublicNumbers
from xynolog_protocol_data import (
    SessionClientAssertionCasesCasesItem,
    SessionClientAssertionCasesJwk,
    SessionClientAssertionCasesThumbprintsItem,
)

from xynolog.http._client_assertion import claims, header, thumbprint
from xynolog.model import written

TABLE: Final = xynolog_protocol_data.session_client_assertion_cases(PROTOCOL)


def number(member: str) -> int:
    return int.from_bytes(base64.urlsafe_b64decode(member + "=" * (-len(member) % 4)), "big")


def key_of(jwk: SessionClientAssertionCasesJwk) -> RSAPublicKey:
    assert jwk.kty == "RSA", "the key is not RSA"
    return RSAPublicNumbers(number(jwk.e), number(jwk.n)).public_key()


@pytest.mark.parametrize("case", TABLE.thumbprints, ids=lambda case: case.why)
def test_a_key_is_named_by_its_thumbprint(case: SessionClientAssertionCasesThumbprintsItem) -> None:
    assert thumbprint(key_of(case.jwk)) == case.thumbprint


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_an_assertion_carries_the_header_and_claims_the_table_states(case: SessionClientAssertionCasesCasesItem) -> None:
    assert header(key_of(case.jwk)) == written(case.header)
    stated = claims(case.client_id, case.token_endpoint, issued_at=case.issued_at, jti=case.jti)
    assert stated == written(case.claims)
