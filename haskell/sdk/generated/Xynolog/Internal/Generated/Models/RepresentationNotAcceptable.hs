-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RepresentationNotAcceptable (RepresentationNotAcceptable (..), RepresentationNotAcceptableCode (..), representationNotAcceptableCodeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RepresentationNotAcceptable = RepresentationNotAcceptable
  { representationNotAcceptableError :: Text,
    representationNotAcceptableCode :: RepresentationNotAcceptableCode,
    representationNotAcceptableHint :: Maybe Text,
    representationNotAcceptableDetails :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON RepresentationNotAcceptable where parseJSON = checked "RepresentationNotAcceptable" $ withObject "RepresentationNotAcceptable" (\fields -> RepresentationNotAcceptable <$> (fields .: "error") <*> (fields .: "code") <*> optional fields "hint" <*> optional fields "details")

instance ToJSON RepresentationNotAcceptable where toJSON value = Object (KM.fromList (concat [[("error", toJSON (representationNotAcceptableError value))], [("code", toJSON (representationNotAcceptableCode value))], optionalPair "hint" (representationNotAcceptableHint value), optionalPair "details" (representationNotAcceptableDetails value)]))

instance Held RepresentationNotAcceptable where heldAs _ = Component "RepresentationNotAcceptable"

data RepresentationNotAcceptableCode = RepresentationNotAcceptableCodeNotYet | RepresentationNotAcceptableCodeNoSuchType deriving (Eq, Show)

instance FromJSON RepresentationNotAcceptableCode where parseJSON = \value -> if value == String "not-yet" then pure RepresentationNotAcceptableCodeNotYet else if value == String "no-such-type" then pure RepresentationNotAcceptableCodeNoSuchType else fail "unknown enumeration member"

instance ToJSON RepresentationNotAcceptableCode where
  toJSON RepresentationNotAcceptableCodeNotYet = String "not-yet"
  toJSON RepresentationNotAcceptableCodeNoSuchType = String "no-such-type"

representationNotAcceptableCodeText :: RepresentationNotAcceptableCode -> Text
representationNotAcceptableCodeText RepresentationNotAcceptableCodeNotYet = "not-yet"
representationNotAcceptableCodeText RepresentationNotAcceptableCodeNoSuchType = "no-such-type"
