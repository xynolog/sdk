-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PutAnchoredTextRequest (PutAnchoredTextRequest (..)) where

import Data.Text (Text)
import Xynolog.Internal.Generated.Models.ByteSource
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId

data PutAnchoredTextRequest = PutAnchoredTextRequest
  { putAnchoredTextRequestFile :: ByteSource,
    putAnchoredTextRequestInstrument :: Maybe [Instrument],
    putAnchoredTextRequestJobId :: Maybe JobId,
    putAnchoredTextRequestAttempt :: Maybe JobAttempt,
    putAnchoredTextRequestContentChecksum :: Text,
    putAnchoredTextRequestReplaces :: Maybe Text,
    putAnchoredTextRequestLanguage :: Maybe Text
  }
