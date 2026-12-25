-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.FrameAddOk (FrameAddOk (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.FrameAddOkResponse
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data FrameAddOk = FrameAddOk
  { frameAddOkResponse :: FrameAddOkResponse
  }
  deriving (Eq, Show)

instance FromJSON FrameAddOk where parseJSON = checked "FrameAddOk" $ withObject "FrameAddOk" (\fields -> FrameAddOk <$> (fields .: "response"))

instance ToJSON FrameAddOk where toJSON value = Object (KM.fromList (concat [[("response", toJSON (frameAddOkResponse value))]]))

instance Held FrameAddOk where heldAs _ = Component "FrameAddOk"
