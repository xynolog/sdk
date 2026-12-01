"""Attention, as the state of a viewer of one resource: which annotation is hovered.

It hears the viewer's hover (`client.beckon.hover`) and holds it, and sparkles
an annotation the moment it is hovered. It hears an annotation opened, by this
viewer or by another participant driving it, and turns the viewer's focus to it.
Every focus it says names its resource.
"""

from types import TracebackType
from typing import Final, Self, final, override

from xynolog._reading import Reading
from xynolog.bus import decoded
from xynolog.channels import BECKON_FOCUS, BECKON_HOVER, BECKON_SPARKLE, BROWSE_CLICK
from xynolog.client import XynologClient
from xynolog.events import Events
from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.state._tasks import Tasks
from xynolog.state_unit import StateUnit
from xynolog.transport import Frame, Transport
from xynolog.types import BeckonFocusEvent, BeckonSparkleEvent, Fault, FrameRefusal
from xynolog.watched import Variable, Watched

__all__ = ["BeckonStateUnit"]


@final
class BeckonStateUnit(StateUnit):
    """See the module's documentation. It attends to `resource_id`."""

    def __init__(self, client: XynologClient[Transport], resource_id: ResourceId) -> None:
        self._client: Final = client
        self._resource_id: Final = resource_id
        self._hovered: Final = Variable[AnnotationId | None](None)
        self._tasks: Final = Tasks()
        self._disposed = False
        # One reader of both, taken now, so what is said from here on is heard in the order it was said.
        self._tasks.run(self._listen(client.bus.frames_among([BECKON_HOVER.name, BROWSE_CLICK.name])))

    @property
    def hovered_annotation_id(self) -> Watched[AnnotationId | None]:
        """The annotation this viewer hovers, or none."""
        return Reading(self._hovered)

    def focus(self, annotation_id: AnnotationId) -> None:
        """Signal: turn this viewer's focus to an annotation of its resource."""
        if not self._disposed:
            self._client.bus.publish(BECKON_FOCUS, BeckonFocusEvent(resource_id=self._resource_id, annotation_id=annotation_id))

    async def _listen(self, heard: Events[Frame | FrameRefusal]) -> None:
        async with heard:
            async for frame in heard:
                if isinstance(frame, FrameRefusal):
                    # A frame refused is nobody's to act on.
                    continue
                self._heard(frame)

    def _heard(self, frame: Frame) -> None:
        """Acts on `frame`. A frame that is not its channel's is nobody's to act on."""
        if frame.channel == BECKON_HOVER.name:
            hover = decoded(BECKON_HOVER, frame.payload)
            if isinstance(hover, Fault):
                return
            self._hovered.set(hover.annotation_id)
            if hover.annotation_id is not None:
                self._client.bus.publish(BECKON_SPARKLE, BeckonSparkleEvent(annotation_id=hover.annotation_id))
        else:
            click = decoded(BROWSE_CLICK, frame.payload)
            if not isinstance(click, Fault):
                self.focus(click.annotation_id)

    @override
    def dispose(self) -> None:
        self._disposed = True
        self._tasks.stop()
        self._hovered.end()

    async def __aenter__(self) -> Self:
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        self.dispose()
        await self._tasks.ended()
