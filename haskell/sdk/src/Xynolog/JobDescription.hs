-- | What a job was asked to do, by its type: a @mark@ job's 'MarkJobParams',
-- or a @yield@ job's 'YieldJobRequest', which has no @context@.
module Xynolog.JobDescription (JobRequest (..), jobDescription) where

import Xynolog.Internal.JobDescription
