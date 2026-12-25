module Xynolog.Internal.Conversation (ConversationNamespace, newConversation, startRun, callTools, returnTool, endRun) where

import Control.Monad (void)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Internal.Generated.Namespaces (ConversationNamespaceCallTools, ConversationNamespaceEndRun, ConversationNamespaceReturnTool, ConversationNamespaceStartRun)
import Xynolog.Types

newtype ConversationNamespace = ConversationNamespace Bus.Bus

newConversation :: Bus.Bus -> ConversationNamespace
newConversation = ConversationNamespace

-- | Record that a run starts, before the model is asked: the turn it answers,
-- the oldest turn it is shown, the texts it is given, each one
-- 'Xynolog.Yield.givenText' made, and the oldest turn it is shown the tool
-- calls from, when it is shown those of the runs before it.
startRun :: ConversationNamespace -> ConversationNamespaceStartRun
startRun (ConversationNamespace wire) conversation run answers shownFrom given callsShownFrom instrument =
  void (Bus.request wire ConversationStartRunOperation (ConversationStartRunCommand {conversationStartRunCommandUserId = Nothing, conversationStartRunCommandInstrument = instrument, conversationStartRunCommandAnswersTurnId = answers, conversationStartRunCommandCallsShownFromTurnId = callsShownFrom, conversationStartRunCommandConversationId = conversation, conversationStartRunCommandGivenResourceIds = given, conversationStartRunCommandRunId = run, conversationStartRunCommandShownFromTurnId = shownFrom}) Nothing)

-- | Record the tools the model calls, before any of them is run, with what it
-- said beside them.
callTools :: ConversationNamespace -> ConversationNamespaceCallTools
callTools (ConversationNamespace wire) conversation run calls said instrument =
  void (Bus.request wire ConversationCallToolsOperation (ConversationCallToolsCommand {conversationCallToolsCommandUserId = Nothing, conversationCallToolsCommandInstrument = instrument, conversationCallToolsCommandCalls = calls, conversationCallToolsCommandConversationId = conversation, conversationCallToolsCommandRunId = run, conversationCallToolsCommandSaid = said}) Nothing)

-- | Record what became of one call, and what the model is told of it, word for
-- word.
returnTool :: ConversationNamespace -> ConversationNamespaceReturnTool
returnTool (ConversationNamespace wire) conversation run call outcome told instrument =
  void (Bus.request wire ConversationReturnToolOperation (ConversationReturnToolCommand {conversationReturnToolCommandUserId = Nothing, conversationReturnToolCommandInstrument = instrument, conversationReturnToolCommandCallId = call, conversationReturnToolCommandConversationId = conversation, conversationReturnToolCommandOutcome = outcome, conversationReturnToolCommandRunId = run, conversationReturnToolCommandTold = told}) Nothing)

-- | Record that a run ended with no answer, and why.
endRun :: ConversationNamespace -> ConversationNamespaceEndRun
endRun (ConversationNamespace wire) conversation run outcome reason instrument =
  void (Bus.request wire ConversationEndRunOperation (ConversationEndRunCommand {conversationEndRunCommandUserId = Nothing, conversationEndRunCommandInstrument = instrument, conversationEndRunCommandConversationId = conversation, conversationEndRunCommandOutcome = outcome, conversationEndRunCommandReason = reason, conversationEndRunCommandRunId = run}) Nothing)
