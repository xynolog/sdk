-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.SmelterMessages (SmelterMessages (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.LibrarianMessages

data SmelterMessages = SmelterMessages
  { smelterMessagesComment :: Text,
    smelterMessagesLogged :: [SmelterMessagesLoggedItem]
  }
  deriving (Eq, Show)

instance FromJSON SmelterMessages where parseJSON = withObject "SmelterMessages" (\fields -> SmelterMessages <$> (fields .: "$comment") <*> (fields .: "logged"))

instance ToJSON SmelterMessages where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (smelterMessagesComment value))], [("logged", toJSON (smelterMessagesLogged value))]]))
