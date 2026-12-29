-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobLastAttempt (JobLastAttempt (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.FailureClass
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobError
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobLastAttempt = JobLastAttempt
  { jobLastAttemptAttempt :: JobAttempt,
    jobLastAttemptHolder :: UserId,
    jobLastAttemptEndedAt :: Text,
    jobLastAttemptError :: Maybe JobError,
    jobLastAttemptFailureClass :: Maybe FailureClass
  }
  deriving (Eq, Show)

instance FromJSON JobLastAttempt where parseJSON = checked "JobLastAttempt" $ withObject "JobLastAttempt" (\fields -> JobLastAttempt <$> (fields .: "attempt") <*> (fields .: "holder") <*> (fields .: "endedAt") <*> optional fields "error" <*> optional fields "failureClass")

instance ToJSON JobLastAttempt where toJSON value = Object (KM.fromList (concat [[("attempt", toJSON (jobLastAttemptAttempt value))], [("holder", toJSON (jobLastAttemptHolder value))], [("endedAt", toJSON (jobLastAttemptEndedAt value))], optionalPair "error" (jobLastAttemptError value), optionalPair "failureClass" (jobLastAttemptFailureClass value)]))

instance Held JobLastAttempt where heldAs _ = Component "JobLastAttempt"
