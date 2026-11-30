module Xynolog.Frame (FrameNamespace, newFrame, addEntityType, addEntityTypes, addTagSchema) where

import Data.Text (Text)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Types

newtype FrameNamespace = FrameNamespace Bus.Bus

newFrame :: Bus.Bus -> FrameNamespace
newFrame = FrameNamespace

addEntityType :: FrameNamespace -> Text -> IO EmptyBusPayload
addEntityType (FrameNamespace bus) tag = Bus.request bus FrameAddEntityTypeOperation (FrameAddEntityTypeCommand {frameAddEntityTypeCommandUserId = Nothing, frameAddEntityTypeCommandTag = tag}) Nothing

addEntityTypes :: FrameNamespace -> [Text] -> IO [EmptyBusPayload]
addEntityTypes namespace = mapM (addEntityType namespace)

addTagSchema :: FrameNamespace -> TagSchema -> IO EmptyBusPayload
addTagSchema (FrameNamespace bus) schema = Bus.request bus FrameAddTagSchemaOperation (FrameAddTagSchemaCommand {frameAddTagSchemaCommandUserId = Nothing, frameAddTagSchemaCommandSchema = schema}) Nothing
