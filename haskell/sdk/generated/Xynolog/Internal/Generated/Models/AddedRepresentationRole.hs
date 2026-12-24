-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AddedRepresentationRole (AddedRepresentationRole (..), addedRepresentationRoleText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AddedRepresentationRole = AddedRepresentationRoleSource | AddedRepresentationRoleThumbnail | AddedRepresentationRolePreview | AddedRepresentationRoleOptimized | AddedRepresentationRoleOther deriving (Eq, Show)

instance FromJSON AddedRepresentationRole where parseJSON = checked "AddedRepresentationRole" $ \value -> if value == String "source" then pure AddedRepresentationRoleSource else if value == String "thumbnail" then pure AddedRepresentationRoleThumbnail else if value == String "preview" then pure AddedRepresentationRolePreview else if value == String "optimized" then pure AddedRepresentationRoleOptimized else if value == String "other" then pure AddedRepresentationRoleOther else fail "unknown enumeration member"

instance ToJSON AddedRepresentationRole where
  toJSON AddedRepresentationRoleSource = String "source"
  toJSON AddedRepresentationRoleThumbnail = String "thumbnail"
  toJSON AddedRepresentationRolePreview = String "preview"
  toJSON AddedRepresentationRoleOptimized = String "optimized"
  toJSON AddedRepresentationRoleOther = String "other"

addedRepresentationRoleText :: AddedRepresentationRole -> Text
addedRepresentationRoleText AddedRepresentationRoleSource = "source"
addedRepresentationRoleText AddedRepresentationRoleThumbnail = "thumbnail"
addedRepresentationRoleText AddedRepresentationRolePreview = "preview"
addedRepresentationRoleText AddedRepresentationRoleOptimized = "optimized"
addedRepresentationRoleText AddedRepresentationRoleOther = "other"

instance Held AddedRepresentationRole where heldAs _ = Component "AddedRepresentationRole"
