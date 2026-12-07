"""What this SDK keeps of each row of `client/timing.json`."""

import re

from xynolog import timing
from xynolog.timing import ClientTiming, TransportTiming


def timing_row(name: str) -> object:
    """What this SDK keeps of the row `name` of `client/timing.json`.

    A row a caller may set is a member of its home's default record, and every other row a constant.
    """
    member = re.sub(r"(?<!^)(?=[A-Z])", "_", name).lower()
    for record in (ClientTiming(), TransportTiming()):
        if hasattr(record, member):
            return getattr(record, member)
    return getattr(timing, member.upper())
