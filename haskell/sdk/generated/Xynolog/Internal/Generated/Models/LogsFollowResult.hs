-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LogsFollowResult (LogsFollowResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ServiceRole
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data LogsFollowResult = LogsFollowResult
  { logsFollowResultServices :: [ServiceRole]
  }
  deriving (Eq, Show)

instance FromJSON LogsFollowResult where parseJSON = checked "LogsFollowResult" $ withObject "LogsFollowResult" (\fields -> LogsFollowResult <$> (fields .: "services"))

instance ToJSON LogsFollowResult where toJSON value = Object (KM.fromList (concat [[("services", toJSON (logsFollowResultServices value))]]))

instance Held LogsFollowResult where heldAs _ = Component "LogsFollowResult"
