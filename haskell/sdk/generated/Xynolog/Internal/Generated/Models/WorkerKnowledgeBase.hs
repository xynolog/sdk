-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkerKnowledgeBase (WorkerKnowledgeBase (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobEngines
import Xynolog.Internal.Generated.Models.KbDid
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkerKnowledgeBase = WorkerKnowledgeBase
  { workerKnowledgeBaseDid :: KbDid,
    workerKnowledgeBaseRoot :: Maybe Text,
    workerKnowledgeBaseOn :: Bool,
    workerKnowledgeBaseJobs :: JobEngines
  }
  deriving (Eq, Show)

instance FromJSON WorkerKnowledgeBase where parseJSON = checked "WorkerKnowledgeBase" $ withObject "WorkerKnowledgeBase" (\fields -> WorkerKnowledgeBase <$> (fields .: "did") <*> optional fields "root" <*> (fields .: "on") <*> (fields .: "jobs"))

instance ToJSON WorkerKnowledgeBase where toJSON value = Object (KM.fromList (concat [[("did", toJSON (workerKnowledgeBaseDid value))], optionalPair "root" (workerKnowledgeBaseRoot value), [("on", toJSON (workerKnowledgeBaseOn value))], [("jobs", toJSON (workerKnowledgeBaseJobs value))]]))

instance Held WorkerKnowledgeBase where heldAs _ = Component "WorkerKnowledgeBase"
