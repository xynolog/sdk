-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AnnotationsMade (AnnotationsMade (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AnnotationsMade = AnnotationsMade
  { annotationsMadeAnnotations :: Integer
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsMade where parseJSON = checked "AnnotationsMade" $ withObject "AnnotationsMade" (\fields -> AnnotationsMade <$> (fields .: "annotations"))

instance ToJSON AnnotationsMade where toJSON value = Object (KM.fromList (concat [[("annotations", toJSON (annotationsMadeAnnotations value))]]))

instance Held AnnotationsMade where heldAs _ = Component "AnnotationsMade"
