-- | Running a model over a conversation: what is recorded of the run before the
-- model is asked, of each tool it calls before that is run, and of a run that
-- ends with no answer. A run that answers is ended by its turn, which
-- 'Xynolog.Yield.message' adds.
module Xynolog.Conversation (ConversationNamespace, ConversationNamespaceStartRun, ConversationNamespaceCallTools, ConversationNamespaceReturnTool, ConversationNamespaceEndRun, newConversation, startRun, callTools, returnTool, endRun) where

import Xynolog.Internal.Conversation
import Xynolog.Internal.Generated.Namespaces (ConversationNamespaceCallTools, ConversationNamespaceEndRun, ConversationNamespaceReturnTool, ConversationNamespaceStartRun)
