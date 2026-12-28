-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.BusResumeGap (BusResumeGap (..), BusResumeGapMetadata (..), BusResumeGapReason (..), busResumeGapReasonText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data BusResumeGap = BusResumeGap
  { busResumeGapScope :: ResourceId,
    busResumeGapLastSeenId :: Maybe Text,
    busResumeGapMetadata :: Maybe BusResumeGapMetadata,
    busResumeGapReason :: BusResumeGapReason
  }
  deriving (Eq, Show)

instance FromJSON BusResumeGap where parseJSON = checked "BusResumeGap" $ withObject "BusResumeGap" (\fields -> BusResumeGap <$> (fields .: "scope") <*> optional fields "lastSeenId" <*> optional fields "metadata" <*> (fields .: "reason"))

instance ToJSON BusResumeGap where toJSON value = Object (KM.fromList (concat [[("scope", toJSON (busResumeGapScope value))], optionalPair "lastSeenId" (busResumeGapLastSeenId value), optionalPair "metadata" (busResumeGapMetadata value), [("reason", toJSON (busResumeGapReason value))]]))

instance Held BusResumeGap where heldAs _ = Component "BusResumeGap"

data BusResumeGapMetadata = BusResumeGapMetadata
  { busResumeGapMetadataSequenceNumber :: Integer
  }
  deriving (Eq, Show)

instance FromJSON BusResumeGapMetadata where parseJSON = withObject "BusResumeGapMetadata" (\fields -> BusResumeGapMetadata <$> (fields .: "sequenceNumber"))

instance ToJSON BusResumeGapMetadata where toJSON value = Object (KM.fromList (concat [[("sequenceNumber", toJSON (busResumeGapMetadataSequenceNumber value))]]))

data BusResumeGapReason = BusResumeGapReasonNoLastEventId | BusResumeGapReasonUnparseableLastEventId | BusResumeGapReasonScopeMismatch | BusResumeGapReasonRetentionExceeded | BusResumeGapReasonQueryError deriving (Eq, Show)

instance FromJSON BusResumeGapReason where parseJSON = \value -> if value == String "no-last-event-id" then pure BusResumeGapReasonNoLastEventId else if value == String "unparseable-last-event-id" then pure BusResumeGapReasonUnparseableLastEventId else if value == String "scope-mismatch" then pure BusResumeGapReasonScopeMismatch else if value == String "retention-exceeded" then pure BusResumeGapReasonRetentionExceeded else if value == String "query-error" then pure BusResumeGapReasonQueryError else fail "unknown enumeration member"

instance ToJSON BusResumeGapReason where
  toJSON BusResumeGapReasonNoLastEventId = String "no-last-event-id"
  toJSON BusResumeGapReasonUnparseableLastEventId = String "unparseable-last-event-id"
  toJSON BusResumeGapReasonScopeMismatch = String "scope-mismatch"
  toJSON BusResumeGapReasonRetentionExceeded = String "retention-exceeded"
  toJSON BusResumeGapReasonQueryError = String "query-error"

busResumeGapReasonText :: BusResumeGapReason -> Text
busResumeGapReasonText BusResumeGapReasonNoLastEventId = "no-last-event-id"
busResumeGapReasonText BusResumeGapReasonUnparseableLastEventId = "unparseable-last-event-id"
busResumeGapReasonText BusResumeGapReasonScopeMismatch = "scope-mismatch"
busResumeGapReasonText BusResumeGapReasonRetentionExceeded = "retention-exceeded"
busResumeGapReasonText BusResumeGapReasonQueryError = "query-error"
