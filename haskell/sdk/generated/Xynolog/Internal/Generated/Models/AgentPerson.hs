-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AgentPerson (AgentPerson (..), AgentPersonType (..), agentPersonTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AgentPerson = AgentPerson
  { agentPersonType :: AgentPersonType,
    agentPersonId :: Text,
    agentPersonName :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON AgentPerson where parseJSON = checked "AgentPerson" $ withObject "AgentPerson" (\fields -> AgentPerson <$> (fields .: "@type") <*> (fields .: "@id") <*> optional fields "name")

instance ToJSON AgentPerson where toJSON value = Object (KM.fromList (concat [[("@type", toJSON (agentPersonType value))], [("@id", toJSON (agentPersonId value))], optionalPair "name" (agentPersonName value)]))

instance Held AgentPerson where heldAs _ = Component "AgentPerson"

data AgentPersonType = AgentPersonTypePerson deriving (Eq, Show)

instance FromJSON AgentPersonType where parseJSON = \value -> if value == String "Person" then pure AgentPersonTypePerson else fail "unknown enumeration member"

instance ToJSON AgentPersonType where toJSON AgentPersonTypePerson = String "Person"

agentPersonTypeText :: AgentPersonType -> Text
agentPersonTypeText AgentPersonTypePerson = "Person"
