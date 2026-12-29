-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AnnotationAddedPayload (AnnotationAddedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Annotation
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AnnotationAddedPayload = AnnotationAddedPayload
  { annotationAddedPayloadAnnotation :: Annotation,
    annotationAddedPayloadContentChecksum :: Maybe Text,
    annotationAddedPayloadJobId :: Maybe JobId
  }
  deriving (Eq, Show)

instance FromJSON AnnotationAddedPayload where parseJSON = checked "AnnotationAddedPayload" $ withObject "AnnotationAddedPayload" (\fields -> AnnotationAddedPayload <$> (fields .: "annotation") <*> optional fields "contentChecksum" <*> optional fields "jobId")

instance ToJSON AnnotationAddedPayload where toJSON value = Object (KM.fromList (concat [[("annotation", toJSON (annotationAddedPayloadAnnotation value))], optionalPair "contentChecksum" (annotationAddedPayloadContentChecksum value), optionalPair "jobId" (annotationAddedPayloadJobId value)]))

instance Held AnnotationAddedPayload where heldAs _ = Component "AnnotationAddedPayload"
