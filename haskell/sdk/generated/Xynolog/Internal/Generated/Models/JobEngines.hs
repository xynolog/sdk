-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobEngines (JobEngines (..), JobEnginesMark (..), JobEnginesYield (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject)
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Engine
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobEngines = JobEngines
  { jobEnginesMark :: Maybe JobEnginesMark,
    jobEnginesYield :: Maybe JobEnginesYield
  }
  deriving (Eq, Show)

instance FromJSON JobEngines where parseJSON = checked "JobEngines" $ withObject "JobEngines" (\fields -> JobEngines <$> optional fields "mark" <*> optional fields "yield")

instance ToJSON JobEngines where toJSON value = Object (KM.fromList (concat [optionalPair "mark" (jobEnginesMark value), optionalPair "yield" (jobEnginesYield value)]))

instance Held JobEngines where heldAs _ = Component "JobEngines"

data JobEnginesMark = JobEnginesMark
  { jobEnginesMarkHighlighting :: Maybe Engine,
    jobEnginesMarkCommenting :: Maybe Engine,
    jobEnginesMarkAssessing :: Maybe Engine,
    jobEnginesMarkLinking :: Maybe Engine,
    jobEnginesMarkTagging :: Maybe Engine
  }
  deriving (Eq, Show)

instance FromJSON JobEnginesMark where parseJSON = withObject "JobEnginesMark" (\fields -> JobEnginesMark <$> optional fields "highlighting" <*> optional fields "commenting" <*> optional fields "assessing" <*> optional fields "linking" <*> optional fields "tagging")

instance ToJSON JobEnginesMark where toJSON value = Object (KM.fromList (concat [optionalPair "highlighting" (jobEnginesMarkHighlighting value), optionalPair "commenting" (jobEnginesMarkCommenting value), optionalPair "assessing" (jobEnginesMarkAssessing value), optionalPair "linking" (jobEnginesMarkLinking value), optionalPair "tagging" (jobEnginesMarkTagging value)]))

data JobEnginesYield = JobEnginesYield
  { jobEnginesYieldResource :: Maybe Engine
  }
  deriving (Eq, Show)

instance FromJSON JobEnginesYield where parseJSON = withObject "JobEnginesYield" (\fields -> JobEnginesYield <$> optional fields "resource")

instance ToJSON JobEnginesYield where toJSON value = Object (KM.fromList (concat [optionalPair "resource" (jobEnginesYieldResource value)]))
