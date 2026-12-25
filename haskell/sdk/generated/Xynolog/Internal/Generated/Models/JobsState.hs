-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobsState (JobsState (..)) where

import Control.Exception (SomeException)
import Xynolog.Internal.Generated.Models.Job

data JobsState = JobsState
  { jobsStateJobs :: [Job],
    jobsStateIsListed :: Bool,
    jobsStateFailure :: Maybe SomeException
  }
  deriving (Show)
