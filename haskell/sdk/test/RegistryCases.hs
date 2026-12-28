{-# LANGUAGE OverloadedStrings #-}

module RegistryCases (registryCases) where

import Control.Concurrent.STM (atomically, modifyTVar', newTVarIO, readTVar, readTVarIO)
import Control.Exception (bracket, throwIO, try)
import Control.Monad (filterM, forM_, unless, when)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), encode, fromJSON, object, toJSON, (.=))
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString.Lazy qualified as Lazy
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust, maybeToList)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import IssuerCases (form, jsonReply, route, streamingPeer)
import Network.HTTP.Client (defaultManagerSettings, noProxy)
import SessionCases (jwt)
import System.Timeout (timeout)
import Xynolog.Bus qualified as Bus
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (SessionError (..), UnknownKbError (..))
import Xynolog.Http qualified as Http
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Registry qualified as Browser
import Xynolog.Registry.Factory qualified as Factory
import Xynolog.Registry.Identity qualified as Identity
import Xynolog.Registry.Resources qualified as Resources
import Xynolog.Registry.Stored qualified as Stored
import Xynolog.Retry qualified as Retry
import Xynolog.SessionStorage qualified as Storage
import Xynolog.StateValue qualified as State
import Xynolog.Testing.Sessions qualified as Sessions
import Xynolog.Testing.Storage qualified as Shared
import Xynolog.Testing.Transport qualified as Faulty
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Types
import Xynolog.WireJson (wireJson)

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

decode :: (FromJSON result) => Value -> IO result
decode value = case fromJSON value of Error message -> ioError (userError message); Success parsed -> pure parsed

fixture :: (FromJSON result) => Map.Map Text Value -> Text -> IO result
fixture fixtures name = maybe (ioError (userError "No registry fixture")) decode (Map.lookup name fixtures)

registryCases :: FilePath -> Map.Map Text Value -> IO ()
registryCases protocol fixtures = do
  table <- ProtocolData.sessionRegistryCases protocol
  forM_ (ProtocolData.sessionRegistryCasesTableCases table) $ \row -> do
    one <- decode (ProtocolData.sessionRegistryCasesCasesItemOne row)
    other <- decode (ProtocolData.sessionRegistryCasesCasesItemOther row)
    require "registry did not match knowledge bases by their whole origin" (Identity.samePlace one other == ProtocolData.sessionRegistryCasesCasesItemSamePlace row)
  forM_ (ProtocolData.sessionRegistryCasesTableOpenResourceOrder table) $ \row -> do
    open <- traverse decode (ProtocolData.sessionRegistryCasesOpenResourceOrderItemOpen row)
    shown <- traverse (either (ioError . userError) pure . mkResourceId) (ProtocolData.sessionRegistryCasesOpenResourceOrderItemShown row)
    require "registry did not show open resources by place, then by when each was opened" (map openResourceId (Resources.sortOpenResources open) == shown)
  forM_ (ProtocolData.sessionRegistryCasesTableActivations table) (activationCase fixtures)
  forM_ (ProtocolData.sessionRegistryCasesTableForgets table) (forgetCase fixtures)
  revocationCases fixtures
  forM_ (ProtocolData.sessionRegistryCasesTableWrittenElsewhere table) (writtenElsewhereCase fixtures)
  forM_ (ProtocolData.sessionRegistryCasesTableOpenWrittenElsewhere table) (openWrittenElsewhereCase fixtures)
  forM_ (ProtocolData.sessionRegistryCasesTableViewedWrittenElsewhere table) (viewedWrittenElsewhereCase fixtures)
  storage <- Storage.newMemoryStorage
  kb <- fixture fixtures "KnowledgeBase"
  let value = case toJSON kb of
        Object fields -> Object (KM.insert "email" (String "not-part-of-a-kb@example.test") fields)
        _ -> error "knowledge base is no object"
  Storage.set storage Stored.knowledgeBasesKey (decodeUtf8 (Lazy.toStrict (encode [Null, value, Object KM.empty])))
  loaded <- Stored.loadKnowledgeBases storage
  require "registry did not reject invalid rows and project a KB's own members" (loaded == [kb])
  Stored.saveKnowledgeBases storage loaded
  saved <- Storage.get storage Stored.knowledgeBasesKey
  written <- either (ioError . userError . Text.unpack) pure (wireJson [kb])
  require "registry copied a previous person's profile into an entry" (saved == Just (decodeUtf8 (Lazy.toStrict written)))
  require "stored session-key reading did not use the authority's prefix" (Stored.kbOfSessionKey (Stored.sessionKey "kb") == Just "kb" && Stored.kbOfSessionKey "unrelated" == Nothing)
  resource <- either (ioError . userError) pure (mkResourceId "one")
  other <- either (ioError . userError) pure (mkResourceId "two")
  third <- either (ioError . userError) pure (mkResourceId "three")
  let tab identity name at order = OpenResource {openResourceId = identity, openResourceMediaType = (Just "text/plain"), openResourceName = name, openResourceOpenedAt = at, openResourceOrder = order, openResourceStorageUri = Nothing}
      one = tab resource "old" 1 1
      two = tab other "unknown" 2 2
      three = tab third "gone" 3 3
      ready = TabCheckReady (MkTabCheckReady {tabCheckReadyMediaType = Nothing, tabCheckReadyName = "new", tabCheckReadyVerdict = TabVerdictReady})
      gone = TabCheckGone (MkTabCheckGone TabVerdictGone)
      checks = Map.fromList [(resource, ready), (third, gone)]
  require
    "resource checks lost unknown/unseen tabs, or failed to refresh an affirmed one"
    (Resources.applyTabChecks [one, two, three] checks == [one {openResourceName = "new"}, two])
  putStrLn "PASS every registry whole-origin case, open-resource order, activation and forgetting, write elsewhere, projected stored entries and open-resource verdicts"

