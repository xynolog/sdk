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

-- An upload, of a resource with all its files, of one file more, of a
-- resource's anchored text, of a message with its turn or of a text a model is
-- given, reports its files' size together
-- before any bytes are sent, how much of them is sent as it goes, and the
-- resource they are of once the gateway has answered. An upload that fails
-- reports no resource. A read is of the resource's display, or of the
-- representation whose checksum it is given; a conversation is read whole, and
-- a run of one alone. A resource's anchored text is unpacked: the one read from
-- its display's present bytes, or why there is none.
data ContentTransport = ContentTransport
  { putBinary :: PutBinaryRequest -> (UploadProgress -> IO ()) -> IO CreateResourceResponse,
    putRepresentation :: ResourceId -> PutRepresentationRequest -> (UploadProgress -> IO ()) -> IO AddRepresentationResponse,
    putAnchoredText :: ResourceId -> PutAnchoredTextRequest -> (UploadProgress -> IO ()) -> IO AddRepresentationResponse,
    putMessage :: ConversationId -> TurnId -> PutMessageRequest -> (UploadProgress -> IO ()) -> IO CreateResourceResponse,
    putGivenText :: PutGivenTextRequest -> (UploadProgress -> IO ()) -> IO CreateResourceResponse,
    getBinary :: ResourceId -> Maybe Text -> IO ResourceRepresentation,
    getBinaryStream :: forall result. ResourceId -> Maybe Text -> (ResourceRepresentationStream -> IO result) -> IO result,
    getResourceGraph :: ResourceId -> IO GetResourceResponse,
    getAnnotations :: ResourceId -> IO GetAnnotationsResponse,
    getAnchoredText :: ResourceId -> IO AnchoredTextAnswer,
    getConversation :: ConversationId -> IO Conversation,
    getConversationRun :: ConversationId -> RunId -> IO ConversationRunDetail,
    dispose :: IO ()
  }
