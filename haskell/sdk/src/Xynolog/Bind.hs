module Xynolog.Bind (BindNamespace, BindNamespaceBody, BindNamespaceInitiate, BindNamespaceReportBodyError, newBind, body, initiate, reportBodyError) where

import Control.Monad (void)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.EventBus (EventBus)
import Xynolog.Internal.Generated.Namespaces (BindNamespaceBody, BindNamespaceInitiate, BindNamespaceReportBodyError)
import Xynolog.Internal.Local qualified as Local
import Xynolog.Types

data BindNamespace = BindNamespace Bus.Bus EventBus

newBind :: Bus.Bus -> EventBus -> BindNamespace
newBind = BindNamespace

body :: BindNamespace -> BindNamespaceBody
body (BindNamespace wire _) resource annotation operations instrument =
  void (Bus.request wire BindUpdateBodyOperation (BindUpdateBodyCommand {bindUpdateBodyCommandUserId = Nothing, bindUpdateBodyCommandInstrument = instrument, bindUpdateBodyCommandAnnotationId = annotation, bindUpdateBodyCommandOperations = operations, bindUpdateBodyCommandResourceId = resource}) Nothing)

initiate :: BindNamespace -> BindNamespaceInitiate
initiate (BindNamespace _ bus) input = Local.signal bus BindInitiate input NoScope

reportBodyError :: BindNamespace -> BindNamespaceReportBodyError
reportBodyError (BindNamespace _ bus) input = Local.signal bus BindBodyError input NoScope
