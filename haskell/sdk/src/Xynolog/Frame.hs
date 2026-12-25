module Xynolog.Frame (FrameNamespace, FrameNamespaceAddEntityType, FrameNamespaceAddEntityTypes, FrameNamespaceAddTagSchema, newFrame, addEntityType, addEntityTypes, addTagSchema) where

import Control.Monad (forM_, void)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Internal.Generated.Namespaces (FrameNamespaceAddEntityType, FrameNamespaceAddEntityTypes, FrameNamespaceAddTagSchema)
import Xynolog.Types

newtype FrameNamespace = FrameNamespace Bus.Bus

newFrame :: Bus.Bus -> FrameNamespace
newFrame = FrameNamespace

addEntityType :: FrameNamespace -> FrameNamespaceAddEntityType
addEntityType (FrameNamespace bus) tag instrument = void (Bus.request bus FrameAddEntityTypeOperation (FrameAddEntityTypeCommand {frameAddEntityTypeCommandUserId = Nothing, frameAddEntityTypeCommandInstrument = instrument, frameAddEntityTypeCommandTag = tag}) Nothing)

addEntityTypes :: FrameNamespace -> FrameNamespaceAddEntityTypes
addEntityTypes namespace tags instrument = forM_ tags $ \tag -> addEntityType namespace tag instrument

addTagSchema :: FrameNamespace -> FrameNamespaceAddTagSchema
addTagSchema (FrameNamespace bus) schema instrument = void (Bus.request bus FrameAddTagSchemaOperation (FrameAddTagSchemaCommand {frameAddTagSchemaCommandUserId = Nothing, frameAddTagSchemaCommandInstrument = instrument, frameAddTagSchemaCommandSchema = schema}) Nothing)
