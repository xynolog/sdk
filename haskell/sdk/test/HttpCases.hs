{-# LANGUAGE OverloadedStrings #-}

module HttpCases (httpCases) where

import BusLogCases (busLineHead, tableParts)
import Control.Concurrent (threadDelay)
import Control.Concurrent.Async (async, cancel, race, wait, withAsync)
import Control.Concurrent.STM
import Control.Exception (IOException, bracket, bracket_, finally, onException, try)
import Control.Monad (forM, forM_, forever, replicateM, unless, void, when)
import Data.Aeson (FromJSON, Result (..), ToJSON, Value (..), eitherDecode, eitherDecodeStrict', encode, fromJSON, object, toJSON, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Lazy qualified as Lazy
import Data.Foldable (toList)
import Data.IORef
import Data.Int (Int64)
import Data.List (nub, partition)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import Data.UUID.Types qualified as UUID
import GHC.IO.Handle (hDuplicate, hDuplicateTo)
import Network.HTTP.Client
import Network.URI (parseURI, uriAuthority, uriPort, uriRegName)
import OpenTelemetry.Attributes (Attribute, lookupAttribute, toAttribute)
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext, getContext)
import OpenTelemetry.Processor.Span (FlushResult (..), ShutdownResult (..), SpanProcessor (..))
import OpenTelemetry.Propagator qualified as Propagator
import OpenTelemetry.Trace.Core (ImmutableSpan (..), SpanHot (..))
import OpenTelemetry.Trace.Core qualified as Trace
import OpenTelemetry.Trace.Id qualified as Id
import OpenTelemetry.Trace.Sampler (Sampler (CustomSampler), alwaysOff, alwaysOn, shouldSample)
import OpenTelemetry.Trace.TraceState qualified as TraceState
import Streaming.Prelude qualified as Stream
import System.Directory (createDirectory, getTemporaryDirectory, removeDirectory, removeFile)
import System.Environment (lookupEnv, setEnv, unsetEnv)
import System.FilePath ((</>))
import System.IO (IOMode (AppendMode), hClose, hFlush, hGetLine, hIsClosed, hPutStrLn, openBinaryTempFile, stderr, withBinaryFile)
import System.Process
import System.Timeout (timeout)
import TestProcess (python)
import Text.Read (readMaybe)
import Xynolog.Auth qualified as Auth
import Xynolog.Bus qualified as Bus
import Xynolog.Channels (Channel (BrowseKbRequested, FrameAddEntityType, FrameEntityTypeAddOk), ScopeArg (NoScope), channelName, globalChannels)
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors
import Xynolog.EventBus qualified as Local
import Xynolog.Frame qualified as Frame
import Xynolog.Gateway qualified as Gateway
import Xynolog.Http qualified as Http
import Xynolog.Http.Routes qualified as Routes
import Xynolog.Identity qualified as Principal
import Xynolog.Internal.Generated.BusLogLine (BusPart (..))
import Xynolog.Internal.Generated.TelemetryKeys (attributeContentSizeBytes)
import Xynolog.Internal.Generated.TelemetryNames (spanBusEmit, spanBusRecv, spanContentPut, telemetryChannel)
import Xynolog.Internal.Http (PathId (..), filledPath)
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Registry.Identity qualified as Identity
import Xynolog.Retry qualified as Retry
import Xynolog.ServiceTables (serviceTelemetryLogLines)
import Xynolog.StateValue qualified as State
import Xynolog.System qualified as System
import Xynolog.Telemetry qualified as Telemetry
import Xynolog.Timing qualified as Timing
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Transport.Facts (traceField)
import Xynolog.Types

-- | What every bus-log line begins with: the table's line before its op.
busLinePrefix :: Bytes.ByteString
busLinePrefix = encodeUtf8 (fst (Text.breakOn "{op}" (serviceTelemetryLogLinesBusLine (serviceTelemetryLogLinesBus serviceTelemetryLogLines))))

-- | The trace the propagation case's emits are made in, as an application
-- continues one: their bus log lines name it too.
carriedTraceparent :: Text
carriedTraceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01"

-- | A line written in a live span's trace: its op, its channel, and the
-- span's trace id, as the test that made it recorded them.
type LiveLine = (ServiceTelemetryLogLinesBusOpsItem, Text, Text)

withBusLogs :: IORef [LiveLine] -> IO () -> IO ()
withBusLogs live work = do
  temporary <- getTemporaryDirectory
  bracket
    (openBinaryTempFile temporary "xynolog-http-bus-log")
    (\(filename, handle) -> do closed <- hIsClosed handle; unless closed (hClose handle); removeFile filename)
    $ \(filename, handle) -> do
      bracket
        (lookupEnv "XYNOLOG_BUS_LOG")
        (maybe (unsetEnv "XYNOLOG_BUS_LOG") (setEnv "XYNOLOG_BUS_LOG"))
        ( \_ -> do
            setEnv "XYNOLOG_BUS_LOG" "1"
            bracket (hDuplicate stderr) (\original -> hDuplicateTo original stderr >> hClose original) $ \_ -> do
              hDuplicateTo handle stderr
              work
              hFlush stderr
        )
        -- The peer's stderr is this file too, so a failure shows what the peer and the client said beside the bus log.
        `onException` ( do
                          hClose handle
                          said <- filter (not . Bytes.isPrefixOf busLinePrefix) . Bytes.split 10 <$> Bytes.readFile filename
                          hPutStrLn stderr "The HTTP peer's and client's stderr, without its bus-log lines:"
                          Bytes.hPut stderr (Bytes.intercalate "\n" (drop (length said - 200) said) <> "\n")
                      )
      hClose handle
      bytes <- Bytes.readFile filename
      let linesSeen = filter (Bytes.isPrefixOf busLinePrefix) (Bytes.split 10 bytes)
          lingerNote = encodeUtf8 (" " <> serviceTelemetryLogLinesBusLingerNote (serviceTelemetryLogLinesBus serviceTelemetryLogLines))
          (lingerLines, payloadLines) = partition (Bytes.isPrefixOf (encodeUtf8 (busLineHead ServiceTelemetryLogLinesBusOpsItemLINGER ""))) linesSeen
      forM_ [ServiceTelemetryLogLinesBusOpsItemEMIT, ServiceTelemetryLogLinesBusOpsItemRECV, ServiceTelemetryLogLinesBusOpsItemGET, ServiceTelemetryLogLinesBusOpsItemPUT, ServiceTelemetryLogLinesBusOpsItemLINGER] $ \op ->
        require "HTTP transport omitted a bus-log choke point" (any (Bytes.isPrefixOf (encodeUtf8 (busLineHead op ""))) linesSeen)
      let channel = channelName FrameEntityTypeAddOk
          lingeredLine = encodeUtf8 (busLineHead ServiceTelemetryLogLinesBusOpsItemLINGER channel) <> lingerNote
          retiredDelivery received = Bytes.isPrefixOf (encodeUtf8 (busLineHead ServiceTelemetryLogLinesBusOpsItemRECV channel)) received && Bytes.isInfixOf "lingered" received
      require
        "a frame a retired stream delivered was not written as RECV and then LINGER"
        (any (\(received, after) -> retiredDelivery received && after == lingeredLine) (zip linesSeen (drop 1 linesSeen)))
      forM_ payloadLines $ \line -> do
        let (_, payload) = Bytes.breakSubstring " {" line
        require "HTTP bus-log line has no complete JSON payload" (case eitherDecodeStrict' (Bytes.drop 1 payload) :: Either String Value of Right (Object _) -> True; _ -> False)
      require "an HTTP LINGER line is not its head and the table's note" (all (Bytes.isSuffixOf lingerNote) lingerLines)
      -- The propagation case's emit is written in the trace its request is
      -- sent with. A traceparent's second field is the trace's id.
      let sentIn = case Text.splitOn "-" carriedTraceparent of
            _ : identity : _ -> identity
            _ -> error "the carried traceparent names no trace"
          tracePart = encodeUtf8 (tableParts (\part -> if part == BusPartTraceId then Just sentIn else Nothing))
          propagatedEmits = filter (\line -> Bytes.isPrefixOf (encodeUtf8 (busLineHead ServiceTelemetryLogLinesBusOpsItemEMIT "")) line && "\"Propagated\"" `Bytes.isInfixOf` line) linesSeen
      require
        ("the propagated emit was not written once, in the trace its request was sent with: " ++ show propagatedEmits)
        (map (Bytes.isInfixOf tracePart) propagatedEmits == [True])
      -- A content line's payload names what it reads or uploads, and nothing
      -- else: a GET the resource, the checksum or the media type it is read by
      -- and which read it is, or the conversation, and the run of it; a PUT the
      -- upload's name, or
      -- the resource it adds a file to and what for, its format and storage URI,
      -- or, of its anchored text, what that was read from,
      -- or a message's turn, name and format, or which given text it is and its
      -- format; and, when each of its files states one, its size.
      let payloadOf line = case eitherDecodeStrict' (Bytes.drop 1 (snd (Bytes.breakSubstring " {" line))) of
            Right (Object fields) -> fields
            _ -> error "a content line has no JSON object payload"
          contentPayloads op = [payloadOf line | line <- linesSeen, Bytes.isPrefixOf (encodeUtf8 (busLineHead op "content")) line]
          named = Set.fromList . map Key.fromText
          asked fields = and [value == saidOf key | (key, value) <- KM.toList fields, key `notElem` ["resourceId", "conversationId", "runId"]]
          saidOf key = case key of
            "checksum" -> String askedChecksum
            "accept" -> String "application/vnd.xynolog.anchored-text+json"
            _ -> Bool True
          readKinds = [named ["resourceId"], named ["resourceId", "checksum"], named ["resourceId", "stream"], named ["resourceId", "checksum", "stream"], named ["resourceId", "accept"], named ["resourceId", "graph"], named ["resourceId", "annotations"], named ["conversationId"], named ["conversationId", "runId"]]
          uploads = concat [[named members, named ("sizeBytes" : members)] | members <- [["name", "format", "storageUri"], ["resourceId", "rel", "format", "storageUri"], ["resourceId", "format", "rel", "contentChecksum"], ["conversationId", "turnId", "name", "format"], ["madeAs", "format"]]]
          gets = contentPayloads ServiceTelemetryLogLinesBusOpsItemGET
          puts = contentPayloads ServiceTelemetryLogLinesBusOpsItemPUT
      require
        ("the GET lines are not each read's resource, its checksum and which read it is, or its conversation and run: " ++ show gets)
        (Set.fromList (map (Set.fromList . KM.keys) gets) == Set.fromList readKinds && all asked gets)
      require
        ("the PUT lines are not what each upload is of, its format, where it goes and its stated size: " ++ show puts)
        (Set.fromList (map (Set.fromList . KM.keys) puts) == Set.fromList uploads)
      require
        "the PUT line of an upload of several files does not state their size together"
        (any ((== Just (toJSON severalSize)) . KM.lookup "sizeBytes") puts)
      let captionSize = Bytes.length captionBytes
      forM_
        [ (gets, KM.fromList ["conversationId" .= String "c-1"]),
          (gets, KM.fromList ["conversationId" .= String "c-1", "runId" .= String "run-1"]),
          (puts, KM.fromList ["conversationId" .= String "c-1", "turnId" .= String "t-2", "name" .= String "said λ\".md", "format" .= String "text/markdown", "sizeBytes" .= captionSize]),
          (puts, KM.fromList ["madeAs" .= String "instructions", "format" .= String "text/plain", "sizeBytes" .= captionSize]),
          (puts, KM.fromList ["madeAs" .= String "tool-definitions", "format" .= String "application/json", "sizeBytes" .= captionSize])
        ]
        $ \(written, line) -> require ("no content line of a conversation says " ++ show line) (line `elem` written)
      -- A line made in a recorded span shows that span's trace.
      written <- readIORef live
      require "no bus log line was held to a live span's trace" (not (null written))
      forM_ written $ \(op, liveChannel, traceId) ->
        require
          ("no " ++ Text.unpack (busLineHead op liveChannel) ++ " line was written in its live span's trace " ++ Text.unpack traceId)
          (any (\line -> Bytes.isPrefixOf (encodeUtf8 (busLineHead op liveChannel)) line && Bytes.isInfixOf (encodeUtf8 (tableParts (\part -> if part == BusPartTraceId then Just traceId else Nothing))) line) linesSeen)
      require "HTTP bus log printed a credential" (not ("credential-not-for-bus-log" `Bytes.isInfixOf` bytes) && not ("proof-credential-not-for-log" `Bytes.isInfixOf` bytes))

-- | A checksum no query carries as it is written, and what a query carries.
askedChecksum, encodedChecksum :: Text
askedChecksum = "a/b c:é&d=1"
encodedChecksum = "a%2Fb%20c%3A%C3%A9%26d%3D1"

-- The files of an upload of several, each with bytes a form's framing or a text's encoding would change, were it to
-- read them.
pictureBytes, sketchBytes, captionBytes :: Bytes.ByteString
pictureBytes = "\r\n--the picture--\r\n"
sketchBytes = Bytes.pack [0 .. 255]
captionBytes = encodeUtf8 "Las palabras λ\n"

severalSize :: Integer
severalSize = sum (map (toInteger . Bytes.length) [pictureBytes, sketchBytes, captionBytes])

-- What an upload reports: that it began, of its size if its source states
-- one; the bytes sent so far; and the resource made.
uploadStarted :: Maybe Integer -> UploadProgress
uploadStarted = UploadProgressStarted . MkUploadProgressStarted UploadProgressStartedPhaseStarted

uploadSent :: Integer -> Maybe Integer -> UploadProgress
uploadSent sent = UploadProgressProgress . MkUploadProgressProgress UploadProgressProgressPhaseProgress sent

uploadFinished :: ResourceId -> UploadProgress
uploadFinished = UploadProgressFinished . MkUploadProgressFinished UploadProgressFinishedPhaseFinished

-- | Whether an upload's reports are its start, the bytes sent, which never fall and end as all of them, each with the
-- total, and its resource.
reportsAll :: Maybe Integer -> Integer -> ResourceId -> [UploadProgress] -> Bool
reportsAll total size identity notices =
  notices == [uploadStarted total] ++ [uploadSent done total | done <- sent] ++ [uploadFinished identity]
    && and (zipWith (<=) sent (drop 1 sent))
    && drop (length sent - 1) sent == [size]
  where
    sent = [uploadProgressProgressBytesUploaded done | UploadProgressProgress done <- notices]

-- What opens the bytes, as Content.byteSourceOf makes them.
openingOf :: Bytes.ByteString -> GivesPopper ()
openingOf bytes = case Content.byteSourceOf bytes of
  Produced {byteSourceOpen = opening} -> opening
  Held path -> error ("Content.byteSourceOf holds a file: " <> path)

-- | A source that counts when it is opened, and when each opening is released.
counted :: IORef Int -> IORef Int -> ByteSource -> ByteSource
counted opened released (Produced {byteSourceLength = stated, byteSourceOpen = opening}) = Produced stated (\consume -> atomicModifyIORef' opened (\n -> (n + 1, ())) >> (opening consume `finally` atomicModifyIORef' released (\n -> (n + 1, ()))))
counted _ _ (Held path) = error ("a counted source holds a file: " <> path)

openings :: String -> IORef Int -> IORef Int -> Int -> IO ()
openings what opened released expected = do
  readIORef opened >>= require (what ++ " was not opened " ++ show expected ++ " times") . (== expected)
  readIORef released >>= require (what ++ " was not released each time it was opened") . (== expected)

-- | The size each upload an action makes states in its span.
withSpanSizes :: IO result -> IO (result, [Maybe Attribute])
withSpanSizes uploads = fmap (map (\hot -> lookupAttribute (hotAttributes hot) attributeContentSizeBytes) . filter ((== spanContentPut) . hotName)) <$> withSpans uploads

-- | Each span an action ends.
withSpans :: IO result -> IO (result, [SpanHot])
withSpans action = do
  spans <- newIORef []
  let recording =
        SpanProcessor
          { spanProcessorOnStart = \_ _ -> pure (),
            spanProcessorOnEnd = \ended -> readIORef (spanHot ended) >>= \hot -> atomicModifyIORef' spans (\held -> (held ++ [hot], ())),
            spanProcessorShutdown = pure ShutdownSuccess,
            spanProcessorForceFlush = pure FlushSuccess
          }
  ambient <- Trace.getGlobalTracerProvider
  recorder <- Trace.createTracerProvider [recording] Trace.emptyTracerProviderOptions
  result <- bracket_ (Trace.setGlobalTracerProvider recorder) (Trace.setGlobalTracerProvider ambient) action
  (,) result <$> readIORef spans

-- | A part of a form the peer was sent: its name, its file's name and media type when it is a file's, and its bytes.
data Part = Part {partName :: Text, partFile :: Maybe (Text, Text), partBytes :: Bytes.ByteString} deriving (Eq, Show)

partsOf :: Value -> [Part]
partsOf upload = map part (values "parts" upload)
  where
    part sent = Part (maybe (error "a part has no name") id (text "name" sent)) ((,) <$> text "filename" sent <*> text "type" sent) (maybe (error "a part has no bytes") fileBytes (field "bytes" sent))
    text key sent = case field key sent of Just (String value) -> Just value; _ -> Nothing

-- | The bytes of each part of that name a form the peer was sent has, in order.
partsNamed :: Text -> Value -> [Bytes.ByteString]
partsNamed name upload = [partBytes part | part <- partsOf upload, partName part == name]

-- | The parts a form has, by name, and those its members make: each file's bytes, and any other member's text.
sentMembers :: Value -> Map.Map Text [Bytes.ByteString]
sentMembers upload = Map.fromList [(partName part, partsNamed (partName part) upload) | part <- partsOf upload]

statedMembers :: (ToJSON form) => form -> Map.Map Text [Bytes.ByteString]
statedMembers form = case toJSON form of
  Object members -> Map.fromList [(Key.toText name, carried name value) | (name, value) <- KM.toList members]
  _ -> error "a form is not an object"
  where
    carried _ (Array files) = map fileBytes (toList files)
    carried "file" value = [fileBytes value]
    carried _ (String text) = [encodeUtf8 text]
    carried name _ = error ("a form's member is no text: " ++ show name)

fileBytes :: Value -> Bytes.ByteString
fileBytes value = case fromJSON value of Success bytes -> binaryValue bytes; Error reason -> error reason

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

httpCases :: FilePath -> FilePath -> Map.Map Text Value -> IO ()
httpCases root protocol samples = do
  -- A connection proof derives the knowledge base's DID from the domain its
  -- browse:kb answer describes, which the sampled empty text is not.
  fixtures <- case Map.lookup "KbDescription" samples of
    Just (Object description) ->
      let declared = Object (KM.insert "domain" (String "knowledge.example.test") description)
       in pure (Map.insert "BrowseKbResult" (object ["response" .= declared]) (Map.insert "KbDescription" declared samples))
    _ -> ioError (userError "test fixture missing: KbDescription")
  document <- ProtocolData.openapi protocol
  let reading = field "paths" document >>= field (Key.fromText (Routes.routePath Routes.GetResourceRepresentation)) >>= field "get"
      queries = [name | parameter <- foldMap (values "parameters") reading, field "in" parameter == Just (String "query"), Just (String name) <- [field "name" parameter]]
  pathCases document
  reached <- newIORef "the client's opening"
  live <- newIORef []
  result <- timeout 60000000 $ withBusLogs live $ withPeer root protocol fixtures reached $ \peer -> do
    exercised <- timeout 20000000 (exercise fixtures queries live peer)
    unless (exercised == Just ()) $
      readIORef reached >>= \step ->
        ioError (userError ("real HTTP integration liveness deadline expired at " ++ step))
  step <- readIORef reached
  require ("real HTTP cases did not end within 60 s; the last step begun was " ++ step) (result == Just ())
  putStrLn "PASS real HTTP/SSE, typed client, content scopes, upload renewal and ownership"
  where
    exercise fixtures queries live peer = do
      let origin = peerOrigin peer
      clock <- newTVarIO (0 :: Integer)
      waits <- newTVarIO Set.empty
      ids <- newTVarIO (0 :: Integer)
      supplied <- newTVarIO (Just "initial")
      renewals <- newIORef ([] :: [Text])
      hookRequests <- newIORef (0 :: Int)
      let fresh = atomically $ do
            modifyTVar' ids (+ 1)
            number <- readTVar ids
            pure (UUID.fromWords 0 0 0 (fromInteger number))
          time = Retry.RetryOptions (readTVarIO clock) (\due -> atomically (modifyTVar' waits (Set.insert due)) >> atomically (readTVar clock >>= check . (>= due))) (pure 0)
          options client =
            Http.HttpOptions
              origin
              client
              (readTVarIO supplied)
              (\refused -> modifyIORef' renewals (++ [refused]) >> pure (Just "renewed"))
              time
              Settings.protocolTransportTiming
              fresh
              (Set.fromList globalChannels)
              (pure Map.empty)
              (\_ _ -> pure ())
      pool <-
        Http.newHttpClient
          noProxy
          defaultManagerSettings
            { managerModifyRequest = \asked -> modifyIORef' hookRequests (+ 1) >> pure asked
            }
      http <- Http.newHttpTransport (options pool)
      let busOptions = Bus.BusOptions (Retry.retryNow time) (Retry.retryWaitUntil time) (UUID.toText <$> fresh)
      client <- Client.newClient (Http.transport http) (Http.content http) (Just (Http.gateway http)) busOptions Settings.protocolClientTiming Settings.protocolTransportTiming Nothing
      let contents = Client.content client
          decoded value = case fromJSON value of Error reason -> error reason; Success answer -> answer
          fromFixture name = maybe (error ("test fixture missing: " ++ Text.unpack name)) decoded (Map.lookup name fixtures)
          putting source = Content.putBinary contents everyMember {putBinaryRequestFile = source}
      resource <- either (ioError . userError) pure (mkResourceId "download")
      ( do
          atomically (State.current (Client.state client) >>= check . (== Transport.ConnectionStateOpen))
          reach peer "the connection proof"
          target <- case parseURI (Text.unpack origin) >>= uriAuthority of
            Just address -> case readMaybe (drop 1 (uriPort address)) of
              Just port -> pure (HttpEndpoint {httpEndpointHost = (Text.pack (uriRegName address)), httpEndpointKind = HttpEndpointKindHttp, httpEndpointPort = port, httpEndpointProtocol = HttpEndpointProtocolHttp})
              Nothing -> ioError (userError "HTTP peer named no port")
            Nothing -> ioError (userError "HTTP peer named no origin")
          proven <- Identity.describeConnection (options pool) Settings.protocolClientTiming target "proof-credential-not-for-log"
          let expectedDescription = fromFixture "KbDescription"
          expectedDid <- either (ioError . userError) pure (Principal.kbDid (kbDescriptionDomain expectedDescription))
          require "connection proof invented a knowledge-base identity" (connectionIdentityDescription proven == expectedDescription && connectionIdentityDid proven == expectedDid)
          require "connection proof changed the caller's credential source" . (== Just "initial") =<< readTVarIO supplied
          require "connection proof used the caller's inherited refresher" . null =<< readIORef renewals
          proofRequests <- readState peer
          require
            "connection proof did not send the supplied issued credential"
            ( any
                ( \value -> case field "body" value of
                    Just (Object body) ->
                      KM.lookup "channel" body == Just (String (channelName BrowseKbRequested))
                        && field "token" value == Just (String "Bearer proof-credential-not-for-log")
                    _ -> False
                )
                (values "requests" proofRequests)
            )
          postControl peer "/test/config" (object ["refusedOperations" .= [String (channelName BrowseKbRequested)]])
          notReported <- try (Identity.describeConnection (options pool) Settings.protocolClientTiming target "proof-credential-not-for-log") :: IO (Either Identity.IdentityUnverifiableError ConnectionIdentity)
          require "a KB which refused to describe itself was reported as unreachable" (case notReported of Left failure -> Identity.identityUnverifiableReason failure == Code.KbIdentityNotReported; _ -> False)
          postControl peer "/test/config" (object ["refusedOperations" .= ([] :: [Text]), "emitStatuses" .= ([403] :: [Int])])
          unreachable <- try (Identity.describeConnection (options pool) Settings.protocolClientTiming target "proof-credential-not-for-log") :: IO (Either Identity.IdentityUnverifiableError ConnectionIdentity)
          require "an unreachable KB was reported as having refused its identity" (case unreachable of Left failure -> Identity.identityUnverifiableReason failure == Code.KbIdentityUnreachable; _ -> False)
          void $ Frame.addEntityType (Client.frame client) "Entity" Nothing
          void $ Frame.addEntityTypes (Client.frame client) ["One", "Two"] Nothing
          void $ Frame.addTagSchema (Client.frame client) (fromFixture "TagSchema") Nothing
          reach peer "trace propagation"
          -- A trace travels to the gateway as W3C Trace Context, whatever
          -- propagator the host installed, or none: an emit made in a carried
          -- trace, continued as an application continues one (inTrace), is a
          -- span of that trace, and its request carries that span's
          -- traceparent and tracestate and no header of the host's
          -- propagator, which neither inTrace nor the transport calls.
          hostCalls <- newIORef (0 :: Int)
          emitSpans <- newTVarIO []
          let carried = TraceCarrier {traceCarrierTraceparent = carriedTraceparent, traceCarrierTracestate = Just "congo=t61rcWkgMzE"}
              hostPropagator = Propagator.Propagator ["x-host-trace"] (\_ context -> modifyIORef' hostCalls (+ 1) >> pure context) (\_ fields -> modifyIORef' hostCalls (+ 1) >> pure (Propagator.textMapFromList (("x-host-trace", "not a trace field") : Propagator.textMapToList fields)))
              noPropagator = Propagator.Propagator [] (\_ context -> pure context) (\_ fields -> pure fields)
              recordingEmits =
                SpanProcessor
                  { spanProcessorOnStart = \_ _ -> pure (),
                    spanProcessorOnEnd = \finishedSpan -> do
                      hot <- readIORef (spanHot finishedSpan)
                      parentContext <- traverse Trace.getSpanContext (spanParent finishedSpan)
                      atomically (modifyTVar' emitSpans (++ [(hotName hot, spanContext finishedSpan, parentContext)])),
                    spanProcessorShutdown = pure ShutdownSuccess,
                    spanProcessorForceFlush = pure FlushSuccess
                  }
              emitName = Text.replace telemetryChannel (channelName FrameAddEntityType) spanBusEmit
              propagatedUnder (propagatorName, installedPropagator, emitTag) = do
                atomically (writeTVar emitSpans [])
                ambientTracer <- Trace.getGlobalTracerProvider
                recordingTracer <- Trace.createTracerProvider [recordingEmits] Trace.emptyTracerProviderOptions
                bracket_ (Trace.setGlobalTracerProvider recordingTracer) (Trace.setGlobalTracerProvider ambientTracer) $
                  bracket Propagator.getGlobalTextMapPropagator Propagator.setGlobalTextMapPropagator $ \_ -> do
                    Propagator.setGlobalTextMapPropagator installedPropagator
                    Telemetry.inTrace (Just carried) (void (Frame.addEntityType (Client.frame client) emitTag Nothing))
                emitted <- timeout 5000000 (atomically (readTVar emitSpans >>= \held -> let named = [(emitContext, parentContext) | (name, emitContext, parentContext) <- held, name == emitName] in check (not (null named)) >> pure named))
                emitContext <- case emitted of
                  Just [(emitContext, Just parentContext)]
                    | traceCarrierTraceparent (w3cTrace parentContext) == carriedTraceparent && Trace.traceId emitContext == Trace.traceId parentContext -> pure emitContext
                  _ -> ioError (userError ("with " ++ propagatorName ++ ", an emit made in a carried trace was not one span, a child of the carried one: " ++ show emitted))
                emitRequests <- values "requests" <$> readState peer
                let emitHeaders =
                      [ fields
                      | Object record <- emitRequests,
                        Just (Object body) <- [KM.lookup "body" record],
                        KM.lookup "channel" body == Just (String (channelName FrameAddEntityType)),
                        Just (Object payload) <- [KM.lookup "payload" body],
                        KM.lookup "tag" payload == Just (String emitTag),
                        Just (Object fields) <- [KM.lookup "headers" record]
                      ]
                    leftWith = w3cTrace emitContext
                require
                  ("with " ++ propagatorName ++ ", an emit did not carry its span's W3C trace and no other: " ++ show (emitHeaders, leftWith))
                  ( case emitHeaders of
                      [fields] ->
                        KM.lookup "traceparent" fields == Just (String (traceCarrierTraceparent leftWith))
                          && KM.lookup "tracestate" fields == fmap String (traceCarrierTracestate leftWith)
                          && KM.lookup "x-host-trace" fields == Nothing
                      _ -> False
                  )
          callerKey <- Context.newKey "HTTP propagation caller"
          callerContext <- getContext
          bracket (attachContext (Context.insert callerKey ("caller" :: Text) callerContext)) detachContext $ \_ ->
            mapM_ propagatedUnder [("no propagator", noPropagator, "Propagated"), ("a host's propagator that writes no W3C Trace Context", hostPropagator, "Hosted")]
          readIORef hostCalls >>= require "transport read or wrote a trace with the host's propagator, where the wire carries W3C Trace Context" . (== 0)
          restoredContext <- getContext
          require
            "transport propagation changed the caller's context"
            (Context.lookup callerKey restoredContext == Context.lookup callerKey callerContext)
          propagated <- readState peer
          let traces =
                [ trace
                | Object record <- values "requests" propagated,
                  Just (Object body) <- [KM.lookup "body" record],
                  Just (Object payload) <- [KM.lookup "payload" body],
                  Just trace <- [KM.lookup (Key.fromText traceField) payload]
                ]
          require "transport changed the domain payload to propagate a trace" (null traces)
          -- An emit made in a span the installed sampler dropped, inside a
          -- trace the application continues as a worker runs a job in its
          -- own (inTrace, WORKER-CONTRACT T1), is sent in that dropped span:
          -- its request carries the span's traceparent, unsampled, so the
          -- trace reaches the gateway though nothing records it.
          let begun = TraceCarrier {traceCarrierTraceparent = "00-5bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-00", traceCarrierTracestate = Nothing}
          undropping <- Trace.getGlobalTracerProvider
          dropping <- Trace.createTracerProvider [recordingEmits] Trace.emptyTracerProviderOptions {Trace.tracerProviderOptionsSampler = alwaysOff}
          droppedSpan <-
            bracket_ (Trace.setGlobalTracerProvider dropping) (Trace.setGlobalTracerProvider undropping) $
              Telemetry.inTrace (Just begun) $ do
                application <- Trace.getTracer dropping (Trace.instrumentationLibrary "http-cases" "0") Trace.tracerOptions
                Trace.inSpan'' application "the application's" Trace.defaultSpanArguments $ \opened -> do
                  void (Frame.addEntityType (Client.frame client) "Dropped" Nothing)
                  Trace.getSpanContext opened
          droppedRequests <- values "requests" <$> readState peer
          let droppedHeaders =
                [ fields
                | Object record <- droppedRequests,
                  Just (Object body) <- [KM.lookup "body" record],
                  KM.lookup "channel" body == Just (String (channelName FrameAddEntityType)),
                  Just (Object payload) <- [KM.lookup "payload" body],
                  KM.lookup "tag" payload == Just (String "Dropped"),
                  Just (Object fields) <- [KM.lookup "headers" record]
                ]
          require
            ("an emit made in a span the sampler dropped did not carry that span's trace, unsampled: " ++ show (droppedHeaders, droppedSpan))
            ( Trace.isValid droppedSpan
                && not (Trace.isSampled (Trace.traceFlags droppedSpan))
                && case droppedHeaders of
                  [fields] -> KM.lookup "traceparent" fields == Just (String (traceCarrierTraceparent (w3cTrace droppedSpan)))
                  _ -> False
            )
          -- So is one made in that dropped span's child, or its grandchild,
          -- which hs-opentelemetry begins with no span id of its own: its
          -- request carries the dropped span's trace, unsampled, naming a span
          -- (EVENT-BUS § Trace context on a relayed frame).
          let nestedIn depth action
                | depth <= (0 :: Int) = action
                | otherwise = do
                    application <- Trace.getTracer dropping (Trace.instrumentationLibrary "http-cases" "0") Trace.tracerOptions
                    Trace.inSpan'' application "the application's callee" Trace.defaultSpanArguments (const (nestedIn (depth - 1) action))
              nestedTag depth = "Dropped" <> Text.pack (show depth)
          nestedSpans <-
            bracket_ (Trace.setGlobalTracerProvider dropping) (Trace.setGlobalTracerProvider undropping) $
              Telemetry.inTrace (Just begun) $ do
                application <- Trace.getTracer dropping (Trace.instrumentationLibrary "http-cases" "0") Trace.tracerOptions
                Trace.inSpan'' application "the application's" Trace.defaultSpanArguments $ \opened ->
                  forM [1, 2] $ \depth -> do
                    nestedIn depth (void (Frame.addEntityType (Client.frame client) (nestedTag depth) Nothing))
                    Trace.getSpanContext opened
          nestedRequests <- values "requests" <$> readState peer
          let nestedHeaders depth =
                [ fields
                | Object record <- nestedRequests,
                  Just (Object body) <- [KM.lookup "body" record],
                  KM.lookup "channel" body == Just (String (channelName FrameAddEntityType)),
                  Just (Object payload) <- [KM.lookup "payload" body],
                  KM.lookup "tag" payload == Just (String (nestedTag depth)),
                  Just (Object fields) <- [KM.lookup "headers" record]
                ]
              inDroppedTrace dropped fields = case KM.lookup "traceparent" fields of
                Just (String sent) -> case Text.splitOn "-" sent of
                  ["00", trace, named, "00"] ->
                    trace == Text.splitOn "-" (traceCarrierTraceparent (w3cTrace dropped)) !! 1
                      && Text.length named == 16
                      && named /= Text.replicate 16 "0"
                  _ -> False
                _ -> False
          forM_ (zip [1 :: Int, 2] nestedSpans) $ \(depth, dropped) ->
            require
              ("an emit made " ++ show depth ++ " spans inside a span the sampler dropped did not carry that span's trace, unsampled, naming a span: " ++ show (nestedHeaders depth, dropped))
              (case nestedHeaders depth of [fields] -> inDroppedTrace dropped fields; _ -> False)
          -- A frame that carries no trace is received in a span of its own
          -- with no parent, begun through the installed tracer: its trace is
          -- the frame's when the tracer records the span, and none otherwise.
          reach peer "the trace a received frame is in"
          receipts <- newTVarIO []
          let recordingReceipts =
                SpanProcessor
                  { spanProcessorOnStart = \_ _ -> pure (),
                    spanProcessorOnEnd = \ended -> readIORef (spanHot ended) >>= \hot -> atomically (modifyTVar' receipts (++ [(hotName hot, spanContext ended, null (spanParent ended))])),
                    spanProcessorShutdown = pure ShutdownSuccess,
                    spanProcessorForceFlush = pure FlushSuccess
                  }
              receiptName = Text.replace telemetryChannel (channelName FrameEntityTypeAddOk) spanBusRecv
              -- The trace the frame a request is answered with is delivered
              -- in, which the client's bus the transport is bridged into is
              -- given too.
              answeredTrace = do
                atomically (writeTVar receipts [])
                Local.events (Client.bus client) (channelName FrameEntityTypeAddOk) $ \bridged ->
                  Bus.frames (Client.wire client) FrameEntityTypeAddOk NoScope $
                    \heard -> do
                      void (Frame.addEntityType (Client.frame client) "Received" Nothing)
                      next <- Stream.next heard
                      onBus <- Stream.next bridged
                      case (next, onBus) of
                        (Right (Bus.Heard delivered, _), Right (Transport.Arrived bridgedFrame, _)) -> do
                          require
                            ("the client's bus was given another trace than the frame's: " ++ show (Transport.frameTrace bridgedFrame, Bus.deliveredTrace delivered))
                            (Transport.frameTrace bridgedFrame == Bus.deliveredTrace delivered)
                          pure (Bus.deliveredTrace delivered)
                        _ -> ioError (userError "the frame a request was answered with was not heard on the wire and on the client's bus")
              receivedUnder processors sampler = do
                ambientTracer <- Trace.getGlobalTracerProvider
                installed <- Trace.createTracerProvider processors Trace.emptyTracerProviderOptions {Trace.tracerProviderOptionsSampler = sampler}
                bracket_ (Trace.setGlobalTracerProvider installed) (Trace.setGlobalTracerProvider ambientTracer) answeredTrace
          -- Every case before this one that installs a tracer provider puts
          -- back the one it found, so none is installed here.
          untraced <- answeredTrace
          require ("a frame received with no tracer installed was given a trace: " ++ show untraced) (untraced == Nothing)
          unprocessed <- receivedUnder [] alwaysOn
          require ("a frame received by a tracer provider with no span processor was given a trace: " ++ show unprocessed) (unprocessed == Nothing)
          sampled <- receivedUnder [recordingReceipts] alwaysOn
          recorded <- timeout 5000000 (atomically (readTVar receipts >>= \held -> let named = [(context, rooted) | (name, context, rooted) <- held, name == receiptName] in check (not (null named)) >> pure named))
          require
            ("a frame's receipt was not recorded as one root span whose trace the frame was given: " ++ show (recorded, sampled))
            (case recorded of Just [(context, True)] -> sampled == Just (w3cTrace context) && Trace.isSampled (Trace.traceFlags context); _ -> False)
          -- The emit the frame answers and the frame's receipt were each
          -- recorded in a span: their lines are written in those spans' traces.
          answered <- readTVarIO receipts
          let emits = [context | (name, context, _) <- answered, name == emitName]
              traceIdOf = Id.traceIdBaseEncodedText Id.Base16 . Trace.traceId
          case (emits, recorded) of
            ([emitted], Just [(received, _)]) ->
              modifyIORef'
                live
                ( ++
                    [ (ServiceTelemetryLogLinesBusOpsItemEMIT, channelName FrameAddEntityType, traceIdOf emitted),
                      (ServiceTelemetryLogLinesBusOpsItemRECV, channelName FrameEntityTypeAddOk, traceIdOf received)
                    ]
                )
            _ -> ioError (userError ("the emit a frame answers was not recorded as one span: " ++ show emits))
          dropped <- receivedUnder [recordingReceipts] alwaysOff
          droppedReceipts <- readTVarIO receipts
          require ("a frame whose receipt the sampler dropped was given a trace: " ++ show dropped) (dropped == Nothing && null [() | (name, _, _) <- droppedReceipts, name == receiptName])
          httpFaults peer http client resource clock waits
          reach peer "the typed namespaces and content reads"
          case Client.auth client of
            Nothing -> ioError (userError "HTTP client has no auth namespace")
            Just auth -> do
              Auth.me auth >>= require "typed current user changed" . (== fromFixture "UserResponse")
              Auth.protectedResourceMetadata auth >>= require "protected metadata changed" . (== fromFixture "ProtectedResourceMetadata")
          case Client.system client of
            Nothing -> ioError (userError "HTTP client has no system namespace")
            Just statusNamespace -> do
              System.healthCheck statusNamespace >>= require "typed health changed" . (== fromFixture "HealthResponse")
              System.status statusNamespace >>= require "typed status changed" . (== fromFixture "StatusResponse")
          Content.getResourceGraph contents resource >>= require "typed resource graph changed" . (== fromFixture "GetResourceResponse")
          Content.getAnnotations contents resource >>= require "typed annotation response changed" . (== fromFixture "GetAnnotationsResponse")
          contextKey <- Context.newKey "HTTP consumer context"
          beforeContext <- getContext
          bracket (attachContext (Context.insert contextKey ("consumer" :: Text) beforeContext)) detachContext $ \_ ->
            Content.getBinaryStream contents resource Nothing $ \(ResourceRepresentationStream chunks _) -> do
              actualContext <- getContext
              require "HTTP callback lost the caller's trace context" (Context.lookup contextKey actualContext == Just "consumer")
              Stream.effects chunks
          afterContext <- getContext
          require "HTTP callback leaked its context to the caller" (Context.lookup contextKey afterContext == Context.lookup contextKey beforeContext)
          binary <- Content.getBinary contents resource Nothing
          require "download did not preserve bytes/media type" (binaryValue (resourceRepresentationData binary) == encodeUtf8 "hello λ" && resourceRepresentationContentType binary == "text/plain; charset=utf-8")
          escaped <- Content.getBinaryStream contents resource Nothing (pure . resourceRepresentationStreamStream)
          outside <- try (Stream.effects escaped) :: IO (Either TransportError ())
          require "escaped content reader was usable" (either (const True) (const False) outside)
          reach peer "uploads"
          atomically (writeTVar supplied (Just "renew-upload"))
          opens <- newIORef (0 :: Int)
          progress <- newIORef []
          let bytes = encodeUtf8 "complete upload λ"
              source = Produced (Just (fromIntegral (Bytes.length bytes))) (\consume -> modifyIORef' opens (+ 1) >> openingOf bytes consume)
          uploaded <- putting source (\value -> modifyIORef' progress (++ [value]))
          require "upload response changed" (uploaded == fromFixture "CreateResourceResponse")
          readIORef opens >>= require "renewal did not reopen the complete upload" . (== 2)
          readIORef renewals >>= require "renewal did not receive the refused token exactly once" . (== ["renew-upload"])
          notices <- readIORef progress
          let total = fromIntegral (Bytes.length bytes)
              sending reports = [report | report@(UploadProgressProgress _) <- reports]
              sent reports = [uploadProgressProgressBytesUploaded done | UploadProgressProgress done <- reports]
          require "upload reports are not its size, its progress and its resource" (notices == [uploadStarted (Just total)] ++ sending notices ++ [uploadFinished (createResourceResponseResourceId uploaded)])
          require "upload progress decreased across replay" (and (zipWith (<=) (sent notices) (drop 1 (sent notices))))
          require "upload progress lost its total" (drop (length (sending notices) - 1) (sending notices) == [uploadSent total (Just total)])
          state <- readState peer
          let uploads = values "uploads" state
          case uploads of
            [first, second] -> require "upload attempts changed the idempotency key" (field "key" first == field "key" second)
            _ -> ioError (userError "upload did not have exactly two attempts")
          require "replayed upload lost bytes" (all ((== [bytes]) . partsNamed "file") uploads)
          postControl peer "/test/config" (object ["uploadStatuses" .= ([503] :: [Int])])
          retryProgress <- newIORef []
          began <- readTVarIO clock
          retriedUpload <- async (putting source (\value -> modifyIORef' retryProgress (++ [value])))
          let retryAt = began + Timing.requestRetryPauseMs * 1000000
          waitForDeadline waits retryAt
          atomically (writeTVar clock retryAt)
          wait retriedUpload >>= require "retried upload returned another resource" . (== uploaded)
          readIORef opens >>= require "a retry did not reopen the upload's byte source" . (== 4)
          afterRetry <- readState peer
          let repeats = drop 2 (values "uploads" afterRetry)
          case repeats of
            [first, second] -> do
              require "an upload retry changed its idempotency key" (field "key" first == field "key" second)
              require "another upload reused an earlier upload's key" (field "key" first `notElem` map (field "key") uploads)
            _ -> ioError (userError "keyed upload did not have exactly one retry")
          retriedNotices <- readIORef retryProgress
          require "upload progress decreased across retry" (and (zipWith (<=) (sent retriedNotices) (drop 1 (sent retriedNotices))))
          let invalidSource = Produced (Just (-1)) (openingOf bytes)
          invalidUpload <- try (putting invalidSource (const (pure ()))) :: IO (Either TransportError CreateResourceResponse)
          require "negative upload size was accepted" (either ((== Code.TransportBadRequest) . transportErrorCode) (const False) invalidUpload)
          -- protocol's wire cases upload-unsized-progress and upload-unsized-unanswered, held here.
          unsizedOpens <- newIORef (0 :: Int)
          unsizedProgress <- newIORef []
          let unsizedBytes = encodeUtf8 "no length stated, every byte sent"
              unsized = Produced Nothing (\consume -> modifyIORef' unsizedOpens (+ 1) >> openingOf unsizedBytes consume)
              unsizedUploads = filter ((== Just (Bool False)) . field "sized") . values "uploads"
              whole = (== [unsizedBytes]) . partsNamed "file"
          putting unsized (\value -> modifyIORef' unsizedProgress (++ [value])) >>= require "unsized upload returned another resource" . (== uploaded)
          unsizedNotices <- readIORef unsizedProgress
          let unsizedSent = [uploadProgressProgressBytesUploaded done | UploadProgressProgress done <- unsizedNotices]
          require "an unsized upload stated a total" (all (\notice -> case notice of UploadProgressStarted opened -> uploadProgressStartedTotalBytes opened == Nothing; UploadProgressProgress done -> uploadProgressProgressTotalBytes done == Nothing; UploadProgressFinished _ -> True) unsizedNotices)
          require "an unsized upload's progress decreased" (and (zipWith (<=) unsizedSent (drop 1 unsizedSent)))
          require "an unsized upload's progress did not reach all of it" (drop (length unsizedSent - 1) unsizedSent == [fromIntegral (Bytes.length unsizedBytes)])
          require "an unsized upload did not end with its resource" (drop (length unsizedNotices - 1) unsizedNotices == [uploadFinished (createResourceResponseResourceId uploaded)])
          readIORef unsizedOpens >>= require "an unsized upload was not opened once" . (== 1)
          sentUnsized <- unsizedUploads <$> readState peer
          require "an unsized upload stated a length or lost bytes" (length sentUnsized == 1 && all whole sentUnsized)
          postControl peer "/test/config" (object ["uploadsUnanswered" .= (1 :: Int)])
          unansweredBegan <- readTVarIO clock
          resent <- async (putting unsized (const (pure ())))
          let resendAt = unansweredBegan + Timing.requestRetryPauseMs * 1000000
          waitForDeadline waits resendAt
          atomically (writeTVar clock resendAt)
          wait resent >>= require "a resent unsized upload returned another resource" . (== uploaded)
          readIORef unsizedOpens >>= require "an unanswered unsized upload was not opened again" . (== 3)
          resentUnsized <- drop 1 . unsizedUploads <$> readState peer
          case resentUnsized of
            [first, second] -> require "a resent unsized upload changed its key or lost bytes" (field "key" first == field "key" second && all whole resentUnsized)
            _ -> ioError (userError "an unanswered unsized upload was not sent exactly twice")
          -- Each opening of a source is released: on success, on its failure, on the network's, on cancel.
          -- An empty source reports its start and then 0 bytes; an unsized upload's span states no size.
          let emptyUpload what empty expected = do
                opened <- newIORef 0
                released <- newIORef 0
                reported <- newIORef []
                putting (counted opened released empty) (\value -> modifyIORef' reported (++ [value])) >>= require (what ++ " returned another resource") . (== uploaded)
                readIORef reported >>= require (what ++ " did not report its start and then 0 bytes") . (== expected)
                openings what opened released 1
          ((), sizes) <- withSpanSizes $ do
            emptyUpload "an empty sized upload" (Content.byteSourceOf Bytes.empty) [uploadStarted (Just 0), uploadSent 0 (Just 0), uploadFinished (createResourceResponseResourceId uploaded)]
            emptyUpload "an empty unsized upload" (Produced Nothing (openingOf Bytes.empty)) [uploadStarted Nothing, uploadSent 0 Nothing, uploadFinished (createResourceResponseResourceId uploaded)]
          require "an upload's span stated a size its source does not state" (sizes == [Just (toAttribute (0 :: Int64)), Nothing])
          -- A source that fails ends its upload as error, in its own words, and is not retried.
          let sourceFails what failing said = do
                opened <- newIORef 0
                released <- newIORef 0
                outcome <- timeout 10000000 (try (putting (counted opened released failing) (const (pure ()))))
                problem <- case outcome of
                  Nothing -> ioError (userError (what ++ " was retried"))
                  Just (Right _) -> ioError (userError (what ++ " was uploaded"))
                  Just (Left problem) -> pure problem
                require
                  (what ++ " did not end as the source's error: " ++ show problem)
                  (transportErrorCode problem == Code.TransportError && httpStatus problem == Nothing && Text.isPrefixOf "Upload source failed: " (transportErrorMessage problem) && Text.isInfixOf said (transportErrorMessage problem))
                openings what opened released 1
                pure problem
              stated = fromIntegral (Bytes.length bytes)
          Transport.errors (Client.transport client) $ \failures -> do
            problem <- sourceFails "a source whose read fails" (Produced (Just stated) (\consume -> consume (ioError (userError "the disk failed")))) "the disk failed"
            noticed <- Stream.toList_ (Stream.take 1 failures)
            require "a source's failure was not reported as a transport failure" (noticed == [problem])
          void (sourceFails "a source that cannot be opened" (Produced (Just stated) (\_ -> ioError (userError "the file is gone"))) "the file is gone")
          void (sourceFails "a source shorter than its stated length" (Produced (Just (stated + 5)) (openingOf bytes)) "fewer bytes")
          void (sourceFails "a source longer than its stated length" (Produced (Just (stated - 5)) (openingOf bytes)) "more bytes")
          -- A release that fails never changes the upload's outcome: it is reported as the source's error.
          Transport.errors (Client.transport client) $ \failures -> do
            let releaseFails = Produced (Just stated) (\consume -> openingOf bytes consume >> ioError (userError "the handle would not close"))
            putting releaseFails (const (pure ())) >>= require "an upload whose source's release failed did not resolve with its resource" . (== uploaded)
            noticed <- Stream.toList_ (Stream.take 1 failures)
            require
              ("a failed release was not reported as the source's error: " ++ show noticed)
              (map transportErrorCode noticed == [Code.TransportError] && all (Text.isInfixOf "the handle would not close" . transportErrorMessage) noticed)
          Transport.errors (Client.transport client) $ \failures -> do
            let bothFail = Produced (Just stated) (\consume -> consume (ioError (userError "the disk failed")) `finally` ioError (userError "the handle would not close"))
            outcome <- timeout 10000000 (try (putting bothFail (const (pure ()))))
            problem <- case outcome of
              Just (Left problem) -> pure problem
              _ -> ioError (userError "a source whose read and release failed did not end with its read's failure")
            require
              ("a failed release replaced the failure that ended the sending: " ++ show problem)
              (transportErrorCode problem == Code.TransportError && Text.isInfixOf "the disk failed" (transportErrorMessage problem))
            noticed <- Stream.toList_ (Stream.take 2 failures)
            require
              ("a failed release on a failure path was not reported beside the failure: " ++ show noticed)
              (any (Text.isInfixOf "the handle would not close" . transportErrorMessage) noticed && problem `elem` noticed)
          -- The network failing mid-body is retried once, then unavailable. Only an upload over 1 MiB is cut: the
          -- small ones the cases above abandoned can reach the peer's handler after this is set.
          postControl peer "/test/config" (object ["uploadsCut" .= (2 :: Int), "faultedUploadsOver" .= (1048576 :: Int)])
          cutOpened <- newIORef 0
          cutReleased <- newIORef 0
          let piece = Bytes.replicate 262144 120
              large = Produced (Just (64 * fromIntegral (Bytes.length piece))) $ \consume -> do
                left <- newIORef (64 :: Int)
                consume (atomicModifyIORef' left (\n -> (n - 1, if n > 0 then piece else Bytes.empty)))
          cutBegan <- readTVarIO clock
          cutUpload <- async (try (putting (counted cutOpened cutReleased large) (const (pure ()))) :: IO (Either TransportError CreateResourceResponse))
          let cutRetryAt = cutBegan + Timing.requestRetryPauseMs * 1000000
          race (waitForDeadline waits cutRetryAt) (wait cutUpload) >>= either pure (\outcome -> ioError (userError ("a network failure mid-body was not retried: " ++ show outcome)))
          atomically (writeTVar clock cutRetryAt)
          cutOutcome <- wait cutUpload
          require
            ("a network failure mid-body did not end unavailable after its one retry: " ++ show cutOutcome)
            (either ((== Code.TransportUnavailable) . transportErrorCode) (const False) cutOutcome)
          openings "an upload the network failed mid-body" cutOpened cutReleased 2
          -- Cancelled mid-body, the opening is released.
          stalledOpened <- newIORef 0
          stalledReleased <- newIORef 0
          inBody <- newEmptyTMVarIO
          let stalled = Produced (Just 8) (\consume -> consume (atomically (putTMVar inBody ()) >> forever (threadDelay 1000000)))
          stalledUpload <- async (putting (counted stalledOpened stalledReleased stalled) (const (pure ())))
          atomically (takeTMVar inBody)
          cancel stalledUpload
          openings "an upload cancelled mid-body" stalledOpened stalledReleased 1
          -- An upload cancelled while its connection is stalled releases its opening: the peer reads the body's
          -- first 64 KiB and then nothing more, holding the connection. The case waits on the peer's stall. Only an
          -- upload over 1 MiB is stalled, not the one cancelled mid-body above.
          postControl peer "/test/config" (object ["uploadsStalled" .= (1 :: Int), "faultedUploadsOver" .= (1048576 :: Int)])
          blockedOpened <- newIORef 0
          blockedReleased <- newIORef 0
          let block = Bytes.replicate 65536 120
              stalledFile = Produced (Just (512 * fromIntegral (Bytes.length block))) $ \consume -> do
                left <- newIORef (512 :: Int)
                consume (atomicModifyIORef' left (\n -> (n - 1, if n > 0 then block else Bytes.empty)))
              releasedAll = readIORef blockedReleased >>= \released -> unless (released == 1) (threadDelay 1000 >> releasedAll)
          blockedUpload <- async (putting (counted blockedOpened blockedReleased stalledFile) (const (pure ())))
          void (awaitState peer ((== 1) . count "stalled"))
          readIORef blockedOpened >>= require "an upload whose connection is stalled was not opened once" . (== 1)
          readIORef blockedReleased >>= require "an upload whose connection is stalled was released before its cancel" . (== 0)
          cancelled <- timeout 5000000 (cancel blockedUpload >> releasedAll)
          require "an upload cancelled while its connection is stalled did not release its opening within 5 s" (cancelled == Just ())
          openings "an upload cancelled while its connection is stalled" blockedOpened blockedReleased 1
          -- A held file states its size as the total, is read from its first byte each time it is sent, and is closed
          -- however its sending ends. GHC locks a file it has open, so one that opens for writing is closed.
          temporary <- getTemporaryDirectory
          (heldPath, heldHandle) <- openBinaryTempFile temporary "xynolog-held.txt"
          let heldText = Text.replicate 20000 "held file "
              heldSize = fromIntegral (Bytes.length (encodeUtf8 heldText))
              writable = try (withBinaryFile heldPath AppendMode (const (pure ()))) :: IO (Either IOException ())
              closedFile what = writable >>= require (what ++ " left its file open") . either (const False) (const True)
              sizedUploads = filter ((== Just (Bool True)) . field "sized") . values "uploads"
              wholeFile = (== [encodeUtf8 heldText]) . partsNamed "file"
              -- A held file that cannot be opened has no size: its upload begins stating none, and fails.
              uploadFails what held said = do
                heard <- newIORef []
                outcome <- timeout 10000000 (try (putting held (\value -> modifyIORef' heard (++ [value]))))
                problem <- case outcome of
                  Just (Left problem) -> pure problem
                  _ -> ioError (userError (what ++ " was uploaded or retried"))
                require
                  (what ++ " did not end as the source's error, its cause kept: " ++ show problem)
                  (transportErrorCode problem == Code.TransportError && httpStatus problem == Nothing && Text.isPrefixOf "Upload source failed: " (transportErrorMessage problem) && Text.isInfixOf said (transportErrorMessage problem))
                beginning <- readIORef heard
                require (what ++ " did not begin stating no size: " ++ show beginning) (beginning == [uploadStarted Nothing])
                pure problem
          Bytes.hPut heldHandle (encodeUtf8 heldText) >> hClose heldHandle
          heldProgress <- newIORef []
          heldBefore <- length . sizedUploads <$> readState peer
          postControl peer "/test/config" (object ["uploadsUnanswered" .= (1 :: Int)])
          heldBegan <- readTVarIO clock
          heldUpload <- async (putting (Held heldPath) (\value -> modifyIORef' heldProgress (++ [value])))
          let heldResendAt = heldBegan + Timing.requestRetryPauseMs * 1000000
          waitForDeadline waits heldResendAt
          atomically (writeTVar clock heldResendAt)
          wait heldUpload >>= require "a held file's upload returned another resource" . (== uploaded)
          closedFile "a held file's upload"
          heldNotices <- readIORef heldProgress
          require
            ("a held file's upload did not state its size as the total: " ++ show heldNotices)
            (take 1 heldNotices == [uploadStarted (Just heldSize)] && uploadSent heldSize (Just heldSize) `elem` heldNotices && and [reported == Just heldSize | UploadProgressProgress (MkUploadProgressProgress _ _ reported) <- heldNotices])
          sentHeld <- drop heldBefore . sizedUploads <$> readState peer
          case sentHeld of
            [first, second] -> require "a resent held file changed its key or was not read from its first byte" (field "key" first == field "key" second && all wholeFile sentHeld)
            _ -> ioError (userError "an unanswered held file was not sent exactly twice")
          Transport.errors (Client.transport client) $ \failures -> do
            uploadsBefore <- length . values "uploads" <$> readState peer
            problem <- uploadFails "a held file that is missing" (Held (heldPath ++ ".missing")) "does not exist"
            noticed <- Stream.toList_ (Stream.take 1 failures)
            require "a missing held file's failure was not reported" (noticed == [problem])
            uploadsAfter <- length . values "uploads" <$> readState peer
            require "a missing held file was sent" (uploadsAfter == uploadsBefore)
          createDirectory (heldPath ++ ".directory")
          void (uploadFails "a held file that cannot be read" (Held (heldPath ++ ".directory")) "is a directory")
          removeDirectory (heldPath ++ ".directory")
          grown <- newIORef False
          let grow notice = case notice of
                UploadProgressProgress (MkUploadProgressProgress _ done _) | done > 0 -> do
                  first <- atomicModifyIORef' grown (\was -> (True, not was))
                  when first (callProcess "sh" ["-c", "printf grown >> \"$1\"", "sh", heldPath])
                _ -> pure ()
          grew <- timeout 10000000 (try (putting (Held heldPath) grow))
          case grew of
            Just (Left problem) ->
              require
                ("a held file that grew mid-send did not fail as a length mismatch: " ++ show problem)
                (transportErrorCode problem == Code.TransportError && Text.isInfixOf "more bytes than the length it states" (transportErrorMessage problem))
            _ -> ioError (userError "a held file that grew mid-send was uploaded or retried")
          closedFile "a held file that grew mid-send"
          inHeldBody <- newEmptyTMVarIO
          let stall notice = case notice of
                UploadProgressProgress (MkUploadProgressProgress _ done _) | done > 0 -> atomically (putTMVar inHeldBody ()) >> forever (threadDelay 1000000)
                _ -> pure ()
          stalledHeld <- async (putting (Held heldPath) stall)
          atomically (takeTMVar inHeldBody)
          writable >>= require "a held file mid-send could be opened for writing, so whether it is closed goes unseen" . either (const True) (const False)
          cancel stalledHeld
          closedFile "a held file whose upload was cancelled mid-body"
          -- One upload has one length: a held file found another size when it is to be sent again fails the upload
          -- as its source's error, is not sent again, and every report states the size it had when the upload began.
          Bytes.writeFile heldPath (encodeUtf8 heldText)
          Transport.errors (Client.transport client) $ \failures -> do
            resizedBefore <- length . sizedUploads <$> readState peer
            resizedProgress <- newIORef []
            postControl peer "/test/config" (object ["uploadsUnanswered" .= (1 :: Int)])
            resizedBegan <- readTVarIO clock
            resizedUpload <- async (try (putting (Held heldPath) (\value -> modifyIORef' resizedProgress (++ [value]))) :: IO (Either TransportError CreateResourceResponse))
            let resizedResendAt = resizedBegan + Timing.requestRetryPauseMs * 1000000
            race (waitForDeadline waits resizedResendAt) (wait resizedUpload) >>= either pure (\outcome -> ioError (userError ("an unanswered held file was not to be sent again: " ++ show outcome)))
            callProcess "sh" ["-c", "printf resized >> \"$1\"", "sh", heldPath]
            atomically (writeTVar clock resizedResendAt)
            problem <-
              timeout 10000000 (wait resizedUpload) >>= \outcome -> case outcome of
                Just (Left problem) -> pure problem
                _ -> ioError (userError "a held file found resized was uploaded or retried")
            require
              ("a held file found resized did not end as the source's error, naming both sizes: " ++ show problem)
              ( transportErrorCode problem == Code.TransportError
                  && httpStatus problem == Nothing
                  && Text.isPrefixOf "Upload source failed: " (transportErrorMessage problem)
                  && Text.isInfixOf ("not the " <> Text.pack (show heldSize) <> " it states") (transportErrorMessage problem)
              )
            noticed <- Stream.toList_ (Stream.take 1 failures)
            require "a held file found resized was not reported" (noticed == [problem])
            sentResized <- drop resizedBefore . sizedUploads <$> readState peer
            require "a held file found resized was sent again" (length sentResized == 1)
            resizedNotices <- readIORef resizedProgress
            require
              ("a held file found resized reported another total than its size when the upload began: " ++ show resizedNotices)
              (take 1 resizedNotices == [uploadStarted (Just heldSize)] && and [reported == Just heldSize | UploadProgressProgress (MkUploadProgressProgress _ _ reported) <- resizedNotices])
          closedFile "a held file found resized"
          removeFile heldPath
          severalFileCases peer client queries fixtures supplied renewals clock waits
          conversationCases peer client fixtures supplied renewals clock waits
          anchoredTextReads peer client resource
          malformed <- either (ioError . userError) pure (mkResourceId "malformed")
          malformedAnswer <- try (Content.getResourceGraph contents malformed) :: IO (Either TransportError GetResourceResponse)
          require "malformed HTTP JSON was accepted" (either ((== Code.TransportError) . transportErrorCode) (const False) malformedAnswer)
          refused <- either (ioError . userError) pure (mkResourceId "refused")
          Transport.errors (Client.transport client) $ \failures -> do
            answer <- try (Content.getBinary contents refused Nothing) :: IO (Either TransportError ResourceRepresentation)
            case answer of
              Right _ -> ioError (userError "HTTP refusal became content")
              Left problem -> do
                require "HTTP refusal lost the gateway's words/status" (httpStatus problem == Just 403 && transportErrorCode problem == Code.TransportForbidden && Text.isInfixOf "gateway words preserved" (transportErrorMessage problem))
                noticed <- Stream.toList_ (Stream.take 1 failures)
                require "HTTP refusal was not observed before throw" (noticed == [problem])
          readIORef hookRequests >>= require "caller HTTP hooks were not used" . (> 10)
          Content.dispose contents
          closedContent <- try (Content.getBinary contents resource Nothing) :: IO (Either BusRequestError ResourceRepresentation)
          require "disposed content still performed I/O" (either ((== Code.BusRequestClosed) . busRequestErrorCode) (const False) closedContent)
          Gateway.healthCheck (Http.gateway http) >>= require "disposing content closed the caller's HTTP pool" . (== fromFixture "HealthResponse")
        )
        `finally` Client.dispose client
      reach peer "the client's disposal"
      Client.dispose client
      _ <- awaitState peer (\value -> length (values "subscriptions" value) == count "disconnected" value)
      mediaUrlCases peer (options pool)
      credentialCases peer (options pool) supplied renewals clock waits
      recoveryCases peer (options pool) clock waits
      pure ()

-- | Each parameter the gateway's paths name is one an id fills, and one no id is given for is never left out.
pathCases :: Value -> IO ()
pathCases document = do
  let every = [OfResource (identified (mkResourceId "r1")), OfConversation (identified (mkConversationId "c-1")), OfTurn (identified (mkTurnId "t-2")), OfRun (identified (mkRunId "run-1"))]
      paths = case field "paths" document of
        Just (Object stated) -> map Key.toText (KM.keys stated)
        _ -> error "the OpenAPI document has no paths"
  forM_ paths $ \path ->
    require
      ("the gateway's path " ++ Text.unpack path ++ " names a parameter no id fills: " ++ show (filledPath path every))
      (either (const False) (not . Text.any (`elem` ['{', '}'])) (filledPath path every))
  require
    "a message's path is not its conversation and its turn"
    (filledPath (Routes.routePath Routes.UploadMessage) every == Right "/conversations/c-1/turns/t-2")
  require
    "a path was filled without an id it names"
    (filledPath (Routes.routePath Routes.UploadMessage) [OfConversation (identified (mkConversationId "c-1"))] == Left "HTTP path parameter was not supplied: turnId")

-- | An upload that states every member the request has but further files.
everyMember :: PutBinaryRequest
everyMember =
  PutBinaryRequest
    { putBinaryRequestName = "upload λ\".txt",
      putBinaryRequestFile = Content.byteSourceOf pictureBytes,
      putBinaryRequestFormat = "text/plain",
      putBinaryRequestStorageUri = "local",
      putBinaryRequestLanguage = Just "en",
      putBinaryRequestRepresentations = Nothing,
      putBinaryRequestEntityTypes = Just ["Person"],
      putBinaryRequestSourceAnnotationId = Just (identified (mkAnnotationId "a1")),
      putBinaryRequestSourceResourceId = Just (identified (mkResourceId "r1")),
      putBinaryRequestGenerationPrompt = Just "Write it.",
      putBinaryRequestOriginatedFrom = Just (ResourceOrigin {resourceOriginAddress = "https://example.org/a.txt", resourceOriginLearned = OriginLearnedRead}),
      putBinaryRequestInstrument = Just [Instrument {instrumentName = "gemma3:27b", instrumentProvider = Just "ollama", instrumentVersion = Just "1", instrumentSettings = Just (KM.fromList [("temperature", InstrumentSettingsValueNumber 0.2), ("think", InstrumentSettingsValueBoolean False), ("format", InstrumentSettingsValueText "json λ")])}],
      putBinaryRequestJobId = Just (identified (mkJobId "j1")),
      putBinaryRequestAttempt = Just (JobAttempt 2),
      putBinaryRequestIsDraft = Just True,
      putBinaryRequestCloneToken = Just "credential-not-for-bus-log",
      putBinaryRequestArchiveOriginal = Just False
    }

identified :: Either String identifier -> identifier
identified = either error id

-- | The form of 'everyMember' with a sketch and a caption: each member as its text, and each file as its bytes.
everyMemberForm :: ResourceUpload
everyMemberForm =
  ResourceUpload
    { resourceUploadName = "upload λ\".txt",
      resourceUploadFile = Binary pictureBytes,
      resourceUploadRepresentation = Just [Binary sketchBytes, Binary captionBytes],
      resourceUploadRepresentationFields =
        Just
          "[{\"format\":\"application/vnd.apple.drawing\",\"instrument\":\"[{\\\"name\\\":\\\"Apple Pencil\\\"}]\",\"rel\":\"source\",\"storageUri\":\"file://uploads/sketch.drawing\"},{\"format\":\"text/plain\",\"language\":\"es\",\"rel\":\"other\",\"storageUri\":\"caption.txt\"}]",
      resourceUploadFormat = "text/plain",
      resourceUploadStorageUri = "local",
      resourceUploadLanguage = Just "en",
      resourceUploadEntityTypes = Just "[\"Person\"]",
      resourceUploadSourceAnnotationId = Just (identified (mkAnnotationId "a1")),
      resourceUploadSourceResourceId = Just (identified (mkResourceId "r1")),
      resourceUploadGenerationPrompt = Just "Write it.",
      resourceUploadOriginatedFrom = Just "{\"address\":\"https://example.org/a.txt\",\"learned\":\"read\"}",
      resourceUploadInstrument = Just "[{\"name\":\"gemma3:27b\",\"provider\":\"ollama\",\"settings\":{\"format\":\"json λ\",\"temperature\":0.2,\"think\":false},\"version\":\"1\"}]",
      resourceUploadJobId = Just (identified (mkJobId "j1")),
      resourceUploadAttempt = Just "2",
      resourceUploadIsDraft = Just "true",
      resourceUploadCloneToken = Just "credential-not-for-bus-log",
      resourceUploadArchiveOriginal = Just "false"
    }

-- | An upload of several files, a file added to a resource, and the reads of a file by its checksum.
severalFileCases :: Peer -> Client.Client -> [Text] -> Map.Map Text Value -> TVar (Maybe Text) -> IORef [Text] -> TVar Integer -> TVar (Set.Set Integer) -> IO ()
severalFileCases peer client queries fixtures supplied renewals clock waits = do
  reach peer "an upload of several files"
  (((whole, unstated), sent), sizes) <- withSpanSizes $ withUploads peer $ do
    stated <- reporting (Content.putBinary contents (bringing (Just [sketch, caption])))
    (,) stated <$> reporting (Content.putBinary contents (bringing (Just [sketch {putRepresentationRequestFile = Produced Nothing (openingOf sketchBytes)}, caption])))
  let created = fromFixture "CreateResourceResponse"
      made = createResourceResponseResourceId created
      everyPart upload = sentMembers upload == statedMembers everyMemberForm
      everyFile = [("file", ("upload λ%22.txt", "text/plain")), ("representation", ("sketch.drawing", "application/vnd.apple.drawing")), ("representation", ("caption.txt", "text/plain"))]
  require "an upload of several files returned another resource" (fst whole == created && fst unstated == created)
  require ("the parts of an upload of several files are not its members and its files' bytes: " ++ show (map sentMembers sent)) (length sent == 2 && all everyPart sent)
  require ("an upload's files were not sent in order, each with its name and media type: " ++ show (map filesOf sent)) (all ((== everyFile) . filesOf) sent)
  require "an upload stated a length without one from each file, or none with one from each" (map (field "sized") sent == [Just (Bool True), Just (Bool False)])
  require ("an upload of several files did not report them as one count: " ++ show (snd whole)) (reportsAll (Just severalSize) severalSize made (snd whole))
  require ("an upload one of whose files states no length stated a total: " ++ show (snd unstated)) (reportsAll Nothing severalSize made (snd unstated))
  require ("an upload's span did not state its files' size together: " ++ show sizes) (sizes == [Just (toAttribute (fromInteger severalSize :: Int64)), Nothing])
  forM_ [Nothing, Just []] $ \none -> do
    ((), alone) <- withUploads peer (void (Content.putBinary contents (bringing none) (const (pure ()))))
    require
      "an upload without further files was not sent as its one file and the text of its other members"
      (map sentMembers alone == [statedMembers everyMemberForm {resourceUploadRepresentation = Nothing, resourceUploadRepresentationFields = Nothing}])
  forM_ [(Nothing, Nothing), (Just [], Just "[]")] $ \(given, stated) -> do
    ((), said) <- withUploads peer (void (Content.putBinary contents (bringing Nothing) {putBinaryRequestInstrument = given} (const (pure ()))))
    require
      ("an upload given the instrument " ++ show given ++ " did not state what it was given: " ++ show (map sentMembers said))
      (map sentMembers said == [statedMembers everyMemberForm {resourceUploadRepresentation = Nothing, resourceUploadRepresentationFields = Nothing, resourceUploadInstrument = stated}])

  reach peer "several files sent again"
  counts <- traverse (const ((,) <$> newIORef 0 <*> newIORef 0)) [(), (), ()]
  postControl peer "/test/config" (object ["uploadsUnanswered" .= (1 :: Int)])
  let countedFiles = zipWith (\(opened, released) bytes -> counted opened released (Content.byteSourceOf bytes)) counts [pictureBytes, sketchBytes, captionBytes]
      ofFiles sources = case sources of
        first : rest -> (bringing (Just (zipWith (\file source -> file {putRepresentationRequestFile = source}) [sketch, caption] rest))) {putBinaryRequestFile = first}
        [] -> error "an upload of no files"
  ((_, repeatedNotices), repeated) <- withUploads peer (retried clock waits (reporting (Content.putBinary contents (ofFiles countedFiles))))
  forM_ counts $ \(opened, released) -> openings "a file of an upload sent twice" opened released 2
  require "an upload of several files was not sent whole each time, under one key" (length repeated == 2 && all everyPart repeated && Set.size (Set.fromList (map (field "key") repeated)) == 1)
  require ("an upload of several files did not report one count across its sendings: " ++ show repeatedNotices) (reportsAll (Just severalSize) severalSize made repeatedNotices)

  reach peer "a further file that fails"
  forM_
    [ ("whose read fails", Produced (Just 8) (\consume -> consume (ioError (userError "the disk failed"))), "user error (the disk failed)"),
      ("that cannot be opened", Produced (Just 8) (\_ -> ioError (userError "the file is gone")), "user error (the file is gone)"),
      ("shorter than its stated length", Produced (Just 257) (openingOf sketchBytes), "it gave fewer bytes than the length it states"),
      ("longer than its stated length", Produced (Just 255) (openingOf sketchBytes), "it gave more bytes than the length it states")
    ]
    $ \(what, failing, said) -> do
      failed <- traverse (const ((,) <$> newIORef 0 <*> newIORef 0)) [(), (), ()]
      let sources = zipWith (\(opened, released) source -> counted opened released source) failed [Content.byteSourceOf pictureBytes, failing, Content.byteSourceOf captionBytes]
      outcome <- timeout 10000000 (try (Content.putBinary contents (ofFiles sources) (const (pure ()))))
      require
        ("a further file " ++ what ++ " did not end its upload as its own error: " ++ show outcome)
        (outcome == Just (Left (TransportError Code.TransportError ("Upload source failed: " <> said) Nothing Nothing)))
      forM_ failed $ \(opened, released) -> do
        times <- (,) <$> readIORef opened <*> readIORef released
        require ("a file of an upload with a further file " ++ what ++ " was not released each time it was opened, or was opened again: " ++ show times) (times `elem` [(0, 0), (1, 1)])
      forM_ (take 2 failed) $ \(opened, released) -> openings ("a file of an upload with a further file " ++ what) opened released 1
  temporary <- getTemporaryDirectory
  bracket (openBinaryTempFile temporary "xynolog-held-display.txt") (removeFile . fst) $ \(heldPath, heldHandle) -> do
    Bytes.hPut heldHandle pictureBytes >> hClose heldHandle
    heard <- newIORef []
    outcome <- timeout 10000000 (try (Content.putBinary contents (ofFiles [Held heldPath, Held (heldPath ++ ".missing"), Content.byteSourceOf captionBytes]) (\notice -> modifyIORef' heard (++ [notice]))))
    require
      ("a further held file that is missing did not end its upload: " ++ show outcome)
      (case outcome of Just (Left problem) -> transportErrorCode problem == Code.TransportError && Text.isInfixOf "does not exist" (transportErrorMessage problem); _ -> False)
    readIORef heard >>= require "an upload with a missing held file did not begin stating no size" . (== [uploadStarted Nothing])
    -- GHC locks a file it has open, so one that opens for writing is closed.
    writable <- try (withBinaryFile heldPath AppendMode (const (pure ()))) :: IO (Either IOException ())
    require "an upload with a missing held file left its other one open" (either (const False) (const True) writable)

  reach peer "a file added to a resource"
  identity <- either (ioError . userError) pure (mkResourceId "added_to-1")
  opened <- newIORef 0
  released <- newIORef 0
  renewedBefore <- readIORef renewals
  atomically (writeTVar supplied (Just "renew-representation"))
  postControl peer "/test/config" (object ["uploadStatuses" .= ([503] :: [Int])])
  ((added, addedNotices), adding) <- withUploads peer (retried clock waits (reporting (Content.putRepresentation contents identity caption {putRepresentationRequestFile = counted opened released (Content.byteSourceOf captionBytes)})))
  let captionSize = toInteger (Bytes.length captionBytes)
      captionForm =
        RepresentationUpload
          { representationUploadFormat = "text/plain",
            representationUploadRel = AddedRepresentationRoleOther,
            representationUploadStorageUri = "caption.txt",
            representationUploadLanguage = Just "es",
            representationUploadInstrument = Nothing,
            representationUploadFile = Binary captionBytes
          }
  require "an added file's upload did not give the gateway's whole answer" (added == fromFixture "AddRepresentationResponse")
  require ("an added file's upload did not report its count and its resource: " ++ show addedNotices) (reportsAll (Just captionSize) captionSize identity addedNotices)
  openings "an added file, refused for now and then for its credential" opened released 3
  readIORef renewals >>= require "an added file's upload did not renew its refused credential once" . (== renewedBefore ++ ["renew-representation"])
  require "an added file was not sent to its resource" (map (field "path") adding == replicate 3 (Just (String "/resources/added_to-1/representations")))
  require "an added file's sendings were not under one key" (Set.size (Set.fromList (map (field "key") adding)) == 1 && all ((/= Just Null) . field "key") adding)
  require ("an added file's parts are not its members and its bytes: " ++ show (map sentMembers adding)) (all ((== statedMembers captionForm) . sentMembers) adding)
  require "an added file was not sent with its name and media type" (all ((== [("file", ("caption.txt", "text/plain"))]) . filesOf) adding)
  (_, unspoken) <- withUploads peer (Content.putRepresentation contents identity sketch (const (pure ())))
  require
    ("an added file did not state its own instrument, or stated a language it was not given: " ++ show (map sentMembers unspoken))
    (map sentMembers unspoken == [statedMembers captionForm {representationUploadFormat = "application/vnd.apple.drawing", representationUploadRel = AddedRepresentationRoleSource, representationUploadStorageUri = "file://uploads/sketch.drawing", representationUploadLanguage = Nothing, representationUploadInstrument = Just "[{\"name\":\"Apple Pencil\"}]", representationUploadFile = Binary sketchBytes}])
  void (Content.putRepresentation contents identity sketch {putRepresentationRequestFile = Produced Nothing (openingOf sketchBytes)} (const (pure ())))

  reach peer "a resource's anchored text"
  let packed = "{\"declined\":\"no-text-layer\"}"
      readFrom = Text.replicate 8 "9f86d081"
      another = Text.replicate 8 "60303ae2"
      least =
        PutAnchoredTextRequest
          { putAnchoredTextRequestFile = Content.byteSourceOf packed,
            putAnchoredTextRequestInstrument = Nothing,
            putAnchoredTextRequestJobId = Nothing,
            putAnchoredTextRequestAttempt = Nothing,
            putAnchoredTextRequestContentChecksum = readFrom,
            putAnchoredTextRequestReplaces = Nothing,
            putAnchoredTextRequestLanguage = Just ""
          }
      leastForm =
        AnchoredTextUpload
          { anchoredTextUploadFormat = AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson,
            anchoredTextUploadRel = AnchoredTextFieldsRelAnchoredText,
            anchoredTextUploadContentChecksum = readFrom,
            anchoredTextUploadReplaces = Nothing,
            anchoredTextUploadJobId = Nothing,
            anchoredTextUploadAttempt = Nothing,
            anchoredTextUploadLanguage = Nothing,
            anchoredTextUploadInstrument = Nothing,
            anchoredTextUploadFile = Binary packed
          }
      whole' =
        least
          { putAnchoredTextRequestFile = Produced Nothing (openingOf packed),
            putAnchoredTextRequestInstrument = Just [Instrument {instrumentName = "tesseract", instrumentProvider = Nothing, instrumentVersion = Just "5.5", instrumentSettings = Nothing}],
            putAnchoredTextRequestJobId = Just (identified (mkJobId "job-1")),
            putAnchoredTextRequestAttempt = Just (JobAttempt 3),
            putAnchoredTextRequestReplaces = Just another,
            putAnchoredTextRequestLanguage = Just "es"
          }
      wholeForm =
        leastForm
          { anchoredTextUploadInstrument = Just "[{\"name\":\"tesseract\",\"version\":\"5.5\"}]",
            anchoredTextUploadJobId = Just (identified (mkJobId "job-1")),
            anchoredTextUploadAttempt = Just "3",
            anchoredTextUploadReplaces = Just another,
            anchoredTextUploadLanguage = Just "es"
          }
  (texts, sentTexts) <- withUploads peer (forM [least, whole'] (\asked -> reporting (Content.putAnchoredText contents identity asked)))
  require "an anchored text's upload did not give the gateway's whole answer" (map fst texts == replicate 2 (fromFixture "AddRepresentationResponse"))
  require ("an anchored text's upload did not report its count and its resource: " ++ show (map snd texts)) (and (zipWith (\total (_, notices) -> reportsAll total (toInteger (Bytes.length packed)) identity notices) [Just (toInteger (Bytes.length packed)), Nothing] texts))
  require "an anchored text was not sent to its resource's representations" (map (field "path") sentTexts == replicate 2 (Just (String "/resources/added_to-1/representations")))
  require ("an anchored text's form does not state its type, its role and what it was given: " ++ show (map sentMembers sentTexts)) (map sentMembers sentTexts == map statedMembers [leastForm, wholeForm])
  require ("an anchored text was not sent named by its role, as its type: " ++ show (map filesOf sentTexts)) (map filesOf sentTexts == replicate 2 [("file", ("anchored-text", "application/vnd.xynolog.anchored-text+json"))])

  reach peer "an instrument that has no JSON text"
  let immense = Just [Instrument {instrumentName = "gemma3:27b", instrumentProvider = Nothing, instrumentVersion = Nothing, instrumentSettings = Just (KM.singleton "temperature" (InstrumentSettingsValueNumber 1e400))}]
  forM_
    [ ("an upload's", void (Content.putBinary contents (bringing Nothing) {putBinaryRequestInstrument = immense} (const (pure ())))),
      ("a further file's", void (Content.putBinary contents (bringing (Just [sketch {putRepresentationRequestInstrument = immense}])) (const (pure ())))),
      ("an added file's", void (Content.putRepresentation contents identity sketch {putRepresentationRequestInstrument = immense} (const (pure ())))),
      ("an anchored text's", void (Content.putAnchoredText contents identity least {putAnchoredTextRequestInstrument = immense} (const (pure ()))))
    ]
    $ \(whose, uploading) -> do
      (outcome, reached) <- withUploads peer (try uploading)
      require
        (whose ++ " instrument with a setting past the greatest double was not refused before it was sent: " ++ show (outcome, length reached))
        (outcome == Left (TransportError Code.TransportError "1e+400 is no JSON number" Nothing Nothing) && null reached)

  reach peer "files named by where they go"
  let named =
        [ ("file://uploads/a \"b\".txt", "a %22b%22.txt"),
          ("file://uploads/a\rX-Added: 1", "a%0dX-Added: 1"),
          ("file://uploads/a\nX-Added: 1", "a%0aX-Added: 1"),
          ("file://uploads/a\r\nX-Added: 1", "a%0d%0aX-Added: 1"),
          ("file://uploads/a\\b.txt", "a%5cb.txt"),
          ("file://uploads/é λ.txt", "é λ.txt"),
          ("file://uploads/", "")
        ]
      going = [caption {putRepresentationRequestStorageUri = storageUri} | (storageUri, _) <- named]
      under part = [(part, (filename, "text/plain")) | (_, filename) <- named]
  ((), together) <- withUploads peer (void (Content.putBinary contents (bringing (Just going)) (const (pure ()))))
  require
    ("an upload's further files were not each named, on one line, by the last segment of where they go: " ++ show (map filesOf together))
    (map (drop 1 . filesOf) together == [under "representation"])
  ((), apart) <- withUploads peer (forM_ going (\file -> Content.putRepresentation contents identity file (const (pure ()))))
  require
    ("an added file was not named, on one line, by the last segment of where it goes: " ++ show (map filesOf apart))
    (map filesOf apart == map pure (under "file"))

  reach peer "reads by checksum"
  forM_ [Nothing, Just askedChecksum] $ \checksum -> do
    binary <- Content.getBinary contents identity checksum
    streamed <- Content.getBinaryStream contents identity checksum (fmap Bytes.concat . Stream.toList_ . resourceRepresentationStreamStream)
    require "a read of a representation lost its bytes" (binaryValue (resourceRepresentationData binary) == encodeUtf8 "hello λ" && streamed == encodeUtf8 "hello λ")
  asked <- values "requests" <$> readState peer
  let readPaths = [path | request <- asked, field "method" request == Just (String "GET"), Just (String path) <- [field "path" request], Text.isPrefixOf "/resources/added_to-1" path]
      checked = map (\query -> "/resources/added_to-1?" <> query <> "=" <> encodedChecksum) queries
  require ("the reads did not ask by the checksum they were given, and without one by none: " ++ show readPaths) (readPaths == replicate 2 "/resources/added_to-1" ++ concat (replicate 2 checked) && length queries == 1)
  where
    contents = Client.content client
    fromFixture :: (FromJSON answer) => Text -> answer
    fromFixture name = case fromJSON <$> Map.lookup name fixtures of
      Just (Success answer) -> answer
      _ -> error ("test fixture missing or malformed: " ++ Text.unpack name)
    sketch =
      PutRepresentationRequest
        { putRepresentationRequestFile = Content.byteSourceOf sketchBytes,
          putRepresentationRequestFormat = "application/vnd.apple.drawing",
          putRepresentationRequestRel = AddedRepresentationRoleSource,
          putRepresentationRequestStorageUri = "file://uploads/sketch.drawing",
          putRepresentationRequestLanguage = Nothing,
          putRepresentationRequestInstrument = Just [Instrument {instrumentName = "Apple Pencil", instrumentProvider = Nothing, instrumentVersion = Nothing, instrumentSettings = Nothing}]
        }
    caption =
      PutRepresentationRequest
        { putRepresentationRequestFile = Content.byteSourceOf captionBytes,
          putRepresentationRequestFormat = "text/plain",
          putRepresentationRequestRel = AddedRepresentationRoleOther,
          putRepresentationRequestStorageUri = "caption.txt",
          putRepresentationRequestLanguage = Just "es",
          putRepresentationRequestInstrument = Nothing
        }
    bringing further = everyMember {putBinaryRequestRepresentations = further}

-- | An upload's answer, and what it reported.
reporting :: ((UploadProgress -> IO ()) -> IO answer) -> IO (answer, [UploadProgress])
reporting upload = do
  heard <- newIORef []
  answer <- upload (\notice -> modifyIORef' heard (++ [notice]))
  (,) answer <$> readIORef heard

-- | What an action gives, and each upload the peer was sent meanwhile.
withUploads :: Peer -> IO result -> IO (result, [Value])
withUploads peer action = do
  before <- length . values "uploads" <$> readState peer
  result <- action
  (,) result . drop before . values "uploads" <$> readState peer

-- | An upload whose first sending is to be made again, once the clock has passed its pause.
retried :: TVar Integer -> TVar (Set.Set Integer) -> IO result -> IO result
retried clock waits action = do
  began <- readTVarIO clock
  let due = began + Timing.requestRetryPauseMs * 1000000
  withAsync action $ \uploading -> do
    race (waitForDeadline waits due) (void (wait uploading)) >>= either pure (const (ioError (userError "an upload to be sent again was sent once")))
    atomically (writeTVar clock due)
    wait uploading

-- | Each file of a form the peer was sent: its part's name, and the file's own with its media type.
filesOf :: Value -> [(Text, (Text, Text))]
filesOf upload = [(partName part, named) | part <- partsOf upload, Just named <- [partFile part]]

-- | A message that states every member its request has.
everyMessage :: PutMessageRequest
everyMessage =
  PutMessageRequest
    { putMessageRequestName = "said λ\".md",
      putMessageRequestFile = Content.byteSourceOf captionBytes,
      putMessageRequestFormat = "text/markdown",
      putMessageRequestPriorTurnId = Just (identified (mkTurnId "t-1")),
      putMessageRequestRunId = Just (identified (mkRunId "run-1")),
      putMessageRequestInstrument = Just [Instrument {instrumentName = "gemma3:27b", instrumentProvider = Just "ollama", instrumentVersion = Nothing, instrumentSettings = Nothing}]
    }

-- | The form of 'everyMessage': each member as its text, and its file as its bytes.
everyMessageForm :: MessageUpload
everyMessageForm =
  MessageUpload
    { messageUploadName = "said λ\".md",
      messageUploadFile = Binary captionBytes,
      messageUploadFormat = "text/markdown",
      messageUploadPriorTurnId = Just (identified (mkTurnId "t-1")),
      messageUploadRunId = Just (identified (mkRunId "run-1")),
      messageUploadInstrument = Just "[{\"name\":\"gemma3:27b\",\"provider\":\"ollama\"}]"
    }

-- | A resource's anchored text is one request, for its media type. Why there is none is an answer, and no failure; what
-- does not say so is a failure of the read, told once. A description is asked for by its media type at the same address.
anchoredTextReads :: Peer -> Client.Client -> ResourceId -> IO ()
anchoredTextReads peer client resource = do
  reach peer "a resource's anchored text by its media type"
  let contents = Client.content client
      absent = Right . AnchoredTextAnswerAnchoredTextAbsent . AnchoredTextAbsent
      said code = object ["error" .= ("No" :: Text), "code" .= (code :: Text)]
      wordless = object ["error" .= ("No" :: Text)]
      reads' =
        [ (200, object ["declined" .= ("no-text-layer" :: Text)], Right (AnchoredTextAnswerExtractionDeclined (ExtractionDeclined ExtractionDeclinedKindDeclined ExtractionDeclinedReasonNoTextLayer))),
          (406, said "not-yet", absent AnchoredTextAbsentKindNotYet),
          (406, said "no-such-type", absent AnchoredTextAbsentKindNoMap),
          (404, said "representation", absent AnchoredTextAbsentKindNoMap),
          (404, said "resource", Left Code.TransportNotFound),
          (404, wordless, Left Code.TransportNotFound),
          (404, String "no such page", Left Code.TransportNotFound),
          (404, said "not-yet", Left Code.TransportNotFound),
          (406, wordless, Left Code.TransportError),
          (403, said "representation", Left Code.TransportForbidden),
          (200, String "no text at all", Left Code.TransportError)
        ] ::
          [(Int, Value, Either Code.TransportCode AnchoredTextAnswer)]
  asked <- length . values "requests" <$> readState peer
  postControl peer "/test/config" (object ["textAnswers" .= [(status, answer) | (status, answer, _) <- reads']])
  Transport.errors (Client.transport client) $ \failures -> do
    refused <- fmap concat . forM reads' $ \(status, answer, expected) -> do
      found <- try (Content.getAnchoredText contents resource)
      require ("an anchored text answered " ++ show (status, answer) ++ " was read otherwise: " ++ show found) (either (Left . transportErrorCode) Right found == expected)
      pure (either pure (const []) found)
    told <- Stream.toList_ (Stream.take (length refused) failures)
    require ("the reads that failed are not the ones told of: " ++ show (refused, told)) (told == refused)
  _ <- Content.getResourceGraph contents resource
  sent <- drop asked . values "requests" <$> readState peer
  require
    ("a text or a description was asked for otherwise: " ++ show sent)
    ( [(field "path" request, field "headers" request >>= field "accept") | request <- sent]
        == [(Just (String ("/resources/" <> resourceIdValue resource)), Just (String accept)) | accept <- map (const "application/vnd.xynolog.anchored-text+json") reads' ++ ["application/ld+json"]]
    )

-- | The uploads of a message and of a text a model is given, and the reads of a conversation and of a run.
conversationCases :: Peer -> Client.Client -> Map.Map Text Value -> TVar (Maybe Text) -> IORef [Text] -> TVar Integer -> TVar (Set.Set Integer) -> IO ()
conversationCases peer client fixtures supplied renewals clock waits = do
  reach peer "a message"
  opened <- newIORef 0
  released <- newIORef 0
  renewedBefore <- readIORef renewals
  atomically (writeTVar supplied (Just "renew-message"))
  postControl peer "/test/config" (object ["uploadStatuses" .= ([503] :: [Int])])
  (((put, notices), sent), sizes) <- withSpanSizes (withUploads peer (retried clock waits (reporting (Content.putMessage contents talk turn everyMessage {putMessageRequestFile = counted opened released (Content.byteSourceOf captionBytes)}))))
  require "a message's upload did not give the gateway's whole answer" (put == created)
  require ("a message's upload did not report its count and its resource: " ++ show notices) (reportsAll (Just captionSize) captionSize made notices)
  openings "a message's file, refused for now and then for its credential" opened released 3
  readIORef renewals >>= require "a message's upload did not renew its refused credential once" . (== renewedBefore ++ ["renew-message"])
  require
    ("a message was not put at its turn each time it was sent: " ++ show (map sentTo sent))
    (map sentTo sent == replicate 3 (Just (String "PUT"), Just (String "/conversations/c-1/turns/t-2")))
  require ("a message was sent under a key: " ++ show (map (field "key") sent)) (all ((== Just Null) . field "key") sent)
  require ("a message's parts are not its members and its bytes each time it was sent: " ++ show (map sentMembers sent)) (all ((== statedMembers everyMessageForm) . sentMembers) sent)
  require
    ("a message's parts are not in its members' order: " ++ show (map (map partName . partsOf) sent))
    (all ((== ["name", "file", "format", "priorTurnId", "runId", "instrument"]) . map partName . partsOf) sent)
  require ("a message was not sent under its name and format: " ++ show (map filesOf sent)) (all ((== [("file", ("said λ%22.md", "text/markdown"))]) . filesOf) sent)
  require ("a message's upload is not one content.put span with its size: " ++ show sizes) (sizes == [Just (toAttribute (fromInteger captionSize :: Int64))])
  postControl peer "/test/config" (object ["uploadsUnanswered" .= (1 :: Int)])
  (_, unanswered) <- withUploads peer (retried clock waits (Content.putMessage contents talk turn everyMessage (const (pure ()))))
  require
    "a message that got no answer was not sent once more, the same"
    (length unanswered == 2 && all ((== statedMembers everyMessageForm) . sentMembers) unanswered && all ((== Just Null) . field "key") unanswered)
  (_, plain) <- withUploads peer (Content.putMessage contents talk turn everyMessage {putMessageRequestFile = Produced Nothing (openingOf captionBytes), putMessageRequestPriorTurnId = Nothing, putMessageRequestRunId = Nothing, putMessageRequestInstrument = Nothing} (const (pure ())))
  require
    ("a message that comes after no turn stated what it was not given: " ++ show (map sentMembers plain))
    (map sentMembers plain == [statedMembers everyMessageForm {messageUploadPriorTurnId = Nothing, messageUploadRunId = Nothing, messageUploadInstrument = Nothing}])

  reach peer "a text a model is given"
  forM_ [(GivenTextKindInstructions, "text/plain"), (GivenTextKindToolDefinitions, "application/json")] $ \(madeAs, format) -> do
    atomically (writeTVar supplied (Just ("renew-" <> givenTextKindText madeAs)))
    ((((answer, reports), given), givenSizes), after) <- (,) <$> withSpanSizes (withUploads peer (reporting (Content.putGivenText contents (PutGivenTextRequest madeAs (Content.byteSourceOf captionBytes))))) <*> readIORef renewals
    let form = GivenTextUpload {givenTextUploadMadeAs = madeAs, givenTextUploadFile = Binary captionBytes}
    require "a given text's upload did not give the gateway's whole answer" (answer == created)
    require ("a given text's upload did not report its count and its resource: " ++ show reports) (reportsAll (Just captionSize) captionSize made reports)
    require "a given text was not sent again with a renewed credential" (length given == 2 && drop (length after - 1) after == ["renew-" <> givenTextKindText madeAs])
    require
      ("a given text was not posted to its own address: " ++ show (map sentTo given))
      (all ((== (Just (String "POST"), Just (String (Routes.routePath Routes.UploadGivenText)))) . sentTo) given)
    require ("a given text was sent under a key: " ++ show (map (field "key") given)) (all ((== Just Null) . field "key") given)
    require ("a given text's parts are not which text it is and its bytes: " ++ show (map sentMembers given)) (all ((== statedMembers form) . sentMembers) given)
    require ("a given text's parts are not in its members' order: " ++ show (map (map partName . partsOf) given)) (all ((== ["madeAs", "file"]) . map partName . partsOf) given)
    require ("a given text was not sent as the text it is, with its media type: " ++ show (map filesOf given)) (all ((== [("file", (givenTextKindText madeAs, format))]) . filesOf) given)
    require ("a given text's upload is not one content.put span with its size: " ++ show givenSizes) (givenSizes == [Just (toAttribute (fromInteger captionSize :: Int64))])
  void (Content.putGivenText contents (PutGivenTextRequest GivenTextKindInstructions (Produced Nothing (openingOf captionBytes))) (const (pure ())))
  forM_ [("answered 503", "uploadStatuses" .= ([503] :: [Int]), Just 503), ("that got no answer", "uploadsUnanswered" .= (1 :: Int), Nothing)] $ \(what, control, status) -> do
    postControl peer "/test/config" (object [control])
    (outcome, once) <- withUploads peer (timeout 10000000 (try (Content.putGivenText contents (PutGivenTextRequest GivenTextKindInstructions (Content.byteSourceOf captionBytes)) (const (pure ())))))
    require
      ("a given text " ++ what ++ " did not fail as that: " ++ show outcome)
      (case outcome of Just (Left problem) -> (transportErrorCode problem, httpStatus problem) == (Code.TransportUnavailable, status); _ -> False)
    require ("a given text " ++ what ++ " was sent again") (length once == 1)

  reach peer "the reads of a conversation"
  ((conversation, run), spans) <- withSpans ((,) <$> Content.getConversation contents talk <*> Content.getConversationRun contents talk running)
  require "a conversation is not what the gateway answered" (conversation == fromFixture "Conversation")
  require "a run is not what the gateway answered" (run == fromFixture "ConversationRunDetail")
  require ("a read of a conversation or of a run has a span: " ++ show (map hotName spans)) (null spans)
  asked <- values "requests" <$> readState peer
  let readPaths = [path | request <- asked, field "method" request == Just (String "GET"), Just (String path) <- [field "path" request], Text.isPrefixOf "/conversations/" path]
  require ("a conversation and a run were not each read at their own address: " ++ show readPaths) (readPaths == ["/conversations/c-1", "/conversations/c-1/runs/run-1"])
  forM_ [("a conversation", void (Content.getConversation contents (identified (mkConversationId "unheld")))), ("a run", void (Content.getConversationRun contents talk (identified (mkRunId "unheld"))))] $ \(what, reading) ->
    Transport.errors (Client.transport client) $ \failures -> do
      answer <- try reading
      case answer of
        Right () -> ioError (userError (what ++ " the knowledge base does not hold was read"))
        Left problem -> do
          require
            (what ++ " the knowledge base does not hold did not fail as not found, in the gateway's words: " ++ show problem)
            (transportErrorCode problem == Code.TransportNotFound && httpStatus problem == Just 404 && Text.isInfixOf "the knowledge base holds none of that id" (transportErrorMessage problem))
          noticed <- Stream.toList_ (Stream.take 1 failures)
          require (what ++ " the knowledge base does not hold was not reported") (noticed == [problem])
  where
    contents = Client.content client
    talk = identified (mkConversationId "c-1")
    turn = identified (mkTurnId "t-2")
    running = identified (mkRunId "run-1")
    captionSize = toInteger (Bytes.length captionBytes)
    sentTo upload = (field "method" upload, field "path" upload)
    created = fromFixture "CreateResourceResponse"
    made = createResourceResponseResourceId created
    fromFixture :: (FromJSON answer) => Text -> answer
    fromFixture name = case fromJSON <$> Map.lookup name fixtures of
      Just (Success answer) -> answer
      _ -> error ("test fixture missing or malformed: " ++ Text.unpack name)

httpFaults :: Peer -> Http.HttpTransport -> Client.Client -> ResourceId -> TVar Integer -> TVar (Set.Set Integer) -> IO ()
httpFaults peer http client resource clock waits = do
  reach peer "the stream's opening"
  baseline <- awaitState peer (\value -> length (values "subscriptions" value) - count "disconnected" value == 1)
  let beforeSubscriptions = length (values "subscriptions" baseline)
      beforeDisconnected = count "disconnected" baseline
  bracket (Transport.subscribeToResource (Http.transport http) resource) id $ \_ -> do
    began <- readTVarIO clock
    waitForDeadline waits (began + Timing.reconnectDebounceMs * 1000000)
    atomically (writeTVar clock (began + Timing.reconnectDebounceMs * 1000000))
    _ <- awaitState peer ((>= beforeSubscriptions + 1) . length . values "subscriptions")
    connection <- atomically (State.current (Client.state client))
    require "subscription handoff changed an open connection's state" (connection == Transport.ConnectionStateOpen)
    let channel = channelName FrameEntityTypeAddOk
        publishTo streams identity frame = postControl peer streams (object ["id" .= (identity :: Text), "frame" .= frame])
        replyTo streams correlation = publishTo streams ("e-" <> channel <> ":" <> correlation) (toJSON (BusFrame channel (Just correlation) (BusFramePayload mempty) Nothing))
        publish = replyTo "/test/publish"
        publishOldest = replyTo "/test/publish-oldest"
    reach peer "overlapping streams"
    -- The old stream is retired once its drain waits out lingerMs.
    let retiredAt = began + (Timing.reconnectDebounceMs + (Settings.lingerMs Settings.protocolTransportTiming)) * 1000000
    waitForDeadline waits retiredAt
    Transport.frames (Http.transport http) channel $ \frames -> do
      publish "first"
      publish "first"
      publish "second"
      seen <- Stream.toList_ (Stream.take 2 frames)
      require "overlapping streams duplicated a reply" (map Transport.carriedCorrelationId seen == [Just "first", Just "second"])
    reach peer "refusals both streams carried"
    Transport.errors (Http.transport http) $ \failures -> Transport.frames (Http.transport http) channel $ \frames -> do
      let twice identity frame = publishTo "/test/publish-oldest" identity frame >> publishTo "/test/publish" identity frame
      twice "e-overlap-refused" (object ["channel" .= channel, "correlationId" .= ("overlap-refused" :: Text)])
      publish "after-overlap-refused"
      carried <- Stream.toList_ (Stream.take 2 frames)
      require
        ("overlapping streams duplicated a refused frame: " ++ show carried)
        (map Transport.carriedCorrelationId carried == [Just "overlap-refused", Just "after-overlap-refused"])
      twice "e-overlap-unnamed" (object ["payload" .= object []])
      publishTo "/test/publish" "e-overlap-misnamed" (object ["channel" .= (5 :: Int), "payload" .= object []])
      reported <- Stream.toList_ (Stream.take 2 failures)
      require
        ("overlapping streams duplicated the failure of a frame that names no channel: " ++ show reported)
        (length (nub reported) == 2)
    reach peer "a frame the retired stream delivered"
    Transport.frames (Http.transport http) channel $ \frames -> do
      publishOldest "lingered"
      lingered <- Stream.head_ frames
      require "the retired stream did not deliver its frame" (fmap Transport.carriedCorrelationId lingered == Just (Just "lingered"))
    state <- readState peer
    require "old stream was aborted before its drain window" (count "disconnected" state == beforeDisconnected)
    -- The retired stream's reader is held once it has taken a reply and before
    -- it delivers it, in the sampler its span asks, until the stream's end
    -- cancels it. The reply is then the other stream's to deliver.
    reach peer "a reply the retired stream took and did not deliver"
    held <- newTVarIO False
    released <- newTVarIO False
    let holding = CustomSampler "holds the first frame" $ \context trace name arguments library -> do
          taken <- atomically (swapTVar held True)
          unless taken (atomically (readTVar released >>= check))
          shouldSample alwaysOn context trace name arguments library
        silent =
          SpanProcessor
            { spanProcessorOnStart = \_ _ -> pure (),
              spanProcessorOnEnd = \_ -> pure (),
              spanProcessorShutdown = pure ShutdownSuccess,
              spanProcessorForceFlush = pure FlushSuccess
            }
    ambient <- Trace.getGlobalTracerProvider
    holder <- Trace.createTracerProvider [silent] Trace.emptyTracerProviderOptions {Trace.tracerProviderOptionsSampler = holding}
    bracket_ (Trace.setGlobalTracerProvider holder) (Trace.setGlobalTracerProvider ambient >> atomically (writeTVar released True)) $
      Transport.frames (Http.transport http) channel $ \frames -> do
        publishOldest "taken"
        atomically (readTVar held >>= check)
        publish "taken"
        publish "after-taken"
        -- Nothing tells when the other stream has read them, so it is given time to.
        threadDelay 200000
        atomically (writeTVar clock retiredAt)
        _ <- awaitState peer ((>= beforeDisconnected + 1) . count "disconnected")
        -- With the reply lost this is the second frame, and the case fails at once.
        publish "after-retired"
        delivered <- Stream.toList_ (Stream.take 2 frames)
        require
          ("a reply its first reader did not live to deliver was not delivered once, in its order: " ++ show (map Transport.carriedCorrelationId delivered))
          (map Transport.carriedCorrelationId delivered == [Just "taken", Just "after-taken"])

    reach peer "a refused frame"
    Transport.errors (Http.transport http) $ \failures -> Transport.frames (Http.transport http) channel $ \frames -> do
      postControl
        peer
        "/test/publish"
        ( object
            ["id" .= ("e-frame-refusal" :: Text), "frame" .= object ["payload" .= object []]]
        )
      publish "after-refusal"
      refused <- Stream.head_ failures
      require
        "an unnamed malformed frame did not reach the failure report"
        ( refused
            == Just
              (TransportError Code.TransportError "the stream carried what is not a frame: it has no `channel`" Nothing Nothing)
        )
      continued <- Stream.head_ frames
      require "a malformed frame ended the stream" (fmap Transport.carriedCorrelationId continued == Just (Just "after-refusal"))

    -- A frame whose payload holds a number beyond the greatest double is
    -- refused by the stream and told to its readers with no payload, and the
    -- frame after it is delivered. The peer is sent 1e400 as its digits,
    -- which it carries as they are.
    reach peer "a number no double holds"
    Transport.frames (Http.transport http) channel $ \frames -> do
      postControl
        peer
        "/test/publish"
        ( object
            [ "id" .= ("e-past-doubles" :: Text),
              "frame" .= BusFrame channel (Just "past-doubles") (BusFramePayload (KM.singleton "carried" (Number 1e400))) Nothing
            ]
        )
      publish "after-past-doubles"
      delivered <- Stream.toList_ (Stream.take 2 frames)
      case delivered of
        [Transport.FrameRejected refused, after] ->
          require
            ("the stream did not refuse a number no double holds, or refused it otherwise: " ++ show refused)
            ( refused == FrameRefusal channel "payload.carried" FrameRefusalReasonMalformed Nothing Nothing (Just "past-doubles")
                && Transport.carriedCorrelationId after == Just "after-past-doubles"
            )
        _ -> ioError (userError ("a number no double holds was not refused, or ended the stream: " ++ show delivered))

    reach peer "emit retries"
    postControl peer "/test/config" (object ["emitStatuses" .= ([429, 503] :: [Int])])
    atomically (writeTVar waits Set.empty)
    retryAt <- readTVarIO clock
    retrying <- async (Frame.addEntityType (Client.frame client) "Retried" Nothing)
    let firstWait = retryAt + retryBudgetInitialDelayMs (Settings.emitRetry Settings.protocolTransportTiming) * 1000000 `div` 2
        secondWait = firstWait + retryBudgetInitialDelayMs (Settings.emitRetry Settings.protocolTransportTiming) * 1000000
    waitForDeadline waits firstWait
    atomically (writeTVar clock firstWait)
    waitForDeadline waits secondWait
    atomically (writeTVar clock secondWait)
    void (wait retrying)
    attempted <- readState peer
    let asks = filter (\value -> field "path" value == Just (String (Routes.routePath Routes.EmitOnBus))) (values "requests" attempted)
        lastThree = drop (length asks - 3) asks
    require "emit retries changed their idempotency key" (length lastThree == 3 && Set.size (Set.fromList (map (field "key") lastThree)) == 1)

    atomically (writeTVar waits Set.empty)
    reach peer "a request unanswered at its deadline"
    headerResource <- either (ioError . userError) pure (mkResourceId "headers")
    headerStart <- readTVarIO clock
    stalled <- async (try (Content.getBinary (Http.content http) headerResource Nothing) :: IO (Either TransportError ResourceRepresentation))
    let headerDeadline = headerStart + (Settings.httpRequestTimeoutMs Settings.protocolTransportTiming) * 1000000
    waitForDeadline waits headerDeadline
    let headerPath = Text.replace "{id}" (resourceIdValue headerResource) (Routes.routePath Routes.GetResourceRepresentation)
    _ <- awaitState peer (any (\value -> field "path" value == Just (String headerPath)) . values "requests")
    atomically (writeTVar clock headerDeadline)
    result <- wait stalled
    require "unanswered request was not classified unavailable" (either ((== Code.TransportUnavailable) . transportErrorCode) (const False) result)
    afterHeaders <- awaitState peer ((== 1) . count "headersClosed")
    require "a request unanswered at its deadline was retried" (length (filter (\value -> field "path" value == Just (String headerPath)) (values "requests" afterHeaders)) == 1)

    reach peer "an abandoned response body"
    bodyResource <- either (ioError . userError) pure (mkResourceId "body")
    entered <- newEmptyTMVarIO
    reader <-
      async
        ( Content.getBinaryStream (Http.content http) bodyResource Nothing $ \(ResourceRepresentationStream chunks _) -> do
            first <- Stream.next chunks
            case first of
              Left () -> ioError (userError "body stream ended before its first byte")
              Right (_, rest) -> atomically (putTMVar entered ()) >> Stream.effects rest
        )
    atomically (takeTMVar entered)
    atomically (modifyTVar' clock (+ ((Settings.httpRequestTimeoutMs Settings.protocolTransportTiming) * 2000000)))
    stillOpen <- atomically (State.current (Client.state client))
    require "idle SSE stream inherited an HTTP response timeout" (stillOpen == Transport.ConnectionStateOpen)
    cancel reader
    _ <- awaitState peer ((== 1) . count "bodyClosed")
    pure ()

-- | The address that opens one file of a resource: what the gateway is asked for it, what it is made of, that it is
-- another each time, and that it is read with nothing beside it.
mediaUrlCases :: Peer -> Http.HttpOptions -> IO ()
mediaUrlCases peer options = do
  reach peer "the address of one file"
  before <- length . values "requests" <$> readState peer
  given <- bracket (Http.newHttpTransport options {Http.httpBaseUrl = peerOrigin peer <> "/"}) Http.dispose $ \http ->
    replicateM 2 (Auth.mediaUrl (Auth.newAuth (Http.gateway http)) (identified (mkResourceId "added_to-1")) askedChecksum)
  asked <- drop before . values "requests" <$> readState peer
  let mints = [(field "method" request, field "body" request) | request <- asked, field "path" request == Just (String (Routes.routePath Routes.CreateMediaToken))]
  require
    ("each address was not asked for with its resource and its checksum: " ++ show mints)
    (mints == replicate 2 (Just (String "POST"), Just (object ["resourceId" .= String "added_to-1", "checksum" .= askedChecksum])))
  let made token = MediaUrl {mediaUrlUrl = peerOrigin peer <> "/api/resources/added_to-1?checksum=" <> encodedChecksum <> "&token=" <> token, mediaUrlExpiresInSeconds = 90}
  require
    ("an address is not the base URL's, with its resource, its checksum and its own token, for as long as the gateway said: " ++ show given)
    (given == [made "a%26b%3Dc%2Bd1", made "a%26b%3Dc%2Bd2"])
  forM_ given $ \address -> do
    opened <- parseRequest (Text.unpack (mediaUrlUrl address)) >>= \reading -> httpLbs reading (peerControl peer)
    require ("an address did not open its file: " ++ show (responseStatus opened)) (responseBody opened == "the one file")

credentialCases :: Peer -> Http.HttpOptions -> TVar (Maybe Text) -> IORef [Text] -> TVar Integer -> TVar (Set.Set Integer) -> IO ()
credentialCases peer options supplied renewals clock waits = do
  reach peer "a refused stream credential"
  atomically (writeTVar supplied (Just "refused") >> writeTVar waits Set.empty)
  writeIORef renewals []
  postControl peer "/test/config" (object ["gateSubscribe" .= True, "subscribeFailures" .= ([401, 401] :: [Int])])
  bracket (Client.fromHttp options Settings.protocolClientTiming Nothing) Client.dispose $ \client -> do
    began <- readTVarIO clock
    Transport.errors (Client.transport client) $ \errors -> do
      postControl peer "/test/config" (object ["gateSubscribe" .= False])
      failures <- Stream.toList_ (Stream.take 2 errors)
      require "stream credential refusal lost status or peer words" (all (\problem -> httpStatus problem == Just 401 && Text.isInfixOf "stream credential refused" (transportErrorMessage problem)) failures)
      atomically (State.current (Client.state client) >>= check . (== Transport.ConnectionStateUnauthenticated))
      first <- readState peer
      let attempts state =
            length
              ( filter
                  ( \value -> case value of
                      Object fields -> KM.lookup "path" fields == Just (String (Routes.routePath Routes.SubscribeToBus))
                      _ -> False
                  )
                  (values "requests" state)
              )
          firstPoll = began + (Settings.reconnectMs Settings.protocolTransportTiming) * 1000000
          secondPoll = began + (Settings.reconnectMs Settings.protocolTransportTiming) * 2000000
      waitForDeadline waits firstPoll
      atomically (writeTVar clock firstPoll)
      waitForDeadline waits secondPoll
      second <- readState peer
      require "a twice-refused stream credential was sent again" (attempts first == attempts second)
      readIORef renewals >>= require "stream renewed more than once in one outage" . (== ["refused"])
      atomically (writeTVar supplied (Just "fresh") >> writeTVar clock secondPoll)
      atomically (State.current (Client.state client) >>= check . (== Transport.ConnectionStateOpen))
      void $ Frame.addEntityType (Client.frame client) "Recovered" Nothing
      require "client base URL changed" (Client.baseUrl client == peerOrigin peer)

recoveryCases :: Peer -> Http.HttpOptions -> TVar Integer -> TVar (Set.Set Integer) -> IO ()
recoveryCases peer options clock waits = do
  reach peer "a refused connect's recovery"
  atomically (writeTVar waits Set.empty)
  let seconds = (Timing.degradedThresholdMs * 2 + 999) `div` 1000
  postControl peer "/test/config" (object ["gateSubscribe" .= True, "subscribeFailures" .= ([503] :: [Int]), "subscribeRetryAfter" .= show seconds])
  bracket (Client.fromHttp options Settings.protocolClientTiming Nothing) Client.dispose $ \client -> do
    began <- readTVarIO clock
    Transport.errors (Client.transport client) $ \errors -> do
      postControl peer "/test/config" (object ["gateSubscribe" .= False])
      failures <- Stream.toList_ (Stream.take 1 errors)
      require "refused connect was not reported" (map httpStatus failures == [Just 503])
      atomically (State.current (Client.state client) >>= check . (== Transport.ConnectionStateReconnecting))
      let degradedAt = began + Timing.degradedThresholdMs * 1000000
          reconnectAt = began + seconds * 1000000000
      waitForDeadline waits degradedAt
      atomically (writeTVar clock degradedAt)
      atomically (State.current (Client.state client) >>= check . (== Transport.ConnectionStateDegraded))
      waitForDeadline waits reconnectAt
      atomically (writeTVar clock reconnectAt)
      atomically (State.current (Client.state client) >>= check . (== Transport.ConnectionStateOpen))

waitForDeadline :: TVar (Set.Set Integer) -> Integer -> IO ()
waitForDeadline waits due = atomically (readTVar waits >>= check . Set.member due)

postControl :: Peer -> String -> Value -> IO ()
postControl peer suffix value = do
  base <- parseRequest (Text.unpack (peerOrigin peer) ++ suffix)
  void (httpLbs base {method = "POST", requestHeaders = [("Content-Type", "application/json")], requestBody = RequestBodyLBS (encode value)} (peerControl peer))

-- | A span context's trace, written as W3C Trace Context states one.
w3cTrace :: Trace.SpanContext -> TraceCarrier
w3cTrace context =
  TraceCarrier
    { traceCarrierTraceparent = "00-" <> Id.traceIdBaseEncodedText Id.Base16 (Trace.traceId context) <> "-" <> Id.spanIdBaseEncodedText Id.Base16 (Trace.spanId context) <> (if Trace.isSampled (Trace.traceFlags context) then "-01" else "-00"),
      traceCarrierTracestate = case TraceState.toList (Trace.traceState context) of
        [] -> Nothing
        members -> Just (Text.intercalate "," [key <> "=" <> value | (TraceState.Key key, TraceState.Value value) <- members])
    }

field :: Key.Key -> Value -> Maybe Value
field key (Object fields) = KM.lookup key fields
field _ _ = Nothing

values :: Key.Key -> Value -> [Value]
values key (Object fields) = case KM.lookup key fields of Just (Array items) -> toList items; _ -> error "peer state has no list"
values _ _ = error "peer state is not an object"

count :: Key.Key -> Value -> Int
count key (Object fields) = case KM.lookup key fields of Just (Number value) -> round value; _ -> error "peer state has no counter"
count _ _ = error "peer state is not an object"

readState :: Peer -> IO Value
readState peer = do
  asked <- parseRequest (Text.unpack (peerOrigin peer) ++ "/test/state")
  response <- httpLbs asked (peerControl peer)
  either (ioError . userError) pure (eitherDecode (responseBody response))

awaitState :: Peer -> (Value -> Bool) -> IO Value
awaitState peer accepts = do
  value <- readState peer
  if accepts value then pure value else threadDelay 1000 >> awaitState peer accepts

-- The test peer: its origin, one manager for the test's own control calls, and the step the exercise has reached.
data Peer = Peer {peerOrigin :: Text, peerControl :: Manager, peerReached :: IORef String}

reach :: Peer -> String -> IO ()
reach peer = writeIORef (peerReached peer)

-- | The peer is given, in one file, the fixtures it answers with, the OpenAPI
-- document its routes are read from and the bus registry its operations and
-- channels are.
withPeer :: FilePath -> FilePath -> Map.Map Text Value -> IORef String -> (Peer -> IO result) -> IO result
withPeer root protocol fixtures reached action = bracket
  ( do
      document <- ProtocolData.openapi protocol
      registry <- ProtocolData.busRegistry protocol
      temporary <- getTemporaryDirectory
      (file, handle) <- openBinaryTempFile temporary "xynolog-http-peer.json"
      Lazy.hPut handle (encode (object ["fixtures" .= fixtures, "openapi" .= document, "registry" .= registry]))
      hClose handle
      pure file
  )
  removeFile
  $ \file ->
    bracket
      ( do
          process <- createProcess (proc python [root </> "haskell/sdk/test/http-peer.py", file]) {std_in = CreatePipe, std_out = CreatePipe, std_err = UseHandle stderr}
          case process of
            (Just input, Just output, _, peer) -> pure (input, output, peer)
            _ -> ioError (userError "HTTP peer pipes were not created")
      )
      (\(input, output, peer) -> hPutStrLn input "stop" >> hFlush input >> void (waitForProcess peer) >> hClose input >> hClose output)
      ( \(_, output, _) -> do
          port <- hGetLine output
          control <- newManager (managerSetProxy noProxy defaultManagerSettings)
          action (Peer ("http://127.0.0.1:" <> Text.pack port) control reached)
      )
