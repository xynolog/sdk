"""A resource's representations as a list: the wire states one of them, or a list of them."""

from collections.abc import Sequence

from xynolog.types import Representation, ResourceDescriptor

__all__ = ["representations_of"]


def representations_of(resource: ResourceDescriptor) -> Sequence[Representation]:
    """Every representation of `resource`, in the order it states them."""
    stated = resource.representations
    return [stated] if isinstance(stated, Representation) else stated
