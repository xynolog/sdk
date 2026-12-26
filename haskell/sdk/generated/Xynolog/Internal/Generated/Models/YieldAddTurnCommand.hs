-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.YieldAddTurnCommand (YieldAddTurnCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.TurnId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data YieldAddTurnCommand = YieldAddTurnCommand
  { yieldAddTurnCommandConversationId :: ConversationId,
    yieldAddTurnCommandTurnId :: TurnId,
    yieldAddTurnCommandPriorTurnId :: Maybe TurnId,
    yieldAddTurnCommandResourceId :: ResourceId,
    yieldAddTurnCommandRunId :: Maybe RunId,
    yieldAddTurnCommandUserId :: Maybe UserId,
    yieldAddTurnCommandInstrument :: Maybe [Instrument]
  }
  deriving (Eq, Show)

instance FromJSON YieldAddTurnCommand where parseJSON = checked "YieldAddTurnCommand" $ withObject "YieldAddTurnCommand" (\fields -> YieldAddTurnCommand <$> (fields .: "conversationId") <*> (fields .: "turnId") <*> optional fields "priorTurnId" <*> (fields .: "resourceId") <*> optional fields "runId" <*> optional fields "_userId" <*> optional fields "instrument")

instance ToJSON YieldAddTurnCommand where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (yieldAddTurnCommandConversationId value))], [("turnId", toJSON (yieldAddTurnCommandTurnId value))], optionalPair "priorTurnId" (yieldAddTurnCommandPriorTurnId value), [("resourceId", toJSON (yieldAddTurnCommandResourceId value))], optionalPair "runId" (yieldAddTurnCommandRunId value), optionalPair "_userId" (yieldAddTurnCommandUserId value), optionalPair "instrument" (yieldAddTurnCommandInstrument value)]))

instance Held YieldAddTurnCommand where heldAs _ = Component "YieldAddTurnCommand"
