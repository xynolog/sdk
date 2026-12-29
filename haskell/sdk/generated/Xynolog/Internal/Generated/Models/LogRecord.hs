-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LogRecord (LogRecord (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.OutputStream
import Xynolog.Internal.Generated.Models.RequestId
import Xynolog.Internal.Generated.Models.ServiceRole
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data LogRecord = LogRecord
  { logRecordRequestId :: RequestId,
    logRecordService :: ServiceRole,
    logRecordWorker :: Maybe WorkerName,
    logRecordStream :: OutputStream,
    logRecordLine :: Text,
    logRecordReceivedAt :: Text
  }
  deriving (Eq, Show)

instance FromJSON LogRecord where parseJSON = checked "LogRecord" $ withObject "LogRecord" (\fields -> LogRecord <$> (fields .: "requestId") <*> (fields .: "service") <*> optional fields "worker" <*> (fields .: "stream") <*> (fields .: "line") <*> (fields .: "receivedAt"))

instance ToJSON LogRecord where toJSON value = Object (KM.fromList (concat [[("requestId", toJSON (logRecordRequestId value))], [("service", toJSON (logRecordService value))], optionalPair "worker" (logRecordWorker value), [("stream", toJSON (logRecordStream value))], [("line", toJSON (logRecordLine value))], [("receivedAt", toJSON (logRecordReceivedAt value))]]))

instance Held LogRecord where heldAs _ = Component "LogRecord"
