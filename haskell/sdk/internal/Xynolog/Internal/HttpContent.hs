{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.HttpContent (newContent) where

import Control.Concurrent.STM
import Control.Exception (Exception, IOException, SomeAsyncException, SomeException (..), bracket, bracket_, catch, displayException, finally, fromException, throwIO, toException, try)
import Control.Monad (unless, when)
import Control.Monad.IO.Class (liftIO)
import Data.Aeson (FromJSON, Value (..), object, toJSON, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Lazy qualified as Lazy
import Data.Char (ord)
import Data.IORef
import Data.Int (Int64)
import Data.Maybe (isJust)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8With, encodeUtf8)
import Data.Text.Encoding.Error (lenientDecode)
import Data.UUID.Types qualified as UUID
import Network.HTTP.Client (RequestBody (..), brConsume, brRead, responseBody, responseHeaders)
import Numeric (showHex)
import OpenTelemetry.Attributes (toAttribute)
import OpenTelemetry.Trace.Core qualified as Trace
import Streaming.Prelude qualified as Stream
import System.IO (IOMode (ReadMode), hClose, hFileSize, openBinaryFile)
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors
import Xynolog.Http.Routes
import Xynolog.Internal.BusLog qualified as BusLog
import Xynolog.Internal.Generated.TelemetryKeys (attributeContentStream, attributeResourceId)
import Xynolog.Internal.Generated.TelemetryNames (spanContentGet, spanContentGetAnchoredText, spanContentGetAnnotations, spanContentGetGraph)
import Xynolog.Internal.Http
import Xynolog.Internal.Lifetime qualified as Lifetime
import Xynolog.Internal.Telemetry qualified as Telemetry
import Xynolog.Internal.Transport qualified as Transport
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Types
import Xynolog.WireJson (wireJson)

newContent :: Http -> IO Content.ContentTransport
newContent http = do
  life <- Lifetime.newLifetime "HTTP transport is closed"
  let owned :: IO result -> IO result
      owned = Lifetime.run life
      stream :: Bool -> ResourceId -> (Text.Text -> Stream.Stream (Stream.Of Bytes.ByteString) IO () -> IO result) -> IO result
      stream streaming resource consume = owned
        $ report http
        $ Telemetry.withSpan
          Trace.Client
          spanContentGet
          ((attributeResourceId, toAttribute (resourceIdValue resource)) : [(attributeContentStream, toAttribute True) | streaming])
        $ do
          trace <- Telemetry.outgoingHeaders
          BusLog.content (logger http) ServiceTelemetryLogLinesBusOpsItemGET (object (("resourceId" .= resource) : ["stream" .= True | streaming])) (Telemetry.sentTrace trace)
          exchange http GetResourceRepresentation (Just resource) (pure (RequestBodyBS Bytes.empty)) Nothing Nothing AsTheRuleSays trace [] $ \response -> do
            media <-
              maybe
                (throwIO (TransportError Code.TransportError "Content response has no media type" Nothing Nothing))
                pure
                (lookup "Content-Type" (responseHeaders response))
            active <- newTVarIO True
            let chunks = do
                  bytes <- liftIO $ do
                    available <- atomically ((&&) <$> readTVar active <*> (not <$> Lifetime.isClosed life))
                    unless available (throwIO (TransportError Code.TransportError "Content reader is outside its response scope" Nothing Nothing))
                    brRead (responseBody response)
                  unless (Bytes.null bytes) (Stream.yield bytes >> chunks)
            bracket_ (pure ()) (atomically (writeTVar active False)) (consume (decodeUtf8With lenientDecode media) chunks)
      upload metadata source progress = owned $ report http $ do
        -- The opening of a held file the next sending reads, made before its request is: none once a sending has taken it.
        unread <- newIORef Nothing
        let taken = atomicModifyIORef' unread (\handle -> (Nothing, handle))
            release handle = hClose handle `catch` \(problem :: IOException) -> Transport.reportFailure (transport http) (sourceFailed ("its release failed: " <> described (toException problem)))
            -- A held file, opened for the next sending, and the size of the file it opened.
            measured path = do
              handle <- taken >>= maybe (openBinaryFile path ReadMode `catch` heldFailed) pure
              size <- hFileSize handle `catch` \problem -> release handle >> heldFailed problem
              writeIORef unread (Just handle)
              pure (fromInteger size :: Int64)
            -- A held file's length is the size of its first opening. One that cannot be opened has none: its upload
            -- begins stating none, and ends with its failure.
            stating = case source of
              Produced {byteSourceLength = stated} -> pure stated
              Held path -> (Just <$> measured path) `catch` \(failed :: TransportError) -> progress (UploadProgressStarted (MkUploadProgressStarted UploadProgressStartedPhaseStarted Nothing)) >> throwIO failed
        (`finally` (taken >>= mapM_ release)) $ Telemetry.withUpload (resourceUploadMetadataFormat metadata) stating $ \stated -> do
          trace <- Telemetry.outgoingHeaders
          BusLog.content
            (logger http)
            ServiceTelemetryLogLinesBusOpsItemPUT
            ( object
                ( [ "name" .= resourceUploadMetadataName metadata,
                    "format" .= resourceUploadMetadataFormat metadata,
                    "storageUri" .= resourceUploadMetadataStorageUri metadata
                  ]
                    <> ["sizeBytes" .= size | Just size <- [stated]]
                )
            )
            (Telemetry.sentTrace trace)
          _ <- checked metadata
          when
            (maybe False (< 0) stated)
            (throwIO (TransportError Code.TransportBadRequest "Negative upload length" Nothing Nothing))
          key <- UUID.toText <$> httpNewId (options http)
          boundary <- UUID.toText <$> httpNewId (options http)
          unless
            (Text.all (\c -> c >= ' ' && c <= '~') (resourceUploadMetadataFormat metadata) && not (Text.null (resourceUploadMetadataFormat metadata)))
            (throwIO (TransportError Code.TransportBadRequest "Invalid multipart header value" Nothing Nothing))
          let quoted =
                encodeUtf8
                  . Text.concatMap
                    ( \c ->
                        if c < ' ' || c `elem` ['\DEL', '\r', '\n', '\\', '\"', '%']
                          then let hex = showHex (ord c) "" in "%" <> Text.pack (if length hex == 1 then '0' : hex else hex)
                          else Text.singleton c
                    )
              marker = encodeUtf8 boundary
              part name value = "--" <> marker <> "\r\nContent-Disposition: form-data; name=\"" <> quoted name <> "\"\r\n\r\n" <> value <> "\r\n"
          fields <- case toJSON metadata of Object fields -> pure fields; _ -> throwIO (TransportError Code.TransportBadRequest "Upload metadata is not an object" Nothing Nothing)
          when (KM.member "file" fields) (throwIO (TransportError Code.TransportBadRequest "Upload metadata includes the file part" Nothing Nothing))
          parts <-
            either
              (\unwritten -> throwIO (TransportError Code.TransportError unwritten Nothing Nothing))
              pure
              (traverse (\(name, value) -> part (Key.toText name) <$> (case value of String text -> Right (encodeUtf8 text); _ -> Lazy.toStrict <$> wireJson value)) (KM.toList fields))
          let prefix =
                Bytes.concat parts
                  <> "--"
                  <> marker
                  <> "\r\nContent-Disposition: form-data; name=\"file\"; filename=\""
                  <> quoted (resourceUploadMetadataName metadata)
                  <> "\"\r\nContent-Type: "
                  <> encodeUtf8 (resourceUploadMetadataFormat metadata)
                  <> "\r\n\r\n"
              suffix = "\r\n--" <> marker <> "--\r\n"
              total = fromIntegral <$> stated
              framed size = do
                when
                  (toInteger size + toInteger (Bytes.length prefix + Bytes.length suffix) > toInteger (maxBound :: Int64))
                  (throwIO (TransportError Code.TransportBadRequest "Upload length exceeds the HTTP body's range" Nothing Nothing))
                pure (size + fromIntegral (Bytes.length prefix + Bytes.length suffix))
          mapM_ framed stated
          progress (UploadProgressStarted (MkUploadProgressStarted UploadProgressStartedPhaseStarted total))
          high <- newIORef (-1 :: Integer)
          let reached actual = do
                previous <- readIORef high
                when (actual > previous) (writeIORef high actual >> progress (UploadProgressProgress (MkUploadProgressProgress UploadProgressProgressPhaseProgress actual total)))
              give bound opening consume = do
                ended <- newIORef Nothing
                fromSource (transport http) ended $ opening $ \popper -> do
                  stage <- newIORef (0 :: Int)
                  count <- newIORef (0 :: Integer)
                  let next = do
                        step <- readIORef stage
                        case step of
                          0 -> writeIORef stage 1 >> pure prefix
                          1 -> do
                            chunk <- popper `catch` \problem -> throwIO (if asynchronous problem then problem else toException (sourceFailed (described problem)))
                            if Bytes.null chunk
                              then do
                                actual <- readIORef count
                                when (maybe False ((actual <) . toInteger) bound) (throwIO (sourceFailed "it gave fewer bytes than the length it states"))
                                reached actual
                                writeIORef stage 2
                                pure suffix
                              else do
                                actual <- atomicModifyIORef' count (\n -> let value = n + fromIntegral (Bytes.length chunk) in (value, value))
                                when (maybe False ((actual >) . toInteger) bound) (throwIO (sourceFailed "it gave more bytes than the length it states"))
                                reached actual
                                pure chunk
                          _ -> pure Bytes.empty
                  outcome <- try (consume next)
                  writeIORef ended (Just outcome)
                  either (\problem -> throwIO (if asynchronous problem then problem else toException (Ended problem))) pure outcome
              sized size opening = (\whole -> RequestBodyStream whole (give (Just size) opening)) <$> framed size
              body = case source of
                Produced {byteSourceLength = Nothing, byteSourceOpen = opening} -> pure (RequestBodyStreamChunked (give Nothing opening))
                Produced {byteSourceLength = Just size, byteSourceOpen = opening} -> sized size opening
                -- One upload has one length: the size its file had when the upload began.
                Held path -> do
                  size <- measured path
                  unless (stated == Just size) $ do
                    taken >>= mapM_ release
                    throwIO (sourceFailed ("it is " <> Text.pack (show size) <> " bytes, not the " <> foldMap (Text.pack . show) stated <> " it states"))
                  -- The sending reads the opening made for it, or, made again, a fresh one.
                  sized size (\consume -> bracket (taken >>= maybe (openBinaryFile path ReadMode) pure) hClose (\handle -> consume (Bytes.hGetSome handle 65536)))
          let uploadRoute = UploadResource :: HttpRoute ResourceUpload CreateResourceResponse
          media <- case routeRequestMediaType uploadRoute of
            Just value | value == "multipart/form-data" -> pure value
            _ -> throwIO (TransportError Code.TransportBadRequest "Upload route no longer accepts multipart" Nothing Nothing)
          exchange http uploadRoute Nothing body (Just key) Nothing AsTheRuleSays trace [("Content-Type", media <> "; boundary=" <> marker)] $ \response -> do
            bytes <- deadline http (Settings.httpRequestTimeoutMs (httpTiming (options http))) (Bytes.concat <$> brConsume (responseBody response))
            created <- readAnswer uploadRoute bytes
            progress (UploadProgressFinished (MkUploadProgressFinished UploadProgressFinishedPhaseFinished (createResourceResponseResourceId created)))
            pure created
  -- A read of JSON, in its span, written in the trace its request is sent with. Its bus log line names what
  -- it reads (asked) beside the resource.
  let reading :: (FromJSON answer) => Text.Text -> Key.Key -> HttpRoute () answer -> ResourceId -> IO answer
      reading named asked route resource =
        Telemetry.withSpan Trace.Client named [(attributeResourceId, toAttribute (resourceIdValue resource))] $ do
          trace <- Telemetry.outgoingHeaders
          BusLog.content (logger http) ServiceTelemetryLogLinesBusOpsItemGET (object ["resourceId" .= resource, asked .= True]) (Telemetry.sentTrace trace)
          report http $ exchange http route (Just resource) (jsonBody route ()) Nothing Nothing AsTheRuleSays trace [] (readJson route)
  pure
    Content.ContentTransport
      { Content.putBinary = upload,
        Content.getBinaryStream = \resource consume -> stream True resource (\media chunks -> consume ResourceRepresentationStream {resourceRepresentationStreamStream = chunks, resourceRepresentationStreamContentType = media}),
        Content.getBinary = \resource -> stream False resource (\media chunks -> deadline http (Settings.httpRequestTimeoutMs (httpTiming (options http))) ((\bytes -> ResourceRepresentation {resourceRepresentationData = Binary bytes, resourceRepresentationContentType = media}) . Bytes.concat <$> Stream.toList_ chunks)),
        Content.getResourceGraph = \resource -> owned (reading spanContentGetGraph "graph" GetResourceJsonLd resource),
        Content.getAnnotations = \resource -> owned (reading spanContentGetAnnotations "annotations" GetResourceAnnotations resource),
        Content.getAnchoredText = \resource -> owned (reading spanContentGetAnchoredText "anchoredText" GetResourceAnchoredText resource),
        Content.dispose = Lifetime.close life
      }

heldFailed :: IOException -> IO result
heldFailed problem = throwIO (sourceFailed (described (toException problem)))

-- | A source that fails ends its upload: it could not be opened or read, or
-- gave other than the length it states. It is not the network's failure, so
-- it is not retried.
sourceFailed :: Text.Text -> TransportError
sourceFailed reason = TransportError Code.TransportError ("Upload source failed: " <> reason) Nothing Nothing

described :: SomeException -> Text.Text
described (SomeException problem) = Text.pack (displayException problem)

asynchronous :: SomeException -> Bool
asynchronous problem = isJust (fromException problem :: Maybe SomeAsyncException)

-- | How the sending inside a source's opening ended, carried through the
-- source's release, so that what the release throws is told from it.
newtype Ended = Ended SomeException deriving (Show)

instance Exception Ended

-- | What fails before a source's opening hands over its bytes is the source's:
-- it ends the upload. What fails after, in its release, never changes the
-- upload's outcome: it is reported, and the sending's own outcome stands.
fromSource :: Transport.Transport -> IORef (Maybe (Either SomeException ())) -> IO () -> IO ()
fromSource failures ended action =
  action `catch` \problem -> do
    sent <- readIORef ended
    let released = unless (asynchronous problem) (Transport.reportFailure failures (sourceFailed ("its release failed: " <> described problem)))
    case sent of
      Nothing
        | asynchronous problem -> throwIO problem
        | otherwise -> throwIO (sourceFailed (described problem))
      Just (Right ())
        | asynchronous problem -> throwIO problem
        | otherwise -> released
      Just (Left original) -> do
        unless (isJust (fromException problem :: Maybe Ended)) released
        throwIO original
