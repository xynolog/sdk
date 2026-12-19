-- Generated from protocol/specs/src/client/fault-words.json; do not edit.
-- Regenerate: make generate (codegen/lib/fault_words/haskell.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.FaultSaid (faultSaid) where

import Data.Text (Text)
import Xynolog.Internal.Generated.Models.Fault (Fault (..))
import Xynolog.Internal.Generated.Models.FrameRefusalReason (FrameRefusalReason (..))

-- | What every SDK says of the fault, in the words of protocol\/specs\/src\/client\/fault-words.json.
faultSaid :: Fault -> Text
faultSaid (Fault way FrameRefusalReasonLacks) = "it has no `" <> way <> "`"
faultSaid (Fault "" FrameRefusalReasonMalformed) = "it is malformed"
faultSaid (Fault way FrameRefusalReasonMalformed) = "its `" <> way <> "` is malformed"
