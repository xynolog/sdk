module WorkerWrongResult where

import Xynolog.Types (Instrument, JobReply, MarkJobResult, YieldJobResult)
import qualified Xynolog.Worker as Worker

wrongResult :: Worker.HeldJob MarkJobResult -> YieldJobResult -> Maybe [Instrument] -> IO JobReply
wrongResult = Worker.complete
