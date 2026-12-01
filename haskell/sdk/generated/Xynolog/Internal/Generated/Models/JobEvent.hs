-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobEvent (JobEvent (..), JobEventRefusedData (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.FrameRefusalReason
import Xynolog.Internal.Generated.Models.JobCreatedResultResponse
import Xynolog.Internal.Generated.Models.JobFailCommand
import Xynolog.Internal.Generated.Models.JobProgress
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobEvent c = JobEventCreated JobCreatedResultResponse | JobEventProgress JobProgress | JobEventFailed JobFailCommand | JobEventRefused JobEventRefusedData | JobEventComplete c deriving (Eq, Show, Functor)

instance (FromJSON c) => FromJSON (JobEvent c) where parseJSON = checked "JobEvent" $ \value -> readMember "JobEvent" [([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "data"], signatureAllowed = Just ["kind", "data"], signatureFixed = [("kind", [String "created"])], signatureShape = Nothing, signatureValues = Nothing}], withObject "JobEvent" (\fields -> JobEventCreated <$> (fields .: "data")) value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "data"], signatureAllowed = Just ["kind", "data"], signatureFixed = [("kind", [String "progress"])], signatureShape = Nothing, signatureValues = Nothing}], withObject "JobEvent" (\fields -> JobEventProgress <$> (fields .: "data")) value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "data"], signatureAllowed = Just ["kind", "data"], signatureFixed = [("kind", [String "failed"])], signatureShape = Nothing, signatureValues = Nothing}], withObject "JobEvent" (\fields -> JobEventFailed <$> (fields .: "data")) value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "data"], signatureAllowed = Just ["kind", "data"], signatureFixed = [("kind", [String "refused"])], signatureShape = Nothing, signatureValues = Nothing}], withObject "JobEvent" (\fields -> JobEventRefused <$> (fields .: "data")) value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "data"], signatureAllowed = Just ["kind", "data"], signatureFixed = [("kind", [String "complete"])], signatureShape = Nothing, signatureValues = Nothing}], withObject "JobEvent" (\fields -> JobEventComplete <$> (fields .: "data")) value)] value

instance (ToJSON c) => ToJSON (JobEvent c) where
  toJSON (JobEventCreated value0) = Object (KM.fromList (concat [[("kind", String "created")], [("data", toJSON value0)]]))
  toJSON (JobEventProgress value0) = Object (KM.fromList (concat [[("kind", String "progress")], [("data", toJSON value0)]]))
  toJSON (JobEventFailed value0) = Object (KM.fromList (concat [[("kind", String "failed")], [("data", toJSON value0)]]))
  toJSON (JobEventRefused value0) = Object (KM.fromList (concat [[("kind", String "refused")], [("data", toJSON value0)]]))
  toJSON (JobEventComplete value0) = Object (KM.fromList (concat [[("kind", String "complete")], [("data", toJSON value0)]]))

instance Held (JobEvent c) where heldAs _ = Component "JobEvent"

data JobEventRefusedData = JobEventRefusedData
  { jobEventRefusedDataChannel :: Text,
    jobEventRefusedDataMember :: Text,
    jobEventRefusedDataReason :: FrameRefusalReason
  }
  deriving (Eq, Show)

instance FromJSON JobEventRefusedData where parseJSON = withObject "JobEventRefusedData" (\fields -> JobEventRefusedData <$> (fields .: "channel") <*> (fields .: "member") <*> (fields .: "reason"))

instance ToJSON JobEventRefusedData where toJSON value = Object (KM.fromList (concat [[("channel", toJSON (jobEventRefusedDataChannel value))], [("member", toJSON (jobEventRefusedDataMember value))], [("reason", toJSON (jobEventRefusedDataReason value))]]))
