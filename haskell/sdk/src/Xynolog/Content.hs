{-# LANGUAGE RankNTypes #-}

module Xynolog.Content (ContentTransport (..), byteSourceOf) where

import Data.ByteString (ByteString)
import Data.ByteString qualified as Bytes
import Data.IORef
import Xynolog.Types

-- Each opening reads the bytes afresh, from the first.
byteSourceOf :: ByteString -> ByteSource
byteSourceOf bytes = Produced (Just (fromIntegral (Bytes.length bytes))) $ \consume -> do
  remaining <- newIORef bytes
  consume (atomicModifyIORef' remaining (\value -> (Bytes.empty, value)))

-- An upload reports its body's size before any bytes are sent, how much is
-- sent as it goes, and the resource the gateway's answer names once it has
-- answered. An upload that fails reports no resource.
data ContentTransport = ContentTransport
  { putBinary :: ResourceUploadMetadata -> ByteSource -> (UploadProgress -> IO ()) -> IO CreateResourceResponse,
    getBinary :: ResourceId -> IO ResourceRepresentation,
    getBinaryStream :: forall result. ResourceId -> (ResourceRepresentationStream -> IO result) -> IO result,
    getResourceGraph :: ResourceId -> IO GetResourceResponse,
    getAnnotations :: ResourceId -> IO GetAnnotationsResponse,
    getAnchoredText :: ResourceId -> IO AnchoredTextAnswer,
    dispose :: IO ()
  }
