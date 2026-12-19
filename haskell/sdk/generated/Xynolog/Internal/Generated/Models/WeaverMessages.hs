-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WeaverMessages (WeaverMessages (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.LibrarianMessages
import Xynolog.Internal.Generated.Models.ServiceTelemetryMessages

data WeaverMessages = WeaverMessages
  { weaverMessagesComment :: Text,
    weaverMessagesBoot :: [WorkerMessagesBootItem],
    weaverMessagesLogged :: [SmelterMessagesLoggedItem]
  }
  deriving (Eq, Show)

instance FromJSON WeaverMessages where parseJSON = withObject "WeaverMessages" (\fields -> WeaverMessages <$> (fields .: "$comment") <*> (fields .: "boot") <*> (fields .: "logged"))

instance ToJSON WeaverMessages where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (weaverMessagesComment value))], [("boot", toJSON (weaverMessagesBoot value))], [("logged", toJSON (weaverMessagesLogged value))]]))
