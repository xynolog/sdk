-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobResult (JobResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnchoredTextJobDone
import Xynolog.Internal.Generated.Models.JobDeclined
import Xynolog.Internal.Generated.Models.MarkJobDone
import Xynolog.Internal.Generated.Models.YieldJobDone
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobResult = JobResultMarkJobDone MarkJobDone | JobResultYieldJobDone YieldJobDone | JobResultAnchoredTextJobDone AnchoredTextJobDone | JobResultJobDeclined JobDeclined deriving (Eq, Show)

instance FromJSON JobResult where parseJSON = checked "JobResult" $ \value -> readMember "JobResult" [([Signature {signatureKind = ObjectKind, signatureRequired = ["found", "persisted"], signatureAllowed = Just ["found", "persisted", "errors", "byCategory", "underReportedPieces", "uncheckedPieces"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], JobResultMarkJobDone <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["resourceId", "resourceName", "truncated", "citations", "citationsDropped"], signatureAllowed = Just ["resourceId", "resourceName", "truncated", "citations", "citationsDropped"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], JobResultYieldJobDone <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["anchoredText"], signatureAllowed = Just ["anchoredText", "contentChecksum"], signatureFixed = [("anchoredText", [String "added", String "other-media-type", String "already-there", String "content-unrecorded"])], signatureShape = Nothing, signatureValues = Nothing}], JobResultAnchoredTextJobDone <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["declined", "reason"], signatureAllowed = Just ["declined", "reason", "contentChecksum"], signatureFixed = [("declined", [Bool True]), ("reason", [String "no-text-layer", String "encrypted", String "corrupt", String "too-large", String "empty"])], signatureShape = Nothing, signatureValues = Nothing}], JobResultJobDeclined <$> parseJSON value)] value

instance ToJSON JobResult where
  toJSON (JobResultMarkJobDone value) = toJSON value
  toJSON (JobResultYieldJobDone value) = toJSON value
  toJSON (JobResultAnchoredTextJobDone value) = toJSON value
  toJSON (JobResultJobDeclined value) = toJSON value

instance Held JobResult where heldAs _ = Component "JobResult"
