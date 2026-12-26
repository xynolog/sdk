-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationStartRunCommand (ConversationStartRunCommand (..)) where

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

data ConversationStartRunCommand = ConversationStartRunCommand
  { conversationStartRunCommandConversationId :: ConversationId,
    conversationStartRunCommandRunId :: RunId,
    conversationStartRunCommandAnswersTurnId :: TurnId,
    conversationStartRunCommandGivenResourceIds :: [ResourceId],
    conversationStartRunCommandShownFromTurnId :: TurnId,
    conversationStartRunCommandCallsShownFromTurnId :: Maybe TurnId,
    conversationStartRunCommandUserId :: Maybe UserId,
    conversationStartRunCommandInstrument :: Maybe [Instrument]
  }
  deriving (Eq, Show)

instance FromJSON ConversationStartRunCommand where parseJSON = checked "ConversationStartRunCommand" $ withObject "ConversationStartRunCommand" (\fields -> ConversationStartRunCommand <$> (fields .: "conversationId") <*> (fields .: "runId") <*> (fields .: "answersTurnId") <*> (fields .: "givenResourceIds") <*> (fields .: "shownFromTurnId") <*> optional fields "callsShownFromTurnId" <*> optional fields "_userId" <*> optional fields "instrument")

instance ToJSON ConversationStartRunCommand where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (conversationStartRunCommandConversationId value))], [("runId", toJSON (conversationStartRunCommandRunId value))], [("answersTurnId", toJSON (conversationStartRunCommandAnswersTurnId value))], [("givenResourceIds", toJSON (conversationStartRunCommandGivenResourceIds value))], [("shownFromTurnId", toJSON (conversationStartRunCommandShownFromTurnId value))], optionalPair "callsShownFromTurnId" (conversationStartRunCommandCallsShownFromTurnId value), optionalPair "_userId" (conversationStartRunCommandUserId value), optionalPair "instrument" (conversationStartRunCommandInstrument value)]))

instance Held ConversationStartRunCommand where heldAs _ = Component "ConversationStartRunCommand"
