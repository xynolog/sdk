"""Marking, as one resource's state: the annotation being composed, and the job that annotates the resource.

**The pending annotation.** A selection (`client.mark.request`) becomes the
annotation pending. Submitting it (`client.mark.submit`) creates it, and it
stops being pending when the knowledge base says it is recorded; a creation
that fails leaves it pending and says `mark:create-error` on the client's own
bus. `cancel_pending` drops it.

A request and a submission are signals on the client's own bus that name the
resource they are for, and a unit acts only on its own. A delegation, a cancel
and a dismissal are asked of the unit itself. So several units over one client,
one per open resource, do not answer for each other.

**The delegated job.** `request_delegate` asks for one: the `mark` job of the
parameters it is given, for this unit's resource. The motivation those
parameters state is held until the job ends. The job is held as the queue has
it, from the queue's answer to its creation, and its id is what
`client.job.cancel` names. It stays once it has ended, until it is dismissed
(`dismiss_job`) or the next is asked for, and so does why it ended without
completing. However long nothing is said of a job, it is still followed.
"""

from types import TracebackType
from typing import Final, Self, final, override

from xynolog._reading import Reading
from xynolog.bus import decoded
from xynolog.channels import MARK_CREATE_ERROR, MARK_REQUESTED, MARK_SUBMIT
from xynolog.client import XynologClient
from xynolog.errors import DelegationFailure, XynologError
from xynolog.events import Events
from xynolog.identifiers import ResourceId, UserId
from xynolog.state._jobs import Delegated
from xynolog.state._tasks import Tasks
from xynolog.state_unit import StateUnit
from xynolog.transport import Frame, Transport
from xynolog.types import (
    AnnotationTarget,
    Fault,
    FrameRefusal,
    Job,
    MarkAnnotationRequest,
    MarkJobParams,
    MarkSubmitEvent,
    Motivation,
    PendingAnnotation,
    ResourceErrorEvent,
)
from xynolog.watched import Variable, Watched

__all__ = ["MarkStateUnit"]

_HEARD: Final = (MARK_REQUESTED, MARK_SUBMIT)


@final
class MarkStateUnit(StateUnit):
    """See the module's documentation. It marks `resource_id`."""

    def __init__(self, client: XynologClient[Transport], resource_id: ResourceId) -> None:
        self._client: Final = client
        self._resource_id: Final = resource_id
        self._pending: Final = Variable[PendingAnnotation | None](None)
        self._tasks: Final = Tasks()
        self._delegated: Final = Delegated[Motivation | None](self._tasks, None)
        self._disposed = False
        # One reader of every signal it hears, taken now, so what is said from here on is acted on in the order it was said.
        self._tasks.run(self._listen(client.bus.frames_among([channel.name for channel in _HEARD])))

    @property
    def pending_annotation(self) -> Watched[PendingAnnotation | None]:
        """The annotation being composed, or none."""
        return Reading(self._pending)

    @property
    def delegating_motivation(self) -> Watched[Motivation | None]:
        """The motivation of the job that is under way, from the asking for it to its end, or none."""
        return self._delegated.under_way

    @property
    def job(self) -> Watched[Job | None]:
        """The job asked for last, as the queue has it: who holds it, how far they are, and how it ended.

        There is none before the queue has answered for it, and once it is dismissed.
        """
        return self._delegated.job

    @property
    def failure(self) -> Watched[DelegationFailure | None]:
        """Why the last job ended without completing, until it is dismissed or the next is asked for."""
        return self._delegated.failure

    def request_delegate(self, params: MarkJobParams, asked_of: UserId | None = None) -> None:
        """Delegate the annotating of this unit's resource, as the `mark` job of `params`: what `client.mark.delegate` takes."""
        if self._disposed:
            return
        self._delegated.show(params.motivation, self._client.mark.delegate(self._resource_id, params, asked_of))

    def cancel_pending(self) -> None:
        """Drop the annotation that is pending."""
        if self._disposed:
            return
        self._pending.set(None)

    def dismiss_job(self) -> None:
        """Show the last job no more, nor why it ended."""
        if self._disposed:
            return
        self._delegated.dismiss()

    async def _listen(self, heard: Events[Frame | FrameRefusal]) -> None:
        async with heard:
            async for frame in heard:
                if isinstance(frame, FrameRefusal):
                    # A frame refused is nobody's to act on.
                    continue
                self._heard(frame)

    def _heard(self, frame: Frame) -> None:
        """Acts on `frame`. A frame that is not its channel's is nobody's to act on."""
        match frame.channel:
            case MARK_REQUESTED.name:
                request = decoded(MARK_REQUESTED, frame.payload)
                if not isinstance(request, Fault) and request.source == self._resource_id:
                    self._pending.set(PendingAnnotation(selector=request.selector, motivation=request.motivation))
            case MARK_SUBMIT.name:
                submission = decoded(MARK_SUBMIT, frame.payload)
                if not isinstance(submission, Fault) and submission.source == self._resource_id:
                    self._tasks.run(self._create(submission))
            case _:
                pass

    async def _create(self, submission: MarkSubmitEvent) -> None:
        """The annotation stops being pending here, when its own creation is recorded, and not on any creation's reply.

        A reply does not say which resource it was for, so another viewer's would drop this one's selection.
        """
        target = AnnotationTarget(source=self._resource_id, selector=submission.selector)
        request = MarkAnnotationRequest(motivation=submission.motivation, target=target, body=submission.body)
        try:
            await self._client.mark.annotation(request)
        except XynologError as error:
            self._client.bus.publish(MARK_CREATE_ERROR, ResourceErrorEvent(resource_id=self._resource_id, message=error.message))
            return
        self._pending.set(None)

    @override
    def dispose(self) -> None:
        self._disposed = True
        self._tasks.stop()
        self._pending.end()
        self._delegated.end()

    async def __aenter__(self) -> Self:
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        self.dispose()
        await self._tasks.ended()
