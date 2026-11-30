-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PendingAnnotation (PendingAnnotation (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationSelector
import Xynolog.Internal.Generated.Models.Motivation
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data PendingAnnotation = PendingAnnotation
  { pendingAnnotationSelector :: AnnotationSelector,
    pendingAnnotationMotivation :: Motivation
  }
  deriving (Eq, Show)

instance FromJSON PendingAnnotation where parseJSON = checked "PendingAnnotation" $ withObject "PendingAnnotation" (\fields -> PendingAnnotation <$> (fields .: "selector") <*> (fields .: "motivation"))

instance ToJSON PendingAnnotation where toJSON value = Object (KM.fromList (concat [[("selector", toJSON (pendingAnnotationSelector value))], [("motivation", toJSON (pendingAnnotationMotivation value))]]))

instance Held PendingAnnotation where heldAs _ = Component "PendingAnnotation"
