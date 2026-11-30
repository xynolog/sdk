-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ResourceRepresentationStream (ResourceRepresentationStream (..)) where

import Data.Text (Text)
import Xynolog.Internal.Generated.Models.ByteStream

data ResourceRepresentationStream = ResourceRepresentationStream
  { resourceRepresentationStreamStream :: ByteStream,
    resourceRepresentationStreamContentType :: Text
  }
