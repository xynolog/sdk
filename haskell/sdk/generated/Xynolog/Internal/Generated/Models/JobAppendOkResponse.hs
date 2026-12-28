-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobAppendOkResponse (JobAppendOkResponse (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobMade
import Xynolog.Internal.Generated.Models.StoredEventResponse
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobAppendOkResponse = JobAppendOkResponse
  { jobAppendOkResponseCount :: Integer,
    jobAppendOkResponseEvents :: [StoredEventResponse],
    jobAppendOkResponseMade :: Maybe JobMade
  }
  deriving (Eq, Show)

instance FromJSON JobAppendOkResponse where parseJSON = checked "JobAppendOkResponse" $ withObject "JobAppendOkResponse" (\fields -> JobAppendOkResponse <$> (fields .: "count") <*> (fields .: "events") <*> optional fields "made")

instance ToJSON JobAppendOkResponse where toJSON value = Object (KM.fromList (concat [[("count", toJSON (jobAppendOkResponseCount value))], [("events", toJSON (jobAppendOkResponseEvents value))], optionalPair "made" (jobAppendOkResponseMade value)]))

instance Held JobAppendOkResponse where heldAs _ = Component "JobAppendOkResponse"
