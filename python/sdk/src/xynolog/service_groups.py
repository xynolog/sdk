# Generated from protocol/specs/src/control/service-groups.json; do not edit.
# Regenerate: make generate (codegen/lib/client_tables/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""protocol/specs/src/control/service-groups.json, read as `ControlServiceGroups`."""

from typing import Final

from xynolog.types import ControlServiceGroups

__all__ = ["CONTROL_SERVICE_GROUPS"]

CONTROL_SERVICE_GROUPS: Final[ControlServiceGroups] = ControlServiceGroups.model_validate_json(
    '{"$comment":"The group each service role is in (ServiceRole, ServiceGroup): what'
    " xynolog status shows together, and what --group starts or stops. Each group onc"
    "e, in ServiceGroup's order, and each role in exactly one group, in the order sta"
    "tus reads them; read in order, the roles are ServiceRole's. A knowledge base is "
    "its record and its index. The issuer signs every knowledge base's accounts in. T"
    "he knowledge workers are where people and agents work on it. The providers serve"
    ' its models, and the telemetry watches them all.","groups":[{"group":"record","r'
    'oles":["gateway","archivist","dispatcher","messaging"]},{"group":"index","roles"'
    ':["librarian","smelter","weaver","graph","vectors"]},{"group":"issuer","roles":['
    '"identity","identity-store"]},{"group":"knowledge-workers","roles":["browser","w'
    'orker"]},{"group":"providers","roles":["inference","embedding"]},{"group":"telem'
    'etry","roles":["collector","traces","metrics"]}]}'
)
