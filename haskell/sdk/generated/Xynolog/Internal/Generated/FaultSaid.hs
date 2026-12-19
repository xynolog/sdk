-- Generated from protocol/specs/src/client/fault-words.json; do not edit.
-- Regenerate: make generate (codegen/lib/fault_words/haskell.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.FaultSaid (said) where

import Data.Text (Text)
import Xynolog.Internal.Generated.Models.Fault (Fault (..))
import Xynolog.Internal.Generated.Models.FrameRefusalReason (FrameRefusalReason (..))

-- | What every SDK says of the fault, in the words of protocol\/specs\/src\/client\/fault-words.json.
said :: Fault -> Text
said (Fault way FrameRefusalReasonLacks) = "it has no `" <> way <> "`"
said (Fault "" FrameRefusalReasonMalformed) = "it is malformed"
said (Fault way FrameRefusalReasonMalformed) = "its `" <> way <> "` is malformed"
