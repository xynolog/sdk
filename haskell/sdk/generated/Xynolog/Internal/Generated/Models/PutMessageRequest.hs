-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PutMessageRequest (PutMessageRequest (..)) where

import Data.Text (Text)
import Xynolog.Internal.Generated.Models.ByteSource
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.TurnId

data PutMessageRequest = PutMessageRequest
  { putMessageRequestName :: Text,
    putMessageRequestFile :: ByteSource,
    putMessageRequestFormat :: Text,
    putMessageRequestPriorTurnId :: Maybe TurnId,
    putMessageRequestRunId :: Maybe RunId,
    putMessageRequestInstrument :: Maybe [Instrument]
  }
