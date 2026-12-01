-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE NoFieldSelectors #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ByteSource (ByteSource (..)) where

import Data.Int (Int64)
import Network.HTTP.Client (GivesPopper)

data ByteSource
  = -- | Bytes the host holds, as a file: the SDK opens and reads it, from the first byte, each time it is sent. Their length is the file's size when a sending opens it.
    Held FilePath
  | -- | Bytes the SDK opens and reads, from the first byte, each time they are sent.
    Produced
      { byteSourceLength :: Maybe Int64,
        byteSourceOpen :: GivesPopper ()
      }
