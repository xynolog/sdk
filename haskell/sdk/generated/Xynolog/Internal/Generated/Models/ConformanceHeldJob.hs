-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConformanceHeldJob (ConformanceHeldJob (..), ConformanceHeldJobDescription (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobParams
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.MarkJobParams
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UnitCursor
import Xynolog.Internal.Generated.Models.YieldJobParams
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConformanceHeldJob = ConformanceHeldJob
  { conformanceHeldJobJobId :: JobId,
    conformanceHeldJobJobType :: JobType,
    conformanceHeldJobResourceId :: ResourceId,
    conformanceHeldJobParams :: JobParams,
    conformanceHeldJobAttempt :: JobAttempt,
    conformanceHeldJobCompletedUnits :: [Text],
    conformanceHeldJobUnitCursors :: KM.KeyMap UnitCursor,
    conformanceHeldJobRetryCount :: Integer,
    conformanceHeldJobMaxRetries :: Integer,
    conformanceHeldJobDescription :: ConformanceHeldJobDescription
  }
  deriving (Eq, Show)

instance FromJSON ConformanceHeldJob where parseJSON = checked "ConformanceHeldJob" $ withObject "ConformanceHeldJob" (\fields -> ConformanceHeldJob <$> (fields .: "jobId") <*> (fields .: "jobType") <*> (fields .: "resourceId") <*> (fields .: "params") <*> (fields .: "attempt") <*> (fields .: "completedUnits") <*> (fields .: "unitCursors") <*> (fields .: "retryCount") <*> (fields .: "maxRetries") <*> (fields .: "description"))

instance ToJSON ConformanceHeldJob where toJSON value = Object (KM.fromList (concat [[("jobId", toJSON (conformanceHeldJobJobId value))], [("jobType", toJSON (conformanceHeldJobJobType value))], [("resourceId", toJSON (conformanceHeldJobResourceId value))], [("params", toJSON (conformanceHeldJobParams value))], [("attempt", toJSON (conformanceHeldJobAttempt value))], [("completedUnits", toJSON (conformanceHeldJobCompletedUnits value))], [("unitCursors", toJSON (conformanceHeldJobUnitCursors value))], [("retryCount", toJSON (conformanceHeldJobRetryCount value))], [("maxRetries", toJSON (conformanceHeldJobMaxRetries value))], [("description", toJSON (conformanceHeldJobDescription value))]]))

instance Held ConformanceHeldJob where heldAs _ = Component "ConformanceHeldJob"

data ConformanceHeldJobDescription = ConformanceHeldJobDescriptionMarkJobParams MarkJobParams | ConformanceHeldJobDescriptionYieldJobParams YieldJobParams deriving (Eq, Show)

instance FromJSON ConformanceHeldJobDescription where parseJSON = \value -> readMember "ConformanceHeldJobDescription" [([Signature {signatureKind = ObjectKind, signatureRequired = ["motivation"], signatureAllowed = Just ["motivation", "instructions", "density", "sourceLanguage"], signatureFixed = [("motivation", [String "highlighting"])], signatureShape = Nothing, signatureValues = Nothing}, Signature {signatureKind = ObjectKind, signatureRequired = ["motivation"], signatureAllowed = Just ["motivation", "instructions", "tone", "density", "language", "sourceLanguage"], signatureFixed = [("motivation", [String "commenting"]), ("tone", [String "scholarly", String "explanatory", String "conversational", String "technical"])], signatureShape = Nothing, signatureValues = Nothing}, Signature {signatureKind = ObjectKind, signatureRequired = ["motivation"], signatureAllowed = Just ["motivation", "instructions", "tone", "density", "language", "sourceLanguage"], signatureFixed = [("motivation", [String "assessing"]), ("tone", [String "analytical", String "critical", String "balanced", String "constructive"])], signatureShape = Nothing, signatureValues = Nothing}, Signature {signatureKind = ObjectKind, signatureRequired = ["motivation", "entityTypes"], signatureAllowed = Just ["motivation", "entityTypes", "includeDescriptiveReferences", "language", "sourceLanguage"], signatureFixed = [("motivation", [String "linking"])], signatureShape = Nothing, signatureValues = Nothing}, Signature {signatureKind = ObjectKind, signatureRequired = ["motivation", "schemaId", "categories"], signatureAllowed = Just ["motivation", "schemaId", "categories", "language", "sourceLanguage"], signatureFixed = [("motivation", [String "tagging"])], signatureShape = Nothing, signatureValues = Nothing}], ConformanceHeldJobDescriptionMarkJobParams <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["yields", "title", "storageUri", "context"], signatureAllowed = Nothing, signatureFixed = [("yields", [String "resource"]), ("outputMediaType", [String "text/plain", String "text/markdown", String "text/html", String "text/css", String "text/csv", String "text/xml", String "application/json", String "application/xml", String "application/yaml", String "application/x-yaml", String "application/pdf", String "application/msword", String "application/vnd.openxmlformats-officedocument.wordprocessingml.document", String "application/vnd.ms-excel", String "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", String "application/vnd.ms-powerpoint", String "application/vnd.openxmlformats-officedocument.presentationml.presentation", String "application/zip", String "application/gzip", String "application/x-tar", String "application/x-7z-compressed", String "application/octet-stream", String "application/wasm", String "image/png", String "image/jpeg", String "image/gif", String "image/webp", String "image/svg+xml", String "image/bmp", String "image/tiff", String "image/x-icon", String "application/vnd.apple.drawing", String "application/vnd.xynolog.anchored-text+json", String "video/mp4", String "video/mpeg", String "video/webm", String "video/ogg", String "video/quicktime", String "video/x-msvideo", String "audio/mpeg", String "audio/wav", String "audio/ogg", String "audio/webm", String "audio/aac", String "audio/flac", String "audio/mp4", String "text/javascript", String "application/javascript", String "text/x-typescript", String "application/typescript", String "text/x-python", String "text/x-java", String "text/x-c", String "text/x-c++", String "text/x-csharp", String "text/x-go", String "text/x-rust", String "text/x-ruby", String "text/x-php", String "text/x-swift", String "text/x-kotlin", String "text/x-shell", String "font/woff", String "font/woff2", String "font/ttf", String "font/otf"])], signatureShape = Nothing, signatureValues = Nothing}, Signature {signatureKind = ObjectKind, signatureRequired = ["yields", "mediaType"], signatureAllowed = Just ["yields", "mediaType", "replaces"], signatureFixed = [("yields", [String "anchored-text"]), ("mediaType", [String "application/pdf"])], signatureShape = Nothing, signatureValues = Nothing}], ConformanceHeldJobDescriptionYieldJobParams <$> parseJSON value)] value

instance ToJSON ConformanceHeldJobDescription where
  toJSON (ConformanceHeldJobDescriptionMarkJobParams value) = toJSON value
  toJSON (ConformanceHeldJobDescriptionYieldJobParams value) = toJSON value
