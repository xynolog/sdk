-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RunEndedPayload (RunEndedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.RunEnd
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RunEndedPayload = RunEndedPayload
  { runEndedPayloadConversationId :: ConversationId,
    runEndedPayloadRunId :: RunId,
    runEndedPayloadOutcome :: RunEnd,
    runEndedPayloadReason :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON RunEndedPayload where parseJSON = checked "RunEndedPayload" $ withObject "RunEndedPayload" (\fields -> RunEndedPayload <$> (fields .: "conversationId") <*> (fields .: "runId") <*> (fields .: "outcome") <*> optional fields "reason")

instance ToJSON RunEndedPayload where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (runEndedPayloadConversationId value))], [("runId", toJSON (runEndedPayloadRunId value))], [("outcome", toJSON (runEndedPayloadOutcome value))], optionalPair "reason" (runEndedPayloadReason value)]))

instance Held RunEndedPayload where heldAs _ = Component "RunEndedPayload"
