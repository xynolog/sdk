{-# LANGUAGE OverloadedStrings #-}

module HttpCases (httpCases) where

import BusLogCases (busLineHead, tableParts)
import Control.Concurrent (threadDelay)
import Control.Concurrent.Async (async, cancel, race, wait)
import Control.Concurrent.STM
import Control.Exception (IOException, bracket, bracket_, finally, onException, try)
import Control.Monad (forM, forM_, forever, unless, void, when)
import Data.Aeson (Result (..), Value (..), eitherDecode, eitherDecodeStrict', encode, fromJSON, object, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Lazy qualified as Lazy
import Data.Foldable (toList)
import Data.IORef
import Data.Int (Int64)
import Data.List (partition)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import Data.UUID.Types qualified as UUID
import GHC.IO.Handle (hDuplicate, hDuplicateTo)
import Network.HTTP.Client
import Network.URI (parseURI, uriAuthority, uriPort, uriRegName)
import OpenTelemetry.Attributes (lookupAttribute, toAttribute)
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext, getContext)
import OpenTelemetry.Processor.Span (FlushResult (..), ShutdownResult (..), SpanProcessor (..))
import OpenTelemetry.Propagator qualified as Propagator
import OpenTelemetry.Trace.Core (ImmutableSpan (..), SpanHot (..))
import OpenTelemetry.Trace.Core qualified as Trace
import OpenTelemetry.Trace.Id qualified as Id
import OpenTelemetry.Trace.Sampler (alwaysOff, alwaysOn)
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
      -- else: a GET the resource and which read it is, a PUT the upload's
      -- name, format, storage URI and, when its source states one, size.
      let payloadOf line = case eitherDecodeStrict' (Bytes.drop 1 (snd (Bytes.breakSubstring " {" line))) of
            Right (Object fields) -> fields
            _ -> error "a content line has no JSON object payload"
          contentPayloads op = [payloadOf line | line <- linesSeen, Bytes.isPrefixOf (encodeUtf8 (busLineHead op "content")) line]
          named = Set.fromList . map Key.fromText
          asked fields = and [value == Bool True | (key, value) <- KM.toList fields, key /= "resourceId"]
          readKinds = [named ["resourceId"], named ["resourceId", "stream"], named ["resourceId", "graph"], named ["resourceId", "annotations"], named ["resourceId", "anchoredText"]]
          uploads = [named ["name", "format", "storageUri"], named ["name", "format", "storageUri", "sizeBytes"]]
          gets = contentPayloads ServiceTelemetryLogLinesBusOpsItemGET
          puts = contentPayloads ServiceTelemetryLogLinesBusOpsItemPUT
      require
        ("the GET lines are not each read's resource and which read it is: " ++ show gets)
        (Set.fromList (map (Set.fromList . KM.keys) gets) == Set.fromList readKinds && all asked gets)
      require
        ("the PUT lines are not each upload's name, format, storage URI and stated size: " ++ show puts)
        (Set.fromList (map (Set.fromList . KM.keys) puts) == Set.fromList uploads)
      -- A line made in a recorded span shows that span's trace.
      written <- readIORef live
      require "no bus log line was held to a live span's trace" (not (null written))
      forM_ written $ \(op, liveChannel, traceId) ->
        require
          ("no " ++ Text.unpack (busLineHead op liveChannel) ++ " line was written in its live span's trace " ++ Text.unpack traceId)
          (any (\line -> Bytes.isPrefixOf (encodeUtf8 (busLineHead op liveChannel)) line && Bytes.isInfixOf (encodeUtf8 (tableParts (\part -> if part == BusPartTraceId then Just traceId else Nothing))) line) linesSeen)
      require "HTTP bus log printed a credential" (not ("credential-not-for-bus-log" `Bytes.isInfixOf` bytes) && not ("proof-credential-not-for-log" `Bytes.isInfixOf` bytes))

-- What an upload reports: that it began, of its size if its source states
-- one; the bytes sent so far; and the resource made.
uploadStarted :: Maybe Integer -> UploadProgress
uploadStarted = UploadProgressStarted . MkUploadProgressStarted UploadProgressStartedPhaseStarted

uploadSent :: Integer -> Maybe Integer -> UploadProgress
uploadSent sent = UploadProgressProgress . MkUploadProgressProgress UploadProgressProgressPhaseProgress sent

uploadFinished :: ResourceId -> UploadProgress
uploadFinished = UploadProgressFinished . MkUploadProgressFinished UploadProgressFinishedPhaseFinished

-- What opens the bytes, as Content.byteSourceOf makes them.
openingOf :: Bytes.ByteString -> GivesPopper ()
openingOf bytes = case Content.byteSourceOf bytes of
  Produced {byteSourceOpen = opening} -> opening
  Held path -> error ("Content.byteSourceOf holds a file: " <> path)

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
  reached <- newIORef "the client's opening"
  live <- newIORef []
  result <- timeout 60000000 $ withBusLogs live $ withPeer root protocol fixtures reached $ \peer -> do
    exercised <- timeout 20000000 (exercise fixtures live peer)
    unless (exercised == Just ()) $
      readIORef reached >>= \step ->
        ioError (userError ("real HTTP integration liveness deadline expired at " ++ step))
  step <- readIORef reached
  require ("real HTTP cases did not end within 60 s; the last step begun was " ++ step) (result == Just ())
  putStrLn "PASS real HTTP/SSE, typed client, content scopes, upload renewal and ownership"
  where
    exercise fixtures live peer = do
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
          -- An upload's metadata is the upload without its file.
          uploadMetadata = case Map.lookup "ResourceUpload" fixtures of
            Just (Object upload) -> decoded (Object (KM.delete "file" upload))
            _ -> error "test fixture missing: ResourceUpload"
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
          void $ Frame.addEntityType (Client.frame client) "Entity"
          void $ Frame.addEntityTypes (Client.frame client) ["One", "Two"]
          void $ Frame.addTagSchema (Client.frame client) (fromFixture "TagSchema")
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
                    Telemetry.inTrace (Just carried) (Frame.addEntityType (Client.frame client) emitTag)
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
                  void (Frame.addEntityType (Client.frame client) "Dropped")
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
                    nestedIn depth (void (Frame.addEntityType (Client.frame client) (nestedTag depth)))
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
                      Frame.addEntityType (Client.frame client) "Received"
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
              Auth.mediaToken auth resource >>= require "typed media token changed" . (== fromFixture "MediaTokenResponse")
              Auth.protectedResourceMetadata auth >>= require "protected metadata changed" . (== fromFixture "ProtectedResourceMetadata")
          case Client.system client of
            Nothing -> ioError (userError "HTTP client has no system namespace")
            Just statusNamespace -> do
              System.healthCheck statusNamespace >>= require "typed health changed" . (== fromFixture "HealthResponse")
              System.status statusNamespace >>= require "typed status changed" . (== fromFixture "StatusResponse")
          Content.getResourceGraph contents resource >>= require "typed resource graph changed" . (== fromFixture "GetResourceResponse")
          Content.getAnnotations contents resource >>= require "typed annotation response changed" . (== fromFixture "GetAnnotationsResponse")
          Content.getAnchoredText contents resource >>= require "anchored text sum changed" . (== fromFixture "AnchoredTextAnswer")
          contextKey <- Context.newKey "HTTP consumer context"
          beforeContext <- getContext
          bracket (attachContext (Context.insert contextKey ("consumer" :: Text) beforeContext)) detachContext $ \_ ->
            Content.getBinaryStream contents resource $ \(ResourceRepresentationStream chunks _) -> do
              actualContext <- getContext
              require "HTTP callback lost the caller's trace context" (Context.lookup contextKey actualContext == Just "consumer")
              Stream.effects chunks
          afterContext <- getContext
          require "HTTP callback leaked its context to the caller" (Context.lookup contextKey afterContext == Context.lookup contextKey beforeContext)
          binary <- Content.getBinary contents resource
          require "download did not preserve bytes/media type" (binaryValue (resourceRepresentationData binary) == encodeUtf8 "hello λ" && resourceRepresentationContentType binary == "text/plain; charset=utf-8")
          escaped <- Content.getBinaryStream contents resource (pure . resourceRepresentationStreamStream)
          outside <- try (Stream.effects escaped) :: IO (Either TransportError ())
          require "escaped content reader was usable" (either (const True) (const False) outside)
          reach peer "uploads"
          atomically (writeTVar supplied (Just "renew-upload"))
          opens <- newIORef (0 :: Int)
          progress <- newIORef []
          let metadata =
                uploadMetadata
                  { resourceUploadMetadataName = "upload λ\".txt",
                    resourceUploadMetadataFormat = "text/plain",
                    resourceUploadMetadataStorageUri = "local",
                    resourceUploadMetadataCloneToken = Just "credential-not-for-bus-log"
                  }
              bytes = encodeUtf8 "complete upload λ"
              source = Produced (Just (fromIntegral (Bytes.length bytes))) (\consume -> modifyIORef' opens (+ 1) >> openingOf bytes consume)
          uploaded <- Content.putBinary contents metadata source (\value -> modifyIORef' progress (++ [value]))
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
          require "replayed upload lost bytes" (all (\value -> case field "parts" value of Just (Object fields) -> KM.lookup "file" fields == Just (String "complete upload λ"); _ -> False) uploads)
          postControl peer "/test/config" (object ["uploadStatuses" .= ([503] :: [Int])])
          retryProgress <- newIORef []
          began <- readTVarIO clock
          retriedUpload <- async (Content.putBinary contents metadata source (\value -> modifyIORef' retryProgress (++ [value])))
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
          invalidUpload <- try (Content.putBinary contents metadata invalidSource (const (pure ()))) :: IO (Either TransportError CreateResourceResponse)
          require "negative upload size was accepted" (either ((== Code.TransportBadRequest) . transportErrorCode) (const False) invalidUpload)
          -- protocol's wire cases upload-unsized-progress and upload-unsized-unanswered, held here.
          unsizedOpens <- newIORef (0 :: Int)
          unsizedProgress <- newIORef []
          let unsizedBytes = encodeUtf8 "no length stated, every byte sent"
              unsized = Produced Nothing (\consume -> modifyIORef' unsizedOpens (+ 1) >> openingOf unsizedBytes consume)
              unsizedUploads = filter ((== Just (Bool False)) . field "sized") . values "uploads"
              whole value = case field "parts" value of Just (Object fields) -> KM.lookup "file" fields == Just (String "no length stated, every byte sent"); _ -> False
          Content.putBinary contents metadata unsized (\value -> modifyIORef' unsizedProgress (++ [value])) >>= require "unsized upload returned another resource" . (== uploaded)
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
          resent <- async (Content.putBinary contents metadata unsized (const (pure ())))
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
          let counted opened released (Produced {byteSourceLength = stated, byteSourceOpen = opening}) = Produced stated (\consume -> atomicModifyIORef' opened (\n -> (n + 1, ())) >> (opening consume `finally` atomicModifyIORef' released (\n -> (n + 1, ()))))
              counted _ _ (Held path) = error ("a counted source holds a file: " <> path)
              openings what opened released expected = do
                readIORef opened >>= require (what ++ " was not opened " ++ show expected ++ " times") . (== (expected :: Int))
                readIORef released >>= require (what ++ " was not released each time it was opened") . (== expected)
          -- An empty source reports its start and then 0 bytes; an unsized upload's span states no size.
          spans <- newIORef []
          let recording =
                SpanProcessor
                  { spanProcessorOnStart = \_ _ -> pure (),
                    spanProcessorOnEnd = \ended -> readIORef (spanHot ended) >>= \hot -> atomicModifyIORef' spans (\held -> (held ++ [hot], ())),
                    spanProcessorShutdown = pure ShutdownSuccess,
                    spanProcessorForceFlush = pure FlushSuccess
                  }
              emptyUpload what empty expected = do
                opened <- newIORef 0
                released <- newIORef 0
                reported <- newIORef []
                Content.putBinary contents metadata (counted opened released empty) (\value -> modifyIORef' reported (++ [value])) >>= require (what ++ " returned another resource") . (== uploaded)
                readIORef reported >>= require (what ++ " did not report its start and then 0 bytes") . (== expected)
                openings what opened released 1
          ambient <- Trace.getGlobalTracerProvider
          recorder <- Trace.createTracerProvider [recording] Trace.emptyTracerProviderOptions
          bracket_ (Trace.setGlobalTracerProvider recorder) (Trace.setGlobalTracerProvider ambient) $ do
            emptyUpload "an empty sized upload" (Content.byteSourceOf Bytes.empty) [uploadStarted (Just 0), uploadSent 0 (Just 0), uploadFinished (createResourceResponseResourceId uploaded)]
            emptyUpload "an empty unsized upload" (Produced Nothing (openingOf Bytes.empty)) [uploadStarted Nothing, uploadSent 0 Nothing, uploadFinished (createResourceResponseResourceId uploaded)]
          puts <- filter ((== spanContentPut) . hotName) <$> readIORef spans
          require "an upload's span stated a size its source does not state" (map (\hot -> lookupAttribute (hotAttributes hot) attributeContentSizeBytes) puts == [Just (toAttribute (0 :: Int64)), Nothing])
          -- A source that fails ends its upload as error, in its own words, and is not retried.
          let sourceFails what failing said = do
                opened <- newIORef 0
                released <- newIORef 0
                outcome <- timeout 10000000 (try (Content.putBinary contents metadata (counted opened released failing) (const (pure ()))))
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
            Content.putBinary contents metadata releaseFails (const (pure ())) >>= require "an upload whose source's release failed did not resolve with its resource" . (== uploaded)
            noticed <- Stream.toList_ (Stream.take 1 failures)
            require
              ("a failed release was not reported as the source's error: " ++ show noticed)
              (map transportErrorCode noticed == [Code.TransportError] && all (Text.isInfixOf "the handle would not close" . transportErrorMessage) noticed)
          Transport.errors (Client.transport client) $ \failures -> do
            let bothFail = Produced (Just stated) (\consume -> consume (ioError (userError "the disk failed")) `finally` ioError (userError "the handle would not close"))
            outcome <- timeout 10000000 (try (Content.putBinary contents metadata bothFail (const (pure ()))))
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
          cutUpload <- async (try (Content.putBinary contents metadata (counted cutOpened cutReleased large) (const (pure ()))) :: IO (Either TransportError CreateResourceResponse))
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
          stalledUpload <- async (Content.putBinary contents metadata (counted stalledOpened stalledReleased stalled) (const (pure ())))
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
          blockedUpload <- async (Content.putBinary contents metadata (counted blockedOpened blockedReleased stalledFile) (const (pure ())))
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
              wholeFile value = case field "parts" value of Just (Object fields) -> KM.lookup "file" fields == Just (String heldText); _ -> False
              -- A held file that cannot be opened has no size: its upload begins stating none, and fails.
              uploadFails what held said = do
                heard <- newIORef []
                outcome <- timeout 10000000 (try (Content.putBinary contents metadata held (\value -> modifyIORef' heard (++ [value]))))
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
          heldUpload <- async (Content.putBinary contents metadata (Held heldPath) (\value -> modifyIORef' heldProgress (++ [value])))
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
          grew <- timeout 10000000 (try (Content.putBinary contents metadata (Held heldPath) grow))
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
          stalledHeld <- async (Content.putBinary contents metadata (Held heldPath) stall)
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
            resizedUpload <- async (try (Content.putBinary contents metadata (Held heldPath) (\value -> modifyIORef' resizedProgress (++ [value]))) :: IO (Either TransportError CreateResourceResponse))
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
          malformed <- either (ioError . userError) pure (mkResourceId "malformed")
          malformedAnswer <- try (Content.getResourceGraph contents malformed) :: IO (Either TransportError GetResourceResponse)
          require "malformed HTTP JSON was accepted" (either ((== Code.TransportError) . transportErrorCode) (const False) malformedAnswer)
          refused <- either (ioError . userError) pure (mkResourceId "refused")
          Transport.errors (Client.transport client) $ \failures -> do
            answer <- try (Content.getBinary contents refused) :: IO (Either TransportError ResourceRepresentation)
            case answer of
              Right _ -> ioError (userError "HTTP refusal became content")
              Left problem -> do
                require "HTTP refusal lost the gateway's words/status" (httpStatus problem == Just 403 && transportErrorCode problem == Code.TransportForbidden && Text.isInfixOf "gateway words preserved" (transportErrorMessage problem))
                noticed <- Stream.toList_ (Stream.take 1 failures)
                require "HTTP refusal was not observed before throw" (noticed == [problem])
          readIORef hookRequests >>= require "caller HTTP hooks were not used" . (> 10)
          Content.dispose contents
          closedContent <- try (Content.getBinary contents resource) :: IO (Either BusRequestError ResourceRepresentation)
          require "disposed content still performed I/O" (either ((== Code.BusRequestClosed) . busRequestErrorCode) (const False) closedContent)
          Gateway.healthCheck (Http.gateway http) >>= require "disposing content closed the caller's HTTP pool" . (== fromFixture "HealthResponse")
        )
        `finally` Client.dispose client
      reach peer "the client's disposal"
      Client.dispose client
      _ <- awaitState peer (\value -> length (values "subscriptions" value) == count "disconnected" value)
      credentialCases peer (options pool) supplied renewals clock waits
      recoveryCases peer (options pool) clock waits
      pure ()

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
        publish correlation =
          postControl
            peer
            "/test/publish"
            ( object
                [ "id" .= ("e-" <> channel <> ":" <> correlation),
                  "frame" .= BusFrame channel (Just correlation) (BusFramePayload mempty) Nothing
                ]
            )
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
    reach peer "a frame the retired stream delivered"
    Transport.frames (Http.transport http) channel $ \frames -> do
      postControl
        peer
        "/test/publish-oldest"
        ( object
            [ "id" .= ("e-" <> channel <> ":lingered"),
              "frame" .= BusFrame channel (Just "lingered") (BusFramePayload mempty) Nothing
            ]
        )
      lingered <- Stream.head_ frames
      require "the retired stream did not deliver its frame" (fmap Transport.carriedCorrelationId lingered == Just (Just "lingered"))
    state <- readState peer
    require "old stream was aborted before its drain window" (count "disconnected" state == beforeDisconnected)
    atomically (writeTVar clock retiredAt)
    _ <- awaitState peer ((>= beforeDisconnected + 1) . count "disconnected")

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
    retrying <- async (Frame.addEntityType (Client.frame client) "Retried")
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
    stalled <- async (try (Content.getBinary (Http.content http) headerResource) :: IO (Either TransportError ResourceRepresentation))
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
        ( Content.getBinaryStream (Http.content http) bodyResource $ \(ResourceRepresentationStream chunks _) -> do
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
      void $ Frame.addEntityType (Client.frame client) "Recovered"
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
