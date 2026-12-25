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

    async def add_entity_type(self, type: str, instrument: Sequence[Instrument] | None = None) -> None:
        """Add one entity type. Adding one that is there already changes nothing."""
        await self._links.request(FRAME_ADD_ENTITY_TYPE, FrameAddEntityTypeCommand(tag=type, instrument=carried(instrument)))

    async def add_entity_types(self, types: Sequence[str], instrument: Sequence[Instrument] | None = None) -> None:
        """Add several, one request each, in order, each with the same `instrument`. The first that fails ends it."""
        for entity_type in types:
            await self.add_entity_type(entity_type, instrument)

    async def add_tag_schema(self, schema: TagSchema, instrument: Sequence[Instrument] | None = None) -> None:
        """Register a tag schema. The last registration under an id is the one that stands."""
        await self._links.request(FRAME_ADD_TAG_SCHEMA, FrameAddTagSchemaCommand(schema_=schema, instrument=carried(instrument)))
