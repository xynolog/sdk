{-# LANGUAGE RankNTypes #-}

module Xynolog.Content (ContentTransport (..), bytesSource) where

import Data.ByteString (ByteString)
import Data.ByteString qualified as Bytes
import Data.IORef
import Data.Text (Text)
import Xynolog.Internal.Generated.OperationReports (UploadEvent)
import Xynolog.Types

-- Each opening reads the bytes afresh, from the first.
bytesSource :: ByteString -> ByteSource
bytesSource bytes = ByteSource (Just (fromIntegral (Bytes.length bytes))) $ \consume -> do
  remaining <- newIORef bytes
  consume (atomicModifyIORef' remaining (\value -> (Bytes.empty, value)))

-- An upload reports its body's size before any bytes are sent, how much is
-- sent as it goes, and the resource the gateway's answer names once it has
-- answered. An upload that fails reports no resource.
data ContentTransport = ContentTransport
  { putBinary :: Maybe Text -> ResourceUploadMetadata -> ByteSource -> (UploadEvent -> IO ()) -> IO CreateResourceResponse,
    getBinary :: Maybe Text -> ResourceId -> IO ResourceRepresentation,
    getBinaryStream :: forall result. Maybe Text -> ResourceId -> (ResourceRepresentationStream -> IO result) -> IO result,
    getResourceGraph :: Maybe Text -> ResourceId -> IO GetResourceResponse,
    getAnnotations :: Maybe Text -> ResourceId -> IO GetAnnotationsResponse,
    getAnchoredText :: Maybe Text -> ResourceId -> IO AnchoredTextAnswer,
    dispose :: IO ()
  }
