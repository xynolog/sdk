-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobTakeReply (JobTakeReply (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.GatheredContext
import Xynolog.Internal.Generated.Models.Job
import Xynolog.Internal.Generated.Models.JobMade
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobTakeReply = JobTakeReply
  { jobTakeReplyAccepted :: Bool,
    jobTakeReplyJob :: Job,
    jobTakeReplyContext :: Maybe GatheredContext,
    jobTakeReplyMade :: Maybe JobMade
  }
  deriving (Eq, Show)

instance FromJSON JobTakeReply where parseJSON = checked "JobTakeReply" $ withObject "JobTakeReply" (\fields -> JobTakeReply <$> (fields .: "accepted") <*> (fields .: "job") <*> optional fields "context" <*> optional fields "made")

instance ToJSON JobTakeReply where toJSON value = Object (KM.fromList (concat [[("accepted", toJSON (jobTakeReplyAccepted value))], [("job", toJSON (jobTakeReplyJob value))], optionalPair "context" (jobTakeReplyContext value), optionalPair "made" (jobTakeReplyMade value)]))

instance Held JobTakeReply where heldAs _ = Component "JobTakeReply"
