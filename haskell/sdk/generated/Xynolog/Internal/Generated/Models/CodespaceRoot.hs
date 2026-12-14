-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.CodespaceRoot (CodespaceRoot (..), CodespaceRootPlacement (..), codespaceRootPlacementText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.KbDid
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data CodespaceRoot = CodespaceRoot
  { codespaceRootPlacement :: CodespaceRootPlacement,
    codespaceRootRepo :: Text,
    codespaceRootCodespace :: Text,
    codespaceRootRegistered :: Bool,
    codespaceRootRunning :: Bool,
    codespaceRootDid :: Maybe KbDid,
    codespaceRootSiteName :: Maybe Text,
    codespaceRootCodespaceState :: Maybe Text,
    codespaceRootForwardPort :: Maybe Integer,
    codespaceRootForwarded :: Maybe Bool,
    codespaceRootReachable :: Maybe Bool
  }
  deriving (Eq, Show)

instance FromJSON CodespaceRoot where parseJSON = checked "CodespaceRoot" $ withObject "CodespaceRoot" (\fields -> CodespaceRoot <$> (fields .: "placement") <*> (fields .: "repo") <*> (fields .: "codespace") <*> (fields .: "registered") <*> (fields .: "running") <*> optional fields "did" <*> optional fields "siteName" <*> optional fields "codespaceState" <*> optional fields "forwardPort" <*> optional fields "forwarded" <*> optional fields "reachable")

instance ToJSON CodespaceRoot where toJSON value = Object (KM.fromList (concat [[("placement", toJSON (codespaceRootPlacement value))], [("repo", toJSON (codespaceRootRepo value))], [("codespace", toJSON (codespaceRootCodespace value))], [("registered", toJSON (codespaceRootRegistered value))], [("running", toJSON (codespaceRootRunning value))], optionalPair "did" (codespaceRootDid value), optionalPair "siteName" (codespaceRootSiteName value), optionalPair "codespaceState" (codespaceRootCodespaceState value), optionalPair "forwardPort" (codespaceRootForwardPort value), optionalPair "forwarded" (codespaceRootForwarded value), optionalPair "reachable" (codespaceRootReachable value)]))

instance Held CodespaceRoot where heldAs _ = Component "CodespaceRoot"

data CodespaceRootPlacement = CodespaceRootPlacementCodespace deriving (Eq, Show)

instance FromJSON CodespaceRootPlacement where parseJSON = \value -> if value == String "codespace" then pure CodespaceRootPlacementCodespace else fail "unknown enumeration member"

instance ToJSON CodespaceRootPlacement where toJSON CodespaceRootPlacementCodespace = String "codespace"

codespaceRootPlacementText :: CodespaceRootPlacement -> Text
codespaceRootPlacementText CodespaceRootPlacementCodespace = "codespace"
