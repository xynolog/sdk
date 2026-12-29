-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AnchoredTextJobDone (AnchoredTextJobDone (..), AnchoredTextJobDoneAnchoredText (..), anchoredTextJobDoneAnchoredTextText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AnchoredTextJobDone = AnchoredTextJobDone
  { anchoredTextJobDoneAnchoredText :: AnchoredTextJobDoneAnchoredText,
    anchoredTextJobDoneContentChecksum :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON AnchoredTextJobDone where parseJSON = checked "AnchoredTextJobDone" $ withObject "AnchoredTextJobDone" (\fields -> AnchoredTextJobDone <$> (fields .: "anchoredText") <*> optional fields "contentChecksum")

instance ToJSON AnchoredTextJobDone where toJSON value = Object (KM.fromList (concat [[("anchoredText", toJSON (anchoredTextJobDoneAnchoredText value))], optionalPair "contentChecksum" (anchoredTextJobDoneContentChecksum value)]))

instance Held AnchoredTextJobDone where heldAs _ = Component "AnchoredTextJobDone"

data AnchoredTextJobDoneAnchoredText = AnchoredTextJobDoneAnchoredTextAdded | AnchoredTextJobDoneAnchoredTextOtherMediaType | AnchoredTextJobDoneAnchoredTextAlreadyThere | AnchoredTextJobDoneAnchoredTextContentUnrecorded deriving (Eq, Show)

instance FromJSON AnchoredTextJobDoneAnchoredText where parseJSON = \value -> if value == String "added" then pure AnchoredTextJobDoneAnchoredTextAdded else if value == String "other-media-type" then pure AnchoredTextJobDoneAnchoredTextOtherMediaType else if value == String "already-there" then pure AnchoredTextJobDoneAnchoredTextAlreadyThere else if value == String "content-unrecorded" then pure AnchoredTextJobDoneAnchoredTextContentUnrecorded else fail "unknown enumeration member"

instance ToJSON AnchoredTextJobDoneAnchoredText where
  toJSON AnchoredTextJobDoneAnchoredTextAdded = String "added"
  toJSON AnchoredTextJobDoneAnchoredTextOtherMediaType = String "other-media-type"
  toJSON AnchoredTextJobDoneAnchoredTextAlreadyThere = String "already-there"
  toJSON AnchoredTextJobDoneAnchoredTextContentUnrecorded = String "content-unrecorded"

anchoredTextJobDoneAnchoredTextText :: AnchoredTextJobDoneAnchoredText -> Text
anchoredTextJobDoneAnchoredTextText AnchoredTextJobDoneAnchoredTextAdded = "added"
anchoredTextJobDoneAnchoredTextText AnchoredTextJobDoneAnchoredTextOtherMediaType = "other-media-type"
anchoredTextJobDoneAnchoredTextText AnchoredTextJobDoneAnchoredTextAlreadyThere = "already-there"
anchoredTextJobDoneAnchoredTextText AnchoredTextJobDoneAnchoredTextContentUnrecorded = "content-unrecorded"
