-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobListRequest (JobListRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobPosition
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobListRequest = JobListRequest
  { jobListRequestResourceId :: Maybe ResourceId,
    jobListRequestAfter :: Maybe JobPosition,
    jobListRequestLimit :: Integer
  }
  deriving (Eq, Show)

instance FromJSON JobListRequest where parseJSON = checked "JobListRequest" $ withObject "JobListRequest" (\fields -> JobListRequest <$> optional fields "resourceId" <*> optional fields "after" <*> (fields .: "limit"))

instance ToJSON JobListRequest where toJSON value = Object (KM.fromList (concat [optionalPair "resourceId" (jobListRequestResourceId value), optionalPair "after" (jobListRequestAfter value), [("limit", toJSON (jobListRequestLimit value))]]))

instance Held JobListRequest where heldAs _ = Component "JobListRequest"
