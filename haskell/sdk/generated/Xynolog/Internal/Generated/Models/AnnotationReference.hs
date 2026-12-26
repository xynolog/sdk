-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AnnotationReference (AnnotationReference (..), AnnotationReferenceKind (..), annotationReferenceKindText, AnnotationReferenceTarget (..), AnnotationReferenceTargetSelector (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationId
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AnnotationReference = AnnotationReference
  { annotationReferenceKind :: AnnotationReferenceKind,
    annotationReferenceId :: AnnotationId,
    annotationReferenceResourceName :: Maybe Text,
    annotationReferenceTarget :: AnnotationReferenceTarget
  }
  deriving (Eq, Show)

instance FromJSON AnnotationReference where parseJSON = checked "AnnotationReference" $ withObject "AnnotationReference" (\fields -> AnnotationReference <$> (fields .: "kind") <*> (fields .: "id") <*> optional fields "resourceName" <*> (fields .: "target"))

instance ToJSON AnnotationReference where toJSON value = Object (KM.fromList (concat [[("kind", toJSON (annotationReferenceKind value))], [("id", toJSON (annotationReferenceId value))], optionalPair "resourceName" (annotationReferenceResourceName value), [("target", toJSON (annotationReferenceTarget value))]]))

instance Held AnnotationReference where heldAs _ = Component "AnnotationReference"

data AnnotationReferenceKind = AnnotationReferenceKindAnnotation deriving (Eq, Show)

instance FromJSON AnnotationReferenceKind where parseJSON = \value -> if value == String "annotation" then pure AnnotationReferenceKindAnnotation else fail "unknown enumeration member"

instance ToJSON AnnotationReferenceKind where toJSON AnnotationReferenceKindAnnotation = String "annotation"

annotationReferenceKindText :: AnnotationReferenceKind -> Text
annotationReferenceKindText AnnotationReferenceKindAnnotation = "annotation"

data AnnotationReferenceTarget = AnnotationReferenceTarget
  { annotationReferenceTargetSource :: ResourceId,
    annotationReferenceTargetSelector :: AnnotationReferenceTargetSelector
  }
  deriving (Eq, Show)

instance FromJSON AnnotationReferenceTarget where parseJSON = withObject "AnnotationReferenceTarget" (\fields -> AnnotationReferenceTarget <$> (fields .: "source") <*> (fields .: "selector"))

instance ToJSON AnnotationReferenceTarget where toJSON value = Object (KM.fromList (concat [[("source", toJSON (annotationReferenceTargetSource value))], [("selector", toJSON (annotationReferenceTargetSelector value))]]))

data AnnotationReferenceTargetSelector = AnnotationReferenceTargetSelector
  { annotationReferenceTargetSelectorExact :: Text
  }
  deriving (Eq, Show)

instance FromJSON AnnotationReferenceTargetSelector where parseJSON = withObject "AnnotationReferenceTargetSelector" (\fields -> AnnotationReferenceTargetSelector <$> (fields .: "exact"))

instance ToJSON AnnotationReferenceTargetSelector where toJSON value = Object (KM.fromList (concat [[("exact", toJSON (annotationReferenceTargetSelectorExact value))]]))
