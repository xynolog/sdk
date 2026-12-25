-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AgentSoftware (AgentSoftware (..), AgentSoftwareType (..), agentSoftwareTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AgentSoftware = AgentSoftware
  { agentSoftwareType :: AgentSoftwareType,
    agentSoftwareId :: Text,
    agentSoftwareName :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON AgentSoftware where parseJSON = checked "AgentSoftware" $ withObject "AgentSoftware" (\fields -> AgentSoftware <$> (fields .: "@type") <*> (fields .: "@id") <*> optional fields "name")

instance ToJSON AgentSoftware where toJSON value = Object (KM.fromList (concat [[("@type", toJSON (agentSoftwareType value))], [("@id", toJSON (agentSoftwareId value))], optionalPair "name" (agentSoftwareName value)]))

instance Held AgentSoftware where heldAs _ = Component "AgentSoftware"

data AgentSoftwareType = AgentSoftwareTypeSoftware deriving (Eq, Show)

instance FromJSON AgentSoftwareType where parseJSON = \value -> if value == String "Software" then pure AgentSoftwareTypeSoftware else fail "unknown enumeration member"

instance ToJSON AgentSoftwareType where toJSON AgentSoftwareTypeSoftware = String "Software"

agentSoftwareTypeText :: AgentSoftwareType -> Text
agentSoftwareTypeText AgentSoftwareTypeSoftware = "Software"
