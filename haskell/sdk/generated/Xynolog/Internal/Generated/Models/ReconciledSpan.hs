-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ReconciledSpan (ReconciledSpan (..), ReconciledSpanContextRecovered (..), ReconciledSpanContextRecoveredAnchorMethod (..), reconciledSpanContextRecoveredAnchorMethodText, ReconciledSpanFirstOfMany (..), ReconciledSpanFirstOfManyAnchorMethod (..), reconciledSpanFirstOfManyAnchorMethodText, ReconciledSpanFuzzyMatch (..), ReconciledSpanFuzzyMatchAnchorMethod (..), reconciledSpanFuzzyMatchAnchorMethodText, ReconciledSpanUniqueMatch (..), ReconciledSpanUniqueMatchAnchorMethod (..), reconciledSpanUniqueMatchAnchorMethodText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.MatchQuality
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ReconciledSpan = ReconciledSpanUniqueMatch ReconciledSpanUniqueMatch | ReconciledSpanContextRecovered ReconciledSpanContextRecovered | ReconciledSpanFirstOfMany ReconciledSpanFirstOfMany | ReconciledSpanFuzzyMatch ReconciledSpanFuzzyMatch deriving (Eq, Show)

instance FromJSON ReconciledSpan where parseJSON = checked "ReconciledSpan" $ \value -> readMember "ReconciledSpan" [([Signature {signatureKind = ObjectKind, signatureRequired = ["start", "end", "exact", "anchorMethod"], signatureAllowed = Just ["start", "end", "exact", "prefix", "suffix", "anchorMethod"], signatureFixed = [("anchorMethod", [String "unique-match"])], signaturePattern = Nothing, signatureValues = Nothing}], ReconciledSpanUniqueMatch <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["start", "end", "exact", "anchorMethod"], signatureAllowed = Just ["start", "end", "exact", "prefix", "suffix", "anchorMethod"], signatureFixed = [("anchorMethod", [String "context-recovered"])], signaturePattern = Nothing, signatureValues = Nothing}], ReconciledSpanContextRecovered <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["start", "end", "exact", "anchorMethod"], signatureAllowed = Just ["start", "end", "exact", "prefix", "suffix", "anchorMethod"], signatureFixed = [("anchorMethod", [String "first-of-many"])], signaturePattern = Nothing, signatureValues = Nothing}], ReconciledSpanFirstOfMany <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["start", "end", "exact", "anchorMethod", "matchQuality"], signatureAllowed = Just ["start", "end", "exact", "prefix", "suffix", "anchorMethod", "matchQuality"], signatureFixed = [("anchorMethod", [String "fuzzy-match"]), ("matchQuality", [String "normalized", String "case-insensitive", String "fuzzy"])], signaturePattern = Nothing, signatureValues = Nothing}], ReconciledSpanFuzzyMatch <$> parseJSON value)] value

instance ToJSON ReconciledSpan where
  toJSON (ReconciledSpanUniqueMatch value) = toJSON value
  toJSON (ReconciledSpanContextRecovered value) = toJSON value
  toJSON (ReconciledSpanFirstOfMany value) = toJSON value
  toJSON (ReconciledSpanFuzzyMatch value) = toJSON value

instance Held ReconciledSpan where heldAs _ = Component "ReconciledSpan"

data ReconciledSpanContextRecovered = MkReconciledSpanContextRecovered
  { reconciledSpanContextRecoveredStart :: Integer,
    reconciledSpanContextRecoveredEnd :: Integer,
    reconciledSpanContextRecoveredExact :: Text,
    reconciledSpanContextRecoveredPrefix :: Maybe Text,
    reconciledSpanContextRecoveredSuffix :: Maybe Text,
    reconciledSpanContextRecoveredAnchorMethod :: ReconciledSpanContextRecoveredAnchorMethod
  }
  deriving (Eq, Show)

instance FromJSON ReconciledSpanContextRecovered where parseJSON = checked "ReconciledSpanContextRecovered" $ withObject "ReconciledSpanContextRecovered" (\fields -> MkReconciledSpanContextRecovered <$> (fields .: "start") <*> (fields .: "end") <*> (fields .: "exact") <*> optional fields "prefix" <*> optional fields "suffix" <*> (fields .: "anchorMethod"))

