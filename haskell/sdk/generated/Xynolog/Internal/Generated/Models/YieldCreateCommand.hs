-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.YieldCreateCommand (YieldCreateCommand (..), YieldCreateCommandGeneratedFrom (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationId
import Xynolog.Internal.Generated.Models.ContentFormat
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.ResourceOrigin
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data YieldCreateCommand = YieldCreateCommand
  { yieldCreateCommandUserId :: Maybe UserId,
    yieldCreateCommandInstrument :: Maybe [Instrument],
    yieldCreateCommandJobId :: Maybe JobId,
    yieldCreateCommandAttempt :: Maybe JobAttempt,
    yieldCreateCommandName :: Text,
    yieldCreateCommandStorageUri :: Text,
    yieldCreateCommandContentChecksum :: Text,
    yieldCreateCommandByteSize :: Integer,
    yieldCreateCommandFormat :: ContentFormat,
    yieldCreateCommandLanguage :: Maybe Text,
    yieldCreateCommandEntityTypes :: Maybe [Text],
    yieldCreateCommandIsDraft :: Maybe Bool,
    yieldCreateCommandGeneratedFrom :: Maybe YieldCreateCommandGeneratedFrom,
    yieldCreateCommandGenerationPrompt :: Maybe Text,
    yieldCreateCommandOriginatedFrom :: Maybe ResourceOrigin
  }
  deriving (Eq, Show)

instance FromJSON YieldCreateCommand where parseJSON = checked "YieldCreateCommand" $ withObject "YieldCreateCommand" (\fields -> YieldCreateCommand <$> optional fields "_userId" <*> optional fields "instrument" <*> optional fields "jobId" <*> optional fields "attempt" <*> (fields .: "name") <*> (fields .: "storageUri") <*> (fields .: "contentChecksum") <*> (fields .: "byteSize") <*> (fields .: "format") <*> optional fields "language" <*> optional fields "entityTypes" <*> optional fields "isDraft" <*> optional fields "generatedFrom" <*> optional fields "generationPrompt" <*> optional fields "originatedFrom")

instance ToJSON YieldCreateCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (yieldCreateCommandUserId value), optionalPair "instrument" (yieldCreateCommandInstrument value), optionalPair "jobId" (yieldCreateCommandJobId value), optionalPair "attempt" (yieldCreateCommandAttempt value), [("name", toJSON (yieldCreateCommandName value))], [("storageUri", toJSON (yieldCreateCommandStorageUri value))], [("contentChecksum", toJSON (yieldCreateCommandContentChecksum value))], [("byteSize", toJSON (yieldCreateCommandByteSize value))], [("format", toJSON (yieldCreateCommandFormat value))], optionalPair "language" (yieldCreateCommandLanguage value), optionalPair "entityTypes" (yieldCreateCommandEntityTypes value), optionalPair "isDraft" (yieldCreateCommandIsDraft value), optionalPair "generatedFrom" (yieldCreateCommandGeneratedFrom value), optionalPair "generationPrompt" (yieldCreateCommandGenerationPrompt value), optionalPair "originatedFrom" (yieldCreateCommandOriginatedFrom value)]))

instance Held YieldCreateCommand where heldAs _ = Component "YieldCreateCommand"

data YieldCreateCommandGeneratedFrom = YieldCreateCommandGeneratedFrom
  { yieldCreateCommandGeneratedFromResourceId :: Maybe ResourceId,
    yieldCreateCommandGeneratedFromAnnotationId :: Maybe AnnotationId
  }
  deriving (Eq, Show)

instance FromJSON YieldCreateCommandGeneratedFrom where parseJSON = withObject "YieldCreateCommandGeneratedFrom" (\fields -> YieldCreateCommandGeneratedFrom <$> optional fields "resourceId" <*> optional fields "annotationId")

instance ToJSON YieldCreateCommandGeneratedFrom where toJSON value = Object (KM.fromList (concat [optionalPair "resourceId" (yieldCreateCommandGeneratedFromResourceId value), optionalPair "annotationId" (yieldCreateCommandGeneratedFromAnnotationId value)]))
