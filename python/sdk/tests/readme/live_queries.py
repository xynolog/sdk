from typing import assert_never

from xynolog.client import XynologClient
from xynolog.errors import BusRequestError, TransportError
from xynolog.identifiers import ResourceId
from xynolog.transport import Transport
from xynolog.types import CacheStateFailed, CacheStatePending, CacheStateReady


async def watch(client: XynologClient[Transport], resource: ResourceId) -> None:
    async with client.browse.annotations(resource) as live:  # holds the resource's scope
        async for state in live:
            match state:
                case CacheStatePending():
                    print("asking")
                case CacheStateReady(value=annotations):
                    print(len(annotations), "annotations")
                case CacheStateFailed(error=BusRequestError() | TransportError() as error):  # a state, not a raise: the query lives on
                    print("failed:", error.code)
                case CacheStateFailed(error=error):  # whatever else the request failed with
                    print("failed:", error)
                case _:
                    assert_never(state)
