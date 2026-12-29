-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobDescription (JobDescription (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.MarkJobDescription
import Xynolog.Internal.Generated.Models.YieldJobDescription
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobDescription = JobDescriptionMarkJobDescription MarkJobDescription | JobDescriptionYieldJobDescription YieldJobDescription deriving (Eq, Show)

instance FromJSON JobDescription where parseJSON = checked "JobDescription" $ \value -> readMember "JobDescription" [([Signature {signatureKind = ObjectKind, signatureRequired = ["jobType", "resourceId", "params"], signatureAllowed = Just ["jobType", "resourceId", "params"], signatureFixed = [("jobType", [String "mark"])], signatureShape = Nothing, signatureValues = Nothing}], JobDescriptionMarkJobDescription <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["jobType", "params"], signatureAllowed = Just ["jobType", "resourceId", "params"], signatureFixed = [("jobType", [String "yield"])], signatureShape = Nothing, signatureValues = Nothing}], JobDescriptionYieldJobDescription <$> parseJSON value)] value

instance ToJSON JobDescription where
  toJSON (JobDescriptionMarkJobDescription value) = toJSON value
  toJSON (JobDescriptionYieldJobDescription value) = toJSON value

instance Held JobDescription where heldAs _ = Component "JobDescription"
