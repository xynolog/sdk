-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PutRepresentationRequest (PutRepresentationRequest (..)) where

import Data.Text (Text)
import Xynolog.Internal.Generated.Models.AddedRepresentationRole
import Xynolog.Internal.Generated.Models.ByteSource
import Xynolog.Internal.Generated.Models.Instrument

data PutRepresentationRequest = PutRepresentationRequest
  { putRepresentationRequestFile :: ByteSource,
    putRepresentationRequestFormat :: Text,
    putRepresentationRequestRel :: AddedRepresentationRole,
    putRepresentationRequestStorageUri :: Text,
    putRepresentationRequestLanguage :: Maybe Text,
    putRepresentationRequestInstrument :: Maybe [Instrument]
  }
