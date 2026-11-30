module Xynolog.Bind (BindNamespace, newBind, body, initiate, reportBodyError) where

import Control.Concurrent.STM (STM)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.EventBus (EventBus)
import Xynolog.Internal.Local qualified as Local
import Xynolog.Types

data BindNamespace = BindNamespace Bus.Bus EventBus

newBind :: Bus.Bus -> EventBus -> BindNamespace
newBind = BindNamespace

body :: BindNamespace -> ResourceId -> AnnotationId -> [BindBodyOperation] -> IO BindBodyUpdated
body (BindNamespace wire _) resource annotation operations =
  Bus.request wire BindUpdateBodyOperation (BindUpdateBodyCommand {bindUpdateBodyCommandUserId = Nothing, bindUpdateBodyCommandAnnotationId = annotation, bindUpdateBodyCommandOperations = operations, bindUpdateBodyCommandResourceId = resource}) Nothing

initiate :: BindNamespace -> BindInitiateCommand -> STM ()
initiate (BindNamespace _ bus) input = Local.signal bus BindInitiate input NoScope

reportBodyError :: BindNamespace -> ResourceErrorEvent -> STM ()
reportBodyError (BindNamespace _ bus) input = Local.signal bus BindBodyError input NoScope
