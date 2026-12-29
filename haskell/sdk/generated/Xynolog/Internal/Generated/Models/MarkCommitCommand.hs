-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MarkCommitCommand (MarkCommitCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Annotation
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MarkCommitCommand = MarkCommitCommand
  { markCommitCommandUserId :: Maybe UserId,
    markCommitCommandInstrument :: Maybe [Instrument],
    markCommitCommandJobId :: Maybe JobId,
    markCommitCommandAttempt :: Maybe JobAttempt,
    markCommitCommandResourceId :: ResourceId,
    markCommitCommandAnnotations :: [Annotation]
  }
  deriving (Eq, Show)

instance FromJSON MarkCommitCommand where parseJSON = checked "MarkCommitCommand" $ withObject "MarkCommitCommand" (\fields -> MarkCommitCommand <$> optional fields "_userId" <*> optional fields "instrument" <*> optional fields "jobId" <*> optional fields "attempt" <*> (fields .: "resourceId") <*> (fields .: "annotations"))

instance ToJSON MarkCommitCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (markCommitCommandUserId value), optionalPair "instrument" (markCommitCommandInstrument value), optionalPair "jobId" (markCommitCommandJobId value), optionalPair "attempt" (markCommitCommandAttempt value), [("resourceId", toJSON (markCommitCommandResourceId value))], [("annotations", toJSON (markCommitCommandAnnotations value))]]))

instance Held MarkCommitCommand where heldAs _ = Component "MarkCommitCommand"
