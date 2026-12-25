-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Agent (Agent (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AgentPerson
import Xynolog.Internal.Generated.Models.AgentSoftware
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data Agent = AgentAgentPerson AgentPerson | AgentAgentSoftware AgentSoftware deriving (Eq, Show)

instance FromJSON Agent where parseJSON = checked "Agent" $ \value -> readMember "Agent" [([Signature {signatureKind = ObjectKind, signatureRequired = ["@type", "@id"], signatureAllowed = Just ["@type", "@id", "name"], signatureFixed = [("@type", [String "Person"])], signatureShape = Nothing, signatureValues = Nothing}], AgentAgentPerson <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["@type", "@id"], signatureAllowed = Just ["@type", "@id", "name"], signatureFixed = [("@type", [String "Software"])], signatureShape = Nothing, signatureValues = Nothing}], AgentAgentSoftware <$> parseJSON value)] value

instance ToJSON Agent where
  toJSON (AgentAgentPerson value) = toJSON value
  toJSON (AgentAgentSoftware value) = toJSON value

instance Held Agent where heldAs _ = Component "Agent"
