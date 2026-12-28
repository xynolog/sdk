{-# LANGUAGE OverloadedStrings #-}

-- | The session registry-errors table: a registry reads the errors of each session it activates,
-- from the first thing the session said, under a factory that reads none of them, and reads them to their end as it
-- closes. The factory's sessions are HTTP sessions over the stage whose clients keep, so each says its own errors as
-- a session does: for a write the storage it keeps in refuses, or a sign-in that cannot be read or cannot record the
-- person the gateway names. Its transport's failures are said on its transport as the transport says its own, and its
-- renewal records the token it is handed, so a case holds that the registry renewed nothing. A registry's close also
-- waits for a switch under way to finish closing the session it retired. A registry nobody reads keeps the latest
-- errorsKeptForFirstReaderCount it said for its first reader, and drops them as it closes.
module RegistryErrorsCases (registryErrorsCases) where

import Control.Concurrent.Async (Async, poll, wait, withAsync)
import Control.Concurrent.STM
import Control.Exception (SomeException, bracket, onException, throwIO, try)
import Control.Monad (forM_, unless, void, when)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON)
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust)
import Data.Text (Text)
import Data.Text qualified as Text
import GatewayStage (newStage, registered, signInOf, stageHttp)
import SessionCases (jwt)
import Streaming.Prelude qualified as Stream
import System.Timeout (timeout)
import Xynolog.Browse qualified as Browse
import Xynolog.Cache qualified as Cache
import Xynolog.Client qualified as Client
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (SessionError (..), TransportError (..))
import Xynolog.Gateway qualified as Gateway
import Xynolog.Http qualified as Http
import Xynolog.Internal.Browse qualified as BrowseState
import Xynolog.Internal.Kept (personKey)
import Xynolog.Internal.Transport (reportFailure)
import Xynolog.Issuer qualified as Issuer
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Registry qualified as Browser
import Xynolog.Registry.Factory qualified as Factory
import Xynolog.Session qualified as Session
import Xynolog.SessionStorage qualified as Storage
import Xynolog.SignIn qualified as SignIn
import Xynolog.State.SessionSignals qualified as Signals
import Xynolog.StateValue qualified as State
import Xynolog.Timing (errorsKeptForFirstReaderCount)
import Xynolog.Timing qualified as Timing
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Types

failure :: Text -> String -> IO result
failure why message = ioError (userError ("registry-errors case " ++ show why ++ ": " ++ message))

fixture :: (FromJSON result) => Map.Map Text Value -> Text -> IO result
fixture fixtures name = case Map.lookup name fixtures of
  Just value | Success parsed <- fromJSON value -> pure parsed
  _ -> ioError (userError ("no " ++ Text.unpack name ++ " fixture for the registry-errors cases"))

agreeOn :: (Eq value, Show value) => Text -> String -> value -> value -> IO ()
agreeOn why what found tabled = unless (found == tabled) (failure why (what ++ ": " ++ show found ++ "; the table's is " ++ show tabled))

-- | Waits for probe, the controlled clock moved on by a reconnect's debounce at a time.
eventually :: Time.ControlledTime -> Text -> String -> IO Bool -> IO ()
eventually time why what probe = do
  seen <- Time.within time (Timing.reconnectDebounceMs * 1000000) probe
  unless seen (failure why ("never saw " ++ what))

-- | One thing a session says: one of its own errors, or a failure of its transport with its message.
data Saying = Own Code.SessionCode | Failing Code.TransportCode Text deriving (Eq)

saying :: Text -> ProtocolData.SessionRegistryErrorsCasesSaidItem -> IO Saying
saying why (ProtocolData.SessionRegistryErrorsCasesSaidItemOwn said) =
  let code = ProtocolData.sessionRegistryErrorsCasesOwnOwn said
   in maybe (failure why ("says " ++ show code ++ ", no code of the session group")) (pure . Own) (Code.parseSessionCode code)
