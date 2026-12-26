-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RunStartedPayload (RunStartedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.ResourceAtChecksum
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.TurnId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RunStartedPayload = RunStartedPayload
  { runStartedPayloadConversationId :: ConversationId,
    runStartedPayloadRunId :: RunId,
    runStartedPayloadAnswersTurnId :: TurnId,
    runStartedPayloadGiven :: [ResourceAtChecksum],
    runStartedPayloadShownFromTurnId :: TurnId,
    runStartedPayloadCallsShownFromTurnId :: Maybe TurnId
  }
  deriving (Eq, Show)

instance FromJSON RunStartedPayload where parseJSON = checked "RunStartedPayload" $ withObject "RunStartedPayload" (\fields -> RunStartedPayload <$> (fields .: "conversationId") <*> (fields .: "runId") <*> (fields .: "answersTurnId") <*> (fields .: "given") <*> (fields .: "shownFromTurnId") <*> optional fields "callsShownFromTurnId")

instance ToJSON RunStartedPayload where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (runStartedPayloadConversationId value))], [("runId", toJSON (runStartedPayloadRunId value))], [("answersTurnId", toJSON (runStartedPayloadAnswersTurnId value))], [("given", toJSON (runStartedPayloadGiven value))], [("shownFromTurnId", toJSON (runStartedPayloadShownFromTurnId value))], optionalPair "callsShownFromTurnId" (runStartedPayloadCallsShownFromTurnId value)]))

instance Held RunStartedPayload where heldAs _ = Component "RunStartedPayload"
