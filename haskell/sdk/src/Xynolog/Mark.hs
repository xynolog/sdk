-- | Confirmed writes of annotations, of a resource's own metadata and of a
-- conversation's name, and typed delegated annotation work.
module Xynolog.Mark (MarkNamespace, MarkNamespaceAnnotation, MarkNamespaceDelete, MarkNamespaceArchive, MarkNamespaceUnarchive, MarkNamespaceUpdateEntityTypes, MarkNamespaceNameConversation, MarkNamespaceDelegate, MarkNamespaceRequest, MarkNamespaceSubmit, MarkNamespaceReportDeleteError, annotation, delete, archive, unarchive, updateEntityTypes, nameConversation, delegate, request, submit, reportDeleteError) where

import Xynolog.Internal.Generated.Namespaces (MarkNamespaceAnnotation, MarkNamespaceArchive, MarkNamespaceDelegate, MarkNamespaceDelete, MarkNamespaceNameConversation, MarkNamespaceReportDeleteError, MarkNamespaceRequest, MarkNamespaceSubmit, MarkNamespaceUnarchive, MarkNamespaceUpdateEntityTypes)
import Xynolog.Internal.Mark
