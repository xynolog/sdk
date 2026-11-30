-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.DelegationFailureCode (DelegationFailureCode (..), delegationFailureCode, parseDelegationFailureCode) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withText)
import Data.Foldable (asum)
import Data.Text (Text)
import Xynolog.ErrorCodes (BusRequestCode (..), JobCode (..), TransportCode (..), busRequestCode, jobCode, parseBusRequestCode, parseJobCode, parseTransportCode, transportCode)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data DelegationFailureCode = DelegationFailureCodeJob JobCode | DelegationFailureCodeBusRequest BusRequestCode | DelegationFailureCodeTransport TransportCode deriving (Eq, Ord, Show)

delegationFailureCode :: DelegationFailureCode -> Text
delegationFailureCode (DelegationFailureCodeJob code) = jobCode code
delegationFailureCode (DelegationFailureCodeBusRequest code) = busRequestCode code
delegationFailureCode (DelegationFailureCodeTransport code) = transportCode code

parseDelegationFailureCode :: Text -> Maybe DelegationFailureCode
parseDelegationFailureCode value = asum [DelegationFailureCodeJob <$> parseJobCode value, DelegationFailureCodeBusRequest <$> parseBusRequestCode value, DelegationFailureCodeTransport <$> parseTransportCode value]

instance FromJSON DelegationFailureCode where parseJSON = checked "DelegationFailureCode" $ withText "DelegationFailureCode" (\value -> maybe (fail "unknown error code") pure (parseDelegationFailureCode value))

instance ToJSON DelegationFailureCode where toJSON value = String (delegationFailureCode value)

instance Held DelegationFailureCode where heldAs _ = Component "DelegationFailureCode"
