-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Runtime (Runtime (..), runtimeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data Runtime = RuntimeContainer | RuntimePodman | RuntimeDocker deriving (Eq, Show)

instance FromJSON Runtime where parseJSON = checked "Runtime" $ \value -> if value == String "container" then pure RuntimeContainer else if value == String "podman" then pure RuntimePodman else if value == String "docker" then pure RuntimeDocker else fail "unknown enumeration member"

instance ToJSON Runtime where
  toJSON RuntimeContainer = String "container"
  toJSON RuntimePodman = String "podman"
  toJSON RuntimeDocker = String "docker"

runtimeText :: Runtime -> Text
runtimeText RuntimeContainer = "container"
runtimeText RuntimePodman = "podman"
runtimeText RuntimeDocker = "docker"

instance Held Runtime where heldAs _ = Component "Runtime"
