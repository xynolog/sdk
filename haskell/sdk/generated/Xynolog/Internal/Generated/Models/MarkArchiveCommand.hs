-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MarkArchiveCommand (MarkArchiveCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MarkArchiveCommand = MarkArchiveCommand
  { markArchiveCommandUserId :: Maybe UserId,
    markArchiveCommandInstrument :: Maybe [Instrument],
    markArchiveCommandResourceId :: ResourceId
  }
  deriving (Eq, Show)

instance FromJSON MarkArchiveCommand where parseJSON = checked "MarkArchiveCommand" $ withObject "MarkArchiveCommand" (\fields -> MarkArchiveCommand <$> optional fields "_userId" <*> optional fields "instrument" <*> (fields .: "resourceId"))

instance ToJSON MarkArchiveCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (markArchiveCommandUserId value), optionalPair "instrument" (markArchiveCommandInstrument value), [("resourceId", toJSON (markArchiveCommandResourceId value))]]))

instance Held MarkArchiveCommand where heldAs _ = Component "MarkArchiveCommand"