saying why (ProtocolData.SessionRegistryErrorsCasesSaidItemTransport said) =
  let code = ProtocolData.sessionRegistryErrorsCasesTransportTransport said
   in maybe
        (failure why ("says " ++ show code ++ ", no code of the transport group"))
        (\parsed -> pure (Failing parsed (ProtocolData.sessionRegistryErrorsCasesTransportMessage said)))
        (Code.parseTransportCode code)

-- | The runner's hold on the sessions the factory builds.
data Doubles = Doubles
  { -- | The storage the session's client keeps in refuses each write.
    refusing :: TVar Bool,
    -- | The writes it refused.
    refused :: TVar Int,
    -- | That storage answers no write until this is cleared.
    withholding :: TVar Bool,
    -- | The writes it made wait.
    withheld :: TVar Int,
    -- | The session's sign-in cannot be read.
    unreadable :: TVar Bool,
    -- | The reads of it that failed.
    unread :: TVar Int,
    -- | The session's sign-in cannot record the person the gateway names.
    unrecordable :: TVar Bool,
    -- | What each renewal of the session was handed.
    handed :: TVar [Maybe Text],
    -- | The registry's errors are being read; the factory builds nothing before.
    listening :: TMVar (),
    -- | The session's startup may ask who its token is.
    asking :: TMVar ()
  }

newDoubles :: Bool -> IO Doubles
newDoubles refusingAll =
  atomically $
    Doubles
      <$> newTVar refusingAll
      <*> newTVar 0
      <*> newTVar False
      <*> newTVar 0
      <*> newTVar False
      <*> newTVar 0
      <*> newTVar False
      <*> newTVar []
      <*> newEmptyTMVar
      <*> newEmptyTMVar

-- | Fails for reason while flag holds, noting the failure first.
failWhile :: TVar Bool -> STM () -> String -> IO ()
failWhile flag noted reason = do
  failing <- atomically $ do
    on <- readTVar flag
    when on noted
    pure on
  when failing (ioError (userError reason))

-- | Waits while flag holds, noting the wait first.
waitWhile :: TVar Bool -> STM () -> IO ()
waitWhile flag noted = do
  waits <- atomically $ do
    on <- readTVar flag
    when on noted
    pure on
  when waits (atomically (readTVar flag >>= check . not))

