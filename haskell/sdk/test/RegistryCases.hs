{-# LANGUAGE OverloadedStrings #-}

module RegistryCases (registryCases) where

import Control.Concurrent.STM (atomically)
import Control.Exception (bracket, throwIO, try)
import Control.Monad (filterM, forM_, unless)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), eitherDecodeStrict', encode, fromJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Lazy qualified as Lazy
import Data.Foldable (toList)
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text.Encoding (decodeUtf8)
import Network.HTTP.Client (defaultManagerSettings, noProxy)
import System.FilePath ((</>))
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (SessionError (..), UnknownKbError (..))
import Xynolog.Http qualified as Http
import Xynolog.Registry qualified as Browser
import Xynolog.Registry.Factory qualified as Factory
import Xynolog.Registry.Identity qualified as Identity
import Xynolog.Registry.Resources qualified as Resources
import Xynolog.Registry.Stored qualified as Stored
import Xynolog.Retry qualified as Retry
import Xynolog.SessionStorage qualified as Storage
import Xynolog.StateValue qualified as State
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

member :: Text -> Value -> Value
member key (Object fields) = maybe (error "missing registry case member") id (KM.lookup (Key.fromText key) fields)
member _ _ = error "registry case is no object"

decode :: (FromJSON result) => Value -> IO result
decode value = case fromJSON value of Error message -> ioError (userError message); Success parsed -> pure parsed

fixture :: (FromJSON result) => Map.Map Text Value -> Text -> IO result
fixture fixtures name = maybe (ioError (userError "No registry fixture")) decode (Map.lookup name fixtures)

registryCases :: FilePath -> Map.Map Text Value -> IO ()
registryCases root fixtures = do
  table <- Bytes.readFile (root </> "protocol/specs/src/session/registry-cases.json") >>= either (ioError . userError) pure . eitherDecodeStrict'
  case member "cases" table of
    Array rows -> forM_ (toList rows) $ \row -> do
      one <- decode (member "one" row)
      other <- decode (member "other" row)
      expected <- decode (member "samePlace" row)
      require "registry did not match knowledge bases by their whole origin" (Identity.samePlace one other == expected)
    _ -> ioError (userError "Registry authority has no cases")
  case member "openResourceOrder" table of
    Array rows -> forM_ (toList rows) $ \row -> do
      open <- decode (member "open" row)
      shown <- decode (member "shown" row)
      require "registry did not show open resources by place, then by when each was opened" (map openResourceId (Resources.sortOpenResources open) == shown)
    _ -> ioError (userError "Registry authority has no open-resource order")
  case member "activations" table of
    Array rows -> forM_ (toList rows) (activationCase fixtures)
    _ -> ioError (userError "Registry authority has no activations")
  case member "forgets" table of
    Array rows -> forM_ (toList rows) (forgetCase fixtures)
    _ -> ioError (userError "Registry authority has no forgets")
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
  require "registry copied a previous person's profile into an entry" (saved == Just (decodeUtf8 (Lazy.toStrict (encode [kb]))))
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
  putStrLn "PASS every registry whole-origin case, open-resource order, activation and forgetting, projected stored entries and open-resource verdicts"

-- | A registry holding the entries a row registers, with the one it holds
-- active, asked to activate the row's id: refused, with the id named, or
-- not, and what it holds active and keeps after. Signing in to an id it
-- holds no entry of is refused as well, and keeps no session of it. Its
-- sessions are never built, which no row asks about.
activationCase :: Map.Map Text Value -> Value -> IO ()
activationCase fixtures row = do
  why <- decode (member "why" row) :: IO Text
  let says label = label ++ ": " ++ show why
  registered <- decode (member "registered" row) :: IO [Text]
  active <- decode (member "active" row) :: IO (Maybe Text)
  activates <- decode (member "activates" row)
  refused <- decode (member "refused" row)
  activeAfter <- decode (member "activeAfter" row) :: IO (Maybe Text)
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
-- what it holds and keeps after. Its sessions are never built, and a sign-in
-- it forgets is revoked by nothing, which no row asks about.
forgetCase :: Map.Map Text Value -> Value -> IO ()
forgetCase fixtures row = do
  why <- decode (member "why" row) :: IO Text
  let says label = label ++ ": " ++ show why
  by <- decode (member "by" row) :: IO Text
  registered <- decode (member "registered" row) :: IO [Text]
  stored <- decode (member "stored" row) :: IO [Text]
  active <- decode (member "active" row) :: IO (Maybe Text)
  forgets <- decode (member "forgets" row)
  refused <- decode (member "refused" row)
  registeredAfter <- decode (member "registeredAfter" row) :: IO [Text]
  storedAfter <- decode (member "storedAfter" row) :: IO [Text]
  activeAfter <- decode (member "activeAfter" row) :: IO (Maybe Text)
  kb <- fixture fixtures "KnowledgeBase"
  grant <- fixture fixtures "StoredSession"
  time <- Time.newTime
  storage <- Storage.newMemoryStorage
  pool <- Http.newHttpClient noProxy defaultManagerSettings
  let entries ids = [kb {knowledgeBaseId = identity} | identity <- ids]
      retrying = Retry.RetryOptions (Time.now time) (Time.waitUntil time) (pure 0)
      http = Http.HttpOptions "http://unused.test:1" pool (pure Nothing) (const (pure Nothing)) retrying Settings.protocolTransportTiming (ioError (userError "no id is minted")) Set.empty (pure Map.empty) (\_ _ -> pure ())
      unbuilt options = throwIO (SessionError Code.SessionConstructFailed "no session is built" (knowledgeBaseId (Factory.sessionFactoryOptionsKb options)))
      config = Browser.XynologBrowserConfig storage (Factory.SessionFactory unbuilt (const (pure ()))) http Settings.protocolClientTiming (pure 1800000000)
      storedIds = filterM (fmap isJust . Stored.storedSession storage) (Set.toAscList (Set.fromList (forgets : registered <> stored)))
  Stored.saveKnowledgeBases storage (entries registered)
  forM_ stored (\identity -> Stored.storeSession storage identity grant)
  forM_ active (Storage.set storage Stored.activeKey)
  bracket (Browser.newXynologBrowser config) Browser.dispose $ \browser -> do
    Time.settle
    forgetting <- case by of
      "signOut" -> try (Browser.signOut browser forgets)
      "removal" -> try (Browser.removeKb browser forgets)
      _ -> ioError (userError (says ("a knowledge base is forgotten by " ++ show by ++ ", which the registry does not do")))
    Time.settle
    require
      (says "a forgetting was not refused as the table says, naming the id")
      (either ((== forgets) . unknownKbErrorKbId) (const False) forgetting == refused)
    require (says "the registry holds other entries") . (== entries registeredAfter) =<< atomically (State.current (Browser.kbs browser))
    require (says "the registry keeps other entries") . (== entries registeredAfter) =<< Stored.loadKnowledgeBases storage
    require (says "the registry keeps sign-ins stored for other ids") . (== storedAfter) =<< storedIds
    require (says "the registry holds another active knowledge base") . (== activeAfter) =<< atomically (State.current (Browser.activeKbId browser))
    require (says "the registry keeps another active knowledge base") . (== activeAfter) =<< Storage.get storage Stored.activeKey
