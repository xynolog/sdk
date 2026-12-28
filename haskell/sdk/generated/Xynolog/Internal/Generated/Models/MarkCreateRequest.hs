-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MarkCreateRequest (MarkCreateRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.CreateAnnotationRequest
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MarkCreateRequest = MarkCreateRequest
  { markCreateRequestResourceId :: ResourceId,
    markCreateRequestRequest :: CreateAnnotationRequest,
    markCreateRequestInstrument :: Maybe [Instrument],
    markCreateRequestJobId :: Maybe JobId,
    markCreateRequestAttempt :: Maybe JobAttempt
  }
  deriving (Eq, Show)

instance FromJSON MarkCreateRequest where parseJSON = checked "MarkCreateRequest" $ withObject "MarkCreateRequest" (\fields -> MarkCreateRequest <$> (fields .: "resourceId") <*> (fields .: "request") <*> optional fields "instrument" <*> optional fields "jobId" <*> optional fields "attempt")

instance ToJSON MarkCreateRequest where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (markCreateRequestResourceId value))], [("request", toJSON (markCreateRequestRequest value))], optionalPair "instrument" (markCreateRequestInstrument value), optionalPair "jobId" (markCreateRequestJobId value), optionalPair "attempt" (markCreateRequestAttempt value)]))

instance Held MarkCreateRequest where heldAs _ = Component "MarkCreateRequest"