-- | A registry holding the entries a row registers, with the one it holds
-- active, asked to activate the row's id: refused, with the id named, or
-- not, and what it holds active and keeps after. Signing in to an id it
-- holds no entry of is refused as well, and keeps no session of it. Its
-- sessions are never built, which no row asks about.
activationCase :: Map.Map Text Value -> ProtocolData.SessionRegistryCasesActivationsItem -> IO ()
activationCase fixtures row = do
  let why = ProtocolData.sessionRegistryCasesActivationsItemWhy row
      says label = label ++ ": " ++ show why
      registered = ProtocolData.sessionRegistryCasesActivationsItemRegistered row
      active = ProtocolData.sessionRegistryCasesActivationsItemActive row
      activates = ProtocolData.sessionRegistryCasesActivationsItemActivates row
      refused = ProtocolData.sessionRegistryCasesActivationsItemRefused row
      activeAfter = ProtocolData.sessionRegistryCasesActivationsItemActiveAfter row
  kb <- fixture fixtures "KnowledgeBase"
  grant <- fixture fixtures "StoredSession"
  time <- Time.newTime
  storage <- Storage.newMemoryStorage
  pool <- Http.newHttpClient noProxy defaultManagerSettings
  let entries = [kb {knowledgeBaseId = identity} | identity <- registered]
      retrying = Retry.RetryOptions (Time.now time) (Time.waitUntil time) (pure 0)
      http = Http.HttpOptions "http://unused.test:1" pool (pure Nothing) (const (pure Nothing)) retrying Settings.protocolTransportTiming (ioError (userError "no id is minted")) Set.empty (pure Map.empty) (\_ _ -> pure ())
      unbuilt options = throwIO (SessionError Code.SessionConstructFailed "no session is built" (knowledgeBaseId (Factory.sessionFactoryOptionsKb options)))
      config = Browser.XynologBrowserConfig storage (Factory.SessionFactory unbuilt (const (pure ()))) http Settings.protocolClientTiming (pure 1800000000)
  Stored.saveKnowledgeBases storage entries
  forM_ active (Storage.set storage Stored.activeKey)
  bracket (Browser.newXynologBrowser config) Browser.dispose $ \browser -> do
    Time.settle
    Browser.setActiveKb browser active
    Time.settle
    activation <- try (Browser.setActiveKb browser (Just activates))
    signing <- if refused then Just <$> try (Browser.signIn browser activates grant) else pure Nothing
    Time.settle
    require
      (says "an activation was not refused as the table says, naming the id")
      (either ((== activates) . unknownKbErrorKbId) (const False) activation == refused)
    forM_ signing $ \outcome -> require (says "a sign-in to an id with no entry was not refused, naming it") (either ((== activates) . unknownKbErrorKbId) (const False) outcome)
    require (says "the registry holds another active knowledge base") . (== activeAfter) =<< atomically (State.current (Browser.activeKbId browser))
    require (says "the registry keeps another active knowledge base") . (== activeAfter) =<< Storage.get storage Stored.activeKey
    require (says "an activation changed the entries the registry holds") . (== entries) =<< atomically (State.current (Browser.kbs browser))
    require (says "an activation changed the entries the registry keeps") . (== entries) =<< Stored.loadKnowledgeBases storage
    require (says "a refused sign-in kept a session") . (== Nothing) =<< Browser.storedSession storage activates

