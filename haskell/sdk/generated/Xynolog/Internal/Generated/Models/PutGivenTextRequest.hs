-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PutGivenTextRequest (PutGivenTextRequest (..)) where

import Xynolog.Internal.Generated.Models.ByteSource
import Xynolog.Internal.Generated.Models.GivenTextKind

data PutGivenTextRequest = PutGivenTextRequest
  { putGivenTextRequestMadeAs :: GivenTextKind,
    putGivenTextRequestFile :: ByteSource
  }
