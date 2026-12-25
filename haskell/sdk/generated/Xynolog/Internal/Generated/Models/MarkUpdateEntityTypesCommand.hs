-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MarkUpdateEntityTypesCommand (MarkUpdateEntityTypesCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MarkUpdateEntityTypesCommand = MarkUpdateEntityTypesCommand
  { markUpdateEntityTypesCommandResourceId :: ResourceId,
    markUpdateEntityTypesCommandUserId :: Maybe UserId,
    markUpdateEntityTypesCommandInstrument :: Maybe [Instrument],
    markUpdateEntityTypesCommandCurrentEntityTypes :: [Text],
    markUpdateEntityTypesCommandUpdatedEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON MarkUpdateEntityTypesCommand where parseJSON = checked "MarkUpdateEntityTypesCommand" $ withObject "MarkUpdateEntityTypesCommand" (\fields -> MarkUpdateEntityTypesCommand <$> (fields .: "resourceId") <*> optional fields "_userId" <*> optional fields "instrument" <*> (fields .: "currentEntityTypes") <*> (fields .: "updatedEntityTypes"))

instance ToJSON MarkUpdateEntityTypesCommand where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (markUpdateEntityTypesCommandResourceId value))], optionalPair "_userId" (markUpdateEntityTypesCommandUserId value), optionalPair "instrument" (markUpdateEntityTypesCommandInstrument value), [("currentEntityTypes", toJSON (markUpdateEntityTypesCommandCurrentEntityTypes value))], [("updatedEntityTypes", toJSON (markUpdateEntityTypesCommandUpdatedEntityTypes value))]]))

instance Held MarkUpdateEntityTypesCommand where heldAs _ = Component "MarkUpdateEntityTypesCommand"
