-- | Confirmed annotation writes and typed delegated annotation work.
module Xynolog.Mark (MarkNamespace, MarkNamespaceAnnotation, MarkNamespaceDelete, MarkNamespaceArchive, MarkNamespaceUnarchive, MarkNamespaceUpdateEntityTypes, MarkNamespaceDelegate, MarkNamespaceRequest, MarkNamespaceSubmit, MarkNamespaceReportDeleteError, annotation, delete, archive, unarchive, updateEntityTypes, delegate, request, submit, reportDeleteError) where

import Xynolog.Internal.Generated.Namespaces (MarkNamespaceAnnotation, MarkNamespaceArchive, MarkNamespaceDelegate, MarkNamespaceDelete, MarkNamespaceReportDeleteError, MarkNamespaceRequest, MarkNamespaceSubmit, MarkNamespaceUnarchive, MarkNamespaceUpdateEntityTypes)
import Xynolog.Internal.Mark
