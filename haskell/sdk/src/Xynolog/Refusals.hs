-- | What every SDK says of a value's first fault, in the words of
-- protocol/specs/src/client/fault-words.json. A 'Xynolog.Types.Fault' is the
-- way to the member the fault is at, and why it is one.
module Xynolog.Refusals
  ( said,
  )
where

import Xynolog.Internal.Generated.FaultSaid (said)
