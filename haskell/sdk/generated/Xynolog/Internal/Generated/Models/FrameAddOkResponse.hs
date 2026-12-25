-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.FrameAddOkResponse (FrameAddOkResponse (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data FrameAddOkResponse = FrameAddOkResponse
  { frameAddOkResponseChanged :: Bool
  }
  deriving (Eq, Show)

instance FromJSON FrameAddOkResponse where parseJSON = checked "FrameAddOkResponse" $ withObject "FrameAddOkResponse" (\fields -> FrameAddOkResponse <$> (fields .: "changed"))

instance ToJSON FrameAddOkResponse where toJSON value = Object (KM.fromList (concat [[("changed", toJSON (frameAddOkResponseChanged value))]]))

instance Held FrameAddOkResponse where heldAs _ = Component "FrameAddOkResponse"
