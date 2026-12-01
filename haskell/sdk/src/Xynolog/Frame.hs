module Xynolog.Frame (FrameNamespace, FrameNamespaceAddEntityType, FrameNamespaceAddEntityTypes, FrameNamespaceAddTagSchema, newFrame, addEntityType, addEntityTypes, addTagSchema) where

import Control.Monad (void)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Internal.Generated.Namespaces (FrameNamespaceAddEntityType, FrameNamespaceAddEntityTypes, FrameNamespaceAddTagSchema)
import Xynolog.Types

newtype FrameNamespace = FrameNamespace Bus.Bus

newFrame :: Bus.Bus -> FrameNamespace
newFrame = FrameNamespace

addEntityType :: FrameNamespace -> FrameNamespaceAddEntityType
addEntityType (FrameNamespace bus) tag = void (Bus.request bus FrameAddEntityTypeOperation (FrameAddEntityTypeCommand {frameAddEntityTypeCommandUserId = Nothing, frameAddEntityTypeCommandTag = tag}) Nothing)

addEntityTypes :: FrameNamespace -> FrameNamespaceAddEntityTypes
addEntityTypes namespace = mapM_ (addEntityType namespace)

addTagSchema :: FrameNamespace -> FrameNamespaceAddTagSchema
addTagSchema (FrameNamespace bus) schema = void (Bus.request bus FrameAddTagSchemaOperation (FrameAddTagSchemaCommand {frameAddTagSchemaCommandUserId = Nothing, frameAddTagSchemaCommandSchema = schema}) Nothing)
