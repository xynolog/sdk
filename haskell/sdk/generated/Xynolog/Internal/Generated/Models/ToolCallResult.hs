-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ToolCallResult (ToolCallResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Agent
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.ToolCallOutcome
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ToolCallResult = ToolCallResult
  { toolCallResultOutcome :: ToolCallOutcome,
    toolCallResultTold :: Text,
    toolCallResultBy :: Agent,
    toolCallResultInstrument :: Maybe [Instrument],
    toolCallResultReturned :: Text
  }
  deriving (Eq, Show)

instance FromJSON ToolCallResult where parseJSON = checked "ToolCallResult" $ withObject "ToolCallResult" (\fields -> ToolCallResult <$> (fields .: "outcome") <*> (fields .: "told") <*> (fields .: "by") <*> optional fields "instrument" <*> (fields .: "returned"))

instance ToJSON ToolCallResult where toJSON value = Object (KM.fromList (concat [[("outcome", toJSON (toolCallResultOutcome value))], [("told", toJSON (toolCallResultTold value))], [("by", toJSON (toolCallResultBy value))], optionalPair "instrument" (toolCallResultInstrument value), [("returned", toJSON (toolCallResultReturned value))]]))

instance Held ToolCallResult where heldAs _ = Component "ToolCallResult"
