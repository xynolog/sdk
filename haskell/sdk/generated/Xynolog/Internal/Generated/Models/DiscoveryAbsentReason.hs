-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.DiscoveryAbsentReason (DiscoveryAbsentReason (..), discoveryAbsentReasonText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data DiscoveryAbsentReason
  = -- | There is no document where it was looked for: no file, an HTTP status that is not success, or a page that is not JSON.
    DiscoveryAbsentReasonNotFound
  | -- | There is a document, and it is not JSON.
    DiscoveryAbsentReasonNotJson
  | -- | It is JSON, and not a discovery document: one entry that is not what the schema says makes the whole document invalid, since a partial reading would hide a running knowledge base without a trace.
    DiscoveryAbsentReasonInvalid
  | -- | It is a discovery document of a version this client does not speak, and is not read in part.
    DiscoveryAbsentReasonUnsupportedVersion
  | -- | It could not be read at all: the file could not be opened or decoded, or the request got no answer by its deadline.
    DiscoveryAbsentReasonUnreadable
  deriving (Eq, Show)

instance FromJSON DiscoveryAbsentReason where parseJSON = checked "DiscoveryAbsentReason" $ \value -> if value == String "not-found" then pure DiscoveryAbsentReasonNotFound else if value == String "not-json" then pure DiscoveryAbsentReasonNotJson else if value == String "invalid" then pure DiscoveryAbsentReasonInvalid else if value == String "unsupported-version" then pure DiscoveryAbsentReasonUnsupportedVersion else if value == String "unreadable" then pure DiscoveryAbsentReasonUnreadable else fail "unknown enumeration member"

instance ToJSON DiscoveryAbsentReason where
  toJSON DiscoveryAbsentReasonNotFound = String "not-found"
  toJSON DiscoveryAbsentReasonNotJson = String "not-json"
  toJSON DiscoveryAbsentReasonInvalid = String "invalid"
  toJSON DiscoveryAbsentReasonUnsupportedVersion = String "unsupported-version"
  toJSON DiscoveryAbsentReasonUnreadable = String "unreadable"

discoveryAbsentReasonText :: DiscoveryAbsentReason -> Text
discoveryAbsentReasonText DiscoveryAbsentReasonNotFound = "not-found"
discoveryAbsentReasonText DiscoveryAbsentReasonNotJson = "not-json"
discoveryAbsentReasonText DiscoveryAbsentReasonInvalid = "invalid"
discoveryAbsentReasonText DiscoveryAbsentReasonUnsupportedVersion = "unsupported-version"
discoveryAbsentReasonText DiscoveryAbsentReasonUnreadable = "unreadable"

instance Held DiscoveryAbsentReason where heldAs _ = Component "DiscoveryAbsentReason"
