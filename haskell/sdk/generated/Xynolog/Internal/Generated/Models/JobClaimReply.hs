-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobClaimReply (JobClaimReply (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.GatheredContext
import Xynolog.Internal.Generated.Models.JobRunning
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobClaimReply = JobClaimReply
  { jobClaimReplyJob :: JobRunning,
    jobClaimReplyContext :: Maybe GatheredContext
  }
  deriving (Eq, Show)

instance FromJSON JobClaimReply where parseJSON = checked "JobClaimReply" $ withObject "JobClaimReply" (\fields -> JobClaimReply <$> (fields .: "job") <*> optional fields "context")

instance ToJSON JobClaimReply where toJSON value = Object (KM.fromList (concat [[("job", toJSON (jobClaimReplyJob value))], optionalPair "context" (jobClaimReplyContext value)]))

instance Held JobClaimReply where heldAs _ = Component "JobClaimReply"
