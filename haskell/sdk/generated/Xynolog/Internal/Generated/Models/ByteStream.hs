-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ByteStream (ByteStream) where

import Data.ByteString (ByteString)
import Streaming (Of, Stream)

type ByteStream = Stream (Of ByteString) IO ()
