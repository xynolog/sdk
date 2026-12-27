-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.YieldJobResult (YieldJobResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnchoredTextJobDone
import Xynolog.Internal.Generated.Models.JobDeclined
import Xynolog.Internal.Generated.Models.YieldJobDone
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data YieldJobResult = YieldJobResultYieldJobDone YieldJobDone | YieldJobResultAnchoredTextJobDone AnchoredTextJobDone | YieldJobResultJobDeclined JobDeclined deriving (Eq, Show)

instance FromJSON YieldJobResult where parseJSON = checked "YieldJobResult" $ \value -> readMember "YieldJobResult" [([Signature {signatureKind = ObjectKind, signatureRequired = ["resourceId", "resourceName", "truncated", "citations", "citationsDropped"], signatureAllowed = Just ["resourceId", "resourceName", "truncated", "citations", "citationsDropped"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], YieldJobResultYieldJobDone <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["anchoredText"], signatureAllowed = Just ["anchoredText", "contentChecksum"], signatureFixed = [("anchoredText", [String "added", String "other-media-type", String "already-there", String "content-unrecorded"])], signatureShape = Nothing, signatureValues = Nothing}], YieldJobResultAnchoredTextJobDone <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["declined", "reason"], signatureAllowed = Just ["declined", "reason", "contentChecksum"], signatureFixed = [("declined", [Bool True]), ("reason", [String "no-text-layer", String "encrypted", String "corrupt", String "too-large", String "empty"])], signatureShape = Nothing, signatureValues = Nothing}], YieldJobResultJobDeclined <$> parseJSON value)] value

instance ToJSON YieldJobResult where
  toJSON (YieldJobResultYieldJobDone value) = toJSON value
  toJSON (YieldJobResultAnchoredTextJobDone value) = toJSON value
  toJSON (YieldJobResultJobDeclined value) = toJSON value

instance Held YieldJobResult where heldAs _ = Component "YieldJobResult"
