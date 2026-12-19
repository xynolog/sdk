-- Generated from protocol/specs/src/client/fault-words.json; do not edit.
-- Regenerate: make generate (codegen/lib/fault_words/haskell.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.FaultSaidRows (faultSaidRows) where

import Data.Text (Text)
import Xynolog.Internal.Generated.Models.Fault (Fault (..))
import Xynolog.Internal.Generated.Models.FrameRefusalReason (FrameRefusalReason (..))

-- | Each kind of fault, its member the placeholder the table writes for one, with what the table says of it.
faultSaidRows :: [(Fault, Text)]
faultSaidRows = [(Fault "{member}" FrameRefusalReasonLacks, "it has no `{member}`"), (Fault "{member}" FrameRefusalReasonMalformed, "its `{member}` is malformed"), (Fault "" FrameRefusalReasonMalformed, "it is malformed")]
