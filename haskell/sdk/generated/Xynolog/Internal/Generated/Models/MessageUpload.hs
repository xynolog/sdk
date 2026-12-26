-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MessageUpload (MessageUpload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Binary
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.TurnId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MessageUpload = MessageUpload
  { messageUploadName :: Text,
    messageUploadFile :: Binary,
    messageUploadFormat :: Text,
    messageUploadPriorTurnId :: Maybe TurnId,
    messageUploadRunId :: Maybe RunId,
    messageUploadInstrument :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON MessageUpload where parseJSON = checked "MessageUpload" $ withObject "MessageUpload" (\fields -> MessageUpload <$> (fields .: "name") <*> (fields .: "file") <*> (fields .: "format") <*> optional fields "priorTurnId" <*> optional fields "runId" <*> optional fields "instrument")

instance ToJSON MessageUpload where toJSON value = Object (KM.fromList (concat [[("name", toJSON (messageUploadName value))], [("file", toJSON (messageUploadFile value))], [("format", toJSON (messageUploadFormat value))], optionalPair "priorTurnId" (messageUploadPriorTurnId value), optionalPair "runId" (messageUploadRunId value), optionalPair "instrument" (messageUploadInstrument value)]))

instance Held MessageUpload where heldAs _ = Component "MessageUpload"
