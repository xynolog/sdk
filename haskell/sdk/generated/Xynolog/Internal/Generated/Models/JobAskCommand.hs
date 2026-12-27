-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobAskCommand (JobAskCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobCreateCommand
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobRule
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobAskCommand = JobAskCommand
  { jobAskCommandUserId :: Maybe UserId,
    jobAskCommandRoles :: Maybe [Text],
    jobAskCommandJobId :: JobId,
    jobAskCommandRequester :: UserId,
    jobAskCommandRule :: JobRule,
    jobAskCommandJob :: JobCreateCommand
  }
  deriving (Eq, Show)

instance FromJSON JobAskCommand where parseJSON = checked "JobAskCommand" $ withObject "JobAskCommand" (\fields -> JobAskCommand <$> optional fields "_userId" <*> optional fields "_roles" <*> (fields .: "jobId") <*> (fields .: "requester") <*> (fields .: "rule") <*> (fields .: "job"))

instance ToJSON JobAskCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobAskCommandUserId value), optionalPair "_roles" (jobAskCommandRoles value), [("jobId", toJSON (jobAskCommandJobId value))], [("requester", toJSON (jobAskCommandRequester value))], [("rule", toJSON (jobAskCommandRule value))], [("job", toJSON (jobAskCommandJob value))]]))

instance Held JobAskCommand where heldAs _ = Component "JobAskCommand"
