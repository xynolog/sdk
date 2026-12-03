-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Root (Root (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.CodespaceRoot
import Xynolog.Internal.Generated.Models.LocalRoot
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data Root = RootLocalRoot LocalRoot | RootCodespaceRoot CodespaceRoot deriving (Eq, Show)

instance FromJSON Root where parseJSON = checked "Root" $ \value -> readMember "Root" [([Signature {signatureKind = ObjectKind, signatureRequired = ["placement", "path", "present", "registered", "running"], signatureAllowed = Just ["placement", "path", "present", "current", "registered", "running", "lastUsed", "did", "siteName", "identityError", "config", "configs"], signatureFixed = [("placement", [String "local"]), ("current", [String "cwd", String "xynolog-root"])], signatureShape = Nothing, signatureValues = Nothing}], RootLocalRoot <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["placement", "repo", "codespace", "registered", "running"], signatureAllowed = Just ["placement", "repo", "codespace", "registered", "running", "did", "siteName", "codespaceState", "forwardPort", "forwarded", "reachable"], signatureFixed = [("placement", [String "codespace"])], signatureShape = Nothing, signatureValues = Nothing}], RootCodespaceRoot <$> parseJSON value)] value

instance ToJSON Root where
  toJSON (RootLocalRoot value) = toJSON value
  toJSON (RootCodespaceRoot value) = toJSON value

instance Held Root where heldAs _ = Component "Root"
