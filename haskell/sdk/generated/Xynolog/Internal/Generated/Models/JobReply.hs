-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobReply (JobReply (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Job
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobReply = JobReply
  { jobReplyAccepted :: Bool,
    jobReplyJob :: Job
  }
  deriving (Eq, Show)

instance FromJSON JobReply where parseJSON = checked "JobReply" $ withObject "JobReply" (\fields -> JobReply <$> (fields .: "accepted") <*> (fields .: "job"))

instance ToJSON JobReply where toJSON value = Object (KM.fromList (concat [[("accepted", toJSON (jobReplyAccepted value))], [("job", toJSON (jobReplyJob value))]]))

instance Held JobReply where heldAs _ = Component "JobReply"
