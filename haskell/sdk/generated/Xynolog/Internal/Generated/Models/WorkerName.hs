-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkerName (WorkerName (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype WorkerName = WorkerName {workerNameValue :: Text} deriving (Eq, Show)

instance FromJSON WorkerName where parseJSON = checked "WorkerName" $ \value -> WorkerName <$> parseJSON value

instance ToJSON WorkerName where toJSON (WorkerName value) = toJSON value

instance Held WorkerName where heldAs _ = Component "WorkerName"
