-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.UploadProgress (UploadProgress (..), UploadProgressFinished (..), UploadProgressFinishedPhase (..), uploadProgressFinishedPhaseText, UploadProgressProgress (..), UploadProgressProgressPhase (..), uploadProgressProgressPhaseText, UploadProgressStarted (..), UploadProgressStartedPhase (..), uploadProgressStartedPhaseText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data UploadProgress = UploadProgressStarted UploadProgressStarted | UploadProgressProgress UploadProgressProgress | UploadProgressFinished UploadProgressFinished deriving (Eq, Show)

instance FromJSON UploadProgress where parseJSON = checked "UploadProgress" $ \value -> readMember "UploadProgress" [([Signature {signatureKind = ObjectKind, signatureRequired = ["phase"], signatureAllowed = Just ["phase", "totalBytes"], signatureFixed = [("phase", [String "started"])], signaturePattern = Nothing, signatureValues = Nothing}], UploadProgressStarted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["phase", "bytesUploaded"], signatureAllowed = Just ["phase", "bytesUploaded", "totalBytes"], signatureFixed = [("phase", [String "progress"])], signaturePattern = Nothing, signatureValues = Nothing}], UploadProgressProgress <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["phase", "resourceId"], signatureAllowed = Just ["phase", "resourceId"], signatureFixed = [("phase", [String "finished"])], signaturePattern = Nothing, signatureValues = Nothing}], UploadProgressFinished <$> parseJSON value)] value

instance ToJSON UploadProgress where
  toJSON (UploadProgressStarted value) = toJSON value
  toJSON (UploadProgressProgress value) = toJSON value
  toJSON (UploadProgressFinished value) = toJSON value

instance Held UploadProgress where heldAs _ = Component "UploadProgress"

data UploadProgressFinished = MkUploadProgressFinished
  { uploadProgressFinishedPhase :: UploadProgressFinishedPhase,
    uploadProgressFinishedResourceId :: ResourceId
  }
  deriving (Eq, Show)

instance FromJSON UploadProgressFinished where parseJSON = checked "UploadProgressFinished" $ withObject "UploadProgressFinished" (\fields -> MkUploadProgressFinished <$> (fields .: "phase") <*> (fields .: "resourceId"))

instance ToJSON UploadProgressFinished where toJSON value = Object (KM.fromList (concat [[("phase", toJSON (uploadProgressFinishedPhase value))], [("resourceId", toJSON (uploadProgressFinishedResourceId value))]]))

data UploadProgressFinishedPhase = UploadProgressFinishedPhaseFinished deriving (Eq, Show)

instance FromJSON UploadProgressFinishedPhase where parseJSON = checked "UploadProgressFinishedPhase" $ \value -> if value == String "finished" then pure UploadProgressFinishedPhaseFinished else fail "unknown enumeration member"

instance ToJSON UploadProgressFinishedPhase where toJSON UploadProgressFinishedPhaseFinished = String "finished"

uploadProgressFinishedPhaseText :: UploadProgressFinishedPhase -> Text
uploadProgressFinishedPhaseText UploadProgressFinishedPhaseFinished = "finished"

data UploadProgressProgress = MkUploadProgressProgress
  { uploadProgressProgressPhase :: UploadProgressProgressPhase,
    uploadProgressProgressBytesUploaded :: Integer,
    uploadProgressProgressTotalBytes :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON UploadProgressProgress where parseJSON = checked "UploadProgressProgress" $ withObject "UploadProgressProgress" (\fields -> MkUploadProgressProgress <$> (fields .: "phase") <*> (fields .: "bytesUploaded") <*> optional fields "totalBytes")

instance ToJSON UploadProgressProgress where toJSON value = Object (KM.fromList (concat [[("phase", toJSON (uploadProgressProgressPhase value))], [("bytesUploaded", toJSON (uploadProgressProgressBytesUploaded value))], optionalPair "totalBytes" (uploadProgressProgressTotalBytes value)]))

data UploadProgressProgressPhase = UploadProgressProgressPhaseProgress deriving (Eq, Show)

instance FromJSON UploadProgressProgressPhase where parseJSON = checked "UploadProgressProgressPhase" $ \value -> if value == String "progress" then pure UploadProgressProgressPhaseProgress else fail "unknown enumeration member"

instance ToJSON UploadProgressProgressPhase where toJSON UploadProgressProgressPhaseProgress = String "progress"

uploadProgressProgressPhaseText :: UploadProgressProgressPhase -> Text
uploadProgressProgressPhaseText UploadProgressProgressPhaseProgress = "progress"

data UploadProgressStarted = MkUploadProgressStarted
  { uploadProgressStartedPhase :: UploadProgressStartedPhase,
    uploadProgressStartedTotalBytes :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON UploadProgressStarted where parseJSON = checked "UploadProgressStarted" $ withObject "UploadProgressStarted" (\fields -> MkUploadProgressStarted <$> (fields .: "phase") <*> optional fields "totalBytes")

instance ToJSON UploadProgressStarted where toJSON value = Object (KM.fromList (concat [[("phase", toJSON (uploadProgressStartedPhase value))], optionalPair "totalBytes" (uploadProgressStartedTotalBytes value)]))

data UploadProgressStartedPhase = UploadProgressStartedPhaseStarted deriving (Eq, Show)

instance FromJSON UploadProgressStartedPhase where parseJSON = checked "UploadProgressStartedPhase" $ \value -> if value == String "started" then pure UploadProgressStartedPhaseStarted else fail "unknown enumeration member"

instance ToJSON UploadProgressStartedPhase where toJSON UploadProgressStartedPhaseStarted = String "started"

uploadProgressStartedPhaseText :: UploadProgressStartedPhase -> Text
uploadProgressStartedPhaseText UploadProgressStartedPhaseStarted = "started"
