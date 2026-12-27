-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobFilter (JobFilter (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.MarkJobFilter
import Xynolog.Internal.Generated.Models.YieldJobFilter
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobFilter = JobFilterMarkJobFilter MarkJobFilter | JobFilterYieldJobFilter YieldJobFilter deriving (Eq, Show)

instance FromJSON JobFilter where parseJSON = checked "JobFilter" $ \value -> readMember "JobFilter" [([Signature {signatureKind = ObjectKind, signatureRequired = ["jobType", "params"], signatureAllowed = Just ["jobType", "params"], signatureFixed = [("jobType", [String "mark"])], signatureShape = Nothing, signatureValues = Nothing}], JobFilterMarkJobFilter <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["jobType", "params"], signatureAllowed = Just ["jobType", "params"], signatureFixed = [("jobType", [String "yield"])], signatureShape = Nothing, signatureValues = Nothing}], JobFilterYieldJobFilter <$> parseJSON value)] value

instance ToJSON JobFilter where
  toJSON (JobFilterMarkJobFilter value) = toJSON value
  toJSON (JobFilterYieldJobFilter value) = toJSON value

instance Held JobFilter where heldAs _ = Component "JobFilter"
