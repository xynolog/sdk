-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ByteSource (ByteSource (..)) where

import Data.Int (Int64)
import Network.HTTP.Client (GivesPopper)

data ByteSource = ByteSource
  { byteSourceLength :: Maybe Int64,
    byteSourceOpen :: GivesPopper ()
  }
