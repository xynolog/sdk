-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobProgressCompleteCreated (JobProgressCompleteCreated (..), JobProgressCompleteCreatedCode (..), jobProgressCompleteCreatedCodeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Motivation
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobProgressCompleteCreated = JobProgressCompleteCreated
  { jobProgressCompleteCreatedCode :: JobProgressCompleteCreatedCode,
    jobProgressCompleteCreatedCount :: Integer,
    jobProgressCompleteCreatedMotivation :: Motivation
  }
  deriving (Eq, Show)

instance FromJSON JobProgressCompleteCreated where parseJSON = checked "JobProgressCompleteCreated" $ withObject "JobProgressCompleteCreated" (\fields -> JobProgressCompleteCreated <$> (fields .: "code") <*> (fields .: "count") <*> (fields .: "motivation"))

instance ToJSON JobProgressCompleteCreated where toJSON value = Object (KM.fromList (concat [[("code", toJSON (jobProgressCompleteCreatedCode value))], [("count", toJSON (jobProgressCompleteCreatedCount value))], [("motivation", toJSON (jobProgressCompleteCreatedMotivation value))]]))

instance Held JobProgressCompleteCreated where heldAs _ = Component "JobProgressCompleteCreated"

data JobProgressCompleteCreatedCode = JobProgressCompleteCreatedCodeCompleteCreated deriving (Eq, Show)

instance FromJSON JobProgressCompleteCreatedCode where parseJSON = checked "JobProgressCompleteCreatedCode" $ \value -> if value == String "complete-created" then pure JobProgressCompleteCreatedCodeCompleteCreated else fail "unknown enumeration member"

instance ToJSON JobProgressCompleteCreatedCode where toJSON JobProgressCompleteCreatedCodeCompleteCreated = String "complete-created"

jobProgressCompleteCreatedCodeText :: JobProgressCompleteCreatedCode -> Text
jobProgressCompleteCreatedCodeText JobProgressCompleteCreatedCodeCompleteCreated = "complete-created"
