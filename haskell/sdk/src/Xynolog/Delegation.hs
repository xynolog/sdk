-- | Typed job lifecycle reports and job-following failures.
module Xynolog.Delegation (JobEvent (..), UploadEvent (..), JobError (..), delegationFailureOf, deriveStallDeadlineMs) where

import Xynolog.Internal.Delegation
