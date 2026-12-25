from xynolog.client import XynologClient
from xynolog.identifiers import ConversationId, RunId, TurnId
from xynolog.transport import Transport, byte_source_of
from xynolog.types import Instrument, PutGivenTextRequest, PutMessageRequest


async def ask(client: XynologClient[Transport], conversation: ConversationId, question: bytes) -> TurnId:
    # A conversation begins with its first turn.
    asked = TurnId("t-1")
    await client.yield_.message(
        conversation, asked, PutMessageRequest(name="Where does it begin?", file=byte_source_of(question), format="text/markdown")
    )
    return asked


async def answer(client: XynologClient[Transport], conversation: ConversationId, asked: TurnId, reply: bytes) -> None:
    # What a model is given is recorded before the model is asked.
    given = await client.yield_.given_text(PutGivenTextRequest(made_as="instructions", file=byte_source_of(b"Answer in one sentence.")))
    run, model = RunId("run-1"), [Instrument(name="gemma3:27b", provider="ollama")]
    await client.conversation.start_run(conversation, run, asked, asked, [given.resource_id], instrument=model)

    # Its answer is a turn after the question, and ends the run.
    await client.yield_.message(
        conversation,
        TurnId("t-2"),
        PutMessageRequest(
            name="In the hills",
            file=byte_source_of(reply),
            format="text/markdown",
            prior_turn_id=asked,
            run_id=run,
            instrument=model,
        ),
    )
