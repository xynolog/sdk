module DelegateWrongResult where

import Xynolog.Client (Client, yield)
import Xynolog.Running (Running)
import Xynolog.Types (GenerationJobParams, JobEvent, MarkJobCompleteCommand)
import qualified Xynolog.Yield as Yield

bad :: Client -> GenerationJobParams -> IO (Running (JobEvent MarkJobCompleteCommand) MarkJobCompleteCommand)
bad client params = Yield.delegate (yield client) params Nothing
