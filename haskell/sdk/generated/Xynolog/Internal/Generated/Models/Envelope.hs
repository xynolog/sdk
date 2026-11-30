-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Envelope (Envelope (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject)
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data Envelope = Envelope
  { envelopeCorrelationId :: Maybe Text,
    envelopeScope :: Maybe ResourceId
  }
  deriving (Eq, Show)

instance FromJSON Envelope where parseJSON = checked "Envelope" $ withObject "Envelope" (\fields -> Envelope <$> optional fields "correlationId" <*> optional fields "scope")

instance ToJSON Envelope where toJSON value = Object (KM.fromList (concat [optionalPair "correlationId" (envelopeCorrelationId value), optionalPair "scope" (envelopeScope value)]))

instance Held Envelope where heldAs _ = Component "Envelope"
