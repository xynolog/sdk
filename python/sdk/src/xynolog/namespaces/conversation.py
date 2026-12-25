"""Conversation: running a model over a conversation.

What is recorded of a run before the model is asked, of each tool it calls
before that is run, and of a run that ends with no answer. A run that answers
is ended by its turn (`yield_.message`). Each write is confirmed: it resolves
when the knowledge base says it is recorded, and fails with the failure it
answered. What changed then arrives on the `browse` queries.
"""

from collections.abc import Sequence
from typing import Final, final

from xynolog._instrument import carried
from xynolog.identifiers import CallId, ConversationId, ResourceId, RunId, TurnId
from xynolog.namespaces.links import Links
from xynolog.operations import CONVERSATION_CALL_TOOLS, CONVERSATION_END_RUN, CONVERSATION_RETURN_TOOL, CONVERSATION_START_RUN
from xynolog.types import (
    ConversationCallToolsCommand,
    ConversationEndRunCommand,
    ConversationReturnToolCommand,
    ConversationStartRunCommand,
    Instrument,
    RunEnd,
    ToolCall,
    ToolCallOutcome,
)

__all__ = ["ConversationNamespace"]


@final
class ConversationNamespace:
    """See the module's documentation."""

    def __init__(self, links: Links) -> None:
        self._links: Final = links

    async def start_run(
        self,
        conversation_id: ConversationId,
        run_id: RunId,
        answers_turn_id: TurnId,
        shown_from_turn_id: TurnId,
        given_resource_ids: Sequence[ResourceId],
        calls_shown_from_turn_id: TurnId | None = None,
        instrument: Sequence[Instrument] | None = None,
    ) -> None:
        """Record that a run starts, before the model is asked.

        `answers_turn_id` is the turn it answers, `shown_from_turn_id` the
        oldest turn it is shown, and `given_resource_ids` the texts it is
        given, each one `yield_.given_text` made. `calls_shown_from_turn_id`
        is the oldest turn it is shown the tool calls from, when it is shown
        those of the runs before it.
        """
        await self._links.request(
            CONVERSATION_START_RUN,
            ConversationStartRunCommand(
                conversation_id=conversation_id,
                run_id=run_id,
                answers_turn_id=answers_turn_id,
                given_resource_ids=list(given_resource_ids),
                shown_from_turn_id=shown_from_turn_id,
                calls_shown_from_turn_id=calls_shown_from_turn_id,
                instrument=carried(instrument),
            ),
        )

    async def call_tools(
        self,
        conversation_id: ConversationId,
        run_id: RunId,
        calls: Sequence[ToolCall],
        said: str | None = None,
        instrument: Sequence[Instrument] | None = None,
    ) -> None:
        """Record the tools the model calls, before any of them is run, with what it said beside them."""
        await self._links.request(
            CONVERSATION_CALL_TOOLS,
            ConversationCallToolsCommand(
                conversation_id=conversation_id, run_id=run_id, said=said, calls=list(calls), instrument=carried(instrument)
            ),
        )

    async def return_tool(
        self,
        conversation_id: ConversationId,
        run_id: RunId,
        call_id: CallId,
        outcome: ToolCallOutcome,
        told: str,
        instrument: Sequence[Instrument] | None = None,
    ) -> None:
        """Record what became of one call, and what the model is told of it, word for word."""
        await self._links.request(
            CONVERSATION_RETURN_TOOL,
            ConversationReturnToolCommand(
                conversation_id=conversation_id,
                run_id=run_id,
                call_id=call_id,
                outcome=outcome,
                told=told,
                instrument=carried(instrument),
            ),
        )

    async def end_run(
        self,
        conversation_id: ConversationId,
        run_id: RunId,
        outcome: RunEnd,
        reason: str | None = None,
        instrument: Sequence[Instrument] | None = None,
    ) -> None:
        """Record that a run ended with no answer, and why."""
        await self._links.request(
            CONVERSATION_END_RUN,
            ConversationEndRunCommand(
                conversation_id=conversation_id, run_id=run_id, outcome=outcome, reason=reason, instrument=carried(instrument)
            ),
        )
