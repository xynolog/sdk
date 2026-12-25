-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MarkDeleteCommand (MarkDeleteCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationId
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MarkDeleteCommand = MarkDeleteCommand
  { markDeleteCommandUserId :: Maybe UserId,
    markDeleteCommandInstrument :: Maybe [Instrument],
    markDeleteCommandAnnotationId :: AnnotationId,
    markDeleteCommandResourceId :: Maybe ResourceId
  }
  deriving (Eq, Show)

instance FromJSON MarkDeleteCommand where parseJSON = checked "MarkDeleteCommand" $ withObject "MarkDeleteCommand" (\fields -> MarkDeleteCommand <$> optional fields "_userId" <*> optional fields "instrument" <*> (fields .: "annotationId") <*> optional fields "resourceId")

instance ToJSON MarkDeleteCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (markDeleteCommandUserId value), optionalPair "instrument" (markDeleteCommandInstrument value), [("annotationId", toJSON (markDeleteCommandAnnotationId value))], optionalPair "resourceId" (markDeleteCommandResourceId value)]))

instance Held MarkDeleteCommand where heldAs _ = Component "MarkDeleteCommand"
