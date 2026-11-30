from xynolog.annotations import QuotedText, annotation_of_span, reconcile
from xynolog.channels import PRINCIPAL_PROFILE
from xynolog.claims import JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, HeldMarkJob, HeldYieldJob
from xynolog.client import XynologClient
from xynolog.http import AgentToken, HttpTransport, KeyCredential, ServiceToken, private_key_from_pem
from xynolog.identifiers import AnnotationId
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.types import (
    Agent,
    AgentSoftware,
    Annotation,
    ClaimOptions,
    ClaimRefusal,
    JobFailure,
    JobProgress,
    MarkJobDone,
    MarkJobFilter,
    MarkJobFilterParams,
    PrincipalProfileCommand,
)

PROVIDER, MODEL = "ollama", "gemma3:4b"


async def passages(text: str) -> list[QuotedText]:
    """Your model: the passages of a text it would highlight, each as the words it quoted. This one quotes the first line."""
    return [QuotedText(exact=text.partition("\n")[0])]


async def highlight(client: XynologClient[HttpTransport], job: HeldMarkJob, generator: Agent) -> MarkJobDone:
    """Your work: read the resource, have its passages quoted, and commit a highlight of each one the text has."""
    text = await client.browse.resource_content(job.resource_id)
    quoted = await passages(text)
    await job.progress(JobProgress(percentage=50))
    highlights: dict[AnnotationId, Annotation] = {}
    for quote in quoted:
        # What a model quotes is not trusted: it is found in the text, as the text has it, or it is dropped.
        span = reconcile(text, quote)
        if span is not None:
            built = annotation_of_span(text, span, resource_id=job.resource_id, motivation="highlighting", generator=generator)
            # An annotation's id is worked out from what it is, so a passage quoted twice is one annotation.
            highlights[built.id] = built
    await job.commit(job.resource_id, list(highlights.values()))
    return MarkJobDone(found=len(quoted), persisted=len(highlights))


async def work(gateway: str, issuer: str, client_id: str, key: str) -> None:
    # The process signs in at its issuer as its account, by its key: the agent its work is attributed to.
    service = ServiceToken(
        KeyCredential(issuer=issuer, client_id=client_id, private_key=private_key_from_pem(key)), timing=TransportTiming()
    )
    options = ClaimOptions(accepts=[MarkJobFilter(job_type="mark", params=MarkJobFilterParams(motivation="highlighting"))])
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
        # It says what it is called, as itself: here, its client id. Readers name it by the last name it said, as they name a person.
        await client.wire.emit(PRINCIPAL_PROFILE, PrincipalProfileCommand(name=client_id))
        # What made the annotations it commits: the agent, as the gateway names it, and the engine it ran. It carries no name.
        generator = AgentSoftware(type="Software", id=agent.did, provider=PROVIDER, model=MODEL)
        # Leaving this block stops the worker: a job it still holds is failed first, and the queue retries it.
        async with client.job.claim(options) as claims:
            # Each job the worker comes to hold, one at a time. The next is claimed when this one settles.
            async for handed in claims:
                match handed:
                    case ClaimRefusal(code="bus.unauthorized"):
                        # This credential can never claim. Stop, so that whoever runs the worker sees it.
                        raise PermissionError(handed.message)
                    case ClaimRefusal():
                        print(f"claim refused: {handed.message}")
                    case HeldYieldJob():
                        await handed.fail("this worker runs no yield job", JobFailure(failure_class="deterministic"))
                    case HeldMarkJob():
                        # A job left unsettled at the end of this block is failed.
                        async with handed as job:
                            await job.start()
                            try:
                                result = await highlight(client, job, generator)
                            except Exception as error:
                                await job.fail(str(error))
                            else:
                                await job.complete(result)