-- | A registry over storage that holds an entry of each id a row registers, a
-- sign-in stored for each id it stores, and the id it holds active, asked to
-- sign out of or remove the row's id: refused, with the id named, or not, and
-- what it holds and keeps after. Its sessions are never built, and each
-- sign-in it forgets, an id of the row's stored that is not of its storedAfter,
-- is handed to its factory to revoke.
forgetCase :: Map.Map Text Value -> ProtocolData.SessionRegistryCasesForgetsItem -> IO ()
forgetCase fixtures row = do
  let why = ProtocolData.sessionRegistryCasesForgetsItemWhy row
      says label = label ++ ": " ++ show why
      registered = ProtocolData.sessionRegistryCasesForgetsItemRegistered row
      stored = ProtocolData.sessionRegistryCasesForgetsItemStored row
      active = ProtocolData.sessionRegistryCasesForgetsItemActive row
      forgets = ProtocolData.sessionRegistryCasesForgetsItemForgets row
      refused = ProtocolData.sessionRegistryCasesForgetsItemRefused row
      registeredAfter = ProtocolData.sessionRegistryCasesForgetsItemRegisteredAfter row
      storedAfter = ProtocolData.sessionRegistryCasesForgetsItemStoredAfter row
      activeAfter = ProtocolData.sessionRegistryCasesForgetsItemActiveAfter row
  kb <- fixture fixtures "KnowledgeBase"
  grant <- fixture fixtures "StoredSession"
  time <- Time.newTime
  storage <- Storage.newMemoryStorage
  revoked <- newTVarIO []
  pool <- Http.newHttpClient noProxy defaultManagerSettings
  let entries ids = [kb {knowledgeBaseId = identity} | identity <- ids]
      retrying = Retry.RetryOptions (Time.now time) (Time.waitUntil time) (pure 0)
      http = Http.HttpOptions "http://unused.test:1" pool (pure Nothing) (const (pure Nothing)) retrying Settings.protocolTransportTiming (ioError (userError "no id is minted")) Set.empty (pure Map.empty) (\_ _ -> pure ())
      unbuilt options = throwIO (SessionError Code.SessionConstructFailed "no session is built" (knowledgeBaseId (Factory.sessionFactoryOptionsKb options)))
      config = Browser.XynologBrowserConfig storage (Factory.SessionFactory unbuilt (\held -> atomically (modifyTVar' revoked (<> [held])))) http Settings.protocolClientTiming (pure 1800000000)
      storedIds = filterM (fmap isJust . Stored.storedSession storage) (Set.toAscList (Set.fromList (forgets : registered <> stored)))
  Stored.saveKnowledgeBases storage (entries registered)
  forM_ stored (\identity -> Stored.storeSession storage identity grant)
  forM_ active (Storage.set storage Stored.activeKey)
  bracket (Browser.newXynologBrowser config) Browser.dispose $ \browser -> do
    Time.settle
    forgetting <- case ProtocolData.sessionRegistryCasesForgetsItemBy row of
      ProtocolData.SessionRegistryCasesBySignOut -> try (Browser.signOut browser forgets)
      ProtocolData.SessionRegistryCasesByRemoval -> try (Browser.removeKb browser forgets)
    Time.settle
    require
      (says "a forgetting was not refused as the table says, naming the id")
      (either ((== forgets) . unknownKbErrorKbId) (const False) forgetting == refused)
    require (says "the registry holds other entries") . (== entries registeredAfter) =<< atomically (State.current (Browser.kbs browser))
    require (says "the registry keeps other entries") . (== entries registeredAfter) =<< Stored.loadKnowledgeBases storage
    require (says "the registry keeps sign-ins stored for other ids") . (== storedAfter) =<< storedIds
    require (says "the registry holds another active knowledge base") . (== activeAfter) =<< atomically (State.current (Browser.activeKbId browser))
    require (says "the registry keeps another active knowledge base") . (== activeAfter) =<< Storage.get storage Stored.activeKey
    require (says "the registry revoked other sign-ins than those it forgot") . (== [grant | identity <- stored, identity `notElem` storedAfter]) =<< readTVarIO revoked

-- | A registry over HTTP signs out of, or removes, a knowledge base whose
-- sign-in names a revocation endpoint, at an issuer that answers, refuses, or
-- never answers; or one whose sign-in names none. It holds no entry of it, so
-- that no session is opened, as another context's removal can leave one. Each forgetting revokes the
-- sign-in's refresh token at the endpoint it names (RFC 7009), and none where
-- it names none; it returns without waiting on the issuer, and what it leaves
-- held and kept is the same whatever the issuer does.
revocationCases :: Map.Map Text Value -> IO ()
revocationCases fixtures = do
  grant <- fixture fixtures "StoredSession"
  forM_ [("signOut", Browser.signOut), ("removal", Browser.removeKb)] $ \(by, forget) ->
    forM_ [Just "/revoke", Just "/refuse", Just "/silent", Nothing] $ \endpoint -> do
      let forgotten = "kb-forgotten"
          says label = label ++ ": " ++ by ++ " with the revocation endpoint " ++ show endpoint
          held = grant {storedSessionRefresh = "refresh-to-revoke", storedSessionRevocationEndpoint = ("http://issuer.test" <>) <$> endpoint}
      time <- Time.newTime
      asked <- newTVarIO []
      pool <- streamingPeer $ \request write _ -> do
        atomically (modifyTVar' asked (<> [(route request, [(name, value) | (name, Just value) <- form request])]))
        case route request of
          "/revoke" -> atomically (write (jsonReply 200 (object [])))
          "/refuse" -> atomically (write (jsonReply 400 (object ["error" .= String "invalid_request"])))
          _ -> pure ()
      storage <- Storage.newMemoryStorage
      let http = Http.HttpOptions "http://unused.test:1" pool (pure Nothing) (const (pure Nothing)) (Retry.RetryOptions (Time.now time) (Time.waitUntil time) (pure 0)) Settings.protocolTransportTiming (ioError (userError "no id is minted")) Set.empty (pure Map.empty) (\_ _ -> pure ())
          config = Browser.XynologBrowserConfig storage (Factory.newHttpSessionFactory http Settings.protocolClientTiming (pure 1800000000)) http Settings.protocolClientTiming (pure 1800000000)
      Stored.storeSession storage forgotten held
      bracket (Browser.newXynologBrowser config) Browser.dispose $ \browser -> do
        Time.settle
        forgetting <- timeout 5000000 (forget browser forgotten)
        require (says "the forgetting waited on the issuer") (forgetting == Just ())
        Time.settle
        require (says "the forgetting kept the sign-in") . (== Nothing) =<< Stored.storedSession storage forgotten
        require (says "the forgetting kept an entry") . null =<< Stored.loadKnowledgeBases storage
        require (says "the forgetting holds an entry") . null =<< atomically (State.current (Browser.kbs browser))
        require (says "the forgetting made a knowledge base active") . (== Nothing) =<< atomically (State.current (Browser.activeKbId browser))
        require (says "the forgetting did not revoke the sign-in's refresh token where, and only where, it names an endpoint")
          . (== [(encodeUtf8 path, "refresh-to-revoke") | path <- maybeToList endpoint])
          . map (\(path, fields) -> (path, maybe "" id (lookup "token" fields)))
          =<< readTVarIO asked

-- | A registry over @store@ whose sessions are real, over scripted carriers
-- that answer no request: what an activation asks of the knowledge base and of
-- the resources open in it goes unanswered, which leaves them as they are.
scriptedOver :: Map.Map Text Value -> Storage.SessionStorage -> IO Browser.XynologBrowserConfig
scriptedOver fixtures store = do
  time <- Time.newTime
  ids <- newTVarIO (0 :: Integer)
  let fresh = atomically (modifyTVar' ids (+ 1) >> readTVar ids)
      clock = Retry.RetryOptions (Time.now time) (Time.waitUntil time) (pure 0)
      busOptions = Bus.BusOptions (Time.now time) (Time.waitUntil time) (Text.pack . show <$> fresh)
      unread :: IO result
      unread = ioError (userError "a registry case read content")
      contents _ =
        pure
          ( Content.ContentTransport
              (\_ _ -> unread)
              (\_ _ _ -> unread)
              (\_ _ _ -> unread)
              (\_ _ _ _ -> unread)
              (\_ _ -> unread)
              (\_ _ -> unread)
              (\_ _ _ -> unread)
              (\_ -> unread)
              (\_ -> unread)
              (\_ -> unread)
              (\_ -> unread)
              (\_ _ -> unread)
              (pure ()),
            Nothing
          )
  scripted <-
    Sessions.newScriptedSessions
      clock
      busOptions
      Settings.protocolClientTiming
      Settings.protocolTransportTiming
      (pure 1800000000)
      (\_ name payload -> Faulty.refuseUnscriptedOperation name payload)
      contents
  fixture fixtures "UserResponse" >>= Sessions.saysWho scripted . Just
  pool <- Http.newHttpClient noProxy defaultManagerSettings
  let http = Http.HttpOptions "http://unused.test:1" pool (pure Nothing) (const (pure Nothing)) clock Settings.protocolTransportTiming (ioError (userError "no id is minted")) Set.empty (pure Map.empty) (\_ _ -> pure ())
  pure (Browser.XynologBrowserConfig store (Sessions.factory scripted) http Settings.protocolClientTiming (pure 1800000000))

-- | A sign-in stored for @identity@, its token unexpired and naming nobody,
-- as a sign-in to it writes one; @serial@ tells one apart from another.
signInOf :: StoredSession -> Integer -> Text -> StoredSession
signInOf grant serial identity =
  grant {storedSessionAccess = AccessToken (jwt 3600 serial), storedSessionPersonKey = Nothing, storedSessionRefresh = "refresh-" <> identity}

-- | A registry over storage another context shares, which holds an entry of
-- each id a row registers, a sign-in stored for each id it stores, and the id
-- it holds active, with its session of that one open exactly when a sign-in is
-- stored for it; the other context then writes what the row says, and what the
-- registry holds and keeps after. The shared storage tells the registry each
-- write as it is made, so once the work it started in answer has settled, it
-- has done what it does.
writtenElsewhereCase :: Map.Map Text Value -> ProtocolData.SessionRegistryCasesWrittenElsewhereItem -> IO ()
writtenElsewhereCase fixtures row = do
  let why = ProtocolData.sessionRegistryCasesWrittenElsewhereItemWhy row
      says label = label ++ ": " ++ show why
      registered = ProtocolData.sessionRegistryCasesWrittenElsewhereItemRegistered row
      stored = ProtocolData.sessionRegistryCasesWrittenElsewhereItemStored row
      active = ProtocolData.sessionRegistryCasesWrittenElsewhereItemActive row
      registeredThen = ProtocolData.sessionRegistryCasesWrittenElsewhereItemRegisteredThen row
      storedThen = ProtocolData.sessionRegistryCasesWrittenElsewhereItemStoredThen row
      activeThen = ProtocolData.sessionRegistryCasesWrittenElsewhereItemActiveThen row
      rewritten = ProtocolData.sessionRegistryCasesWrittenElsewhereItemRewritten row
      registeredAfter = ProtocolData.sessionRegistryCasesWrittenElsewhereItemRegisteredAfter row
      activeAfter = ProtocolData.sessionRegistryCasesWrittenElsewhereItemActiveAfter row
      sessionAfter = ProtocolData.sessionRegistryCasesWrittenElsewhereItemSessionAfter row
  kb <- fixture fixtures "KnowledgeBase"
  grant <- fixture fixtures "StoredSession"
  shared <- Shared.newSharedStorage
  there <- Shared.storage <$> Shared.context shared
  let here = Shared.storage shared
      entries ids = [kb {knowledgeBaseId = identity} | identity <- ids]
  Stored.saveKnowledgeBases here (entries registered)
  forM_ stored (\identity -> Stored.storeSession here identity (signInOf grant 1 identity))
  forM_ active (Storage.set here Stored.activeKey)
  config <- scriptedOver fixtures here
  bracket (Browser.newXynologBrowser config) Browser.dispose $ \browser -> do
    Time.settle
    -- A registry opens a session of the one active at its start whether or
    -- not a sign-in is stored for it; its own sign-out leaves it active with
    -- none.
    forM_ active (\identity -> unless (identity `elem` stored) (Browser.signOut browser identity))
    Time.settle
    require (says "the registry did not start with the row's active knowledge base") . (== active) =<< atomically (State.current (Browser.activeKbId browser))
    require (says "the registry did not start with a session exactly when the active one's sign-in is stored") . (== maybe False (`elem` stored) active) . isJust
      =<< atomically (State.current (Browser.activeSession browser))
    forM_ stored (\identity -> unless (identity `elem` storedThen) (Storage.delete there (Stored.sessionKey identity)))
    forM_ storedThen (\identity -> unless (identity `elem` stored) (Stored.storeSession there identity (signInOf grant 2 identity)))
    when (registeredThen /= registered) (Stored.saveKnowledgeBases there (entries registeredThen))
    when (activeThen /= active) (maybe (Storage.delete there Stored.activeKey) (Storage.set there Stored.activeKey) activeThen)
    forM_ rewritten (\identity -> Stored.storeSession there identity (signInOf grant 3 identity))
    Time.settle
    require (says "the registry is still activating") . not =<< atomically (State.current (Browser.sessionActivating browser))
    require (says "the registry holds other knowledge bases") . (== registeredAfter) . map knowledgeBaseId =<< atomically (State.current (Browser.kbs browser))
    require (says "the registry holds another active knowledge base") . (== activeAfter) =<< atomically (State.current (Browser.activeKbId browser))
    require (says "the registry holds a session where the table holds none, or none where it holds one") . (== sessionAfter) . isJust
      =<< atomically (State.current (Browser.activeSession browser))
    -- It keeps under activeKey only an activation of its own: another
    -- context's write of it stays.
    require (says "the registry keeps another active knowledge base") . (== (if activeAfter /= active then activeAfter else activeThen))
      =<< Storage.get here Stored.activeKey

-- | A registry over storage another context shares, kb-a registered, signed
-- in to and active, and @key@ holding @kept@ for kb-a, given its registry once
-- its session is open, and the other context.
signedInTo :: Map.Map Text Value -> Text -> Value -> (Browser.XynologBrowser -> Storage.SessionStorage -> IO ()) -> IO ()
signedInTo fixtures key kept use = do
  kb <- fixture fixtures "KnowledgeBase"
  grant <- fixture fixtures "StoredSession"
  shared <- Shared.newSharedStorage
  there <- Shared.storage <$> Shared.context shared
  let here = Shared.storage shared
  Stored.saveKnowledgeBases here [kb {knowledgeBaseId = "kb-a"}]
  Stored.storeSession here "kb-a" (signInOf grant 1 "kb-a")
  Storage.set here Stored.activeKey "kb-a"
  Storage.set here key (decodeUtf8 (Lazy.toStrict (encode (Object (KM.singleton "kb-a" kept)))))
  config <- scriptedOver fixtures here
  bracket (Browser.newXynologBrowser config) Browser.dispose $ \browser -> do
    Time.settle
    require "the registry opened no session of kb-a" . isJust =<< atomically (State.current (Browser.activeSession browser))
    use browser there

-- | Another context writing @written@ under @key@, or deleting it for none.
writeElsewhere :: Storage.SessionStorage -> Text -> Maybe Text -> IO ()
writeElsewhere there key = maybe (Storage.delete there key) (Storage.set there key)

-- | What the registry shows open in kb-a once another context writes what
-- the row says under @openResourcesByKbKey@.
openWrittenElsewhereCase :: Map.Map Text Value -> ProtocolData.SessionRegistryCasesOpenWrittenElsewhereItem -> IO ()
openWrittenElsewhereCase fixtures row = do
  let why = ProtocolData.sessionRegistryCasesOpenWrittenElsewhereItemWhy row
      says label = label ++ ": " ++ show why
      stated = ProtocolData.sessionRegistryCasesOpenWrittenElsewhereItemOpen row
      written = ProtocolData.sessionRegistryCasesOpenWrittenElsewhereItemWritten row
      shown = ProtocolData.sessionRegistryCasesOpenWrittenElsewhereItemShown row
  open <- traverse decode stated :: IO [OpenResource]
  let showing browser = map (resourceIdValue . openResourceId) <$> atomically (State.current (Browser.openResources browser))
  signedInTo fixtures Stored.openResourcesByKbKey (toJSON stated) $ \browser there -> do
    require (says "the registry does not show what is open in kb-a") . (== map (resourceIdValue . openResourceId) open) =<< showing browser
    writeElsewhere there Stored.openResourcesByKbKey written
    Time.settle
    require (says "the registry shows other resources open") . (== shown) =<< showing browser

-- | What the registry holds as last viewed in kb-a once another context
-- writes what the row says under @lastViewedResourceByKbKey@.
viewedWrittenElsewhereCase :: Map.Map Text Value -> ProtocolData.SessionRegistryCasesViewedWrittenElsewhereItem -> IO ()
viewedWrittenElsewhereCase fixtures row = do
  let why = ProtocolData.sessionRegistryCasesViewedWrittenElsewhereItemWhy row
      says label = label ++ ": " ++ show why
      viewed = ProtocolData.sessionRegistryCasesViewedWrittenElsewhereItemViewed row
      written = ProtocolData.sessionRegistryCasesViewedWrittenElsewhereItemWritten row
      viewedAfter = ProtocolData.sessionRegistryCasesViewedWrittenElsewhereItemViewedAfter row
  let holding browser = fmap resourceIdValue <$> atomically (State.current (Browser.lastViewedResource browser))
  signedInTo fixtures Stored.lastViewedResourceByKbKey (toJSON viewed) $ \browser there -> do
    require (says "the registry does not hold what was last viewed in kb-a") . (== viewed) =<< holding browser
    writeElsewhere there Stored.lastViewedResourceByKbKey written
    Time.settle
    require (says "the registry holds another resource as last viewed") . (== viewedAfter) =<< holding browser
