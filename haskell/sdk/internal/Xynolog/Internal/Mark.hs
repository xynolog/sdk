module Xynolog.Internal.Mark (MarkNamespace, newMark, annotation, delete, archive, unarchive, updateEntityTypes, delegate, request, submit, reportDeleteError) where

import Control.Monad (void)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels hiding (MarkCreateRequest)
import Xynolog.Internal.DelegatedVerbs qualified as Verb
import Xynolog.Internal.Delegation qualified as Delegation
import Xynolog.Internal.Generated.Namespaces (MarkNamespaceAnnotation, MarkNamespaceArchive, MarkNamespaceDelegate, MarkNamespaceDelete, MarkNamespaceReportDeleteError, MarkNamespaceRequest, MarkNamespaceSubmit, MarkNamespaceUnarchive, MarkNamespaceUpdateEntityTypes)
import Xynolog.Internal.Local qualified as Local
import Xynolog.Internal.Transport qualified as LocalBus
import Xynolog.Types

data MarkNamespace = MarkNamespace Bus.Bus LocalBus.EventBus Delegation.Follower

newMark :: Bus.Bus -> LocalBus.EventBus -> Delegation.Follower -> MarkNamespace
newMark = MarkNamespace

annotation :: MarkNamespace -> MarkNamespaceAnnotation
annotation (MarkNamespace wire _ _) input =
  markCreateOkResponse
    <$> Bus.request wire MarkCreateRequestOperation (MarkCreateRequest {markCreateRequestRequest = input, markCreateRequestResourceId = (annotationTargetSource (createAnnotationRequestTarget input))}) Nothing

delete :: MarkNamespace -> MarkNamespaceDelete
delete (MarkNamespace wire _ _) resource mark =
  void (Bus.request wire MarkDeleteOperation (MarkDeleteCommand Nothing mark (Just resource)) Nothing)

archive :: MarkNamespace -> MarkNamespaceArchive
archive (MarkNamespace wire _ _) resource =
  void (Bus.request wire MarkArchiveOperation (MarkArchiveCommand {markArchiveCommandUserId = Nothing, markArchiveCommandKeepFile = Nothing, markArchiveCommandResourceId = resource, markArchiveCommandStorageUri = Nothing}) Nothing)

unarchive :: MarkNamespace -> MarkNamespaceUnarchive
unarchive (MarkNamespace wire _ _) resource =
  void (Bus.request wire MarkUnarchiveOperation (MarkUnarchiveCommand Nothing resource Nothing) Nothing)

updateEntityTypes :: MarkNamespace -> MarkNamespaceUpdateEntityTypes
updateEntityTypes (MarkNamespace wire _ _) resource current updated =
  void (Bus.request wire MarkUpdateEntityTypesOperation (MarkUpdateEntityTypesCommand {markUpdateEntityTypesCommandUserId = Nothing, markUpdateEntityTypesCommandCurrentEntityTypes = current, markUpdateEntityTypesCommandResourceId = resource, markUpdateEntityTypesCommandUpdatedEntityTypes = updated}) Nothing)

delegate :: MarkNamespace -> MarkNamespaceDelegate
delegate (MarkNamespace _ _ follower) resource params =
  Delegation.follow
    follower
    (JobCreateCommandMarkJobCreateCommand (MarkJobCreateCommand {markJobCreateCommandRoles = Nothing, markJobCreateCommandUserId = Nothing, markJobCreateCommandJobType = MarkJobCreateCommandJobTypeMark, markJobCreateCommandParams = params, markJobCreateCommandResourceId = resource}))
    Verb.mark
    resource
    Nothing

request :: MarkNamespace -> MarkNamespaceRequest
request (MarkNamespace _ local _) resource selector motivation = Local.signal local MarkRequested (MarkRequestedEvent {markRequestedEventMotivation = motivation, markRequestedEventSelector = selector, markRequestedEventSource = resource}) NoScope

submit :: MarkNamespace -> MarkNamespaceSubmit
submit (MarkNamespace _ local _) input = Local.signal local MarkSubmit input NoScope

reportDeleteError :: MarkNamespace -> MarkNamespaceReportDeleteError
reportDeleteError (MarkNamespace _ local _) input = Local.signal local MarkDeleteError input NoScope
