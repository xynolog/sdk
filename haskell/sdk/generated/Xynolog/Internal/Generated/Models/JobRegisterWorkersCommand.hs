-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobRegisterWorkersCommand (JobRegisterWorkersCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobWorker
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobRegisterWorkersCommand = JobRegisterWorkersCommand
  { jobRegisterWorkersCommandUserId :: Maybe UserId,
    jobRegisterWorkersCommandClient :: Text,
    jobRegisterWorkersCommandNumber :: Integer,
    jobRegisterWorkersCommandWorkers :: [JobWorker]
  }
  deriving (Eq, Show)

instance FromJSON JobRegisterWorkersCommand where parseJSON = checked "JobRegisterWorkersCommand" $ withObject "JobRegisterWorkersCommand" (\fields -> JobRegisterWorkersCommand <$> optional fields "_userId" <*> (fields .: "client") <*> (fields .: "number") <*> (fields .: "workers"))

instance ToJSON JobRegisterWorkersCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobRegisterWorkersCommandUserId value), [("client", toJSON (jobRegisterWorkersCommandClient value))], [("number", toJSON (jobRegisterWorkersCommandNumber value))], [("workers", toJSON (jobRegisterWorkersCommandWorkers value))]]))

instance Held JobRegisterWorkersCommand where heldAs _ = Component "JobRegisterWorkersCommand"
