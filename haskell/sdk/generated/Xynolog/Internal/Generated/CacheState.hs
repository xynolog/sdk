-- Generated from protocol/specs/src/client/types/CacheState.json; do not edit.
-- Regenerate: make generate (codegen/lib/client_types/haskell.ml)
module Xynolog.Internal.Generated.CacheState (CacheState (..)) where

import Control.Exception (SomeException)

data CacheState v = Pending | Ready v | Failed SomeException deriving (Show, Functor)
