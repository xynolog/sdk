-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MarkAnnotationRequest (MarkAnnotationRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationBodies
import Xynolog.Internal.Generated.Models.AnnotationTarget
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.Motivation
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MarkAnnotationRequest = MarkAnnotationRequest
  { markAnnotationRequestMotivation :: Motivation,
    markAnnotationRequestTarget :: AnnotationTarget,
    markAnnotationRequestBody :: Maybe AnnotationBodies,
    markAnnotationRequestJobId :: Maybe JobId,
    markAnnotationRequestAttempt :: Maybe JobAttempt
  }
  deriving (Eq, Show)

instance FromJSON MarkAnnotationRequest where parseJSON = checked "MarkAnnotationRequest" $ withObject "MarkAnnotationRequest" (\fields -> MarkAnnotationRequest <$> (fields .: "motivation") <*> (fields .: "target") <*> optional fields "body" <*> optional fields "jobId" <*> optional fields "attempt")

instance ToJSON MarkAnnotationRequest where toJSON value = Object (KM.fromList (concat [[("motivation", toJSON (markAnnotationRequestMotivation value))], [("target", toJSON (markAnnotationRequestTarget value))], optionalPair "body" (markAnnotationRequestBody value), optionalPair "jobId" (markAnnotationRequestJobId value), optionalPair "attempt" (markAnnotationRequestAttempt value)]))

instance Held MarkAnnotationRequest where heldAs _ = Component "MarkAnnotationRequest"
