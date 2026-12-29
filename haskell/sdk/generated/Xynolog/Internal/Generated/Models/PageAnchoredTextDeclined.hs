-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PageAnchoredTextDeclined (PageAnchoredTextDeclined (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ExtractionDeclinedReason
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data PageAnchoredTextDeclined = PageAnchoredTextDeclined
  { pageAnchoredTextDeclinedDeclined :: ExtractionDeclinedReason
  }
  deriving (Eq, Show)

instance FromJSON PageAnchoredTextDeclined where parseJSON = checked "PageAnchoredTextDeclined" $ withObject "PageAnchoredTextDeclined" (\fields -> PageAnchoredTextDeclined <$> (fields .: "declined"))

instance ToJSON PageAnchoredTextDeclined where toJSON value = Object (KM.fromList (concat [[("declined", toJSON (pageAnchoredTextDeclinedDeclined value))]]))

instance Held PageAnchoredTextDeclined where heldAs _ = Component "PageAnchoredTextDeclined"
