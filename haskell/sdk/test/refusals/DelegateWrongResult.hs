module DelegateWrongResult where

import Xynolog.Client (Client, yield)
import Xynolog.Running (Running)
import Xynolog.Types (GenerationJobParams, Job, YieldJobResult)
import qualified Xynolog.Yield as Yield

bad :: Client -> GenerationJobParams -> IO (Running Job YieldJobResult)
bad client params = Yield.delegate (yield client) params Nothing
