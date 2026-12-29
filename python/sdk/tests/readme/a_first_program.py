from xynolog.client import XynologClient
from xynolog.identifiers import ResourceId
from xynolog.transport import Transport, byte_source_of
from xynolog.types import GenerationJobParams, LinkingJobParams, PutBinaryRequest, ResourceMade


async def summarize(client: XynologClient[Transport], paper: bytes) -> ResourceId | None:
    # Ingest: the paper's bytes become a resource.
    created = await client.yield_.resource(
        PutBinaryRequest(
            name="Attention Is All You Need",
            file=byte_source_of(paper),
            format="application/pdf",
            storage_uri="file://papers/attention-is-all-you-need.pdf",
        )
    )
    paper_id = created.resource_id

    # Annotate: a model reads it and marks each mention of a concept.
    await client.mark.delegate(paper_id, LinkingJobParams(motivation="linking", entity_types=["Concept"]))

    # Gather: the paper, its annotations, and what the knowledge base holds around it.
    context = await client.gather.resource(paper_id)

    # Generate: a new resource, grounded in that context and linked to its source.
    done = await client.yield_.delegate(
        GenerationJobParams(
            yields="resource",
            title="Attention Is All You Need: a summary",
            storage_uri="file://generated/attention-summary.md",
            context=context,
            task="summary",
        )
    )
    # The job says what was made for it, by the record: here, a resource. A job that was declined made nothing.
    return done.made.resource_id if isinstance(done.made, ResourceMade) else None
