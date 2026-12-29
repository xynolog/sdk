-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobMade (JobMade (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnchoredTextMade
import Xynolog.Internal.Generated.Models.AnnotationsMade
import Xynolog.Internal.Generated.Models.ResourceMade
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobMade = JobMadeAnnotationsMade AnnotationsMade | JobMadeResourceMade ResourceMade | JobMadeAnchoredTextMade AnchoredTextMade deriving (Eq, Show)

instance FromJSON JobMade where parseJSON = checked "JobMade" $ \value -> readMember "JobMade" [([Signature {signatureKind = ObjectKind, signatureRequired = ["annotations"], signatureAllowed = Just ["annotations"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], JobMadeAnnotationsMade <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["resourceId", "resourceName"], signatureAllowed = Just ["resourceId", "resourceName"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], JobMadeResourceMade <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["anchoredText"], signatureAllowed = Just ["anchoredText"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], JobMadeAnchoredTextMade <$> parseJSON value)] value

instance ToJSON JobMade where
  toJSON (JobMadeAnnotationsMade value) = toJSON value
  toJSON (JobMadeResourceMade value) = toJSON value
  toJSON (JobMadeAnchoredTextMade value) = toJSON value

instance Held JobMade where heldAs _ = Component "JobMade"
