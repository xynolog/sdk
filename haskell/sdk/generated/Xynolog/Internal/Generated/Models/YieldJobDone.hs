-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.YieldJobDone (YieldJobDone (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data YieldJobDone = YieldJobDone
  { yieldJobDoneTruncated :: Bool,
    yieldJobDoneCitations :: Integer,
    yieldJobDoneCitationsDropped :: Integer
  }
  deriving (Eq, Show)

instance FromJSON YieldJobDone where parseJSON = checked "YieldJobDone" $ withObject "YieldJobDone" (\fields -> YieldJobDone <$> (fields .: "truncated") <*> (fields .: "citations") <*> (fields .: "citationsDropped"))

instance ToJSON YieldJobDone where toJSON value = Object (KM.fromList (concat [[("truncated", toJSON (yieldJobDoneTruncated value))], [("citations", toJSON (yieldJobDoneCitations value))], [("citationsDropped", toJSON (yieldJobDoneCitationsDropped value))]]))

instance Held YieldJobDone where heldAs _ = Component "YieldJobDone"
