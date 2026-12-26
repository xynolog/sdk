-- Generated from protocol/specs/src/archivist/conversation-file-cases.json; do not edit.
-- Regenerate: make generate (codegen/lib/gateway_http/haskell.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.GivenTextFormat (givenTextFormat) where

import Data.Text (Text)
import Xynolog.Types (GivenTextKind (..))

-- | The media type a text a model is given is sent as, by which text it is: what the knowledge base keeps it as.
givenTextFormat :: GivenTextKind -> Text
givenTextFormat GivenTextKindInstructions = "text/plain"
givenTextFormat GivenTextKindToolDefinitions = "application/json"
