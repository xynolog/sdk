-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.FrameAddEntityTypeCommand (FrameAddEntityTypeCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data FrameAddEntityTypeCommand = FrameAddEntityTypeCommand
  { frameAddEntityTypeCommandTag :: Text,
    frameAddEntityTypeCommandUserId :: Maybe UserId,
    frameAddEntityTypeCommandInstrument :: Maybe [Instrument]
  }
  deriving (Eq, Show)

instance FromJSON FrameAddEntityTypeCommand where parseJSON = checked "FrameAddEntityTypeCommand" $ withObject "FrameAddEntityTypeCommand" (\fields -> FrameAddEntityTypeCommand <$> (fields .: "tag") <*> optional fields "_userId" <*> optional fields "instrument")

instance ToJSON FrameAddEntityTypeCommand where toJSON value = Object (KM.fromList (concat [[("tag", toJSON (frameAddEntityTypeCommandTag value))], optionalPair "_userId" (frameAddEntityTypeCommandUserId value), optionalPair "instrument" (frameAddEntityTypeCommandInstrument value)]))

instance Held FrameAddEntityTypeCommand where heldAs _ = Component "FrameAddEntityTypeCommand"
