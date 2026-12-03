-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ControlServiceGroups (ControlServiceGroups (..), ControlServiceGroupsGroupsItem (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.ServiceGroup
import Xynolog.Internal.Generated.Models.ServiceRole

data ControlServiceGroups = ControlServiceGroups
  { controlServiceGroupsComment :: Text,
    controlServiceGroupsGroups :: [ControlServiceGroupsGroupsItem]
  }
  deriving (Eq, Show)

instance FromJSON ControlServiceGroups where parseJSON = withObject "ControlServiceGroups" (\fields -> ControlServiceGroups <$> (fields .: "$comment") <*> (fields .: "groups"))

instance ToJSON ControlServiceGroups where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (controlServiceGroupsComment value))], [("groups", toJSON (controlServiceGroupsGroups value))]]))

data ControlServiceGroupsGroupsItem = ControlServiceGroupsGroupsItem
  { controlServiceGroupsGroupsItemGroup :: ServiceGroup,
    controlServiceGroupsGroupsItemRoles :: [ServiceRole]
  }
  deriving (Eq, Show)

instance FromJSON ControlServiceGroupsGroupsItem where parseJSON = withObject "ControlServiceGroupsGroupsItem" (\fields -> ControlServiceGroupsGroupsItem <$> (fields .: "group") <*> (fields .: "roles"))

instance ToJSON ControlServiceGroupsGroupsItem where toJSON value = Object (KM.fromList (concat [[("group", toJSON (controlServiceGroupsGroupsItemGroup value))], [("roles", toJSON (controlServiceGroupsGroupsItemRoles value))]]))
