"""Frame: the knowledge base's vocabulary.

Each write is confirmed: it resolves when the knowledge base says it is
recorded, and fails with the failure it answered. Its `instrument` is what it
was done with, by its caller's own word, which is recorded with it.
"""

from collections.abc import Sequence
from typing import Final, final

from xynolog._instrument import carried
from xynolog.namespaces.links import Links
from xynolog.operations import FRAME_ADD_ENTITY_TYPE, FRAME_ADD_TAG_SCHEMA
from xynolog.types import FrameAddEntityTypeCommand, FrameAddTagSchemaCommand, Instrument, TagSchema

__all__ = ["FrameNamespace"]


@final
class FrameNamespace:
    """See the module's documentation."""

    def __init__(self, links: Links) -> None:
        self._links: Final = links

    async def add_entity_type(self, type: str, instrument: Sequence[Instrument] | None = None) -> bool:
        """Add one entity type, and say whether the vocabulary changed: not by one that was there."""
        added = await self._links.request(
            FRAME_ADD_ENTITY_TYPE, FrameAddEntityTypeCommand(tag=type, instrument=carried(instrument))
        )
        return added.response.changed

    async def add_entity_types(self, types: Sequence[str], instrument: Sequence[Instrument] | None = None) -> list[str]:
        """Add several, one request each, in order, each with the same `instrument`, and give those that were new.

        The first that fails ends it.
        """
        return [entity_type for entity_type in types if await self.add_entity_type(entity_type, instrument)]

    async def add_tag_schema(self, schema: TagSchema, instrument: Sequence[Instrument] | None = None) -> bool:
        """Add a tag schema, and say whether the vocabulary changed: not by one equal to the one under its id.

        One that differs replaces it.
        """
        added = await self._links.request(
            FRAME_ADD_TAG_SCHEMA, FrameAddTagSchemaCommand(schema_=schema, instrument=carried(instrument))
        )
        return added.response.changed
