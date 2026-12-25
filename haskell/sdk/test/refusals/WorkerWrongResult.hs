module WorkerWrongResult where

import Xynolog.Types (Instrument, MarkJobResult, YieldJobResult)
import qualified Xynolog.Worker as Worker

wrongResult :: Worker.HeldJob MarkJobResult -> YieldJobResult -> Maybe [Instrument] -> IO ()
wrongResult = Worker.complete