instance ToJSON ReconciledSpanContextRecovered where toJSON value = Object (KM.fromList (concat [[("start", toJSON (reconciledSpanContextRecoveredStart value))], [("end", toJSON (reconciledSpanContextRecoveredEnd value))], [("exact", toJSON (reconciledSpanContextRecoveredExact value))], optionalPair "prefix" (reconciledSpanContextRecoveredPrefix value), optionalPair "suffix" (reconciledSpanContextRecoveredSuffix value), [("anchorMethod", toJSON (reconciledSpanContextRecoveredAnchorMethod value))]]))

data ReconciledSpanContextRecoveredAnchorMethod = ReconciledSpanContextRecoveredAnchorMethodContextRecovered deriving (Eq, Show)

instance FromJSON ReconciledSpanContextRecoveredAnchorMethod where parseJSON = checked "ReconciledSpanContextRecoveredAnchorMethod" $ \value -> if value == String "context-recovered" then pure ReconciledSpanContextRecoveredAnchorMethodContextRecovered else fail "unknown enumeration member"

instance ToJSON ReconciledSpanContextRecoveredAnchorMethod where toJSON ReconciledSpanContextRecoveredAnchorMethodContextRecovered = String "context-recovered"

reconciledSpanContextRecoveredAnchorMethodText :: ReconciledSpanContextRecoveredAnchorMethod -> Text
reconciledSpanContextRecoveredAnchorMethodText ReconciledSpanContextRecoveredAnchorMethodContextRecovered = "context-recovered"

data ReconciledSpanFirstOfMany = MkReconciledSpanFirstOfMany
  { reconciledSpanFirstOfManyStart :: Integer,
    reconciledSpanFirstOfManyEnd :: Integer,
    reconciledSpanFirstOfManyExact :: Text,
    reconciledSpanFirstOfManyPrefix :: Maybe Text,
    reconciledSpanFirstOfManySuffix :: Maybe Text,
    reconciledSpanFirstOfManyAnchorMethod :: ReconciledSpanFirstOfManyAnchorMethod
  }
  deriving (Eq, Show)

instance FromJSON ReconciledSpanFirstOfMany where parseJSON = checked "ReconciledSpanFirstOfMany" $ withObject "ReconciledSpanFirstOfMany" (\fields -> MkReconciledSpanFirstOfMany <$> (fields .: "start") <*> (fields .: "end") <*> (fields .: "exact") <*> optional fields "prefix" <*> optional fields "suffix" <*> (fields .: "anchorMethod"))

instance ToJSON ReconciledSpanFirstOfMany where toJSON value = Object (KM.fromList (concat [[("start", toJSON (reconciledSpanFirstOfManyStart value))], [("end", toJSON (reconciledSpanFirstOfManyEnd value))], [("exact", toJSON (reconciledSpanFirstOfManyExact value))], optionalPair "prefix" (reconciledSpanFirstOfManyPrefix value), optionalPair "suffix" (reconciledSpanFirstOfManySuffix value), [("anchorMethod", toJSON (reconciledSpanFirstOfManyAnchorMethod value))]]))

data ReconciledSpanFirstOfManyAnchorMethod = ReconciledSpanFirstOfManyAnchorMethodFirstOfMany deriving (Eq, Show)

instance FromJSON ReconciledSpanFirstOfManyAnchorMethod where parseJSON = checked "ReconciledSpanFirstOfManyAnchorMethod" $ \value -> if value == String "first-of-many" then pure ReconciledSpanFirstOfManyAnchorMethodFirstOfMany else fail "unknown enumeration member"

instance ToJSON ReconciledSpanFirstOfManyAnchorMethod where toJSON ReconciledSpanFirstOfManyAnchorMethodFirstOfMany = String "first-of-many"

reconciledSpanFirstOfManyAnchorMethodText :: ReconciledSpanFirstOfManyAnchorMethod -> Text
reconciledSpanFirstOfManyAnchorMethodText ReconciledSpanFirstOfManyAnchorMethodFirstOfMany = "first-of-many"

data ReconciledSpanFuzzyMatch = MkReconciledSpanFuzzyMatch
  { reconciledSpanFuzzyMatchStart :: Integer,
    reconciledSpanFuzzyMatchEnd :: Integer,
    reconciledSpanFuzzyMatchExact :: Text,
    reconciledSpanFuzzyMatchPrefix :: Maybe Text,
    reconciledSpanFuzzyMatchSuffix :: Maybe Text,
    reconciledSpanFuzzyMatchAnchorMethod :: ReconciledSpanFuzzyMatchAnchorMethod,
    reconciledSpanFuzzyMatchMatchQuality :: MatchQuality
  }
  deriving (Eq, Show)

