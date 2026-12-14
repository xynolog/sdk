-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LocalRoot (LocalRoot (..), LocalRootCurrent (..), localRootCurrentText, LocalRootPlacement (..), localRootPlacementText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.KbDid
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data LocalRoot = LocalRoot
  { localRootPlacement :: LocalRootPlacement,
    localRootPath :: Text,
    localRootPresent :: Bool,
    localRootCurrent :: Maybe LocalRootCurrent,
    localRootRegistered :: Bool,
    localRootRecorded :: Bool,
    localRootLastUsed :: Maybe Text,
    localRootDid :: Maybe KbDid,
    localRootSiteName :: Maybe Text,
    localRootIdentityError :: Maybe Text,
    localRootConfig :: Maybe Text,
    localRootConfigs :: Maybe [Text]
  }
  deriving (Eq, Show)

instance FromJSON LocalRoot where parseJSON = checked "LocalRoot" $ withObject "LocalRoot" (\fields -> LocalRoot <$> (fields .: "placement") <*> (fields .: "path") <*> (fields .: "present") <*> optional fields "current" <*> (fields .: "registered") <*> (fields .: "recorded") <*> optional fields "lastUsed" <*> optional fields "did" <*> optional fields "siteName" <*> optional fields "identityError" <*> optional fields "config" <*> optional fields "configs")

instance ToJSON LocalRoot where toJSON value = Object (KM.fromList (concat [[("placement", toJSON (localRootPlacement value))], [("path", toJSON (localRootPath value))], [("present", toJSON (localRootPresent value))], optionalPair "current" (localRootCurrent value), [("registered", toJSON (localRootRegistered value))], [("recorded", toJSON (localRootRecorded value))], optionalPair "lastUsed" (localRootLastUsed value), optionalPair "did" (localRootDid value), optionalPair "siteName" (localRootSiteName value), optionalPair "identityError" (localRootIdentityError value), optionalPair "config" (localRootConfig value), optionalPair "configs" (localRootConfigs value)]))

instance Held LocalRoot where heldAs _ = Component "LocalRoot"

data LocalRootCurrent = LocalRootCurrentCwd | LocalRootCurrentXynologRoot deriving (Eq, Show)

instance FromJSON LocalRootCurrent where parseJSON = \value -> if value == String "cwd" then pure LocalRootCurrentCwd else if value == String "xynolog-root" then pure LocalRootCurrentXynologRoot else fail "unknown enumeration member"

instance ToJSON LocalRootCurrent where
  toJSON LocalRootCurrentCwd = String "cwd"
  toJSON LocalRootCurrentXynologRoot = String "xynolog-root"

localRootCurrentText :: LocalRootCurrent -> Text
localRootCurrentText LocalRootCurrentCwd = "cwd"
localRootCurrentText LocalRootCurrentXynologRoot = "xynolog-root"

data LocalRootPlacement = LocalRootPlacementLocal deriving (Eq, Show)

instance FromJSON LocalRootPlacement where parseJSON = \value -> if value == String "local" then pure LocalRootPlacementLocal else fail "unknown enumeration member"

instance ToJSON LocalRootPlacement where toJSON LocalRootPlacementLocal = String "local"

localRootPlacementText :: LocalRootPlacement -> Text
localRootPlacementText LocalRootPlacementLocal = "local"
