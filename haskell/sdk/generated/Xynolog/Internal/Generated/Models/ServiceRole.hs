-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ServiceRole (ServiceRole (..), serviceRoleText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ServiceRole = ServiceRoleGateway | ServiceRoleArchivist | ServiceRoleDispatcher | ServiceRoleMessaging | ServiceRoleLibrarian | ServiceRoleSmelter | ServiceRoleWeaver | ServiceRoleGraph | ServiceRoleVectors | ServiceRoleIdentity | ServiceRoleIdentityStore | ServiceRoleBrowser | ServiceRoleWorker | ServiceRoleInference | ServiceRoleEmbedding | ServiceRoleCollector | ServiceRoleTraces | ServiceRoleMetrics deriving (Eq, Show)

instance FromJSON ServiceRole where parseJSON = checked "ServiceRole" $ \value -> if value == String "gateway" then pure ServiceRoleGateway else if value == String "archivist" then pure ServiceRoleArchivist else if value == String "dispatcher" then pure ServiceRoleDispatcher else if value == String "messaging" then pure ServiceRoleMessaging else if value == String "librarian" then pure ServiceRoleLibrarian else if value == String "smelter" then pure ServiceRoleSmelter else if value == String "weaver" then pure ServiceRoleWeaver else if value == String "graph" then pure ServiceRoleGraph else if value == String "vectors" then pure ServiceRoleVectors else if value == String "identity" then pure ServiceRoleIdentity else if value == String "identity-store" then pure ServiceRoleIdentityStore else if value == String "browser" then pure ServiceRoleBrowser else if value == String "worker" then pure ServiceRoleWorker else if value == String "inference" then pure ServiceRoleInference else if value == String "embedding" then pure ServiceRoleEmbedding else if value == String "collector" then pure ServiceRoleCollector else if value == String "traces" then pure ServiceRoleTraces else if value == String "metrics" then pure ServiceRoleMetrics else fail "unknown enumeration member"

instance ToJSON ServiceRole where
  toJSON ServiceRoleGateway = String "gateway"
  toJSON ServiceRoleArchivist = String "archivist"
  toJSON ServiceRoleDispatcher = String "dispatcher"
  toJSON ServiceRoleMessaging = String "messaging"
  toJSON ServiceRoleLibrarian = String "librarian"
  toJSON ServiceRoleSmelter = String "smelter"
  toJSON ServiceRoleWeaver = String "weaver"
  toJSON ServiceRoleGraph = String "graph"
  toJSON ServiceRoleVectors = String "vectors"
  toJSON ServiceRoleIdentity = String "identity"
  toJSON ServiceRoleIdentityStore = String "identity-store"
  toJSON ServiceRoleBrowser = String "browser"
  toJSON ServiceRoleWorker = String "worker"
  toJSON ServiceRoleInference = String "inference"
  toJSON ServiceRoleEmbedding = String "embedding"
  toJSON ServiceRoleCollector = String "collector"
  toJSON ServiceRoleTraces = String "traces"
  toJSON ServiceRoleMetrics = String "metrics"

serviceRoleText :: ServiceRole -> Text
serviceRoleText ServiceRoleGateway = "gateway"
serviceRoleText ServiceRoleArchivist = "archivist"
serviceRoleText ServiceRoleDispatcher = "dispatcher"
serviceRoleText ServiceRoleMessaging = "messaging"
serviceRoleText ServiceRoleLibrarian = "librarian"
serviceRoleText ServiceRoleSmelter = "smelter"
serviceRoleText ServiceRoleWeaver = "weaver"
serviceRoleText ServiceRoleGraph = "graph"
serviceRoleText ServiceRoleVectors = "vectors"
serviceRoleText ServiceRoleIdentity = "identity"
serviceRoleText ServiceRoleIdentityStore = "identity-store"
serviceRoleText ServiceRoleBrowser = "browser"
serviceRoleText ServiceRoleWorker = "worker"
serviceRoleText ServiceRoleInference = "inference"
serviceRoleText ServiceRoleEmbedding = "embedding"
serviceRoleText ServiceRoleCollector = "collector"
serviceRoleText ServiceRoleTraces = "traces"
serviceRoleText ServiceRoleMetrics = "metrics"

instance Held ServiceRole where heldAs _ = Component "ServiceRole"
