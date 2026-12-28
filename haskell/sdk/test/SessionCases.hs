{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module SessionCases (jwt, sessionCases, sessionClockCases) where

-- Runs the clock table's cases through the shared clock runner.
import ClockCases (Scenario (..), clockCasesFor)
import Control.Concurrent.Async (async, poll, replicateConcurrently, wait, withAsync)
import Control.Concurrent.STM
import Control.Exception (IOException, bracket, finally, throwIO, try)
import Control.Monad (forM_, unless, void, when)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), encode, fromJSON, object, toJSON, (.=))
import Data.ByteString.Base64.URL qualified as Base64
import Data.ByteString.Lazy qualified as Lazy
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust)
import Data.Scientific (Scientific)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Data.UUID.Types qualified as UUID
import IssuerCases (jsonReply, route, streamingPeer)
import Streaming.Prelude qualified as Stream
import Xynolog.Bus qualified as Bus
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors
import Xynolog.Http qualified as Http
import Xynolog.Http.Routes (HttpRoute (GetCurrentUser), routePath)
import Xynolog.ProtocolData (ClientClockCasesSubject (..))
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Registry.Stored qualified as Stored
import Xynolog.Retry qualified as Retry
import Xynolog.Session qualified as Session
import Xynolog.SessionStorage qualified as Storage
import Xynolog.SignIn qualified as SignIn
import Xynolog.StateValue qualified as State
import Xynolog.Timing (errorsKeptForFirstReaderCount, requestRetryPauseMs)
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

readValue :: (FromJSON value) => Value -> IO value
readValue value = case fromJSON value of Error message -> ioError (userError message); Success parsed -> pure parsed

jwt :: Scientific -> Integer -> Text
jwt lifetime serial =
  "e30."
    <> decodeUtf8
      ( Base64.encodeUnpadded
          ( Lazy.toStrict
              (encode (object ["iat" .= (1800000000 :: Scientific), "exp" .= (1800000000 + lifetime), "n" .= serial]))
          )
      )
    <> "."

kb :: IO KbTarget
kb =
  readValue
    ( object
        [ "id" .= String "session-cases",
          "label" .= String "Sessions",
          "endpoint" .= object ["kind" .= String "http", "host" .= String "localhost", "port" .= (4000 :: Integer), "protocol" .= String "http"]
        ]
    )

timeOptions :: Time.ControlledTime -> Retry.RetryOptions
timeOptions time = Retry.RetryOptions (Time.now time) (Time.waitUntil time) (pure 0)

-- | A client, and the input of its transport, through which a case has the
-- transport meet a failure.
withClient :: Time.ControlledTime -> (Client.Client -> Transport.TransportInput -> IO result) -> IO result
withClient time action = do
  let unused = ioError (userError "the session used a client operation its case never called")
      contents =
        Content.ContentTransport
          (\_ _ -> unused)
          (\_ _ _ -> unused)
          (\_ _ _ -> unused)
          (\_ _ _ _ -> unused)
          (\_ _ -> unused)
          (\_ _ -> unused)
          (\_ _ _ -> unused)
          (\_ -> unused)
          (\_ -> unused)
          (\_ -> unused)
          (\_ -> unused)
          (\_ _ -> unused)
          (pure ())
      options = Bus.BusOptions (Time.now time) (Time.waitUntil time) (pure "session-case")
  (transport, input) <- Transport.newTransport (Transport.TransportOptions "http://localhost:4000" Set.empty (const unused) (pure ()))
  bracket (Client.newClient transport contents Nothing options Settings.protocolClientTiming Settings.protocolTransportTiming Nothing) Client.dispose (\owned -> action owned input)

stored :: Text -> StoredSession
stored access = StoredSession {storedSessionAccess = AccessToken access, storedSessionClientId = "session-cases", storedSessionPersonKey = Nothing, storedSessionRefresh = "refresh-credential", storedSessionRevocationEndpoint = Nothing, storedSessionTokenEndpoint = "https://issuer.test/token"}

-- | Each thing the session says, as its code: a session error's own, a
-- transport failure's prefixed, so a row that expects none fails on either.
codeOf :: Either SessionError TransportError -> Text
codeOf (Left failure) = Code.sessionCode (sessionErrorCode failure)
codeOf (Right failure) = "transport:" <> Code.transportCode (transportErrorCode failure)

