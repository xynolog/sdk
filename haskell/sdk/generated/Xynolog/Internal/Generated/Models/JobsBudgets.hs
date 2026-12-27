-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobsBudgets (JobsBudgets (..), JobsBudgetsBudgetsItem (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield

data JobsBudgets = JobsBudgets
  { jobsBudgetsComment :: Text,
    jobsBudgetsBudgets :: [JobsBudgetsBudgetsItem]
  }
  deriving (Eq, Show)

instance FromJSON JobsBudgets where parseJSON = withObject "JobsBudgets" (\fields -> JobsBudgets <$> (fields .: "$comment") <*> (fields .: "budgets"))

instance ToJSON JobsBudgets where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (jobsBudgetsComment value))], [("budgets", toJSON (jobsBudgetsBudgets value))]]))

data JobsBudgetsBudgetsItem = JobsBudgetsBudgetsItem
  { jobsBudgetsBudgetsItemJobType :: JobType,
    jobsBudgetsBudgetsItemYields :: Maybe JobYield,
    jobsBudgetsBudgetsItemMaxRetries :: Integer
  }
  deriving (Eq, Show)

instance FromJSON JobsBudgetsBudgetsItem where parseJSON = withObject "JobsBudgetsBudgetsItem" (\fields -> JobsBudgetsBudgetsItem <$> (fields .: "jobType") <*> optional fields "yields" <*> (fields .: "maxRetries"))

instance ToJSON JobsBudgetsBudgetsItem where toJSON value = Object (KM.fromList (concat [[("jobType", toJSON (jobsBudgetsBudgetsItemJobType value))], optionalPair "yields" (jobsBudgetsBudgetsItemYields value), [("maxRetries", toJSON (jobsBudgetsBudgetsItemMaxRetries value))]]))
