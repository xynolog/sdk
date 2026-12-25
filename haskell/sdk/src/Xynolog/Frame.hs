module Xynolog.Frame (FrameNamespace, FrameNamespaceAddEntityType, FrameNamespaceAddEntityTypes, FrameNamespaceAddTagSchema, newFrame, addEntityType, addEntityTypes, addTagSchema) where

import Control.Monad (filterM)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Internal.Generated.Namespaces (FrameNamespaceAddEntityType, FrameNamespaceAddEntityTypes, FrameNamespaceAddTagSchema)
import Xynolog.Types

newtype FrameNamespace = FrameNamespace Bus.Bus

newFrame :: Bus.Bus -> FrameNamespace
newFrame = FrameNamespace

-- | Whether the vocabulary changed: not by a type that was there.
addEntityType :: FrameNamespace -> FrameNamespaceAddEntityType
addEntityType (FrameNamespace bus) tag instrument =
  frameAddOkResponseChanged . frameAddOkResponse
    <$> Bus.request bus FrameAddEntityTypeOperation (FrameAddEntityTypeCommand {frameAddEntityTypeCommandUserId = Nothing, frameAddEntityTypeCommandInstrument = instrument, frameAddEntityTypeCommandTag = tag}) Nothing

-- | The types that were new, in the order they were given: one request each,
-- and the first that fails ends it.
addEntityTypes :: FrameNamespace -> FrameNamespaceAddEntityTypes
addEntityTypes namespace tags instrument = filterM (\tag -> addEntityType namespace tag instrument) tags

-- | Whether the vocabulary changed: not by a schema equal to the one under its
-- id. One that differs replaces it.
addTagSchema :: FrameNamespace -> FrameNamespaceAddTagSchema
addTagSchema (FrameNamespace bus) schema instrument =
  frameAddOkResponseChanged . frameAddOkResponse
    <$> Bus.request bus FrameAddTagSchemaOperation (FrameAddTagSchemaCommand {frameAddTagSchemaCommandUserId = Nothing, frameAddTagSchemaCommandInstrument = instrument, frameAddTagSchemaCommandSchema = schema}) Nothing