-- | The knowledge base's HTTP session over the stage, for person, reading none of its errors. Its client keeps in a
-- storage the doubles hold and refuse writes to; its sign-in, in memory, names person and fails as the doubles say;
-- its renewal records what it is handed. What the case has it say as the factory builds it, it says then.
factoryOf :: Text -> Doubles -> Http.HttpOptions -> UserResponse -> [Saying] -> IO Factory.SessionFactory
factoryOf why doubles http person opening = do
  underlying <- Storage.newMemoryStorage
  let answer =
        waitWhile (withholding doubles) (modifyTVar' (withheld doubles) (+ 1))
          >> failWhile (refusing doubles) (modifyTVar' (refused doubles) (+ 1)) "the storage refuses every write"
      keeping =
        Storage.SessionStorage
          (Storage.get underlying)
          (\key value -> answer >> Storage.set underlying key value)
          (\key -> answer >> Storage.delete underlying key)
          (\key change -> answer >> Storage.update underlying key change)
          (Storage.subscribe underlying)
      named = personKey (userIdValue (userResponseDid person))
      open inputs = do
        atomically (readTMVar (listening doubles))
        let kb = Factory.sessionFactoryOptionsKb inputs
        endpoint <- case knowledgeBaseEndpoint kb of
          KbEndpointHttpEndpoint value -> pure value
          KbEndpointLocalEndpoint _ -> failure why "registers a knowledge base the stage does not serve"
        base <- either (failure why . Text.unpack) pure (Gateway.gatewayUrl endpoint)
        memory <- SignIn.newMemorySignIn
        SignIn.keep memory (signInOf Issuer.browserClientId (jwt 3600 1) "r1" (Just named))
        let kept =
              memory
                { SignIn.held =
                    failWhile (unreadable doubles) (modifyTVar' (unread doubles) (+ 1)) "the sign-in cannot be read"
                      >> SignIn.held memory,
                  SignIn.recordPersonKey = \access key ->
                    failWhile (unrecordable doubles) (pure ()) "the sign-in cannot record a person"
                      >> SignIn.recordPersonKey memory access key
                }
            renew given = atomically (modifyTVar' (handed doubles) (<> [given])) >> pure (Just (jwt 7200 2))
            validate _ _ = atomically (readTMVar (asking doubles)) >> pure (Just person)
            settings =
              Session.SessionOptions
                (knowledgeBaseId kb)
                (KbTarget {kbTargetEndpoint = (knowledgeBaseEndpoint kb), kbTargetId = (knowledgeBaseId kb), kbTargetLabel = (knowledgeBaseLabel kb)})
                kept
                Nothing
                (Just renew)
                (Just validate)
                (atomically . Signals.notifySessionEnded (Factory.sessionFactoryOptionsSignals inputs))
                (pure 1800000000)
        opened <- Session.fromHttp http {Http.httpBaseUrl = base} Settings.protocolClientTiming (Just keeping) settings
        (mapM_ (sayOpening (Session.openedSession opened)) opening >> atomically (void (tryPutTMVar (asking doubles) ())))
          `onException` Session.closeOpenedSession opened
        pure opened
      -- The runner waits in a transaction while the factory builds, so this settling is of everything else.
      sayOpening session said = case said of
        Own Code.SessionKeepFailed -> do
          atomically (writeTVar (unrecordable doubles) True >> void (tryPutTMVar (asking doubles) ()))
          Session.ready session
          atomically (writeTVar (unrecordable doubles) False)
        Own code -> failure why ("says " ++ show (Code.sessionCode code) ++ " as its factory builds it, before its client holds anything")
        Failing code message ->
          reportFailure (Client.transport (Session.client session)) (TransportError code message Nothing Nothing)
            >> Time.settle
  pure (Factory.SessionFactory open (const (pure ())))

-- | The session's client asks the gateway for the resource of that name, the clock moved on by step nanoseconds at a
-- time until it is answered: with a step of nothing, no save the client comes to owe falls due.
holding :: Text -> Time.ControlledTime -> Integer -> Session.Session -> Text -> IO ()
holding why time step session name = do
  identity <- either (failure why) pure (mkResourceId name)
  withAsync (Cache.fresh (Browse.resource (Client.browse (Session.client session)) identity)) $ \fetch -> do
    fetched <- Time.within time step (isJust <$> poll fetch)
    unless fetched (failure why ("never saw " ++ Text.unpack name ++ " fetched"))
    void (wait fetch)

-- | Every code said on the registry's errors, in order, until they end.
reading :: Doubles -> TVar [Text] -> Browser.XynologBrowser -> IO ()
reading doubles said browser = Browser.errors browser $ \failures -> do
  atomically (putTMVar (listening doubles) ())
  Stream.mapM_ (\problem -> atomically (modifyTVar' said (<> [Code.sessionCode (sessionErrorCode problem)]))) failures

-- | A registry over the stage whose one knowledge base is active, its sessions the factory's, its errors read from
-- before it activates anything: the registry's active session, its signals, and the codes said on its errors.
overTheStage ::
  Text ->
  Doubles ->
  UserResponse ->
  [Saying] ->
  (Time.ControlledTime -> Browser.XynologBrowser -> Async () -> TVar [Text] -> Session.Session -> Signals.SessionSignals -> IO ()) ->
  IO ()
overTheStage why doubles person opening body = do
  stage <- newStage
  time <- Time.newTime
  http <- stageHttp stage time
  factory <- factoryOf why doubles http person opening
  store <- Storage.newMemoryStorage
  Browser.saveKnowledgeBases store [registered "kb-a"]
  Storage.set store Browser.activeKey "kb-a"
  said <- newTVarIO []
  bracket (Browser.newXynologBrowser (Browser.XynologBrowserConfig store factory http Settings.protocolClientTiming (pure 1800000000))) Browser.dispose $ \browser ->
    withAsync (reading doubles said browser) $ \reader -> do
      atomically (readTMVar (listening doubles))
      session <- atomically (State.current (Browser.activeSession browser) >>= maybe retry pure)
      signals <- atomically (State.current (Browser.activeSignals browser)) >>= maybe (failure why "has an active session with no signals") pure
      body time browser reader said session signals

runCase :: Map.Map Text Value -> ProtocolData.SessionRegistryErrorsCasesCasesItem -> IO ()
runCase fixtures row = do
  let why = ProtocolData.sessionRegistryErrorsCasesCasesItemWhy row
      expected = ProtocolData.sessionRegistryErrorsCasesCasesItemRegistryErrors row
      denied = ProtocolData.sessionRegistryErrorsCasesCasesItemPermissionDenied row
  said <- mapM (saying why) (ProtocolData.sessionRegistryErrorsCasesCasesItemSaid row)
  let (opening, active) = case ProtocolData.sessionRegistryErrorsCasesCasesItemWhile row of
        ProtocolData.SessionRegistryErrorsCasesWhileOpening -> (said, [])
        ProtocolData.SessionRegistryErrorsCasesWhileActive -> ([], said)
  forM_ opening $ \first -> case first of
    Own code
      | code /= Code.SessionKeepFailed ->
          failure why ("says " ++ show (Code.sessionCode code) ++ " as its factory builds it, before its client holds anything")
    _ -> pure ()
  final <- case reverse said of
    last' : _ -> pure last'
    [] -> failure why "says nothing"
  case final of
    Failing code _
      | code /= Code.TransportForbidden ->
          failure why ("ends with " ++ show (Code.transportCode code) ++ ", which has no effect a runner can wait for")
    _ -> pure ()
  person <- fixture fixtures "UserResponse"
  doubles <- newDoubles False
  names <- newTVarIO (0 :: Int)
  overTheStage why doubles person opening $ \time _ _ registrySaid session signals -> do
    let fetchNext = do
          next <- atomically (modifyTVar' names (+ 1) >> readTVar names)
          holding why time (Timing.reconnectDebounceMs * 1000000) session ("res-" <> Text.pack (show next))
        -- A fetch fails as flag says until failures grows, and the registry then says code before the next thing is
        -- said, so the next is met after it.
        failingWhile flag failures what code = do
          let registrySays = length . filter (== Code.sessionCode code) <$> readTVarIO registrySaid
          (failedBefore, saidBefore) <- (,) <$> atomically (writeTVar flag True >> readTVar failures) <*> registrySays
          fetchNext
          eventually time why what ((> failedBefore) <$> readTVarIO failures)
          atomically (writeTVar flag False)
          eventually time why ("the registry say " ++ show (Code.sessionCode code)) ((> saidBefore) <$> registrySays)
        sayActive saidNow = case saidNow of
          Own Code.SessionSaveRefused ->
            failingWhile (refusing doubles) (refused doubles) "the storage refuse a write" Code.SessionSaveRefused
          Own Code.SessionKeepFailed ->
            failingWhile (unreadable doubles) (unread doubles) "the sign-in fail to be read" Code.SessionKeepFailed
          Own code -> failure why ("says " ++ show (Code.sessionCode code) ++ ", which the runner has no way to have a session say")
          Failing code message -> do
            reportFailure (Client.transport (Session.client session)) (TransportError code message Nothing Nothing)
            Time.settle
        deniedNow = fmap permissionDeniedDetail <$> atomically (State.current (Signals.permissionDenied signals))
    mapM_ sayActive active
    case final of
      Own code -> do
        let times = length (filter (== Own code) said)
        eventually
          time
          why
          ("the registry say " ++ show (Code.sessionCode code))
          ((>= times) . length . filter (== Code.sessionCode code) <$> readTVarIO registrySaid)
      Failing _ _ -> eventually time why "a refusal for lack of permission said through the signals" (isJust <$> deniedNow)
    readTVarIO registrySaid >>= \found -> agreeOn why "said on the registry's errors" found expected
    readTVarIO (handed doubles) >>= \tokens -> agreeOn why "renewals the registry handed the session" tokens []
    deniedNow >>= \found -> agreeOn why "said through the signals as a refusal for lack of permission" found (Just <$> denied)

runClosing :: Map.Map Text Value -> ProtocolData.SessionRegistryErrorsCasesClosingItem -> IO ()
runClosing fixtures row = do
  let why = ProtocolData.sessionRegistryErrorsCasesClosingItemWhy row
      owed = ProtocolData.sessionRegistryErrorsCasesClosingItemOwed row
      expected = ProtocolData.sessionRegistryErrorsCasesClosingItemRegistryErrors row
  person <- fixture fixtures "UserResponse"
  doubles <- newDoubles True
  overTheStage why doubles person [] $ \time browser reader registrySaid session _ -> do
    when owed (holding why time 0 session "res-1")
    owes <- atomically (BrowseState.persistencePending (Client.browse (Session.client session)))
    agreeOn why "the client owes a save" owes owed
    before <- length <$> readTVarIO registrySaid
    Browser.dispose browser
    wait reader
    readTVarIO registrySaid >>= \found -> agreeOn why "said on the registry's errors as it closed" (drop before found) expected

-- | A registry that closes while a switch away from its knowledge base is still closing the session it retired waits
-- for that close. The save the retired session's client owes is held by the storage until the registry's close has
-- gone as far as it goes without it, then refused, and the refusal is said on the registry's errors before they end.
runRetiredClosing :: Map.Map Text Value -> IO ()
runRetiredClosing fixtures = do
  let why = "a registry's close waits for a switch under way to finish closing the session it retired"
  person <- fixture fixtures "UserResponse"
  doubles <- newDoubles True
  overTheStage why doubles person [] $ \time browser reader registrySaid session _ -> do
    holding why time 0 session "res-1"
    owes <- atomically (BrowseState.persistencePending (Client.browse (Session.client session)))
    unless owes (failure why "has a client that owes no save")
    before <- length <$> readTVarIO registrySaid
    atomically (writeTVar (withholding doubles) True)
    withAsync (Browser.setActiveKb browser Nothing) $ \_ -> do
      atomically (readTVar (withheld doubles) >>= check . (> 0))
      withAsync (Browser.dispose browser) $ \disposal -> do
        Time.settle
        atomically (writeTVar (withholding doubles) False)
        wait disposal
    wait reader
    found <- drop before <$> readTVarIO registrySaid
    unless
      (found == [Code.sessionCode Code.SessionSaveRefused])
      (failure why ("said " ++ show found ++ " on the registry's errors as it closed, not the retired session's refused save"))

-- | A registry over one knowledge base whose factory refuses each session it is asked for, saying why on the
-- registry's errors, which nobody reads: it refuses count, then body is handed the registry.
refusedBuilds :: Text -> Int -> (Browser.XynologBrowser -> IO ()) -> IO ()
refusedBuilds why count body = do
  stage <- newStage
  time <- Time.newTime
  http <- stageHttp stage time
  builds <- newTVarIO (0 :: Int)
  let refuse _ = do
        build <- atomically (modifyTVar' builds (+ 1) >> readTVar builds)
        throwIO (SessionError Code.SessionConstructFailed ("build " <> Text.pack (show build) <> " refused") "kb-a")
  store <- Storage.newMemoryStorage
  Browser.saveKnowledgeBases store [registered "kb-a"]
  bracket
    (Browser.newXynologBrowser (Browser.XynologBrowserConfig store (Factory.SessionFactory refuse (const (pure ()))) http Settings.protocolClientTiming (pure 1800000000)))
    Browser.dispose
    $ \browser -> do
      -- The registry activates its knowledge base as it opens, and again each time it is selected with no session live.
      atomically $ do
        built <- readTVar builds
        activating <- State.current (Browser.sessionActivating browser)
        check (built >= 1 && not activating)
      forM_ [2 .. count] (\_ -> Browser.setActiveKb browser (Just "kb-a"))
      built <- readTVarIO builds
      unless (built == count) (failure why ("was asked for " ++ show built ++ " sessions, not " ++ show count))
      body browser

-- | A registry nobody reads says more than it keeps for a first reader: the first reader is given the latest
-- errorsKeptForFirstReaderCount, in the order said, and no more. What one keeps as it closes is dropped: a reader who
-- comes after hears nothing.
runKeptForFirstReader :: IO ()
runKeptForFirstReader = do
  let why = "a registry's first reader is given the latest it said before it came, in order, and no more"
      beyond = 3 :: Int
      count = fromInteger errorsKeptForFirstReaderCount + beyond
  refusedBuilds why count $ \browser -> do
    heard <- Browser.errors browser (\given -> Browser.dispose browser >> Stream.toList_ given)
    agreeOn
      why
      "heard by the first reader"
      (map sessionErrorMessage heard)
      ["build " <> Text.pack (show build) <> " refused" | build <- [beyond + 1 .. count]]
  let dropped = "a registry drops what it kept for a first reader as it closes"
  refusedBuilds dropped 1 $ \browser -> do
    Browser.dispose browser
    afterClose <- Browser.errors browser Stream.toList_
    agreeOn dropped "heard by a reader who came after the close" (map sessionErrorMessage afterClose) []

-- | A registry that closes while the session of its knowledge base is still being opened ends that opening, and has
-- not failed: its close says nothing of the work it cut short.
runClosedWhileOpening :: IO ()
runClosedWhileOpening = do
  stage <- newStage
  time <- Time.newTime
  http <- stageHttp stage time
  opening <- newEmptyTMVarIO
  let neverOpened _ = atomically (putTMVar opening ()) >> atomically retry
  store <- Storage.newMemoryStorage
  Browser.saveKnowledgeBases store [registered "kb-a"]
  closed <-
    try $
      bracket
        (Browser.newXynologBrowser (Browser.XynologBrowserConfig store (Factory.SessionFactory neverOpened (const (pure ()))) http Settings.protocolClientTiming (pure 1800000000)))
        Browser.dispose
        (const (atomically (takeTMVar opening)))
  case closed of
    Left problem -> failure "a registry closes while it opens a session" ("its close failed: " ++ show (problem :: SomeException))
    Right () -> pure ()

registryErrorsCases :: FilePath -> Map.Map Text Value -> IO ()
registryErrorsCases protocol fixtures = do
  table <- ProtocolData.sessionRegistryErrorsCases protocol
  let cases = ProtocolData.sessionRegistryErrorsCasesTableCases table
      closing = ProtocolData.sessionRegistryErrorsCasesTableClosing table
  outcome <-
    timeout
      60000000
      (mapM_ (runCase fixtures) cases >> mapM_ (runClosing fixtures) closing >> runRetiredClosing fixtures >> runClosedWhileOpening >> runKeptForFirstReader)
  maybe (ioError (userError "the registry-errors cases did not finish in a minute")) pure outcome
  putStrLn
    ( "PASS "
        ++ show (length cases)
        ++ " shared registry-errors cases and "
        ++ show (length closing)
        ++ " of a registry's close, a close that waits for a switch to finish closing the session it retired, one while a session is being opened, and what a"
        ++ " registry keeps for its first reader"
    )
