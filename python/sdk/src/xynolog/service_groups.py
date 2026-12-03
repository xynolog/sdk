# Generated from protocol/specs/src/control/service-groups.json; do not edit.
# Regenerate: make generate (codegen/lib/client_tables/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""protocol/specs/src/control/service-groups.json, read as `ControlServiceGroups`."""

from typing import Final

from xynolog.types import ControlServiceGroups

__all__ = ["CONTROL_SERVICE_GROUPS"]

CONTROL_SERVICE_GROUPS: Final[ControlServiceGroups] = ControlServiceGroups.model_validate_json(
    '{"$comment":"AUTHORITY for the group each service role is in (ServiceRole, Servi'
    "ceGroup): what xynolog status shows together, and what --group starts or stops. "
    "Each group once, in ServiceGroup's order, and each role in exactly one group, in"
    " the order status reads them; read in order, the roles are ServiceRole's. A know"
    "ledge base is its record and its index. The issuer signs every knowledge base's "
    "accounts in. The knowledge workers are where people and agents work on it. The p"
    'roviders serve its models, and the telemetry watches them all.","groups":[{"grou'
    'p":"record","roles":["gateway","archivist","dispatcher","messaging"]},{"group":"'
    'index","roles":["librarian","smelter","weaver","graph","vectors"]},{"group":"iss'
    'uer","roles":["identity","identity-store"]},{"group":"knowledge-workers","roles"'
    ':["browser","worker"]},{"group":"providers","roles":["inference","embedding"]},{'
    '"group":"telemetry","roles":["collector","traces","metrics"]}]}'
)
