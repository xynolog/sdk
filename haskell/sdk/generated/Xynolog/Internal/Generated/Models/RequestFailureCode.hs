-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RequestFailureCode (RequestFailureCode (..), requestFailureCode, parseRequestFailureCode) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withText)
import Data.Foldable (asum)
import Data.Text (Text)
import Xynolog.ErrorCodes (BusRequestCode (..), TransportCode (..), busRequestCode, parseBusRequestCode, parseTransportCode, transportCode)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RequestFailureCode = RequestFailureCodeBusRequest BusRequestCode | RequestFailureCodeTransport TransportCode deriving (Eq, Ord, Show)

requestFailureCode :: RequestFailureCode -> Text
requestFailureCode (RequestFailureCodeBusRequest code) = busRequestCode code
requestFailureCode (RequestFailureCodeTransport code) = transportCode code

parseRequestFailureCode :: Text -> Maybe RequestFailureCode
parseRequestFailureCode value = asum [RequestFailureCodeBusRequest <$> parseBusRequestCode value, RequestFailureCodeTransport <$> parseTransportCode value]

instance FromJSON RequestFailureCode where parseJSON = checked "RequestFailureCode" $ withText "RequestFailureCode" (\value -> maybe (fail "unknown error code") pure (parseRequestFailureCode value))

instance ToJSON RequestFailureCode where toJSON value = String (requestFailureCode value)

instance Held RequestFailureCode where heldAs _ = Component "RequestFailureCode"
