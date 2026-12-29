from xynolog.annotations import QuotedText, annotation_of_span, reconcile
from xynolog.claims import JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, HeldMarkJob, HeldYieldJob, Worker
from xynolog.client import XynologClient
from xynolog.http import AgentToken, HttpTransport, KeyCredential, ServiceToken, private_key_from_pem
from xynolog.identifiers import AnnotationId
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.types import (
    Annotation,
    ClaimRefusal,
    Engine,
    Instrument,
    JobFailure,
    JobProgress,
    MarkJobDone,
    MarkJobFilter,
    MarkJobFilterParams,
)

# What the work is done with: your model, and who provides it.
ENGINE = Engine(provider="ollama", model="gemma3:4b")
INSTRUMENT = [Instrument(name=ENGINE.model, provider=ENGINE.provider)]


async def passages(text: str) -> list[QuotedText]:
    """Your model: the passages of a text it would highlight, each as the words it quoted. This one quotes the first line."""
    return [QuotedText(exact=text.partition("\n")[0])]


async def highlight(client: XynologClient[HttpTransport], job: HeldMarkJob) -> MarkJobDone:
    """Your work: read the resource, have its passages quoted, and commit a highlight of each one the text has."""
    text = await client.browse.resource_content(job.resource_id)
    quoted = await passages(text)
    await job.progress(JobProgress(percentage=50))
    highlights: dict[AnnotationId, Annotation] = {}
    for quote in quoted:
        # What a model quotes is not trusted: it is found in the text, as the text has it, or it is dropped.
        span = reconcile(text, quote)
        if span is not None:
            built = annotation_of_span(text, span, resource_id=job.resource_id, motivation="highlighting")
            # An annotation's id is worked out from what it is, so a passage quoted twice is one annotation.
            highlights[built.id] = built
    await job.commit(job.resource_id, list(highlights.values()), INSTRUMENT)
    return MarkJobDone(found=len(quoted))


async def work(gateway: str, issuer: str, client_id: str, key: str) -> None:
    # The process signs in at its issuer as its account, by its key: the agent its work is attributed to.
    service = ServiceToken(
        KeyCredential(issuer=issuer, client_id=client_id, private_key=private_key_from_pem(key)), timing=TransportTiming()
    )
    # What it takes, the `mark` jobs of one motivation, and the engine it does them with. A program makes each of its workers
    # once, when it starts, and gives it to whatever client it has.
    highlighter = Worker([MarkJobFilter(job_type="mark", params=MarkJobFilterParams(motivation="highlighting"))], ENGINE)
    async with (
        AgentToken(gateway, service=service, timing=TransportTiming()) as agent,
        # Its stream names what claiming and committing read. This worker awaits nothing else, so it names nothing else.
        HttpTransport(
            gateway,
            token=agent.token,
            refresher=agent.refresh,
            channels=(*JOB_CLAIM_CHANNELS, *JOB_COMMIT_CHANNELS),
            timing=TransportTiming(),
        ) as transport,
        XynologClient(transport, transport.content, transport, timing=ClientTiming()) as client,
    ):
        print(f"working as {agent.did}")
        # Leaving this block stops the worker. It lets go of a job it still holds, which waits for somebody again.
        async with client.job.claim(highlighter) as claims:
            # Each job the worker comes to hold, one at a time. The next is claimed once the queue has this one's end.
            async for handed in claims:
                match handed:
                    case ClaimRefusal():
                        # The queue refused, or did not answer. The worker goes on.
                        print(f"refused: {handed.message}")
                    case HeldYieldJob():
                        # No work was done, so there is nothing it was done with.
                        await handed.fail("this worker runs no yield job", JobFailure(failure_class="deterministic"))
                    case HeldMarkJob():
                        # A job whose end was not said by the end of this block is failed.
                        async with handed as job:
                            try:
                                result = await highlight(client, job)
                            except Exception as error:
                                await job.fail(str(error), instrument=INSTRUMENT)
                            else:
                                await job.complete(result, INSTRUMENT)
