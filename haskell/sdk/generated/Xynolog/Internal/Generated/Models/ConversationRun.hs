-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationRun (ConversationRun (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Agent
import Xynolog.Internal.Generated.Models.ConversationRunState
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.ResourceAtChecksum
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.TurnId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConversationRun = ConversationRun
  { conversationRunRunId :: RunId,
    conversationRunAnswersTurnId :: TurnId,
    conversationRunGiven :: [ResourceAtChecksum],
    conversationRunShownFromTurnId :: TurnId,
    conversationRunCallsShownFromTurnId :: Maybe TurnId,
    conversationRunBy :: Agent,
    conversationRunInstrument :: Maybe [Instrument],
    conversationRunStarted :: Text,
    conversationRunState :: ConversationRunState,
    conversationRunEnded :: Maybe Text,
    conversationRunReason :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON ConversationRun where parseJSON = checked "ConversationRun" $ withObject "ConversationRun" (\fields -> ConversationRun <$> (fields .: "runId") <*> (fields .: "answersTurnId") <*> (fields .: "given") <*> (fields .: "shownFromTurnId") <*> optional fields "callsShownFromTurnId" <*> (fields .: "by") <*> optional fields "instrument" <*> (fields .: "started") <*> (fields .: "state") <*> optional fields "ended" <*> optional fields "reason")

instance ToJSON ConversationRun where toJSON value = Object (KM.fromList (concat [[("runId", toJSON (conversationRunRunId value))], [("answersTurnId", toJSON (conversationRunAnswersTurnId value))], [("given", toJSON (conversationRunGiven value))], [("shownFromTurnId", toJSON (conversationRunShownFromTurnId value))], optionalPair "callsShownFromTurnId" (conversationRunCallsShownFromTurnId value), [("by", toJSON (conversationRunBy value))], optionalPair "instrument" (conversationRunInstrument value), [("started", toJSON (conversationRunStarted value))], [("state", toJSON (conversationRunState value))], optionalPair "ended" (conversationRunEnded value), optionalPair "reason" (conversationRunReason value)]))

instance Held ConversationRun where heldAs _ = Component "ConversationRun"
