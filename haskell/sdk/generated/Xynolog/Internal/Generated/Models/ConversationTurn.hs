-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationTurn (ConversationTurn (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Agent
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.ResourceAtChecksum
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.TurnId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConversationTurn = ConversationTurn
  { conversationTurnTurnId :: TurnId,
    conversationTurnPriorTurnId :: Maybe TurnId,
    conversationTurnMessage :: ResourceAtChecksum,
    conversationTurnRunId :: Maybe RunId,
    conversationTurnBy :: Agent,
    conversationTurnInstrument :: Maybe [Instrument],
    conversationTurnAdded :: Text
  }
  deriving (Eq, Show)

instance FromJSON ConversationTurn where parseJSON = checked "ConversationTurn" $ withObject "ConversationTurn" (\fields -> ConversationTurn <$> (fields .: "turnId") <*> optional fields "priorTurnId" <*> (fields .: "message") <*> optional fields "runId" <*> (fields .: "by") <*> optional fields "instrument" <*> (fields .: "added"))

instance ToJSON ConversationTurn where toJSON value = Object (KM.fromList (concat [[("turnId", toJSON (conversationTurnTurnId value))], optionalPair "priorTurnId" (conversationTurnPriorTurnId value), [("message", toJSON (conversationTurnMessage value))], optionalPair "runId" (conversationTurnRunId value), [("by", toJSON (conversationTurnBy value))], optionalPair "instrument" (conversationTurnInstrument value), [("added", toJSON (conversationTurnAdded value))]]))

instance Held ConversationTurn where heldAs _ = Component "ConversationTurn"
