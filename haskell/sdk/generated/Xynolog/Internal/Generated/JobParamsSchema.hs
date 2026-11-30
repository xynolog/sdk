-- Generated from protocol/specs/src/components/schemas/JobCreateCommand.json and protocol/specs/src/components/schemas/JobType.json; do not edit.
-- Regenerate: make generate (codegen/lib/job_storage/job_storage.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.JobParamsSchema (jobTypeParamsSchema) where

import Data.Text (Text)
import Xynolog.Types (JobType (..))

-- | The schema a job\'s params are, by its job type (WORKER-CONTRACT R3).
jobTypeParamsSchema :: JobType -> Text
jobTypeParamsSchema JobTypeMark = "MarkJobParams"
jobTypeParamsSchema JobTypeYield = "GenerationJobParams"
