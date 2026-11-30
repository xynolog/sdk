-- | Typed job lifecycle reports and job-following failures.
module Xynolog.Delegation (JobError (..), delegationFailureOf, deriveStallDeadlineMs) where

import Xynolog.Internal.Delegation
