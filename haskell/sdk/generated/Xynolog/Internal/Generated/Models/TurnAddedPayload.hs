-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.TurnAddedPayload (TurnAddedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.ResourceAtChecksum
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.TurnId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data TurnAddedPayload = TurnAddedPayload
  { turnAddedPayloadConversationId :: ConversationId,
    turnAddedPayloadTurnId :: TurnId,
    turnAddedPayloadPriorTurnId :: Maybe TurnId,
    turnAddedPayloadMessage :: ResourceAtChecksum,
    turnAddedPayloadRunId :: Maybe RunId
  }
  deriving (Eq, Show)

instance FromJSON TurnAddedPayload where parseJSON = checked "TurnAddedPayload" $ withObject "TurnAddedPayload" (\fields -> TurnAddedPayload <$> (fields .: "conversationId") <*> (fields .: "turnId") <*> optional fields "priorTurnId" <*> (fields .: "message") <*> optional fields "runId")

instance ToJSON TurnAddedPayload where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (turnAddedPayloadConversationId value))], [("turnId", toJSON (turnAddedPayloadTurnId value))], optionalPair "priorTurnId" (turnAddedPayloadPriorTurnId value), [("message", toJSON (turnAddedPayloadMessage value))], optionalPair "runId" (turnAddedPayloadRunId value)]))

instance Held TurnAddedPayload where heldAs _ = Component "TurnAddedPayload"
