from contextlib import aclosing

from xynolog.http import HttpTransport
from xynolog.identifiers import ResourceId
from xynolog.transport import byte_source_of
from xynolog.types import PutBinaryRequest, UploadProgressFinished, UploadProgressProgress, UploadProgressStarted


async def store(transport: HttpTransport, page: bytes) -> ResourceId:
    upload = transport.content.put_binary(
        PutBinaryRequest(
            name="A page", file=byte_source_of(page), format="text/markdown", storage_uri="file://pages/a.md", entity_types=["Note"]
        )
    )
    async for progress in upload:
        match progress:
            case UploadProgressStarted(total_bytes=total):
                print("sending", total)
            case UploadProgressProgress(bytes_uploaded=sent, total_bytes=total):
                print(sent, "of", total)
            case UploadProgressFinished(resource_id=made):
                print("made", made)
    created = await upload

    stored = await transport.content.get_binary(created.resource_id)
    assert (stored.data, stored.content_type) == (page, "text/markdown")
    streamed = await transport.content.get_binary_stream(created.resource_id)
    async with aclosing(streamed.stream) as pieces:  # however the read ends, the stream is closed
        async for piece in pieces:
            print(len(piece))

    me = await transport.get_current_user()
    print(me.did, (await transport.health_check()).status)
    return created.resource_id
