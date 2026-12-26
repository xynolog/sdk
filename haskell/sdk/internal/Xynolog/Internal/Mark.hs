module Xynolog.Internal.Mark (MarkNamespace, newMark, annotation, delete, archive, unarchive, updateEntityTypes, nameConversation, delegate, request, submit, reportDeleteError) where

import Control.Monad (void)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels hiding (MarkCreateRequest)
import Xynolog.Internal.DelegatedVerbs qualified as Verb
import Xynolog.Internal.Delegation qualified as Delegation
import Xynolog.Internal.Generated.Namespaces (MarkNamespaceAnnotation, MarkNamespaceArchive, MarkNamespaceDelegate, MarkNamespaceDelete, MarkNamespaceNameConversation, MarkNamespaceReportDeleteError, MarkNamespaceRequest, MarkNamespaceSubmit, MarkNamespaceUnarchive, MarkNamespaceUpdateEntityTypes)
import Xynolog.Internal.Local qualified as Local
import Xynolog.Internal.Transport qualified as LocalBus
import Xynolog.Types

data MarkNamespace = MarkNamespace Bus.Bus LocalBus.EventBus Delegation.Follower

newMark :: Bus.Bus -> LocalBus.EventBus -> Delegation.Follower -> MarkNamespace
newMark = MarkNamespace

annotation :: MarkNamespace -> MarkNamespaceAnnotation
annotation (MarkNamespace wire _ _) input instrument =
  markCreateOkResponse
    <$> Bus.request wire MarkCreateRequestOperation (MarkCreateRequest {markCreateRequestRequest = input, markCreateRequestInstrument = instrument, markCreateRequestResourceId = (annotationTargetSource (createAnnotationRequestTarget input))}) Nothing

delete :: MarkNamespace -> MarkNamespaceDelete
delete (MarkNamespace wire _ _) resource mark instrument =
  void (Bus.request wire MarkDeleteOperation (MarkDeleteCommand {markDeleteCommandUserId = Nothing, markDeleteCommandInstrument = instrument, markDeleteCommandAnnotationId = mark, markDeleteCommandResourceId = Just resource}) Nothing)

archive :: MarkNamespace -> MarkNamespaceArchive
archive (MarkNamespace wire _ _) resource instrument =
  void (Bus.request wire MarkArchiveOperation (MarkArchiveCommand {markArchiveCommandUserId = Nothing, markArchiveCommandInstrument = instrument, markArchiveCommandResourceId = resource}) Nothing)

unarchive :: MarkNamespace -> MarkNamespaceUnarchive
unarchive (MarkNamespace wire _ _) resource instrument =
  void (Bus.request wire MarkUnarchiveOperation (MarkUnarchiveCommand {markUnarchiveCommandUserId = Nothing, markUnarchiveCommandInstrument = instrument, markUnarchiveCommandResourceId = resource}) Nothing)

updateEntityTypes :: MarkNamespace -> MarkNamespaceUpdateEntityTypes
updateEntityTypes (MarkNamespace wire _ _) resource current updated instrument =
  void (Bus.request wire MarkUpdateEntityTypesOperation (MarkUpdateEntityTypesCommand {markUpdateEntityTypesCommandUserId = Nothing, markUpdateEntityTypesCommandInstrument = instrument, markUpdateEntityTypesCommandCurrentEntityTypes = current, markUpdateEntityTypesCommandResourceId = resource, markUpdateEntityTypesCommandUpdatedEntityTypes = updated}) Nothing)

nameConversation :: MarkNamespace -> MarkNamespaceNameConversation
nameConversation (MarkNamespace wire _ _) conversation name instrument =
  void (Bus.request wire MarkNameConversationOperation (MarkNameConversationCommand {markNameConversationCommandUserId = Nothing, markNameConversationCommandInstrument = instrument, markNameConversationCommandConversationId = conversation, markNameConversationCommandName = name}) Nothing)

delegate :: MarkNamespace -> MarkNamespaceDelegate
delegate (MarkNamespace _ _ follower) resource params =
  Delegation.follow
    follower
    (JobCreateCommandMarkJobCreateCommand (MarkJobCreateCommand {markJobCreateCommandRoles = Nothing, markJobCreateCommandUserId = Nothing, markJobCreateCommandJobType = MarkJobCreateCommandJobTypeMark, markJobCreateCommandParams = params, markJobCreateCommandResourceId = resource}))
    Verb.mark
    Nothing

request :: MarkNamespace -> MarkNamespaceRequest
request (MarkNamespace _ local _) resource selector motivation = Local.signal local MarkRequested (MarkRequestedEvent {markRequestedEventMotivation = motivation, markRequestedEventSelector = selector, markRequestedEventSource = resource}) NoScope

submit :: MarkNamespace -> MarkNamespaceSubmit
submit (MarkNamespace _ local _) input = Local.signal local MarkSubmit input NoScope

reportDeleteError :: MarkNamespace -> MarkNamespaceReportDeleteError
reportDeleteError (MarkNamespace _ local _) input = Local.signal local MarkDeleteError input NoScope
