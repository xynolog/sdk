//! Conversation: running a model over a conversation. What is recorded of a
//! run before the model is asked, of each tool it calls before that is run,
//! and of a run that ends with no answer. A run that answers is ended by its
//! turn (`yield_.message`). Each write is confirmed: it resolves when the
//! knowledge base says it is recorded, and fails with the failure it
//! answered. What changed then arrives on the `browse` queries.

use crate::channels::{
    ConversationCallTools, ConversationEndRun, ConversationReturnTool, ConversationStartRun,
};
use crate::client::Links;
use crate::errors::XynologError;
use crate::prelude::ConversationNamespace;
use crate::types::{
    CallId, ConversationCallToolsCommand, ConversationEndRunCommand, ConversationId,
    ConversationReturnToolCommand, ConversationStartRunCommand, Instrument, ResourceId, RunEnd,
    RunId, ToolCall, ToolCallOutcome, TurnId,
};

pub struct Conversation {
    links: Links,
}

impl Conversation {
    pub(crate) fn new(links: Links) -> Conversation {
        Conversation { links }
    }
}

impl ConversationNamespace for Conversation {
    /// Record that a run starts, before the model is asked: the turn it
    /// answers, the texts it is given (each one `yield_.given_text` made),
    /// the oldest turn it is shown, and, when it is also shown the tool calls
    /// of the runs before it, the oldest turn it is shown those from.
    async fn start_run(
        &self,
        conversation_id: &ConversationId,
        run_id: &RunId,
        answers_turn_id: &TurnId,
        shown_from_turn_id: &TurnId,
        given_resource_ids: Vec<ResourceId>,
        calls_shown_from_turn_id: Option<&TurnId>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<ConversationStartRun>(&ConversationStartRunCommand {
                conversation_id: conversation_id.clone(),
                run_id: run_id.clone(),
                answers_turn_id: answers_turn_id.clone(),
                given_resource_ids,
                shown_from_turn_id: shown_from_turn_id.clone(),
                calls_shown_from_turn_id: calls_shown_from_turn_id.cloned(),
                _user_id: None,
                instrument,
            })
            .await?;
        Ok(())
    }

    /// Record the tools the model calls, before any of them is run, with what
    /// it said beside them.
    async fn call_tools(
        &self,
        conversation_id: &ConversationId,
        run_id: &RunId,
        calls: Vec<ToolCall>,
        said: Option<&str>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<ConversationCallTools>(&ConversationCallToolsCommand {
                conversation_id: conversation_id.clone(),
                run_id: run_id.clone(),
                said: said.map(str::to_owned),
                calls,
                _user_id: None,
                instrument,
            })
            .await?;
        Ok(())
    }

    /// Record what became of one call, and what the model is told of it, word
    /// for word.
    async fn return_tool(
        &self,
        conversation_id: &ConversationId,
        run_id: &RunId,
        call_id: &CallId,
        outcome: ToolCallOutcome,
        told: &str,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<ConversationReturnTool>(&ConversationReturnToolCommand {
                conversation_id: conversation_id.clone(),
                run_id: run_id.clone(),
                call_id: call_id.clone(),
                outcome,
                told: told.to_owned(),
                _user_id: None,
                instrument,
            })
            .await?;
        Ok(())
    }

    /// Record that a run ended with no answer, and why.
    async fn end_run(
        &self,
        conversation_id: &ConversationId,
        run_id: &RunId,
        outcome: RunEnd,
        reason: Option<&str>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<ConversationEndRun>(&ConversationEndRunCommand {
                conversation_id: conversation_id.clone(),
                run_id: run_id.clone(),
                outcome,
                reason: reason.map(str::to_owned),
                _user_id: None,
                instrument,
            })
            .await?;
        Ok(())
    }
}
