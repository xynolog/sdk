-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AnchoredTextUpload (AnchoredTextUpload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnchoredTextFields
import Xynolog.Internal.Generated.Models.Binary
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AnchoredTextUpload = AnchoredTextUpload
  { anchoredTextUploadFormat :: AnchoredTextFieldsFormat,
    anchoredTextUploadRel :: AnchoredTextFieldsRel,
    anchoredTextUploadContentChecksum :: Text,
    anchoredTextUploadReplaces :: Maybe Text,
    anchoredTextUploadJobId :: Maybe JobId,
    anchoredTextUploadAttempt :: Maybe Text,
    anchoredTextUploadLanguage :: Maybe Text,
    anchoredTextUploadInstrument :: Maybe Text,
    anchoredTextUploadFile :: Binary
  }
  deriving (Eq, Show)

instance FromJSON AnchoredTextUpload where parseJSON = checked "AnchoredTextUpload" $ withObject "AnchoredTextUpload" (\fields -> AnchoredTextUpload <$> (fields .: "format") <*> (fields .: "rel") <*> (fields .: "contentChecksum") <*> optional fields "replaces" <*> optional fields "jobId" <*> optional fields "attempt" <*> optional fields "language" <*> optional fields "instrument" <*> (fields .: "file"))

instance ToJSON AnchoredTextUpload where toJSON value = Object (KM.fromList (concat [[("format", toJSON (anchoredTextUploadFormat value))], [("rel", toJSON (anchoredTextUploadRel value))], [("contentChecksum", toJSON (anchoredTextUploadContentChecksum value))], optionalPair "replaces" (anchoredTextUploadReplaces value), optionalPair "jobId" (anchoredTextUploadJobId value), optionalPair "attempt" (anchoredTextUploadAttempt value), optionalPair "language" (anchoredTextUploadLanguage value), optionalPair "instrument" (anchoredTextUploadInstrument value), [("file", toJSON (anchoredTextUploadFile value))]]))

instance Held AnchoredTextUpload where heldAs _ = Component "AnchoredTextUpload"
