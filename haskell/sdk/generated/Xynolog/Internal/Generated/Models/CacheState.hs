-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.CacheState (CacheState (..)) where

import Control.Exception (SomeException)

data CacheState v = CacheStatePending | CacheStateReady v | CacheStateFailed SomeException deriving (Show, Functor)
