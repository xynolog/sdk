{-# LANGUAGE RankNTypes #-}

module Xynolog.Content (ContentTransport (..), byteSourceOf) where

import Data.ByteString (ByteString)
import Data.ByteString qualified as Bytes
import Data.IORef
import Data.Text (Text)
import Xynolog.Types

-- Each opening reads the bytes afresh, from the first.
byteSourceOf :: ByteString -> ByteSource
byteSourceOf bytes = Produced (Just (fromIntegral (Bytes.length bytes))) $ \consume -> do
  remaining <- newIORef bytes
  consume (atomicModifyIORef' remaining (\value -> (Bytes.empty, value)))

-- An upload, of a resource with all its files or of one file more, reports
-- its files' size together before any bytes are sent, how much of them is sent
-- as it goes, and the resource they are of once the gateway has answered. An
-- upload that fails reports no resource. A read is of the resource's display,
-- or of the representation whose checksum it is given.
data ContentTransport = ContentTransport
  { putBinary :: PutBinaryRequest -> (UploadProgress -> IO ()) -> IO CreateResourceResponse,
    putRepresentation :: ResourceId -> PutRepresentationRequest -> (UploadProgress -> IO ()) -> IO AddRepresentationResponse,
    getBinary :: ResourceId -> Maybe Text -> IO ResourceRepresentation,
    getBinaryStream :: forall result. ResourceId -> Maybe Text -> (ResourceRepresentationStream -> IO result) -> IO result,
    getResourceGraph :: ResourceId -> IO GetResourceResponse,
    getAnnotations :: ResourceId -> IO GetAnnotationsResponse,
    getAnchoredText :: ResourceId -> IO AnchoredTextAnswer,
    dispose :: IO ()
  }
