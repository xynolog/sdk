{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import ActorCases (actorCases)
import AnnotationCases (annotationCases)
import AnswerCases (answerCases)
import BinaryCases (binaryCases)
import BusCases (busCases)
import BusLogCases (busLogCases)
import CacheCases (cacheCases)
import CacheDocumentCases (cacheDocumentCases)
import ClientAssertionCases (clientAssertionCases)
import ClockCases (cacheClockCases, clientClockCases, clockCensus, discoveryClockCases, httpClockCases, jobPollClockCases)
import Control.Monad (forM, forM_, unless)
import Data.Aeson (FromJSON, ToJSON, Value (..), eitherDecodeStrict', parseJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.Types (parseEither)
import Data.ByteString qualified as Bytes
import Data.ByteString.Char8 qualified as Char8
import Data.Either (isLeft)
import Data.Foldable (toList)
import Data.IORef (modifyIORef', newIORef, readIORef)
import Data.List (find, isPrefixOf, isSuffixOf)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Data.Vector qualified as V
import DelegationCases (delegationCases, followerClockCases)
import DeriveViewsCases (deriveViewsCases)
import Discovery (discoveryCases)
import FlowCases (flowCases)
import FrameCases (frameCases)
import GHC.IO.Encoding (setFileSystemEncoding)
import GatewayCases (gatewayCases)
import HeldCases (heldCases, heldClockCases)
import HttpCases (httpCases)
import HttpDiscoveryCases (httpDiscoveryCases)
import IdentityCases (identityCases)
import IssuerCases (accountTokenClockCases, agentClockCases, deviceClockCases, issuerCases, serviceTokenCases)
import JobsCases (jobsCases)
import LifetimeCases (lifetimeCases)
import NumberCases (numberCases)
import OpenResourceCases (openResourceCases)
import PersistedCases (persistedCases)
import PersistenceCases (persistenceCases)
import ProtocolDataCases (protocolDataCases)
import RefreshCases (refreshCases)
import RegistryCases (registryCases)
import RegistryErrorsCases (registryErrorsCases)
import RegistryRuntimeCases (registryRuntimeCases)
import ResourceCases (resourceCases)
import Runtime (runtimeCases)
import SessionCases (sessionCases, sessionClockCases)
import ShapeCases (shapeCases)
import SignInStoreCases (signInStoreCases, storeWriter)
import StateUnitCases (stateUnitCases)
import SurfaceCases (surfaceCases)
import System.Directory (doesDirectoryExist, listDirectory)
import System.Environment (getArgs)
import System.FilePath ((</>))
import System.IO (BufferMode (LineBuffering), hSetBuffering, stdout, utf8)
import TableSamples (admitsNull, channelShape, flat, memberNames, requiredNames, sample, sampleNamed, schemaShapes, shapeMembers, variant)
import TestingCases (testingCases)
import TextCases (textCases)
import TokenStorageCases (tokenStorageCases)
import VocabularyCases (vocabularyCases)
import WorkerCases (workerCases)
import Xynolog.Channels qualified as Channels
import Xynolog.Internal.Codec (Kind (..), Signature (..), admittedBy, readMember)
import Xynolog.Internal.Generated.ChannelRoundTrip (channelMetadata, roundTripChannel)
import Xynolog.Internal.Generated.ErrorRoundTrip (roundTripError)
import Xynolog.Internal.Generated.FaultSaidRows (faultSaidRows)
import Xynolog.Internal.Generated.RoundTrip (enumerationCases, holdingUnnamed, roundTrip, unionMembers)
import Xynolog.Internal.Generated.ServiceTextRows (numberedServiceTextRows, serviceTextRows)
import Xynolog.Internal.Held (HeldAs (..))
import Xynolog.Internal.Required qualified as Required
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Refusals (said)
import Xynolog.Retry qualified as Retry
import Xynolog.ServiceTables (serviceTables)
import Xynolog.ServiceTexts (archivistLayoutEventFileName, archivistLayoutStreamsResourcePath, archivistMessagesRefusalsUnassignedJob, gatewayMessagesMessagesNotFound)
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Types qualified as Types
import Xynolog.WireJson (wireJson)

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

object :: Value -> KM.KeyMap Value
object (Object fields) = fields
object _ = KM.empty

at :: Key.Key -> Value -> Value
at key value = maybe Null id (KM.lookup key (object value))

expectRoundTrip :: Text -> Value -> IO ()
expectRoundTrip name value = case roundTrip name value of
  Left reason -> ioError (userError (T.unpack name ++ ": " ++ reason))
  Right encoded -> require (T.unpack name ++ " was not written back as read: " ++ show (wireJson value) ++ " -> " ++ show (wireJson encoded)) (encoded == value)

-- Every shape of the Required table has a sample it admits and its model
-- writes back as read: with each member
-- that may be null null, and absent where it is optional; with a member its
-- shape does not name, kept where its model holds such members and dropped
-- where it does not; filled out with what it may hold; and, of an enumeration,
-- each of its values but no other.
schemaCases :: IO ()
schemaCases = do
  forM_ (Map.toAscList schemaShapes) $ \(name, shape) -> do
    value <- either (ioError . userError . ((T.unpack name ++ ": ") ++)) pure (sample 0 shape)
    require
      ("the Required table refused its own sample of " ++ T.unpack name ++ ": " ++ show (Required.faultOf name value))
      (Required.faultOf name value == Nothing)
    expectRoundTrip name value
    let own = flat shape
        required = requiredNames own
    forM_ (shapeMembers own) $ \(key, field) ->
      if not (admitsNull field)
        then pure ()
        else do
          expectRoundTrip name (Object (KM.insert (Key.fromText key) Null (object value)))
          if key `elem` required
            then pure ()
            else expectRoundTrip name (Object (KM.delete (Key.fromText key) (object value)))
    case value of
      Object fields | at "kinds" own == Array (V.fromList [String "object"]) && all (\word -> at word own == Null) ["closed", "oneOf"] -> do
        extra <- case at "values" own of
          Null -> pure (Number 18446744073709551617)
          values -> either (ioError . userError) pure (sample 0 values)
        case [Key.fromText probe | probe <- memberNames own, not (KM.member (Key.fromText probe) fields)] of
          probe : _
            | name `elem` holdingUnnamed -> expectRoundTrip name given
            | otherwise -> require (T.unpack name ++ " kept a member its schema does not name: " ++ show given) (either (const False) (== value) (roundTrip name given))
            where
              given = Object (KM.insert probe extra fields)
          [] -> pure ()
      _ -> pure ()
    forM_ [1 .. 3] $ \k -> case variant k 0 shape of
      Right fuller -> expectRoundTrip name fuller
      Left reason -> ioError (userError (T.unpack name ++ " variant " ++ show k ++ ": " ++ reason))
    case at "enum" own of
      Array values -> do
        mapM_ (expectRoundTrip name) values
        let unknown candidate = if String candidate `V.elem` values then unknown (candidate <> "_") else candidate
        require (T.unpack name ++ " accepted an unknown enum member") (isLeft (roundTrip name (String (unknown "__haskell_unknown"))))
      _ -> pure ()

-- Every value of every enumeration the models declare is written as
-- Protocol states it, read back as itself, and, of words, has its word.
enumerationValueCases :: IO ()
enumerationValueCases = forM_ enumerationCases $ \(name, wire, written, readBack, word) -> do
  let label = T.unpack name ++ " " ++ show wire
  require (label ++ " is written as " ++ show written) (written == wire)
  require (label ++ " is read back as " ++ show readBack) (readBack == Right wire)
  require (label ++ " has the word " ++ show word) (maybe True ((== wire) . String) word)

-- Every union the models declare reads a value each of its members'
-- signatures admits as that member, and a value none admits as none.
unionMemberCases :: IO ()
unionMemberCases = do
  require "the models declare no union" (not (null unionMembers))
  forM_ unionMembers $ \(name, members) -> do
    let indexed = [(map fst signed, pure index) | (index, (_, signed)) <- zip [0 :: Int ..] members]
    forM_ (zip [0 ..] members) $ \(index, (memberName, signed)) -> forM_ signed $ \(signature, value) -> do
      let label = T.unpack name ++ "'s member " ++ T.unpack memberName
      require (label ++ " does not admit " ++ show value) (admittedBy signature value)
      require (label ++ " reads " ++ show value ++ " as another member") (parseEither (readMember name indexed) value == Right index)
  let unstated kind = Signature kind [] Nothing [] Nothing Nothing
  require "a value no member admits was read" (isLeft (parseEither (readMember "Union" [([unstated ObjectKind], pure ())]) Null))
  require "a text its shape refuses was admitted" (not (admittedBy (unstated TextKind) {signatureShape = Just "PersistedEventId"} (String "e-x")))
  require "a whole number was not admitted as an integer" (admittedBy (unstated IntegerKind) (Number 2.0))
  require "a fraction was admitted as an integer" (not (admittedBy (unstated IntegerKind) (Number 2.5)))
  forM_ [(BooleanKind, Bool True), (NullKind, Null), (AnyKind, String "x"), (NumberKind, Number 0.5), (ListKind, Array V.empty)] $ \(kind, value) ->
    require (show kind ++ " did not admit " ++ show value) (admittedBy (unstated kind) value)
  require "a boolean was admitted as text" (not (admittedBy (unstated TextKind) (Bool True)))

-- What refers to a resource says by its kind which it is, an annotation or a
-- conversation, and an answer whose reference says none is refused.
referenceCases :: IO ()
referenceCases = do
  annotation <- either (ioError . userError) pure (sampleNamed "AnnotationReference")
  conversation <- either (ioError . userError) pure (sampleNamed "ConversationReference")
  let readPage references =
        Types.getReferencedByResponseReferencedBy
          <$> parseEither parseJSON (Object (KM.fromList [("referencedBy", Array (V.fromList references)), ("total", Number 2), ("offset", Number 0), ("limit", Number 50)]))
      kindless reference = case reference of
        Object members -> Object (KM.delete "kind" members)
        _ -> error "a reference is not an object"
  case readPage [annotation, conversation] of
    Right [Types.IncomingReferenceAnnotationReference _, Types.IncomingReferenceConversationReference _] -> pure ()
    other -> ioError (userError ("references were not read as their kinds say: " ++ show other))
  forM_ [annotation, conversation] $ \reference ->
    require ("a reference of no kind was read: " ++ show (kindless reference)) (isLeft (readPage [kindless reference]))

identifierCases :: FilePath -> IO ()
identifierCases protocol = do
  kinds <- ProtocolData.identifiersKinds protocol
  forM_ (Types.identifiersKindsKinds kinds) $ \kind -> do
    let name = Types.identifiersKindsKindsItemSchema kind
        identifier = String . Types.identifiersKindsKindsItemAcceptsItemId
    forM_ (Types.identifiersKindsKindsItemAccepts kind) $ \entry -> expectRoundTrip name (identifier entry)
    forM_ (Types.identifiersKindsKindsItemRefuses kind) $ \entry ->
      require (T.unpack name ++ " accepted " ++ show (identifier entry)) (isLeft (roundTrip name (identifier entry)))

-- A text of the services' tables, filled by its function: each placeholder is
-- the argument in its place, and a number is written in the digits its table
-- states.
serviceTextCases :: IO ()
serviceTextCases = do
  require
    "a refusal was not its text with each placeholder filled"
    ( archivistMessagesRefusalsUnassignedJob "mark:commit" "job-1" "res-1"
        == "mark:commit refused: cites job job-1, but the log of res-1 holds no assignment of it, and the job did not make it"
    )
  require "a text with no placeholder was not its text" (gatewayMessagesMessagesNotFound == "Not found")
  require "a path was not filled" (archivistLayoutStreamsResourcePath "2b/bb" "res-1" == ".xynolog/events/2b/bb/res-1")
  require "an event file's number was not written in its digits" (archivistLayoutEventFileName 7 == "events-000007.jsonl")
  require "an event file's number past its digits was cut" (archivistLayoutEventFileName 1234567 == "events-1234567.jsonl")
  forM_ serviceTextRows $ \(function, table, place, filled) ->
    require (T.unpack function <> " given its placeholders' names is not its table's text") (Just filled == textAt table place)
  forM_ numberedServiceTextRows $ \(function, table, place, number, filled) ->
    require
      (T.unpack function <> " given its placeholders' names is not its table's text")
      (Just filled == fmap (T.replace "{number}" number) (textAt table place))

-- What is said of a fault is each row of Protocol's table.
faultSaidCases :: IO ()
faultSaidCases = forM_ faultSaidRows $ \(fault, stated) ->
  require (show fault <> " is not said in the words of Protocol's table") (said fault == stated)

-- The text at a place in a table, as Xynolog.ServiceTables holds it.
textAt :: Text -> [Text] -> Maybe Text
textAt table place = lookup table serviceTables >>= down place
  where
    down [] (String text) = Just text
    down (step : rest) (Object members) = KM.lookup (Key.fromText step) members >>= down rest
    down (step : rest) (Array rows) = case reads (T.unpack step) of
      [(index, "")] -> rows V.!? index >>= down rest
      _ -> Nothing
    down _ _ = Nothing

sourcesUnder :: FilePath -> IO [FilePath]
sourcesUnder directory = do
  names <- listDirectory directory
  fmap concat $
    mapM
      ( \name -> do
          let path = directory </> name
          nested <- doesDirectoryExist path
          if nested then sourcesUnder path else pure [path | ".hs" `isSuffixOf` name]
      )
      names

-- Only a caller builds a default timing record; the library holds the
-- records its caller passed. "Xynolog.Timing.Settings" publishes them to
-- callers, and the testing kit is one.
defaultTimingCensus :: FilePath -> IO ()
defaultTimingCensus root = do
  let sdk = root </> "haskell/sdk"
      callers = [sdk </> "src/Xynolog/Timing/Settings.hs", sdk </> "src/Xynolog/Testing.hs"]
      testingKit = sdk </> "src/Xynolog/Testing/"
  library <- (++) <$> sourcesUnder (sdk </> "src") <*> sourcesUnder (sdk </> "internal")
  let held = [path | path <- library, path `notElem` callers, not (testingKit `isPrefixOf` path)]
  require "the library census read no source" (not (null held))
  forM_ held $ \path -> do
    source <- Bytes.readFile path
    forM_ ["protocolClientTiming", "protocolTransportTiming"] $ \maker ->
      require (path ++ " builds the default record " ++ maker ++ ", which only a caller builds") (not (Char8.pack maker `Bytes.isInfixOf` source))
  putStrLn "PASS the library builds no default timing record"

-- The members of [read] that [written] leaves out, each by the names of the
-- members it is within and its own, joined by dots, from [path].
leftOut :: Text -> Value -> Value -> [Text]
leftOut path (Object before) (Object after) =
  concat [let here = inside (Key.toText key) in maybe [here] (leftOut here value) (KM.lookup key after) | (key, value) <- KM.toList before]
  where
    inside key = if T.null path then key else path <> "." <> key
leftOut path (Array before) (Array after)
  | V.length before == V.length after = concat (zipWith3 (\index item kept -> leftOut (path <> "[" <> T.pack (show index) <> "]") item kept) [0 :: Int ..] (toList before) (toList after))
leftOut _ _ _ = []

-- Every payload the corpora state is read as its channel reads what it
-- receives: what a gateway stamps that the channel's payload does not declare
-- left out, held to the table, and decoded; and what it decodes is written
-- back as it was read. A Backend step's turnedAway says otherwise of its
-- payload: refused, or read without the members it names, which hold no value
-- the payload's shape recognizes. A payload that holds a `$number`, a number by
-- the text it is written as, is passed over: that text is a read or a written
-- text of json/number-cases.json, which NumberCases holds.
corpusCases :: FilePath -> IO ()
corpusCases protocol = do
  registry <- ProtocolData.busRegistry protocol
  let channels = Map.fromList (map corpusChannel (ProtocolData.busRegistryTableChannels registry))
  held <- newIORef (0 :: Int)
  marked <- newIORef (0 :: Int)
  heldMarked <- newIORef (0 :: Int)
  let resolve names value = case value of
        Object fields | KM.member "$number" fields -> Nothing
        Object fields -> case KM.lookup "$var" fields of
          Just (String key) -> KM.lookup (Key.fromText key) names
          _ -> case KM.lookup "$join" fields of
            Just (Array parts) -> String . T.concat <$> traverse (\part -> case resolve names part of Just (String text) -> Just text; _ -> Nothing) (toList parts)
            _ -> Object <$> traverse (resolve names) fields
        Array values -> Array <$> traverse (resolve names) values
        String "_" -> Nothing
        _ -> Just value
      refused marker = marker == Just (Types.ConformanceStepBackendTurnedAwayRefused Types.ConformanceStepBackendTurnedAwayRefusedRefused)
      readWithout marker = case marker of
        Just (Types.ConformanceStepBackendTurnedAwayObject members) -> Types.conformanceStepBackendTurnedAwayObjectReadWithout members
        _ -> []
      walk file names marker value = case value of
        Object fields | KM.member "backend" fields -> do
          step <- either (\problem -> ioError (userError (file ++ ": a Backend step is not ConformanceStep's: " ++ problem))) pure (parseEither parseJSON value)
          let stated = Types.conformanceStepBackendTurnedAway step
          case stated of
            Just _ -> modifyIORef' marked (+ 1)
            Nothing -> pure ()
          -- A frame a carry step writes is one the gateway never sends, or
          -- sends only when it exports: its payload need not be its channel's.
          if Types.conformanceStepBackendBackend step == Types.ConformanceStepBackendBackendCarry
            then pure names
            else foldWalk file names stated (map snd (KM.toList fields))
        Object fields -> do
          let bindings = KM.mapMaybe (resolve names) (object (at "let" value))
              current = bindings <> names
          case (KM.lookup "channel" fields, KM.lookup "payload" fields) of
            (Just (String channel), Just raw) -> case (Map.lookup channel channels, resolve current raw) of
              (Just (Just (name, envelope)), Just resolved) -> do
                let stated = file ++ " " ++ T.unpack channel
                    inResponse whole = if envelope then at "response" whole else whole
                    payload = inResponse (Required.channelValue channel resolved)
                unless (payload == Null) $ do
                  mapM_ (const (modifyIORef' heldMarked (+ 1))) marker
                  case Required.readAs (Required.heldShape (Component name)) payload of
                    Left fault -> require (stated ++ ": " ++ show payload ++ " was refused as a " ++ T.unpack name ++ ": " ++ show fault) (refused marker)
                    Right asRead -> do
                      require (stated ++ ": " ++ show payload ++ " is marked refused, and was read as a " ++ T.unpack name) (not (refused marker))
                      require
                        (stated ++ ": " ++ show payload ++ " was read as " ++ show asRead)
                        (filter (not . T.isPrefixOf "_" . snd . T.breakOnEnd ".") (leftOut (if envelope then "response" else "") (inResponse resolved) asRead) == readWithout marker)
                      expectRoundTrip name asRead
                      modifyIORef' held (+ 1)
              _ -> pure ()
            _ -> pure ()
          foldWalk file current Nothing (map snd (KM.toList fields))
        Array values -> foldWalk file names Nothing (toList values)
        _ -> pure names
      foldWalk _ names _ [] = pure names
      foldWalk file names marker (value : rest) = walk file names marker value >>= \next -> foldWalk file next marker rest
  suites <- (++) <$> ProtocolData.sdkSuite protocol <*> ProtocolData.workerSuite protocol
  forM_ suites $ \corpusCase -> walk (T.unpack (ProtocolData.corpusCaseName corpusCase)) corpusBound Nothing (ProtocolData.corpusCaseJson corpusCase)
  count <- readIORef held
  markers <- readIORef marked
  heldMarkers <- readIORef heldMarked
  require ("the corpora mark " ++ show markers ++ " payloads turned away, and the walk read " ++ show heldMarkers ++ " of them") (markers > 0 && heldMarkers == markers)
  require ("the corpora gave " ++ show count ++ " payloads: the walk is reading the wrong thing") (count >= 150)
  putStrLn ("PASS corpus payloads: " ++ show count ++ " read and written back; " ++ show markers ++ " turned away as their steps mark")

-- | Corpus values that hold numbers, read into their models, are written back
-- as stated.
numbersWrittenBack :: FilePath -> IO ()
numbersWrittenBack protocol = do
  sdk <- ProtocolData.sdkSuite protocol
  worker <- ProtocolData.workerSuite protocol
  let stated suite caseName name = do
        value <- maybe (ioError (userError ("the corpus has no case " ++ T.unpack caseName))) (pure . ProtocolData.corpusCaseJson) (find ((== caseName) . ProtocolData.corpusCaseName) suite)
        case [bound | Object step <- steps value, Just bound <- [KM.lookup name (object (at "let" (Object step)))]] of
          bound : _ -> pure bound
          [] -> ioError (userError (T.unpack caseName ++ " lets no " ++ T.unpack (Key.toText name)))
      steps value = case at "steps" value of
        Array items -> toList items
        _ -> []
  anchored <- stated sdk "content-read" "anchored"
  expectRoundTrip "ExtractedText" anchored
  job <- stated worker "claim-on-start" "job"
  -- The job's params less JobParams' resourceId, which the verb's params do not hold.
  expectRoundTrip "HighlightingJobParams" (Object (KM.delete "resourceId" (object (at "params" job))))
  putStrLn "PASS corpus numbers written back as stated"

-- | The names a case uses that its driver binds, not its steps: the resources
-- and annotations it writes, and who signs in.
corpusBound :: KM.KeyMap Value
corpusBound =
  KM.fromList [(Key.fromText key, String key) | key <- ["r1", "r2", "r3", "a1", "a2"]]
    <> KM.fromList [(Key.fromText key, String ("did:web:example.org:users:" <> key)) | key <- ["client", "participant"]]

-- | Each channel of the bus registry, by its name, with what its corpus
-- payloads are read as: of one whose payload a component schema names, that
-- component and whether the payload is the response of an envelope.
corpusChannel :: ProtocolData.BusRegistryChannelsItem -> (Text, Maybe (Text, Bool))
corpusChannel item = case item of
  ProtocolData.BusRegistryChannelsItemSchema channel -> (ProtocolData.busRegistrySchemaChannel channel, Just (ProtocolData.busRegistrySchemaSchema channel, False))
  ProtocolData.BusRegistryChannelsItemEnvelope channel -> (ProtocolData.busRegistryEnvelopeChannel channel, Just (ProtocolData.busRegistryEnvelopeSchema channel, True))
  ProtocolData.BusRegistryChannelsItemStoredEvent channel -> (ProtocolData.busRegistryStoredEventChannel channel, Just (ProtocolData.busRegistryStoredEventPayload channel, False))
  ProtocolData.BusRegistryChannelsItemEmpty channel -> (ProtocolData.busRegistryEmptyChannel channel, Nothing)
  ProtocolData.BusRegistryChannelsItemVoid channel -> (ProtocolData.busRegistryVoidChannel channel, Nothing)

-- | Each channel's decoder keeps the stamps its payload declares and drops
-- one it does not, holds to the channel's common shape, and refuses a payload
-- that is no object.
channelCases :: IO ()
channelCases = do
  require "the SDK declares no channels" (not (null Channels.channelNames))
  forM_ Channels.channelNames $ \name -> do
    payload <- either (ioError . userError) pure (sample 0 (channelShape name))
    stamped <- case payload of
      Object fields -> pure (Object (KM.insert "__testStamp" (String "gateway-owned") fields))
      _ -> ioError (userError "channel payload is not an object")
    require
      ("channel decoder lost a declared stamp or retained an unknown one on " ++ T.unpack name)
      (either (const False) (== payload) (roundTripChannel name stamped))
    require "common channel shape disagrees with the typed codec" (Required.faultChannel name stamped == Nothing)
    require "channel accepted a non-object payload" (isLeft (roundTripChannel name Null))
  putStrLn ("PASS typed payload decoding and stamp handling for all " ++ show (length Channels.channelNames) ++ " registry channels")

-- | A record of what a caller may set holds the table's rows it is the home of, each at the table's value; each of
-- them can be overridden, and no other of the table's rows can.
timingRecordCases :: (FromJSON timing, ToJSON timing) => timing -> Map.Map Text Value -> Map.Map Text Value -> IO ()
timingRecordCases timing held table = do
  let stated values = Object (KM.fromList [(Key.fromText key, value) | (key, value) <- Map.toList values])
      overridden key value = toJSON <$> Settings.withOverrides timing (stated (Map.singleton key value))
  require "a timing record differs from the protocol's rows" (not (Map.null held) && toJSON timing == stated held)
  forM_ (Map.toList held) $ \(key, value) -> do
    let changed = case value of
          Number number -> Number (number + 1)
          Object fields -> Object (KM.mapWithKey (\member number -> case number of Number n | member == "attempts" -> Number (n + 1); other -> other) fields)
          other -> other
    require "a protocol timing cannot be overridden" (overridden key changed == Right (stated (Map.insert key changed held)))
  forM_ (Map.toList (Map.difference table held)) $ \(key, value) ->
    require "a timing record took a row it does not hold" (isLeft (overridden key value))

-- | Each error vocabulary refuses a code it does not hold; each timing record
-- holds the table's rows it is the home of, each overridable, and refuses a
-- malformed override; and the discovery reason refuses one it does not hold.
factCases :: FilePath -> IO ()
factCases protocol = do
  errors <- toJSON <$> ProtocolData.errorsCodes protocol
  let families = map Key.toText (KM.keys (KM.delete "$comment" (object errors)))
  require "no error families" (not (null families))
  forM_ families $ \family ->
    require "unknown error code was accepted" (isLeft (roundTripError family (String "__unknown_test_code")))
  timings <- ProtocolData.clientTiming protocol
  let rows = ProtocolData.clientTimingTableTiming timings
      valued row = (ProtocolData.clientTimingTimingItemName row, toJSON (ProtocolData.clientTimingTimingItemValue row))
      table = Map.fromList (map valued rows)
      settable owner = Map.fromList [valued row | row <- rows, ProtocolData.clientTimingTimingItemRecord row == Just owner]
  timingRecordCases Settings.protocolClientTiming (settable ProtocolData.ClientTimingRecordClient) table
  timingRecordCases Settings.protocolTransportTiming (settable ProtocolData.ClientTimingRecordTransport) table
  forM_
    [ Object (KM.singleton "unknown" (Number 1)),
      Object (KM.singleton "reconnectMs" (Number (-1))),
      Object (KM.singleton "emitRetry" (Object KM.empty)),
      Object (KM.singleton "reconnectMs" (Number 0.5))
    ]
    $ \invalid ->
      require "malformed timing override was accepted" (isLeft (Settings.withOverrides Settings.protocolTransportTiming invalid))
  require
    "unknown discovery reason was accepted"
    (isLeft (roundTrip "DiscoveryAbsentReason" (String "__unknown_test_reason")))
  putStrLn "PASS every error vocabulary and the discovery reason refuse what they do not hold, and each timing record holds its rows"

-- | A row of the retry table, as its rule's decision is asked it.
data Decision = Decision
  { decisionRule :: Text,
    decisionWhy :: Text,
    decisionStatus :: Maybe Integer,
    decisionMethod :: Maybe Text,
    decisionKeyed :: Bool,
    decisionCode :: Maybe Text,
    decisionRetries :: Bool
  }

decision :: ProtocolData.RetryCasesRulesItem -> Decision
decision row = case row of
  ProtocolData.RetryCasesRulesItemBoot asked ->
    Decision (ProtocolData.retryCasesBootRule asked) (ProtocolData.retryCasesBootWhy asked) (Just (ProtocolData.retryCasesBootStatus asked)) Nothing False Nothing (ProtocolData.retryCasesBootRetries asked)
  ProtocolData.RetryCasesRulesItemJob asked ->
    Decision (ProtocolData.retryCasesJobRule asked) (ProtocolData.retryCasesJobWhy asked) (Just (ProtocolData.retryCasesJobStatus asked)) Nothing False Nothing (ProtocolData.retryCasesJobRetries asked)
  ProtocolData.RetryCasesRulesItemTransport asked ->
    Decision
      (ProtocolData.retryCasesTransportRule asked)
      (ProtocolData.retryCasesTransportWhy asked)
      (ProtocolData.retryCasesTransportStatus asked)
      (ProtocolData.retryCasesTransportMethod asked)
      (ProtocolData.retryCasesTransportKeyed asked == Just True)
      Nothing
      (ProtocolData.retryCasesTransportRetries asked)
  ProtocolData.RetryCasesRulesItemRefresh asked ->
    Decision (ProtocolData.retryCasesRefreshRule asked) (ProtocolData.retryCasesRefreshWhy asked) (ProtocolData.retryCasesRefreshStatus asked) Nothing False Nothing (ProtocolData.retryCasesRefreshRetries asked)
  ProtocolData.RetryCasesRulesItemFollow asked ->
    Decision (ProtocolData.retryCasesFollowRule asked) (ProtocolData.retryCasesFollowWhy asked) Nothing Nothing False (Just (ProtocolData.retryCasesFollowCode asked)) (ProtocolData.retryCasesFollowRetries asked)

retryCases :: FilePath -> IO ()
retryCases protocol = do
  table <- ProtocolData.retryCases protocol
  let rules = [minBound .. maxBound] :: [Retry.RetryRule]
      decisions = map decision (ProtocolData.retryCasesTableRules table)
  require
    "retry rule vocabulary differs from its authority"
    (Set.fromList (map decisionRule decisions) == Set.fromList (map Retry.ruleName rules))
  forM_ decisions $ \asked -> do
    rule <- case filter ((== decisionRule asked) . Retry.ruleName) rules of
      [one] -> pure one
      _ -> ioError (userError "unknown retry rule")
    code <- traverse (either (ioError . userError) pure . parseEither parseJSON . String) (decisionCode asked)
    require
      ("retry decision differs from spec: " ++ show (decisionWhy asked))
      (Retry.retryable rule (fromInteger <$> decisionStatus asked) (decisionMethod asked) (decisionKeyed asked) code == decisionRetries asked)
  forM_ (ProtocolData.retryCasesTableRetryAfter table) $ \row ->
    require "Retry-After differs from spec" (Retry.retryAfterMs (ProtocolData.retryCasesRetryAfterItemHeader row) == ProtocolData.retryCasesRetryAfterItemMs row)
  putStrLn "PASS all retry rules and Retry-After cases"

-- | Holds the JSON text to the shape written as the table writes one.
faultsAs :: Bytes.ByteString -> Bytes.ByteString -> Maybe Types.Fault -> IO ()
faultsAs written text expected = do
  shape <- either (ioError . userError . (("no required shape " ++ show written ++ ": ") ++)) pure (eitherDecodeStrict' written)
  value <- either (ioError . userError) pure (eitherDecodeStrict' text)
  let actual = Required.walk shape value ""
  require (show text ++ " as " ++ show written ++ " has the fault " ++ show actual ++ ", not " ++ show expected) (actual == expected)

-- | A pattern's group is one of its alternatives, repeated as often as it
-- says, and a text is of the pattern when some reading of it takes all of it.
-- An object carries no set of notAll whole, a member that holds null being
-- carried; carries minMembers to maxMembers members; and names each of its members
-- as names says. A reader refuses a part it does not know.
requiredWalkerCases :: IO ()
requiredWalkerCases = do
  let malformed way = Just (Types.Fault way Types.FrameRefusalReasonMalformed)
      lacks way = Just (Types.Fault way Types.FrameRefusalReasonLacks)
      letter = "{\"of\":[[97,122]],\"min\":1,\"max\":1}"
      anything = "{\"of\":[[0,1114111]],\"min\":0}"
      methodThen end = "{\"kinds\":[\"string\"],\"pattern\":[{\"either\":[[{\"of\":[[71,71]],\"min\":1,\"max\":1},{\"of\":[[69,69]],\"min\":1,\"max\":1},{\"of\":[[84,84]],\"min\":1,\"max\":1}],[{\"of\":[[80,80]],\"min\":1,\"max\":1},{\"of\":[[79,79]],\"min\":1,\"max\":1},{\"of\":[[83,83]],\"min\":1,\"max\":1},{\"of\":[[84,84]],\"min\":1,\"max\":1}]],\"min\":1,\"max\":1},{\"of\":[[32,32]],\"min\":1,\"max\":1},{\"of\":[[47,47]],\"min\":1,\"max\":1}" <> end <> "]}"
      method = methodThen ("," <> anything)
      anchoredMethod = methodThen ""
  faultsAs method "\"GET /\"" Nothing
  faultsAs method "\"POST /kb/x\"" Nothing
  faultsAs method "\"PUT /\"" (malformed "")
  faultsAs method "\"GET\"" (malformed "")
  faultsAs anchoredMethod "\"GET /\"" Nothing
  faultsAs anchoredMethod "\"GET /kb/x\"" (malformed "")

  let kebab = "{\"kinds\":[\"string\"],\"pattern\":[{\"of\":[[97,122]],\"min\":1},{\"either\":[[{\"of\":[[45,45]],\"min\":1,\"max\":1},{\"of\":[[97,122]],\"min\":1}]],\"min\":0}]}"
  faultsAs kebab "\"a\"" Nothing
  faultsAs kebab "\"one-two-three\"" Nothing
  faultsAs kebab "\"one--two\"" (malformed "")
  faultsAs kebab "\"one-\"" (malformed "")

  let twoOrThreeLetters = "{\"kinds\":[\"string\"],\"pattern\":[{\"either\":[[" <> letter <> "]],\"min\":2,\"max\":3}]}"
  faultsAs twoOrThreeLetters "\"ab\"" Nothing
  faultsAs twoOrThreeLetters "\"abc\"" Nothing
  faultsAs twoOrThreeLetters "\"a\"" (malformed "")
  faultsAs twoOrThreeLetters "\"abcd\"" (malformed "")

  let lettersThenLetter = "{\"kinds\":[\"string\"],\"pattern\":[{\"either\":[[" <> letter <> "]],\"min\":0}," <> letter <> "]}"
  faultsAs lettersThenLetter "\"abc\"" Nothing
  faultsAs lettersThenLetter "\"\"" (malformed "")

  let emptyRepeated = "{\"kinds\":[\"string\"],\"pattern\":[{\"either\":[[{\"of\":[[97,97]],\"min\":0}]],\"min\":0},{\"of\":[[98,98]],\"min\":1,\"max\":1}]}"
  faultsAs emptyRepeated "\"aab\"" Nothing
  faultsAs emptyRepeated "\"aac\"" (malformed "")

  require "a term that is both a step and a group was read" (isLeft (eitherDecodeStrict' "{\"pattern\":[{\"of\":[[97,97]],\"either\":[],\"min\":1}]}" :: Either String Required.Shape))
  require "a term with a part no reader knows was read" (isLeft (eitherDecodeStrict' "{\"pattern\":[{\"of\":[[97,97]],\"min\":1,\"times\":2}]}" :: Either String Required.Shape))
  require "a shape with a part no reader knows was read" (isLeft (eitherDecodeStrict' "{\"kinds\":[\"object\"],\"notAny\":[[\"a\"]]}" :: Either String Required.Shape))

  let portOrExternal = "{\"kinds\":[\"object\"],\"notAll\":[[\"port\",\"external\"]]}"
  faultsAs portOrExternal "{\"port\":1}" Nothing
  faultsAs portOrExternal "{\"external\":\"x\"}" Nothing
  faultsAs portOrExternal "{\"port\":1,\"external\":\"x\"}" (malformed "")
  faultsAs portOrExternal "{\"port\":1,\"external\":null}" (malformed "")

  let oneOrMore = "{\"kinds\":[\"object\"],\"minMembers\":1}"
  faultsAs oneOrMore "{\"a\":1}" Nothing
  faultsAs oneOrMore "{}" (malformed "")

  let oneOrNone = "{\"kinds\":[\"object\"],\"maxMembers\":1}"
  faultsAs oneOrNone "{}" Nothing
  faultsAs oneOrNone "{\"a\":1}" Nothing
  faultsAs oneOrNone "{\"a\":1,\"b\":null}" (malformed "")

  let lower = "{\"kinds\":[\"object\"],\"names\":{\"kinds\":[\"string\"],\"pattern\":[{\"of\":[[97,122]],\"min\":1}]}}"
  faultsAs lower "{\"ab\":1,\"cd\":2}" Nothing
  faultsAs lower "{\"ab\":1,\"Cd\":2,\"X\":3}" (malformed "Cd")
  faultsAs ("{\"kinds\":[\"object\"],\"members\":[[\"providers\"," <> lower <> "]]}") "{\"providers\":{\"Cd\":2}}" (malformed "providers.Cd")

  let ordered = "{\"kinds\":[\"object\"],\"required\":[\"a\"],\"names\":{\"kinds\":[\"string\"],\"pattern\":[{\"of\":[[97,122]],\"min\":1}]},\"notAll\":[[\"a\",\"b\"]]}"
  faultsAs ordered "{\"B\":1}" (lacks "a")
  faultsAs ordered "{\"a\":1,\"B\":1}" (malformed "B")
  faultsAs ordered "{\"a\":1,\"b\":1}" (malformed "")
  let boundedFirst = "{\"kinds\":[\"object\"],\"minMembers\":2,\"required\":[\"a\"]}"
  faultsAs boundedFirst "{}" (malformed "")
  faultsAs boundedFirst "{\"b\":1,\"c\":1}" (lacks "a")
  putStrLn "PASS common required-shape reader holds patterns, notAll, minMembers, maxMembers and names in order"

main :: IO ()
main = do
  setFileSystemEncoding utf8
  hSetBuffering stdout LineBuffering
  args <- getArgs
  case args of
    ["--store-writer", filename, key] -> storeWriter filename (T.pack key)
    [root] -> runCases root
    _ -> ioError (userError "expected repository root or a native store peer")

runCases :: FilePath -> IO ()
runCases root = do
  let protocol = root </> "protocol"
  protocolDataCases protocol
  defaultTimingCensus root
  busLogCases protocol
  identityCases protocol
  annotationCases protocol
  deriveViewsCases protocol
  stateUnitCases protocol
  flowCases protocol
  actorCases protocol
  jobsCases
  runtimeCases
  lifetimeCases
  cacheCases
  saveClock <- cacheClockCases protocol
  httpClock <- httpClockCases protocol
  schemaCases
  enumerationValueCases
  unionMemberCases
  referenceCases
  requiredWalkerCases
  putStrLn "PASS Required-table samples, null presence, open members, exact numbers and enums"
  resourceCases protocol
  frameCases protocol
  shapeCases protocol
  textCases protocol
  tokenStorageCases protocol
  signInStoreCases root protocol
  clientAssertionCases root protocol
  identifierCases protocol
  putStrLn "PASS shared identifier acceptance/refusal cases"
  serviceTextCases
  faultSaidCases
  putStrLn "PASS each text of the services' tables filled by its function"
  channelCases
  factCases protocol
  retryCases protocol
  metadata <-
    either (ioError . userError) pure (sampleNamed "JobMetadata")
      >>= either (ioError . userError) pure . parseEither parseJSON
  workerCases protocol metadata
  gatewayCases protocol
  kb <-
    either (ioError . userError) pure (sampleNamed "DiscoveredKB")
      >>= either (ioError . userError) pure . parseEither parseJSON
  document <-
    either (ioError . userError) pure (sampleNamed "DiscoveryDocument")
      >>= either (ioError . userError) pure . parseEither parseJSON
  discoveryCases kb document
  httpDiscoveryCases document
  discoveryClock <- discoveryClockCases protocol kb
  command <-
    either (ioError . userError) pure (sampleNamed "FrameAddEntityTypeCommand")
      >>= either (ioError . userError) pure . parseEither parseJSON
  event <- either (ioError . userError) pure (sampleNamed "EnrichedResourceEvent")
  browse <-
    either (ioError . userError) pure (sampleNamed "BrowseResourceRequest")
      >>= either (ioError . userError) pure . parseEither parseJSON
  busErrors <- Types.errorsCodesBusRequest <$> ProtocolData.errorsCodes protocol
  fallback <- either (ioError . userError) pure (parseEither parseJSON (String (Types.errorsCodesBusRequestUnrecognizedFailure busErrors)))
  failureRows <- forM [(wire, row) | row <- Types.errorsCodesBusRequestCodes busErrors, Just wire <- [Types.errorsCodesBusRequestCodesItemWire row]] $ \(wire, row) -> do
    wireText <- either (ioError . userError) pure (parseEither parseJSON (toJSON wire))
    code <- either (ioError . userError) pure (parseEither parseJSON (String (Types.errorsCodesBusRequestCodesItemCode row)))
    pure (Just wireText, code, Just wireText)
  busCases protocol command browse event (failureRows ++ [(Nothing, fallback, Nothing), (Just "__unknown_test_code", fallback, Nothing)])
  answerCases protocol
  schemaFixtures <- traverse (either (ioError . userError) pure . sample 0) schemaShapes
  -- A payload a channel names by no component schema, an envelope or the
  -- empty payload, is sampled from the channel's own shape.
  channelFixtures <- forM Channels.channelNames $ \name -> do
    (_, named, _) <- either (ioError . userError) pure (channelMetadata name)
    (named,) <$> either (ioError . userError) pure (sample 0 (channelShape name))
  let fixtures = Map.union schemaFixtures (Map.fromList channelFixtures)
  registryRuntimeCases fixtures
  testingCases fixtures
  registryCases protocol fixtures
  openResourceCases protocol fixtures
  registryErrorsCases protocol fixtures
  persistenceCases fixtures
  cacheDocumentCases protocol
  persistedCases protocol fixtures
  issuerCases fixtures
  serviceTokenCases root
  deviceClock <- deviceClockCases protocol
  agentClock <- agentClockCases protocol fixtures
  accountTokenClock <- accountTokenClockCases protocol fixtures
  sessionCases protocol fixtures
  sessionClock <- sessionClockCases protocol fixtures
  delegationCases fixtures
  followerClock <- followerClockCases protocol fixtures
  surfaceCases root protocol fixtures
  vocabularyCases
  clientClock <- clientClockCases protocol fixtures
  jobPollClock <- jobPollClockCases protocol fixtures
  refreshCases protocol fixtures
  heldCases protocol corpusBound [(stated, code) | (Just stated, code, _) <- failureRows] fixtures
  heldClock <- heldClockCases protocol fixtures
  clockCensus protocol (concat [saveClock, httpClock, discoveryClock, deviceClock, agentClock, accountTokenClock, sessionClock, followerClock, clientClock, jobPollClock, heldClock])
  httpCases root protocol fixtures
  corpusCases protocol
  numbersWrittenBack protocol
  numberCases protocol
  binaryCases protocol
