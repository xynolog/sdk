-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PutBinaryRequest (PutBinaryRequest (..)) where

import Data.Text (Text)
import Xynolog.Internal.Generated.Models.AnnotationId
import Xynolog.Internal.Generated.Models.ByteSource
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.PutRepresentationRequest
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.ResourceOrigin

data PutBinaryRequest = PutBinaryRequest
  { putBinaryRequestName :: Text,
    putBinaryRequestFile :: ByteSource,
    putBinaryRequestFormat :: Text,
    putBinaryRequestStorageUri :: Text,
    putBinaryRequestLanguage :: Maybe Text,
    putBinaryRequestRepresentations :: Maybe [PutRepresentationRequest],
    putBinaryRequestEntityTypes :: Maybe [Text],
    putBinaryRequestSourceAnnotationId :: Maybe AnnotationId,
    putBinaryRequestSourceResourceId :: Maybe ResourceId,
    putBinaryRequestGenerationPrompt :: Maybe Text,
    putBinaryRequestOriginatedFrom :: Maybe ResourceOrigin,
    putBinaryRequestInstrument :: Maybe [Instrument],
    putBinaryRequestJobId :: Maybe JobId,
    putBinaryRequestAttempt :: Maybe JobAttempt,
    putBinaryRequestIsDraft :: Maybe Bool,
    putBinaryRequestCloneToken :: Maybe Text,
    putBinaryRequestArchiveOriginal :: Maybe Bool
  }
