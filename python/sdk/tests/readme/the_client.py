from xynolog.channels import BRIDGED_CHANNELS
from xynolog.client import XynologClient
from xynolog.http import HttpTransport
from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.transport import Transport
from xynolog.types import HighlightingJobParams, JobCancelled, JobComplete, JobFailed, JobPending, JobProgress, JobRunning
from xynolog.watched import Variable


async def annotate(client: XynologClient[Transport], resource: ResourceId, annotation: AnnotationId) -> None:
    described = await client.browse.resource(resource).fresh()  # a query, read once
    text = await client.browse.resource_content(resource)  # asked once, answered once
    print(described.name, len(text))

    async for job in client.mark.delegate(resource, HighlightingJobParams(motivation="highlighting")):  # a job, followed
        match job:
            case JobPending():
                print("waiting:", job.metadata.id)  # what client.job.cancel names
            case JobRunning(progress=JobProgress(percentage=percentage)):
                print("under way:", percentage)
            case JobRunning():
                print("taken by", job.holder)  # who has said nothing of it yet
            case JobComplete():
                print("made:", job.made)  # what the record has of it
            case JobFailed() | JobCancelled():
                print("ended:", job.status)  # and then a JobError is raised

    reached = await client.beckon.attention(resource, annotation)  # a drive: how many the gateway reached
    client.browse.click(annotation)  # a signal: this viewer's own, never sent
    print(reached)


async def over_http(origin: str, token: str, resource: ResourceId, annotation: AnnotationId) -> None:
    async with (
        HttpTransport(origin, token=Variable[str | None](token), channels=BRIDGED_CHANNELS, timing=TransportTiming()) as transport,
        XynologClient(transport, transport.content, transport, timing=ClientTiming()) as client,
    ):
        await annotate(client, resource, annotation)
