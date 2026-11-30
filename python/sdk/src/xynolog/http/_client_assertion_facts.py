# Generated from protocol/specs/src/session/client-assertion-cases.json; do not edit.
# Regenerate: make generate (codegen/lib/client_assertion.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The client assertion's type and lifetime."""

from typing import Final

__all__ = ["JWT_BEARER", "LIFETIME_SECONDS"]

# The grant's client_assertion_type for an assertion that is a JWT.
JWT_BEARER: Final = "urn:ietf:params:oauth:client-assertion-type:jwt-bearer"

# How long after it is made an assertion is good for, in seconds.
LIFETIME_SECONDS: Final = 60