collect :: Session.Session -> TVar [Text] -> IO ()
collect session into = Session.errors session (Stream.mapM_ (\value -> atomically (modifyTVar' into (<> [codeOf value]))))

-- | What a startup or refusal row expects of the session at a moment: how many times it asked who its token is, how
-- many renewals it asked for, and how it ends.
data Moment = Moment Integer Integer ProtocolData.SessionCasesEnds

-- | A startup or refusal row, as the runner reads it. A refusal row's session starts with an unexpired token, and the
-- row says which token is then refused and whether a credential is given back.
data SessionRow = SessionRow
  { rowWhy :: Text,
    rowStored :: ProtocolData.SessionCasesStored,
    rowRefused :: Maybe (ProtocolData.SessionCasesRefused, Bool),
    rowGateway :: [ProtocolData.SessionCasesGatewayItem],
    rowIssuer :: [ProtocolData.SessionCasesIssuerItem],
    rowExpected :: Moment,
    rowTold :: Maybe ProtocolData.SessionCasesSessionEndReason,
    rowError :: Maybe Text,
    rowKept :: Bool,
    rowThen :: Maybe Moment
  }

startupRow :: ProtocolData.SessionCasesStartupItem -> SessionRow
startupRow row =
  SessionRow
    { rowWhy = ProtocolData.sessionCasesStartupItemWhy row,
      rowStored = ProtocolData.sessionCasesStartupItemStored row,
      rowRefused = Nothing,
      rowGateway = ProtocolData.sessionCasesStartupItemGateway row,
      rowIssuer = ProtocolData.sessionCasesStartupItemIssuer row,
      rowExpected =
        Moment
          (ProtocolData.sessionCasesStartupItemAsks row)
          (ProtocolData.sessionCasesStartupItemRenewals row)
          (ProtocolData.sessionCasesStartupItemEnds row),
      rowTold = ProtocolData.sessionCasesStartupItemTold row,
      rowError = ProtocolData.sessionCasesStartupItemError row,
      rowKept = ProtocolData.sessionCasesStartupItemKept row,
      rowThen =
        ( \later ->
            Moment
              (ProtocolData.sessionCasesThenAsks later)
              (ProtocolData.sessionCasesThenRenewals later)
              (ProtocolData.sessionCasesThenEnds later)
        )
          <$> ProtocolData.sessionCasesStartupItemThen row
    }

refusalRow :: ProtocolData.SessionCasesRefusalItem -> SessionRow
refusalRow row =
  SessionRow
    { rowWhy = ProtocolData.sessionCasesRefusalItemWhy row,
      rowStored = ProtocolData.SessionCasesStoredUnexpired,
      rowRefused = Just (ProtocolData.sessionCasesRefusalItemRefused row, ProtocolData.sessionCasesRefusalItemGiven row),
      rowGateway = ProtocolData.sessionCasesRefusalItemGateway row,
      rowIssuer = ProtocolData.sessionCasesRefusalItemIssuer row,
      rowExpected =
        Moment
          (ProtocolData.sessionCasesRefusalItemAsks row)
          (ProtocolData.sessionCasesRefusalItemRenewals row)
          (ProtocolData.sessionCasesRefusalItemEnds row),
      rowTold = ProtocolData.sessionCasesRefusalItemTold row,
      rowError = ProtocolData.sessionCasesRefusalItemError row,
      rowKept = ProtocolData.sessionCasesRefusalItemKept row,
      rowThen =
        ( \later ->
            Moment
              (ProtocolData.sessionCasesItemThenAsks later)
              (ProtocolData.sessionCasesItemThenRenewals later)
              (ProtocolData.sessionCasesItemThenEnds later)
        )
          <$> ProtocolData.sessionCasesRefusalItemThen row
    }

sessionCases :: FilePath -> Map.Map Text Value -> IO ()
sessionCases protocol fixtures = do
  table <- ProtocolData.sessionCases protocol
  target <- kb
  person <- maybe (ioError (userError "session cases lack UserResponse fixture")) readValue (Map.lookup "UserResponse" fixtures)
  let rows = map startupRow (ProtocolData.sessionCasesTableStartup table) ++ map refusalRow (ProtocolData.sessionCasesTableRefusal table)
  forM_ rows $ \row -> do
    let says label = label ++ ": " ++ show (rowWhy row)
    time <- Time.newTime
    withClient time $ \owned _ -> do
      storage <- Storage.newMemoryStorage
      let found = case rowStored row of
            ProtocolData.SessionCasesStoredNone -> Nothing
            ProtocolData.SessionCasesStoredUnexpired -> Just (jwt 3600 0)
            ProtocolData.SessionCasesStoredExpired -> Just (jwt (-300) 0)
      forM_ found (Stored.storeSession storage (kbTargetId target) . stored)
      asks <- newTVarIO (0 :: Integer)
      renewals <- newTVarIO (0 :: Integer)
      beginning <- newTVarIO (isJust (rowRefused row))
      told <- newTVarIO []
      failures <- newTVarIO []
      handedOther <- newTVarIO []
      answered <- newTVarIO Nothing
      let script answers count = case answers of
            [] -> ioError (userError "empty session answer script")
            _ -> pure (answers !! min (fromInteger count) (length answers - 1))
          validate _ = do
            before <- readTVarIO beginning
            count <- atomically $ do n <- readTVar asks; unless before (writeTVar asks (n + 1)); pure n
            said <- if before then pure ProtocolData.SessionCasesGatewayItemAccepts else script (rowGateway row) count
            case said of
              ProtocolData.SessionCasesGatewayItemAccepts -> do
                let current = person {userResponseName = Just (decodeUtf8 (Lazy.toStrict (encode count)))}
                atomically (writeTVar answered (Just current))
                pure (Just current)
              ProtocolData.SessionCasesGatewayItemRefuses -> throwIO (TransportError Code.TransportUnauthorized "refused" (Just 401) Nothing)
              -- The session's ask reaches this validate with no transport between, so the runner counts
              -- where the gateway receives each ask; unreachable is a 503, an answer.
              ProtocolData.SessionCasesGatewayItemUnreachable -> throwIO (TransportError Code.TransportUnavailable "HTTP 503 Service Unavailable" (Just 503) Nothing)
          renew handed = do
            unless (handed == found) (atomically (modifyTVar' handedOther (<> [handed])))
            count <- atomically $ do n <- readTVar renewals; writeTVar renewals (n + 1); pure n
            said <- script (rowIssuer row) count
            case said of
              ProtocolData.SessionCasesIssuerItemRenews -> pure (Just (jwt 3600 (count + 1)))
              ProtocolData.SessionCasesIssuerItemRefuses -> throwIO (SignInError Code.SignInExchange "refused" (Just 400))
              ProtocolData.SessionCasesIssuerItemUnreachable -> throwIO (SignInError Code.SignInExchange "no answer" Nothing)
          options =
            Session.SessionOptions
              "case"
              target
              (Stored.keptIn storage (kbTargetId target))
              Nothing
              (Just renew)
              (Just (\_ -> validate))
              (\reason -> atomically (modifyTVar' told (<> [reason])))
              (pure 1800000000)
          checkState (Moment expectedAsks expectedRenewals _) = do
            require (says "a renewal was handed another token than the row stored")
              . null
              =<< readTVarIO handedOther
            actualAsks <- readTVarIO asks
            actualRenewals <- readTVarIO renewals
            require
              (says ("session asks/renewals differ: actual " ++ show (actualAsks, actualRenewals)))
              ((actualAsks, actualRenewals) == (expectedAsks, expectedRenewals))
          checkEnd session (Moment _ _ ends) = do
            held <- atomically (State.current (Session.token session))
            signedIn <- atomically (State.current (Session.user session))
            let ended = case held of
                  Nothing -> ProtocolData.SessionCasesEndsSignedOut
                  Just _ -> if signedIn == Nothing then ProtocolData.SessionCasesEndsUnconfirmed else ProtocolData.SessionCasesEndsSignedIn
            require (says "session end differs") (ended == ends)
            when (ends == ProtocolData.SessionCasesEndsSignedIn) $
              require "session did not keep the gateway's latest person" . (== signedIn) =<< readTVarIO answered
      bracket (Session.newSession owned options (timeOptions time) Settings.protocolTransportTiming) Session.dispose $ \session ->
        withAsync (collect session failures) $ \_ -> do
          Session.ready session
          forM_ (rowRefused row) $ \(refused, expectedGiven) -> do
            atomically (writeTVar beginning False)
            held <- atomically (State.current (Session.token session))
            let previous = case refused of
                  ProtocolData.SessionCasesRefusedHeld -> held
                  ProtocolData.SessionCasesRefusedReplaced -> Just (jwt 3600 (-1))
            given <- Session.refresh session previous
            require "refusal returned the wrong credential presence" (isJust given == expectedGiven)
          Time.settle
          checkState (rowExpected row)
          checkEnd session (rowExpected row)
          expectedTold <- traverse (readValue . toJSON) (rowTold row)
          require "session end notification differs" . (== maybe [] (: []) expectedTold) =<< readTVarIO told
          require "session error differs" . (== maybe [] (: []) (rowError row)) =<< readTVarIO failures
          kept <- Stored.storedSession storage (kbTargetId target)
          require "session forgot a usable credential or kept a refused one" (isJust kept == rowKept row)
          case rowThen row of
            Just later -> do
              Time.advance time ((Settings.reconnectMs Settings.protocolTransportTiming) * 1200000)
              checkState later
              checkEnd session later
            Nothing -> do
              let Moment _ _ ends = rowExpected row
              when (ends == ProtocolData.SessionCasesEndsSignedOut) $ do
                Time.advance time (2 * 60 * 60 * 1000000000)
                checkState (rowExpected row)
  concurrentCases target person
  externalCases target person
  orderCases target
  keptForFirstReaderCases target person
  whoAmICases person
  putStrLn "PASS every shared session startup/refusal case, bounded renewal, reconnect recovery, disposal, the order errors are said in, what is kept for their first reader, and the who-am-I ask sent once more when it got no answer"

concurrentCases :: KbTarget -> UserResponse -> IO ()
concurrentCases target person = do
  time <- Time.newTime
  withClient time $ \owned _ -> do
    storage <- Storage.newMemoryStorage
    Stored.storeSession storage (kbTargetId target) (stored (jwt 3600 0))
    calls <- newTVarIO (0 :: Integer)
    gate <- newEmptyTMVarIO
    let renew = atomically (modifyTVar' calls (+ 1)) >> atomically (readTMVar gate) >> pure (Just (jwt 3600 1))
        options =
          Session.SessionOptions
            "concurrent"
            target
            (Stored.keptIn storage (kbTargetId target))
            Nothing
            (Just (const renew))
            (Just (\_ _ -> pure (Just person)))
            (const (pure ()))
            (pure 1800000000)
    bracket (Session.newSession owned options (timeOptions time) Settings.protocolTransportTiming) Session.dispose $ \session -> do
      Session.ready session
      pending <- async (replicateConcurrently 20 (Session.refresh session Nothing))
      Time.settle
      require "concurrent refusals rotated the grant more than once" . (== 1) =<< readTVarIO calls
      atomically (putTMVar gate ())
      answers <- wait pending
      require "concurrent refusals did not share the issued credential" (all (== Just (jwt 3600 1)) answers)
      Session.dispose session
      Time.advance time (2 * 60 * 60 * 1000000000)
      require "disposed session renewed" . (== 1) =<< readTVarIO calls
      require "session disposal disposed its client's transport" . (/= Transport.ConnectionStateClosed) =<< atomically (State.current (Client.state owned))

-- | A session's own errors and its transport's failures are said in the
-- order they were met: an own error, a transport failure, an own error and a
-- transport failure. The middle two are met back to back on the session's
-- worker, as its renewal meets the transport's failure and then fails, and
-- the session says so at once. Heard by a reader that reads only once all
-- four are said, and by one already listening.
orderCases :: KbTarget -> IO ()
orderCases target = do
  let unavailable = TransportError Code.TransportUnavailable "the gateway cannot be reached" Nothing Nothing
      refused = TransportError Code.TransportUnauthorized "refused" (Just 401) Nothing
      inOrder = [Code.sessionCode Code.SessionAuthFailed, codeOf (Right unavailable), Code.sessionCode Code.SessionRefreshExhausted, codeOf (Right refused)]
      -- The session's start says the first, an own error, before it is ready;
      -- the rest are said by `sayTheRest`, which `hear` is handed.
      saidInTurn hear = do
        time <- Time.newTime
        withClient time $ \owned input -> do
          storage <- Storage.newMemoryStorage
          Stored.storeSession storage (kbTargetId target) (stored (jwt 3600 0))
          let unanswered _ = Transport.reportError input unavailable >> ioError (userError "the issuer did not answer")
              unconfirmed _ _ = throwIO (TransportError Code.TransportUnavailable "the gateway did not answer" Nothing Nothing)
              options =
                Session.SessionOptions
                  "order"
                  target
                  (Stored.keptIn storage (kbTargetId target))
                  Nothing
                  (Just unanswered)
                  (Just unconfirmed)
                  (const (pure ()))
                  (pure 1800000000)
          bracket (Session.newSession owned options (timeOptions time) Settings.protocolTransportTiming) Session.dispose $ \session -> do
            Session.ready session
            let sayTheRest = Session.refresh session Nothing >> Transport.reportError input refused
            hear session sayTheRest
  unread <- saidInTurn $ \session sayTheRest -> do
    sayTheRest
    Session.errors session (fmap (map codeOf) . Stream.toList_ . Stream.take 4)
  require ("what was said before anyone read is not in the order it was met: " ++ show unread) (unread == inOrder)
  heard <- saidInTurn $ \session sayTheRest -> do
    into <- newTVarIO []
    withAsync (collect session into) $ \_ -> do
      -- Listening once it has heard the first.
      atomically (readTVar into >>= \so -> when (null so) retry)
      sayTheRest
      atomically (readTVar into >>= \so -> if length so < length inOrder then retry else pure so)
  require ("what a reader listening heard is not in the order it was met: " ++ show heard) (heard == inOrder)

-- | A kept session's ask of who its token is is a read (the session cases table's `startup`): one whose
-- connection closed before any response is sent once more, after requestRetryPauseMs, and the two are one ask;
-- one the gateway answers, a 503 among them, is not sent again. Counted as the requests the gateway receives.
whoAmICases :: UserResponse -> IO ()
whoAmICases person =
  forM_ [(["unanswered", "accepts"], 2, Just person), (["unavailable"], 1, Nothing)] $ \(script, sent, named) -> do
    time <- Time.newTime
    replies <- newTVarIO (script :: [Text])
    asks <- newTVarIO (0 :: Int)
    pool <- streamingPeer $ \request write hangUp ->
      if route request == encodeUtf8 (routePath GetCurrentUser)
        then do
          reply <- atomically $ do
            modifyTVar' asks (+ 1)
            pending <- readTVar replies
            case pending of
              next : rest -> writeTVar replies (if null rest then [next] else rest) >> pure next
              [] -> pure "unavailable"
          atomically $ case reply of
            "unanswered" -> hangUp
            "accepts" -> write (jsonReply 200 (toJSON person))
            _ -> write (jsonReply 503 (object ["error" .= String "not ready"]))
        else atomically (write (jsonReply 503 (object ["error" .= String "not ready"])))
    kept <- SignIn.newMemorySignIn
    target <- kb
    SignIn.keep kept (stored (jwt 3600 0))
    let http = Http.HttpOptions "http://unused.test:1" pool (ioError (userError "the session did not replace the token reader")) (const (ioError (userError "the session did not replace the renewer"))) (timeOptions time) Settings.protocolTransportTiming (pure (UUID.fromWords 0 0 0 1)) Set.empty (pure Map.empty) (\_ _ -> pure ())
        options = Session.KeptSessionOptions "who-am-i" target kept Nothing (const (pure ())) (pure 1800000000)
    opening <- async (Session.fromKeptSession http Settings.protocolClientTiming Nothing options)
    Time.advance time (requestRetryPauseMs * 1000000)
    opened <- wait opening
    (`finally` Session.closeOpenedSession opened) $ do
      require ("the gateway was asked who the token is " ++ show sent ++ " times, not as " ++ show script ++ " says") . (== sent) =<< readTVarIO asks
      require "the session does not name whom the gateway last said" . (== named) =<< atomically (State.current (Session.user (Session.openedSession opened)))

-- | A session nobody has read says more than it keeps for a first reader:
-- the first reader is given the latest errorsKeptForFirstReaderCount, in the
-- order said, and no more. What one keeps when it ends is dropped.
keptForFirstReaderCases :: KbTarget -> UserResponse -> IO ()
keptForFirstReaderCases target person = do
  time <- Time.newTime
  withClient time $ \owned input -> do
    storage <- Storage.newMemoryStorage
    Stored.storeSession storage (kbTargetId target) (stored (jwt 3600 0))
    let options =
          Session.SessionOptions
            "kept-for-first-reader"
            target
            (Stored.keptIn storage (kbTargetId target))
            Nothing
            Nothing
            (Just (\_ _ -> pure (Just person)))
            (const (pure ()))
            (pure 1800000000)
        beyond = 3
        said =
          [ TransportError Code.TransportUnavailable (Text.pack ("request " <> show serial <> " unanswered")) Nothing Nothing
          | serial <- [1 .. fromInteger errorsKeptForFirstReaderCount + beyond]
          ]
    bracket (Session.newSession owned options (timeOptions time) Settings.protocolTransportTiming) Session.dispose $ \session -> do
      Session.ready session
      mapM_ (Transport.reportError input) said
      -- The first reader comes, and the session ends: what it is given is all it hears.
      heard <- Session.errors session (\given -> Session.dispose session >> Stream.toList_ given)
      require
        ("the first reader was not given the latest the session said, in order: " ++ show (map codeOf heard))
        (heard == map Right (drop beyond said))
    -- One is said with nobody reading, and the session ends: a reader who comes after hears nothing.
    bracket (Session.newSession owned options {Session.sessionId = "dropped-at-end"} (timeOptions time) Settings.protocolTransportTiming) Session.dispose $ \session -> do
      Session.ready session
      Transport.reportError input (TransportError Code.TransportUnavailable "said before the session ended" Nothing Nothing)
      Session.dispose session
      afterEnd <- Session.errors session Stream.toList_
      require ("a reader who came after the session ended was given what was kept: " ++ show (map codeOf afterEnd)) (null afterEnd)
  -- What the transport met before the session was made is kept for the session, its first reader: the session says
  -- it before what the transport meets next, and a reader of the transport after the session is given none of it.
  withClient time $ \owned input -> do
    storage <- Storage.newMemoryStorage
    Stored.storeSession storage (kbTargetId target) (stored (jwt 3600 0))
    let options =
          Session.SessionOptions
            "kept-before-the-session"
            target
            (Stored.keptIn storage (kbTargetId target))
            Nothing
            Nothing
            (Just (\_ _ -> pure (Just person)))
            (const (pure ()))
            (pure 1800000000)
        before = TransportError Code.TransportUnavailable "met before the session was made" Nothing Nothing
        after = TransportError Code.TransportUnavailable "met once the session was made" Nothing Nothing
    Transport.reportError input before
    bracket (Session.newSession owned options (timeOptions time) Settings.protocolTransportTiming) Session.dispose $ \session -> do
      Session.ready session
      transportHeard <- Transport.errors (Client.transport owned) $ \given ->
        Transport.reportError input after >> Stream.toList_ (Stream.take 1 given)
      require "a reader of the transport after the session was given what was kept for the session" (transportHeard == [after])
      heard <- Session.errors session (\given -> Session.dispose session >> Stream.toList_ given)
      require
        ("the session did not say what its transport met before it was made, and then what came after: " ++ show (map codeOf heard))
        (heard == [Right before, Right after])

externalCases :: KbTarget -> UserResponse -> IO ()
externalCases target person = do
  time <- Time.newTime
  withClient time $ \owned _ -> do
    memory <- Storage.newMemoryStorage
    listener <- newEmptyTMVarIO
    detached <- newTVarIO (0 :: Integer)
    let storage =
          memory
            { Storage.subscribe = \observe -> do
                atomically (putTMVar listener observe)
                pure (Just (atomically (modifyTVar' detached (+ 1))))
            }
    Stored.storeSession storage (kbTargetId target) (stored (jwt 3600 0))
    gate <- newEmptyTMVarIO
    started <- newEmptyTMVarIO
    let issue = atomically (putTMVar started ()) >> atomically (readTMVar gate) >> pure (Just (jwt 3600 1))
        options =
          Session.SessionOptions
            "external"
            target
            (Stored.keptIn storage (kbTargetId target))
            Nothing
            (Just (const issue))
            (Just (\_ _ -> pure (Just person)))
            (const (ioError (userError "external sign-out notified expiry")))
            (pure 1800000000)
    session <- Session.newSession owned options (timeOptions time) Settings.protocolTransportTiming
    Session.ready session
    pending <- async (Session.refresh session Nothing)
    atomically (readTMVar started)
    Stored.clearStoredSession storage (kbTargetId target)
    observe <- atomically (readTMVar listener)
    observe (Stored.sessionKey (kbTargetId target)) Nothing
    require "external sign-out did not quarantine the in-flight credential immediately" . (== Nothing)
      =<< atomically (State.current (Session.token session))
    atomically (putTMVar gate ())
    require "an old renewal resurrected a signed-out session" . (== Nothing) =<< wait pending
    said <- Session.errors session (\given -> Session.dispose session >> Session.dispose session >> Stream.toList_ given)
    require "session detached its storage listener more than once" . (== 1) =<< readTVarIO detached
    require "a replaced renewal said a failure" (null said)
    -- The issuer holds its answer to the kept sign-in's refresh while a
    -- refusal waits on it, and the session is disposed: the refusal is given
    -- no token at once, rather than an error it never had, and disposal
    -- waits for the renewal, whose rotated refresh token is kept. The
    -- disposed session takes no token from it and ends nothing, and a
    -- refusal after it, of the token held or one replaced, is given none
    -- with the issuer not asked.
    Stored.storeSession memory (kbTargetId target) (stored (jwt 3600 0))
    waiting <- newEmptyTMVarIO
    granting <- newEmptyTMVarIO
    renewing <- newTVarIO (0 :: Integer)
    ended <- newTVarIO []
    let kept = Stored.keptIn memory (kbTargetId target)
        exchange _ = do
          atomically (modifyTVar' renewing (+ 1) >> void (tryPutTMVar waiting ()))
          atomically (readTMVar granting)
          pure (IssuedTokens (jwt 3600 1) "rotated-credential")
        held =
          options
            { Session.sessionKept = kept,
              Session.sessionRefresh = Just (\holding -> SignIn.renewKept kept holding (const (pure False)) exchange),
              Session.sessionOnAuthFailed = (\reason -> atomically (modifyTVar' ended (<> [reason])))
            }
    blocked <- Session.newSession owned held (timeOptions time) Settings.protocolTransportTiming
    Session.ready blocked
    first <- atomically (State.current (Session.token blocked))
    refusal <- async (try (Session.refresh blocked first) :: IO (Either BusRequestError (Maybe Text)))
    atomically (readTMVar waiting)
    closing <- async (Session.dispose blocked)
    outcome <- wait refusal
    require "a refusal waiting on the renewal under way at disposal was not given no token at once" (outcome == Right Nothing)
    Time.settle
    require "disposal ended before the renewal under way did" . maybe True (const False) =<< poll closing
    atomically (putTMVar granting ())
    wait closing
    require "disposal lost the refresh token its renewal under way brought"
      . (== Just "rotated-credential")
      . fmap storedSessionRefresh
      =<< Stored.storedSession memory (kbTargetId target)
    require "a disposed session took the token its renewal brought" . (== first) =<< atomically (State.current (Session.token blocked))
    afterwards <- try (Session.refresh blocked first) :: IO (Either BusRequestError (Maybe Text))
    require "a refusal made once the session was disposed was not given no token" (afterwards == Right Nothing)
    replaced <- try (Session.refresh blocked (Just (jwt 3600 (-1)))) :: IO (Either BusRequestError (Maybe Text))
    require "a refusal of a token already replaced, once the session was disposed, was not given no token" (replaced == Right Nothing)
    require "a disposed session asked the issuer again" . (== 1) =<< readTVarIO renewing
    require "disposal said the sign-in ended" . null =<< readTVarIO ended
    -- The gateway refuses the token the issuer has just renewed, and the
    -- host's onAuthFailed, told so, fails.
    Stored.storeSession memory (kbTargetId target) (stored (jwt 3600 0))
    let broken =
          options
            { Session.sessionKept = Stored.keptIn memory (kbTargetId target),
              Session.sessionRefresh = Just (\_ -> pure (Just (jwt 3600 1))),
              Session.sessionValidate = Just (\_ _ -> throwIO (TransportError Code.TransportUnauthorized "refused" (Just 401) Nothing))
            }
    failed <- Session.newSession owned broken (timeOptions time) Settings.protocolTransportTiming
    badReady <- try (Session.ready failed) :: IO (Either IOException ())
    require "a failed host callback made startup look successful" (case badReady of Left _ -> True; _ -> False)
    afterFailure <- try (Session.refresh failed Nothing) :: IO (Either BusRequestError (Maybe Text))
    require "a refusal of a session whose work stopped was not given no token" (afterFailure == Right Nothing)
    Session.dispose failed
    grant <- SignIn.newMemorySignIn
    SignIn.keep grant (stored (jwt 3600 0))
    let forgotten = options {Session.sessionKept = grant, Session.sessionRefresh = Just (const (pure Nothing))}
    missing <- Session.newSession owned forgotten (timeOptions time) Settings.protocolTransportTiming
    Session.ready missing
    SignIn.forget grant
    answer <- Session.refresh missing Nothing
    require "forgotten grant remained usable" (answer == Nothing)
    require "forgotten grant retained its old person" . (== Nothing) =<< atomically (State.current (Session.user missing))
    Session.dispose missing

sessionClockCases :: FilePath -> Map.Map Text Value -> IO [ClientClockCasesSubject]
sessionClockCases protocol fixtures = do
  table <- ProtocolData.clientClockCases protocol
  clockCasesFor table [ClientClockCasesSubjectRenewal] $ \time row -> do
    target <- kb
    person <- maybe (ioError (userError "session clock lacks UserResponse")) readValue (Map.lookup "UserResponse" fixtures)
    lifetime <-
      maybe (ioError (userError "a renewal case states no lifetime")) (pure . fromInteger) $
        ProtocolData.clientClockCasesCasesItemGiven row >>= ProtocolData.clientClockCasesGivenLifetimeSeconds
    storage <- Storage.newMemoryStorage
    Stored.storeSession storage (kbTargetId target) (stored (jwt lifetime 0))
    calls <- newTVarIO (0 :: Integer)
    -- This subject supplies wall time as well, so freshly minted token claims
    -- track the issuer's clock while every wait stays on monotonic controlled time.
    let now = (1800000000 +) . (/ 1000000000) . fromInteger <$> Time.now time
        issue = do
          count <- atomically $ do modifyTVar' calls (+ 1); readTVar calls
          issued <- now
          pure
            ( Just
                ( "e30."
                    <> decodeUtf8
                      ( Base64.encodeUnpadded
                          ( Lazy.toStrict
                              (encode (object ["iat" .= issued, "exp" .= (issued + lifetime), "n" .= count]))
                          )
                      )
                    <> "."
                )
            )
        unused = ioError (userError "renewal clock unexpectedly used the client")
        contents =
          Content.ContentTransport
            (\_ _ -> unused)
            (\_ _ _ -> unused)
            (\_ _ _ -> unused)
            (\_ _ _ _ -> unused)
            (\_ _ -> unused)
            (\_ _ -> unused)
            (\_ _ _ -> unused)
            (\_ -> unused)
            (\_ -> unused)
            (\_ -> unused)
            (\_ -> unused)
            (\_ _ -> unused)
            (pure ())
        busOptions = Bus.BusOptions (Time.now time) (Time.waitUntil time) (pure "session-clock")
    (transport, _) <- Transport.newTransport (Transport.TransportOptions "http://localhost:4000" Set.empty (const unused) (pure ()))
    owned <- Client.newClient transport contents Nothing busOptions Settings.protocolClientTiming Settings.protocolTransportTiming Nothing
    let options =
          Session.SessionOptions
            "clock"
            target
            (Stored.keptIn storage (kbTargetId target))
            Nothing
            (Just (const issue))
            (Just (\_ _ -> pure (Just person)))
            (const (pure ()))
            now
    session <- Session.newSession owned options (timeOptions time) Settings.protocolTransportTiming
    Session.ready session
    pure (Scenario (pure ()) (readTVarIO calls) (Client.dispose owned `finally` Session.dispose session))