instance FromJSON ReconciledSpanFuzzyMatch where parseJSON = checked "ReconciledSpanFuzzyMatch" $ withObject "ReconciledSpanFuzzyMatch" (\fields -> MkReconciledSpanFuzzyMatch <$> (fields .: "start") <*> (fields .: "end") <*> (fields .: "exact") <*> optional fields "prefix" <*> optional fields "suffix" <*> (fields .: "anchorMethod") <*> (fields .: "matchQuality"))

instance ToJSON ReconciledSpanFuzzyMatch where toJSON value = Object (KM.fromList (concat [[("start", toJSON (reconciledSpanFuzzyMatchStart value))], [("end", toJSON (reconciledSpanFuzzyMatchEnd value))], [("exact", toJSON (reconciledSpanFuzzyMatchExact value))], optionalPair "prefix" (reconciledSpanFuzzyMatchPrefix value), optionalPair "suffix" (reconciledSpanFuzzyMatchSuffix value), [("anchorMethod", toJSON (reconciledSpanFuzzyMatchAnchorMethod value))], [("matchQuality", toJSON (reconciledSpanFuzzyMatchMatchQuality value))]]))

data ReconciledSpanFuzzyMatchAnchorMethod = ReconciledSpanFuzzyMatchAnchorMethodFuzzyMatch deriving (Eq, Show)

instance FromJSON ReconciledSpanFuzzyMatchAnchorMethod where parseJSON = checked "ReconciledSpanFuzzyMatchAnchorMethod" $ \value -> if value == String "fuzzy-match" then pure ReconciledSpanFuzzyMatchAnchorMethodFuzzyMatch else fail "unknown enumeration member"

instance ToJSON ReconciledSpanFuzzyMatchAnchorMethod where toJSON ReconciledSpanFuzzyMatchAnchorMethodFuzzyMatch = String "fuzzy-match"

reconciledSpanFuzzyMatchAnchorMethodText :: ReconciledSpanFuzzyMatchAnchorMethod -> Text
reconciledSpanFuzzyMatchAnchorMethodText ReconciledSpanFuzzyMatchAnchorMethodFuzzyMatch = "fuzzy-match"

data ReconciledSpanUniqueMatch = MkReconciledSpanUniqueMatch
  { reconciledSpanUniqueMatchStart :: Integer,
    reconciledSpanUniqueMatchEnd :: Integer,
    reconciledSpanUniqueMatchExact :: Text,
    reconciledSpanUniqueMatchPrefix :: Maybe Text,
    reconciledSpanUniqueMatchSuffix :: Maybe Text,
    reconciledSpanUniqueMatchAnchorMethod :: ReconciledSpanUniqueMatchAnchorMethod
  }
  deriving (Eq, Show)

instance FromJSON ReconciledSpanUniqueMatch where parseJSON = checked "ReconciledSpanUniqueMatch" $ withObject "ReconciledSpanUniqueMatch" (\fields -> MkReconciledSpanUniqueMatch <$> (fields .: "start") <*> (fields .: "end") <*> (fields .: "exact") <*> optional fields "prefix" <*> optional fields "suffix" <*> (fields .: "anchorMethod"))

instance ToJSON ReconciledSpanUniqueMatch where toJSON value = Object (KM.fromList (concat [[("start", toJSON (reconciledSpanUniqueMatchStart value))], [("end", toJSON (reconciledSpanUniqueMatchEnd value))], [("exact", toJSON (reconciledSpanUniqueMatchExact value))], optionalPair "prefix" (reconciledSpanUniqueMatchPrefix value), optionalPair "suffix" (reconciledSpanUniqueMatchSuffix value), [("anchorMethod", toJSON (reconciledSpanUniqueMatchAnchorMethod value))]]))

data ReconciledSpanUniqueMatchAnchorMethod = ReconciledSpanUniqueMatchAnchorMethodUniqueMatch deriving (Eq, Show)

instance FromJSON ReconciledSpanUniqueMatchAnchorMethod where parseJSON = checked "ReconciledSpanUniqueMatchAnchorMethod" $ \value -> if value == String "unique-match" then pure ReconciledSpanUniqueMatchAnchorMethodUniqueMatch else fail "unknown enumeration member"

instance ToJSON ReconciledSpanUniqueMatchAnchorMethod where toJSON ReconciledSpanUniqueMatchAnchorMethodUniqueMatch = String "unique-match"

reconciledSpanUniqueMatchAnchorMethodText :: ReconciledSpanUniqueMatchAnchorMethod -> Text
reconciledSpanUniqueMatchAnchorMethodText ReconciledSpanUniqueMatchAnchorMethodUniqueMatch = "unique-match"
