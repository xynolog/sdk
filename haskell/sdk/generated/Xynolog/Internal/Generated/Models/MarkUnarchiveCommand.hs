-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MarkUnarchiveCommand (MarkUnarchiveCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MarkUnarchiveCommand = MarkUnarchiveCommand
  { markUnarchiveCommandUserId :: Maybe UserId,
    markUnarchiveCommandInstrument :: Maybe [Instrument],
    markUnarchiveCommandResourceId :: ResourceId
  }
  deriving (Eq, Show)

instance FromJSON MarkUnarchiveCommand where parseJSON = checked "MarkUnarchiveCommand" $ withObject "MarkUnarchiveCommand" (\fields -> MarkUnarchiveCommand <$> optional fields "_userId" <*> optional fields "instrument" <*> (fields .: "resourceId"))

instance ToJSON MarkUnarchiveCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (markUnarchiveCommandUserId value), optionalPair "instrument" (markUnarchiveCommandInstrument value), [("resourceId", toJSON (markUnarchiveCommandResourceId value))]]))

instance Held MarkUnarchiveCommand where heldAs _ = Component "MarkUnarchiveCommand"
