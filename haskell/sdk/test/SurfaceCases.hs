{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module SurfaceCases (surfaceCases) where

import Control.Concurrent.Async (async, wait, withAsync)
import Control.Concurrent.MVar
import Control.Concurrent.STM
import Control.Exception (IOException, bracket, catch, displayException, throwIO, try)
import Control.Monad (forM_, unless, void, zipWithM)
import Crypto.Hash (Digest, SHA256, hash)
import Data.Aeson (FromJSON, ToJSON, Value (..), eitherDecodeStrict', object, toJSON, withObject, (.:), (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.Types (parseEither, parseJSON)
import Data.ByteString qualified as Bytes
import Data.Foldable (toList)
import Data.IORef (IORef, newIORef, readIORef, writeIORef)
import Data.List (find)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Streaming (Of (..), Stream)
import Streaming.Prelude qualified as Stream
import System.FilePath ((</>))
import System.Timeout (timeout)
import Xynolog.Auth qualified as Auth
import Xynolog.Beckon qualified as Beckon
import Xynolog.Bind qualified as Bind
import Xynolog.Browse qualified as Browse
import Xynolog.Bus qualified as Bus
import Xynolog.Cache qualified as Cache
import Xynolog.Channels
import Xynolog.Channels qualified as Channel
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.Conversation qualified as Conversation
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (BusRequestError (..), TransportError (..))
import Xynolog.EventBus qualified as Local
import Xynolog.Frame qualified as Frame
import Xynolog.Gateway qualified as Gateway
import Xynolog.Gather qualified as Gather
import Xynolog.Job qualified as Job
import Xynolog.Mark qualified as Mark
import Xynolog.Match qualified as Match
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Running qualified as Running
import Xynolog.System qualified as System
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types
import Xynolog.Types qualified as Types
import Xynolog.Worker qualified as Worker
import Xynolog.Yield qualified as Yield

require :: String -> Bool -> IO ()
require label value = unless value (ioError (userError label))

readJSON :: FilePath -> IO Value
readJSON path = Bytes.readFile path >>= either (ioError . userError) pure . eitherDecodeStrict'

decode :: (FromJSON value) => Value -> IO value
decode value = either (ioError . userError) pure (parseEither parseJSON value)

field :: (FromJSON value) => Key.Key -> Value -> IO value
field key value = either (ioError . userError) pure (parseEither (withObject "surface row" (.: key)) value)

optional :: (FromJSON value) => Key.Key -> Value -> IO (Maybe value)
optional key (Object row) = traverse decode (KM.lookup key row)
optional _ _ = ioError (userError "surface arguments are not an object")

fixture :: (FromJSON value) => Map.Map Text Value -> Text -> IO value
fixture fixtures name = maybe (ioError (userError ("missing surface fixture " ++ T.unpack name))) decode (Map.lookup name fixtures)

data Called = Called Text Value deriving (Eq, Show)

-- | What the read of a file ends with whose bytes the table does not state.
unreadable :: TransportError
unreadable = TransportError Code.TransportForbidden "the surface does not say what the file holds" (Just 403) Nothing

data Rig = Rig Client.Client Transport.TransportInput Bus.BusOptions (TQueue Called)

-- | A client whose requests are answered with what the case states, for those
-- the row names, and a sample of the answer otherwise.
withAnswers :: Map.Map Text Value -> Maybe (Text, Value) -> (Rig -> IO result) -> IO result
withAnswers fixtures answerOverride action = do
  calls <- newTQueueIO
  ids <- newTVarIO (0 :: Integer)
  inputCell <- newEmptyTMVarIO
  let clock = Bus.BusOptions (pure 0) (\_ -> atomically retry) (atomically $ do modifyTVar' ids (+ 1); T.pack . show <$> readTVar ids)
      record name sent = atomically (writeTQueue calls (Called ("content:" <> name) (object sent)))
      stating name = maybe [] (\value -> [name .= value])
      bytesOf source = case source of
        Held path -> Bytes.readFile path
        Produced {byteSourceOpen = opening} -> do
          captured <- newEmptyTMVarIO
          opening $ \popper -> do
            let readAll = do chunk <- popper; if Bytes.null chunk then pure Bytes.empty else (chunk <>) <$> readAll
            readAll >>= atomically . putTMVar captured
          atomically (takeTMVar captured)
      -- A file beside the display: its bytes, and what is stated of it.
      added (PutRepresentationRequest file format rel storageUri language instrument) = do
        bytes <- bytesOf file
        pure (bytes, ["format" .= format, "rel" .= rel, "storageUri" .= storageUri] <> stating "language" language <> stating "instrument" instrument)
      uploading :: (UploadProgress -> IO ()) -> Integer -> ResourceId -> answer -> IO answer
      uploading progress size identity answer = do
        progress (UploadProgressStarted (MkUploadProgressStarted UploadProgressStartedPhaseStarted (Just size)))
        progress (UploadProgressProgress (MkUploadProgressProgress UploadProgressProgressPhaseProgress size (Just size)))
        progress (UploadProgressFinished (MkUploadProgressFinished UploadProgressFinishedPhaseFinished identity))
        pure answer
      sizeOf = toInteger . Bytes.length
      contents =
        Content.ContentTransport
          ( \(PutBinaryRequest name file format storageUri language representations entityTypes sourceAnnotation sourceResource generationPrompt originatedFrom instrument job attempt isDraft token archiveOriginal) progress -> do
              bytes <- bytesOf file
              further <- traverse (traverse added) representations
              record
                "putBinary"
                ( ["name" .= name, "content" .= decodeUtf8 bytes, "format" .= format, "storageUri" .= storageUri]
                    <> stating "language" language
                    <> stating "representations" (map (\(held, stated) -> object ("content" .= decodeUtf8 held : stated)) <$> further)
                    <> stating "entityTypes" entityTypes
                    <> stating "sourceAnnotationId" sourceAnnotation
                    <> stating "sourceResourceId" sourceResource
                    <> stating "generationPrompt" generationPrompt
                    <> stating "originatedFrom" originatedFrom
                    <> stating "instrument" instrument
                    <> stating "jobId" job
                    <> stating "attempt" attempt
                    <> stating "isDraft" isDraft
                    <> stating "cloneToken" token
                    <> stating "archiveOriginal" archiveOriginal
                )
              created <- fixture fixtures "CreateResourceResponse"
              uploading progress (sum (map sizeOf (bytes : foldMap (map fst) further))) (createResourceResponseResourceId created) created
          )
          ( \identity asked progress -> do
              (bytes, stated) <- added asked
              record "putRepresentation" ("resourceId" .= identity : "content" .= decodeUtf8 bytes : stated)
              representation <- decode (object ("mediaType" .= putRepresentationRequestFormat asked : "checksum" .= show (hash bytes :: Digest SHA256) : "byteSize" .= sizeOf bytes : filter ((/= "format") . fst) stated))
              uploading progress (sizeOf bytes) identity (AddRepresentationResponse representation)
          )
          ( \identity (PutAnchoredTextRequest file instrument job attempt content replaces language) progress -> do
              bytes <- bytesOf file
              record
                "putAnchoredText"
                ( ["resourceId" .= identity, "content" .= decodeUtf8 bytes, "contentChecksum" .= content]
                    <> stating "replaces" replaces
                    <> stating "jobId" job
                    <> stating "attempt" attempt
                    <> stating "language" language
                    <> stating "instrument" instrument
                )
              answer <- fixture fixtures "AddRepresentationResponse"
              uploading progress (sizeOf bytes) identity answer
          )
          ( \within identity (PutMessageRequest name file format prior run instrument) progress -> do
              bytes <- bytesOf file
              record
                "putMessage"
                ( ["conversationId" .= within, "turnId" .= identity, "name" .= name, "content" .= decodeUtf8 bytes, "format" .= format]
                    <> stating "priorTurnId" prior
                    <> stating "runId" run
                    <> stating "instrument" instrument
                )
              created <- fixture fixtures "CreateResourceResponse"
              uploading progress (sizeOf bytes) (createResourceResponseResourceId created) created
          )
          ( \(PutGivenTextRequest madeAs file) progress -> do
              bytes <- bytesOf file
              record "putGivenText" ["madeAs" .= madeAs, "content" .= decodeUtf8 bytes]
              created <- fixture fixtures "CreateResourceResponse"
              uploading progress (sizeOf bytes) (createResourceResponseResourceId created) created
          )
          -- A description the table states names a file, and the table does not say what that holds: its read is refused.
          (\identity checksum -> record "getBinary" ("resourceId" .= identity : stating "checksum" checksum) >> maybe (pure ()) (const (throwIO unreadable)) answerOverride >> pure (ResourceRepresentation {resourceRepresentationData = Binary "surface", resourceRepresentationContentType = "text/plain"}))
          (\identity checksum consume -> record "getBinaryStream" ("resourceId" .= identity : stating "checksum" checksum) >> consume ResourceRepresentationStream {resourceRepresentationStreamStream = Stream.yield "surface", resourceRepresentationStreamContentType = "text/plain"})
          (\identity -> record "getResourceGraph" ["resourceId" .= identity] >> fixture fixtures "GetResourceResponse")
          (\identity -> record "getAnnotations" ["resourceId" .= identity] >> fixture fixtures "GetAnnotationsResponse")
          (\identity -> record "getConversation" ["conversationId" .= identity] >> fixture fixtures "Conversation")
          (\within identity -> record "getConversationRun" ["conversationId" .= within, "runId" .= identity] >> fixture fixtures "ConversationRunDetail")
          (pure ())
      gatewayCall :: (FromJSON result) => Text -> Value -> Text -> IO result
      gatewayCall name input schema = atomically (writeTQueue calls (Called ("gateway:" <> name) input)) >> fixture fixtures schema
      gateway =
        Gateway.GatewayOperations
          (\_ -> gatewayCall "getCurrentUser" (Object KM.empty) "UserResponse")
          (\_ -> gatewayCall "getCurrentUserOnce" (Object KM.empty) "UserResponse")
          (\resource checksum -> gatewayCall "getMediaUrl" (object ["resourceId" .= resource, "checksum" .= checksum]) "MediaUrl")
          (gatewayCall "getProtectedResourceMetadata" (Object KM.empty) "ProtectedResourceMetadata")
          (gatewayCall "healthCheck" (Object KM.empty) "HealthResponse")
          (gatewayCall "getStatus" (Object KM.empty) "StatusResponse")
      send frame = do
        atomically (writeTQueue calls (Called ("request:" <> busFrameChannel frame) (Object (busFramePayloadAdditionalProperties (busFramePayload frame)))))
        input <- atomically (readTMVar inputCell)
        let answer [] = pure ()
            answer (SomeOperation operation : rest)
              | channelName asked /= busFrameChannel frame = answer rest
              -- No job waits: a claim that has no answer is the client's to let go of.
              | JobClaimOperation <- operation = pure ()
              | otherwise = do
                  value <- maybe (ioError (userError "missing operation answer fixture")) pure (Map.lookup (channelName answered) fixtures)
                  let stated = snd <$> find ((== channelName asked) . fst) answerOverride
                  payload <- either (ioError . userError) pure (decodePayload answered (maybe value (Object . KM.singleton "response") stated))
                  case encodePayload answered payload of
                    Object fields -> Transport.receive input (BusFrame (channelName answered) (busFrameCorrelationId frame) (BusFramePayload fields) Nothing)
                    _ -> ioError (userError "answer is not an object")
              where
                (asked, answered, _) = operationChannels operation
        answer allOperations
        pure (Just 37)
  bracket
    (Transport.newTransport (Transport.TransportOptions "local://surface" (Set.fromList channelNames) send (pure ())))
    (Transport.dispose . fst)
    $ \(carrier, input) -> do
      atomically (putTMVar inputCell input)
      Transport.setState input Transport.ConnectionStateConnecting
      Transport.setState input Transport.ConnectionStateOpen
      bracket (Client.newClient carrier contents (Just gateway) clock Settings.protocolClientTiming Settings.protocolTransportTiming Nothing) Client.dispose $ \client ->
        action (Rig client input clock calls)

surfaceCases :: FilePath -> FilePath -> Map.Map Text Value -> IO ()
surfaceCases root protocol fixtures = do
  searchFailureCase fixtures
  addedFileCase fixtures
  result <- timeout 15000000 $ do
    surface <- ProtocolData.clientSurface protocol
    examples <- decode (toJSON (ProtocolData.clientSurfaceTableFixtures surface)) :: IO (Map.Map Text Value)
    made <- Made <$> newIORef Set.empty <*> newIORef Map.empty
    let expand value = case value of
          Object fields
            | KM.size fields == 1,
              Just (String name) <- KM.lookup "$fixture" fields ->
                maybe (error "missing shared surface example") expand (Map.lookup name examples)
          Object fields -> Object (fmap expand fields)
          Array values -> Array (fmap expand values)
          _ -> value
    inventory <- readJSON (root </> "haskell/sdk/public-api.json")
    modules <- field "modules" inventory
    client <- field "Xynolog.Client" modules
    values <- field "values" client :: IO (Map.Map Text Text)
    let reached = Set.fromList [name | (name, signature) <- Map.toList values, T.isPrefixOf "Xynolog.Client.Client -> " signature, T.isSuffixOf "Namespace" signature]
    forM_ (ProtocolData.clientSurfaceTableNamespaces surface) $ \namespace -> do
      let name = ProtocolData.clientSurfaceNamespacesItemNamespace namespace
      requireReached reached name
      forM_ (ProtocolData.clientSurfaceNamespacesItemMethods namespace) $ \method -> do
        let member = ProtocolData.clientSurfaceMethodsItemMethod method
            via = expand (toJSON (ProtocolData.clientSurfaceMethodsItemVia method))
        forM_ (map (expand . toJSON) (ProtocolData.clientSurfaceMethodsItemCases method)) $ \row ->
          (writeIORef (madeInCase made) Map.empty >> runCase made fixtures name member via row)
            `catch` ( \(problem :: IOException) ->
                        ioError (userError (T.unpack name ++ "." ++ T.unpack member ++ ": " ++ displayException problem ++ "; " ++ show row))
                    )
  require "client surface liveness deadline expired" (result == Just ())
  putStrLn "PASS every shared behavior case of each compiled client namespace"
  where
    requireReached reached name = unless (Set.member name reached) (ioError (userError (T.unpack name ++ " is a namespace of client/surface.json that Xynolog.Client does not give")))

-- | The values the client makes for itself, which a case states as
-- @{"$fresh": name}@: a name stands for one value in a case, and no two cases,
-- nor two names, are given the same.
data Made = Made {everMade :: IORef (Set.Set Text), madeInCase :: IORef (Map.Map Text Text)}

-- | What a case states, with each fresh value of it read as the one that was
-- sent in its place, once that is held to be one.
readIn :: Made -> Value -> Maybe Value -> IO Value
readIn made stated sent = case stated of
  Object fields
    | [("$fresh", String name)] <- KM.toList fields -> String <$> fresh made name sent
    | otherwise -> Object <$> KM.traverseWithKey (\key value -> readIn made value (member' key)) fields
  Array items -> toJSON <$> zipWithM (readIn made) (toList items) (map Just members ++ repeat Nothing)
  other -> pure other
  where
    member' key = case sent of Just (Object fields) -> KM.lookup key fields; _ -> Nothing
    members = case sent of Just (Array items) -> toList items; _ -> []

fresh :: Made -> Text -> Maybe Value -> IO Text
fresh made name sent = case sent of
  Just (String value) | not (T.null value) -> do
    known <- readIORef (madeInCase made)
    case Map.lookup name known of
      Just earlier -> pure earlier
      Nothing -> do
        ever <- readIORef (everMade made)
        require (T.unpack name ++ " was made before: " ++ T.unpack value) (Set.notMember value ever)
        writeIORef (everMade made) (Set.insert value ever)
        value <$ writeIORef (madeInCase made) (Map.insert name value known)
  other -> ioError (userError ("no " ++ T.unpack name ++ " was made: " ++ show other))

-- | Holds what was sent to what a case states of it.
requireSent :: Made -> String -> Called -> Called -> IO ()
requireSent made label actual@(Called _ sent) (Called route stated) = do
  expected <- Called route <$> readIn made stated (Just sent)
  require (label ++ ": " ++ show actual ++ " /= " ++ show expected) (actual == expected)

runCase :: Made -> Map.Map Text Value -> Text -> Text -> Value -> Value -> IO ()
runCase made fixtures namespace member via row = do
  requested <- optional "request" via
  answers <- optional "answers" row
  withAnswers fixtures ((,) <$> requested <*> answers) $ \rigValue@(Rig client input _ calls) -> do
    args <- field "args" row
    expected <- field "sends" row
    local <- optional "local" via
    observes <- optional "observes" via
    case (local, observes) of
      (Just channel, _) -> do
        ready <- newEmptyMVar
        listener <- async $ Local.events (Client.bus client) channel $ \events -> putMVar ready () >> Stream.head_ events
        takeMVar ready
        invoke rigValue namespace member args
        carried <- wait listener >>= maybe (ioError (userError "local signal disappeared")) pure
        frame <- case carried of Transport.Arrived value -> pure value; Transport.FrameRejected _ -> ioError (userError "local signal was refused")
        correlation <- optional "correlationId" row
        require "local correlation escaped its envelope" (busFrameCorrelationId (Transport.wireFrame frame) == correlation)
        require "local signal differs from surface table" (Object (busFramePayloadAdditionalProperties (busFramePayload (Transport.wireFrame frame))) == expected)
        atomically (isEmptyTQueue calls) >>= require "local signal escaped to the wire"
      (_, Just channel) -> do
        ready <- newEmptyMVar
        listener <- async (readEvent client member (putMVar ready ()))
        takeMVar ready
        payload <- decode expected
        Transport.receive input (BusFrame channel Nothing (BusFramePayload payload) Nothing)
        actual <- wait listener
        require "job observation differs from surface table" (actual == expected)
      _ -> do
        invoke rigValue namespace member args
        emit <- optional "emit" via
        gateway <- optional "gateway" via
        content <- optional "content" via
        prefix <- case (requested, emit, gateway, content) of
          (Just channel, _, _, _) -> pure ("request:" <> channel)
          (_, Just channel, _, _) -> pure ("request:" <> channel)
          (_, _, Just name, _) -> pure ("gateway:" <> name)
          (_, _, _, Just name) -> pure ("content:" <> name)
          _ -> ioError (userError "unhandled surface operation route")
        actual <- atomically (readTQueue calls)
        requireSent made "its first effect differs" actual (Called prefix expected)
        remaining <- maybe [] id <$> optional "then" row
        forM_ remaining $ \step -> do
          continuedRequest <- optional "request" step
          continuedContent <- optional "content" step
          continuationPrefix <- case (continuedRequest, continuedContent) of
            (Just channel, Nothing) -> pure ("request:" <> channel)
            (Nothing, Just name) -> pure ("content:" <> name)
            _ -> ioError (userError "surface continuation has no single operation")
          payload <- field "sends" step
          received <- atomically (readTQueue calls)
          requireSent made "surface continuation differs" received (Called continuationPrefix payload)
        if namespace == "browse" && member == "engines"
          then
            forM_
              limitsOperations
              ( \operation -> do
                  let (channel, _, _) = operationChannels operation
                  received <- atomically (readTQueue calls)
                  require "engine limits lost their derived operation" (received == Called ("request:" <> channelName channel) (Object mempty))
              )
          else pure ()
        -- A worker that stops says so.
        if namespace == "job" && member == "claim"
          then atomically (readTQueue calls) >>= \(Called route _) -> require "a worker that stopped did not say so" (route == "request:" <> channelName JobRegisterWorkers)
          else pure ()
        atomically (isEmptyTQueue calls) >>= require "surface method performed an unlisted extra effect"

invoke :: Rig -> Text -> Text -> Value -> IO ()
invoke (Rig client _ _ calls) namespace member args = case (namespace, member) of
  ("frame", "addEntityType") -> field "type" args >>= doneWith . Frame.addEntityType (Client.frame client)
  ("frame", "addEntityTypes") -> field "types" args >>= doneWith . Frame.addEntityTypes (Client.frame client)
  ("frame", "addTagSchema") -> field "schema" args >>= doneWith . Frame.addTagSchema (Client.frame client)
  ("bind", "body") -> do
    resource <- field "resourceId" args
    annotation <- field "annotationId" args
    operations <- field "operations" args
    doneWith (Bind.body (Client.bind client) resource annotation operations)
  ("bind", "initiate") -> field "input" args >>= atomically . Bind.initiate (Client.bind client)
  ("bind", "reportBodyError") -> field "input" args >>= atomically . Bind.reportBodyError (Client.bind client)
  ("beckon", "attention") -> do
    resource <- field "resourceId" args
    annotation <- optional "annotationId" args
    Beckon.attention (Client.beckon client) resource annotation >>= counted
  ("beckon", "click") -> field "annotationId" args >>= Beckon.click (Client.beckon client) >>= counted
  ("beckon", "openResource") -> field "resourceId" args >>= Beckon.openResource (Client.beckon client) >>= counted
  ("beckon", "sparkleAll") -> field "annotationId" args >>= Beckon.sparkleAll (Client.beckon client) >>= counted
  ("beckon", "hover") -> field "annotationId" args >>= atomically . Beckon.hover (Client.beckon client)
  ("beckon", "sparkle") -> field "annotationId" args >>= atomically . Beckon.sparkle (Client.beckon client)
  ("browse", "resource") -> field "resourceId" args >>= void . Cache.fresh . Browse.resource (Client.browse client)
  ("browse", "resources") -> optional "filters" args >>= void . Cache.fresh . Browse.resources (Client.browse client)
  ("browse", "annotations") -> field "resourceId" args >>= void . Cache.fresh . Browse.annotations (Client.browse client)
  ("browse", "annotation") -> do
    identity <- field "resourceId" args
    mark <- field "annotationId" args
    void (Cache.fresh (Browse.annotation (Client.browse client) identity mark))
  ("browse", "conversations") -> optional "filters" args >>= void . Cache.fresh . Browse.conversations (Client.browse client)
  ("browse", "conversation") -> field "conversationId" args >>= void . Cache.fresh . Browse.conversation (Client.browse client)
  ("browse", "conversationRun") -> do
    within <- field "conversationId" args
    identity <- field "runId" args
    void (Cache.fresh (Browse.conversationRun (Client.browse client) within identity))
  ("browse", "entityTypes") -> void (Cache.fresh (Browse.entityTypes (Client.browse client)))
  ("browse", "tagSchemas") -> void (Cache.fresh (Browse.tagSchemas (Client.browse client)))
  ("browse", "engines") -> void (Cache.fresh (Browse.engines (Client.browse client)))
  ("browse", "events") -> field "resourceId" args >>= void . Cache.fresh . Browse.events (Client.browse client)
  ("browse", "resourceContent") -> field "resourceId" args >>= void . Browse.resourceContent (Client.browse client)
  ("browse", "resourceGraph") -> field "resourceId" args >>= void . Browse.resourceGraph (Client.browse client)
  ("browse", "resourceAnchoredText") ->
    (field "resourceId" args >>= void . Browse.resourceAnchoredText (Client.browse client))
      `catch` (\refused -> require ("the text's read failed otherwise than it was refused: " ++ show refused) (refused == unreadable))
  ("browse", "resourceRepresentation") -> do
    identity <- field "resourceId" args
    checksum <- optional "checksum" args
    void (Browse.resourceRepresentation (Client.browse client) identity checksum)
  ("browse", "resourceRepresentationStream") -> do
    identity <- field "resourceId" args
    checksum <- optional "checksum" args
    Browse.resourceRepresentationStream (Client.browse client) identity checksum (Stream.mapM_ (const (pure ())) . resourceRepresentationStreamStream)
  ("browse", "resourceEvents") -> field "resourceId" args >>= void . Browse.resourceEvents (Client.browse client)
  ("browse", "annotationHistory") -> do
    identity <- field "resourceId" args
    mark <- field "annotationId" args
    void (Browse.annotationHistory (Client.browse client) identity mark)
  ("browse", "files") -> do
    path <- optional "dirPath" args
    sort <- optional "sort" args
    void (Browse.files (Client.browse client) path sort)
  ("browse", "kb") -> void (Browse.kb (Client.browse client))
  ("browse", "profiles") -> optional "dids" args >>= void . Browse.profiles (Client.browse client)
  ("browse", "click") -> do
    annotation <- field "annotationId" args
    anchorRect <- optional "anchorRect" args
    atomically (Browse.click (Client.browse client) annotation anchorRect)
  ("browse", "openResource") -> field "resourceId" args >>= atomically . Browse.openResource (Client.browse client)
  ("browse", "resourceViewed") -> field "resourceId" args >>= atomically . Browse.resourceViewed (Client.browse client)
  ("gather", "annotation") -> do
    identity <- field "resourceId" args
    mark <- field "annotationId" args
    options <- optional "options" args
    Gather.annotation (Client.gather client) identity mark options >>= void . Running.await
  ("gather", "resource") -> do
    identity <- field "resourceId" args
    options <- optional "options" args
    void (Gather.resource (Client.gather client) identity options)
  ("gather", "referencedBy") -> do
    identity <- field "resourceId" args
    filters <- optional "filters" args
    void (Cache.fresh (Gather.referencedBy (Client.gather client) identity filters))
  ("match", "search") -> do
    identity <- field "resourceId" args
    reference <- field "referenceId" args
    context <- field "context" args
    options <- optional "options" args
    Match.search (Client.match client) identity reference context options >>= void . Running.await
  ("match", "requestSearch") -> do
    input <- field "input" args
    correlation <- field "correlationId" args
    atomically (Match.requestSearch (Client.match client) input correlation)
  ("match", "resources") -> do
    text <- field "search" args
    filters <- optional "filters" args
    void (Cache.fresh (Match.resources (Client.match client) text filters))
  ("mark", "annotation") -> field "input" args >>= doneWith . Mark.annotation (Client.mark client)
  ("mark", "delete") -> do
    identity <- field "resourceId" args
    mark <- field "annotationId" args
    doneWith (Mark.delete (Client.mark client) identity mark)
  ("mark", "archive") -> field "resourceId" args >>= doneWith . Mark.archive (Client.mark client)
  ("mark", "unarchive") -> field "resourceId" args >>= doneWith . Mark.unarchive (Client.mark client)
  ("mark", "updateEntityTypes") -> do
    identity <- field "resourceId" args
    current <- field "current" args
    updated <- field "updated" args
    doneWith (Mark.updateEntityTypes (Client.mark client) identity current updated)
  ("mark", "nameConversation") -> do
    identity <- field "conversationId" args
    name <- field "name" args
    doneWith (Mark.nameConversation (Client.mark client) identity name)
  ("mark", "delegate") -> do
    identity <- field "resourceId" args
    params <- field "params" args
    askedOf <- optional "askedOf" args
    operation <- Mark.delegate (Client.mark client) identity params askedOf
    Running.withReports operation (Stream.effects . Stream.take 1)
  ("mark", "request") -> do
    identity <- field "source" args
    selector <- field "selector" args
    motivation <- field "motivation" args
    atomically (Mark.request (Client.mark client) identity selector motivation)
  ("mark", "submit") -> field "input" args >>= atomically . Mark.submit (Client.mark client)
  ("mark", "reportDeleteError") -> field "input" args >>= atomically . Mark.reportDeleteError (Client.mark client)
  ("yield", "resource") -> do
    input <- field "data" args
    upload <-
      PutBinaryRequest
        <$> field "name" input
        <*> (Content.byteSourceOf . encodeUtf8 <$> field "file" input)
        <*> field "format" input
        <*> field "storageUri" input
        <*> optional "language" input
        <*> (optional "representations" input >>= traverse (traverse addedFile))
        <*> optional "entityTypes" input
        <*> optional "sourceAnnotationId" input
        <*> optional "sourceResourceId" input
        <*> optional "generationPrompt" input
        <*> optional "originatedFrom" input
        <*> optional "instrument" input
        <*> optional "jobId" input
        <*> optional "attempt" input
        <*> optional "isDraft" input
        <*> optional "cloneToken" input
        <*> optional "archiveOriginal" input
    Yield.resource (Client.yield client) upload >>= void . Running.await
  ("yield", "representation") -> do
    identity <- field "resourceId" args
    upload <- field "data" args >>= addedFile
    Yield.representation (Client.yield client) identity upload >>= void . Running.await
  ("yield", "anchoredText") -> do
    identity <- field "resourceId" args
    input <- field "data" args
    upload <-
      PutAnchoredTextRequest
        <$> (Content.byteSourceOf . encodeUtf8 <$> field "file" input)
        <*> optional "instrument" input
        <*> optional "jobId" input
        <*> optional "attempt" input
        <*> field "contentChecksum" input
        <*> optional "replaces" input
        <*> optional "language" input
    Yield.anchoredText (Client.yield client) identity upload >>= void . Running.await
  ("yield", "message") -> do
    within <- field "conversationId" args
    identity <- field "turnId" args
    input <- field "data" args
    upload <-
      PutMessageRequest
        <$> field "name" input
        <*> (Content.byteSourceOf . encodeUtf8 <$> field "file" input)
        <*> field "format" input
        <*> optional "priorTurnId" input
        <*> optional "runId" input
        <*> optional "instrument" input
    Yield.message (Client.yield client) within identity upload >>= void . Running.await
  ("yield", "turn") -> do
    within <- field "conversationId" args
    identity <- field "turnId" args
    said <- field "resourceId" args
    prior <- optional "priorTurnId" args
    run <- optional "runId" args
    doneWith (Yield.turn (Client.yield client) within identity said prior run)
  ("yield", "givenText") -> do
    input <- field "data" args
    upload <- PutGivenTextRequest <$> field "madeAs" input <*> (Content.byteSourceOf . encodeUtf8 <$> field "file" input)
    Yield.givenText (Client.yield client) upload >>= void . Running.await
  ("yield", "delegate") -> do
    params <- field "params" args
    askedOf <- optional "askedOf" args
    operation <- Yield.delegate (Client.yield client) params askedOf
    Running.withReports operation (Stream.effects . Stream.take 1)
  ("yield", "delegateAnchoredText") -> do
    identity <- field "resourceId" args
    params <- field "params" args
    askedOf <- optional "askedOf" args
    operation <- Yield.delegateAnchoredText (Client.yield client) identity params askedOf
    Running.withReports operation (Stream.effects . Stream.take 1)
  ("yield", "cloneToken") -> field "resourceId" args >>= void . Yield.cloneToken (Client.yield client)
  ("yield", "fromToken") -> field "token" args >>= void . Yield.fromToken (Client.yield client)
  ("yield", "createFromToken") -> do
    field "options" args >>= void . Yield.createFromToken (Client.yield client)
  ("yield", "clone") -> atomically (Yield.clone (Client.yield client))
  ("job", "status") -> field "jobId" args >>= void . Job.status (Client.job client)
  ("job", "list") -> field "page" args >>= void . Job.list (Client.job client)
  ("job", "create") -> do
    job <- field "job" args
    askedOf <- optional "askedOf" args
    void (Job.create (Client.job client) job askedOf)
  ("job", "take") -> field "job" args >>= doneWith . Job.take (Client.job client)
  ("job", "complete") -> do
    job <- field "job" args
    result <- optional "result" args
    doneWith (Job.complete (Client.job client) job result)
  ("job", "release") -> do
    job <- field "job" args
    reached <- optional "reached" args
    doneWith (Job.release (Client.job client) job reached)
  ("job", "cancel") -> field "jobId" args >>= doneWith . Job.cancel (Client.job client)
  ("job", "workers") -> void (Job.workers (Client.job client))
  ("job", "claim") -> do
    worker <-
      field "worker" args >>= \stated -> do
        accepts <- field "accepts" stated
        engine <- optional "engine" stated
        Worker.newWorker accepts engine Nothing
    options <- optional "options" args
    bracket (Job.claim (Client.job client) worker options) Worker.stop $ \claims ->
      withAsync (Worker.next claims (const (pure ()))) $ \_ ->
        atomically $ do
          sent <- flushTQueue calls
          mapM_ (writeTQueue calls) sent
          check (length sent == 2)
  ("conversation", "startRun") -> do
    within <- field "conversationId" args
    run <- field "runId" args
    answers <- field "answersTurnId" args
    shownFrom <- field "shownFromTurnId" args
    given <- field "givenResourceIds" args
    callsShownFrom <- optional "callsShownFromTurnId" args
    doneWith (Conversation.startRun (Client.conversation client) within run answers shownFrom given callsShownFrom)
  ("conversation", "callTools") -> do
    within <- field "conversationId" args
    run <- field "runId" args
    called <- field "calls" args
    said <- optional "said" args
    doneWith (Conversation.callTools (Client.conversation client) within run called said)
  ("conversation", "returnTool") -> do
    within <- field "conversationId" args
    run <- field "runId" args
    call <- field "callId" args
    outcome <- field "outcome" args
    told <- field "told" args
    doneWith (Conversation.returnTool (Client.conversation client) within run call outcome told)
  ("conversation", "endRun") -> do
    within <- field "conversationId" args
    run <- field "runId" args
    outcome <- field "outcome" args
    reason <- optional "reason" args
    doneWith (Conversation.endRun (Client.conversation client) within run outcome reason)
  ("auth", "me") -> auth >>= void . Auth.me
  ("auth", "mediaUrl") -> do
    resource <- field "resourceId" args
    checksum <- field "checksum" args
    auth >>= \value -> void (Auth.mediaUrl value resource checksum)
  ("auth", "protectedResourceMetadata") -> auth >>= void . Auth.protectedResourceMetadata
  ("system", "healthCheck") -> system >>= void . System.healthCheck
  ("system", "status") -> system >>= void . System.status
  _ -> ioError (userError ("no surface behavior reader for " ++ T.unpack namespace ++ "." ++ T.unpack member))
  where
    -- A method that takes last what it was done with, given what the case states.
    doneWith :: (Maybe [Instrument] -> IO result) -> IO ()
    doneWith method = optional "instrument" args >>= void . method
    counted result = require "wire subscriber count was lost" (result == Just 37)
    auth = maybe (ioError (userError "missing auth namespace")) pure (Client.auth client)
    system = maybe (ioError (userError "missing system namespace")) pure (Client.system client)
    addedFile input =
      PutRepresentationRequest
        <$> (Content.byteSourceOf . encodeUtf8 <$> field "file" input)
        <*> field "format" input
        <*> field "rel" input
        <*> field "storageUri" input
        <*> optional "language" input
        <*> optional "instrument" input

readEvent :: Client.Client -> Text -> IO () -> IO Value
readEvent client member ready = case member of
  "announce" -> Job.announce (Client.job client) consume
  _ -> ioError (userError "unhandled job event")
  where
    consume :: (ToJSON payload) => Stream (Of (Bus.Heard payload)) IO () -> IO Value
    consume events = do
      ready
      heard <- Stream.head_ events
      case heard of { Just (Bus.Heard delivered) -> pure (toJSON (Bus.deliveredPayload delivered)); _ -> ioError (userError "valid surface event was refused") }

searchFailureCase :: Map.Map Text Value -> IO ()
searchFailureCase fixtures = do
  inputCell <- newEmptyTMVarIO
  context <- fixture fixtures "GatheredContext"
  identity <- either (ioError . userError) pure (mkResourceId "search-resource")
  reference <- either (ioError . userError) pure (mkAnnotationId "search-annotation")
  let input = MatchSearchRequest {matchSearchRequestContext = context, matchSearchRequestLimit = Nothing, matchSearchRequestReferenceId = reference, matchSearchRequestResourceId = identity, matchSearchRequestUseSemanticScoring = Nothing}
      send frame = do
        source <- atomically (readTMVar inputCell)
        let refusal = Types.MatchSearchFailed {matchSearchFailedCode = Nothing, matchSearchFailedDetails = Nothing, matchSearchFailedMessage = "the search was refused", matchSearchFailedReferenceId = reference}
        case encodePayload Channel.MatchSearchFailed refusal of
          Object fields -> Transport.receive source (BusFrame (channelName Channel.MatchSearchFailed) (busFrameCorrelationId frame) (BusFramePayload fields) Nothing)
          _ -> ioError (userError "search failure is not an object")
        pure Nothing
      options = Bus.BusOptions (pure 0) (const (atomically retry)) (pure "search-failure")
  bracket
    (Transport.newTransport (Transport.TransportOptions "local://search-failure" (Set.fromList channelNames) send (pure ())))
    (Transport.dispose . fst)
    $ \(carrier, source) -> do
      atomically (putTMVar inputCell source)
      Transport.setState source Transport.ConnectionStateConnecting
      Transport.setState source Transport.ConnectionStateOpen
      outcome <- try (Bus.request (Bus.newBus options Settings.protocolClientTiming carrier) MatchSearchRequestedOperation input Nothing)
      case outcome of
        Left problem -> require "search failure lost its channel's words" (busRequestErrorMessage problem == "the search was refused")
        Right _ -> ioError (userError "refused search returned a result")

-- An added file's upload reports its start, its bytes and the resource it is of, and then gives the whole answer.
addedFileCase :: Map.Map Text Value -> IO ()
addedFileCase fixtures = withAnswers fixtures Nothing $ \(Rig client _ _ _) -> do
  identity <- either (ioError . userError) pure (mkResourceId "r1")
  adding <-
    Yield.representation
      (Client.yield client)
      identity
      PutRepresentationRequest
        { putRepresentationRequestFile = Content.byteSourceOf "test",
          putRepresentationRequestFormat = "text/plain",
          putRepresentationRequestRel = AddedRepresentationRoleOther,
          putRepresentationRequestStorageUri = "file://a.txt",
          putRepresentationRequestLanguage = Just "en",
          putRepresentationRequestInstrument = Nothing
        }
  reports :> answer <- Running.withReports adding Stream.toList
  require
    ("an added file's upload did not report its start, its bytes and its resource: " ++ show reports)
    ( reports
        == [ UploadProgressStarted (MkUploadProgressStarted UploadProgressStartedPhaseStarted (Just 4)),
             UploadProgressProgress (MkUploadProgressProgress UploadProgressProgressPhaseProgress 4 (Just 4)),
             UploadProgressFinished (MkUploadProgressFinished UploadProgressFinishedPhaseFinished identity)
           ]
    )
  expected <-
    decode
      ( object
          [ "representation"
              .= object
                [ "mediaType" .= String "text/plain",
                  "rel" .= String "other",
                  "storageUri" .= String "file://a.txt",
                  "language" .= String "en",
                  "checksum" .= String "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08",
                  "byteSize" .= Number 4
                ]
          ]
      )
  require ("an added file's upload gave another answer than the content transport's: " ++ show answer) (answer == expected)
