{-# LANGUAGE OverloadedStrings #-}

-- | protocol/specs/src/session/open-resource-cases.json: a registry whose knowledge base's sessions are scripted
-- becomes active with the case's resources open, asks the knowledge base who it is and about each of them, and closes
-- only those it says are gone. A request the knowledge base does not answer fails, as a fault, which is no verdict.
module OpenResourceCases (openResourceCases) where

import Control.Concurrent.STM
import Control.Exception (bracket, throwIO)
import Control.Monad (forM, unless)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Object, Result (..), Value (..), eitherDecodeStrict', encode, fromJSON, object, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Lazy qualified as Lazy
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Data.UUID.Types qualified as UUID
import Network.HTTP.Client (defaultManagerSettings, noProxy)
import SessionCases (jwt)
import System.FilePath ((</>))
import System.Timeout (timeout)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels qualified as Channel
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..))
import Xynolog.Http qualified as Http
import Xynolog.Identity qualified as Identity
import Xynolog.Registry qualified as Browser
import Xynolog.Retry (RetryOptions (..))
import Xynolog.SessionStorage qualified as Storage
import Xynolog.StateValue qualified as State
import Xynolog.Testing.Sessions qualified as Sessions
import Xynolog.Testing.Transport qualified as Faulty
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Types

failure :: Text -> String -> IO result
failure why message = ioError (userError ("open-resource case " ++ show why ++ ": " ++ message))

field :: (FromJSON value) => Text -> Text -> Value -> IO value
field why name (Object fields) = case KM.lookup (Key.fromText name) fields of
  Just value | Success parsed <- fromJSON value -> pure parsed
  _ -> failure why ("states no " ++ Text.unpack name ++ " of its kind")
field why _ _ = failure why "is no object"

fixture :: (FromJSON result) => Map.Map Text Value -> Text -> IO result
fixture fixtures name = case Map.lookup name fixtures of
  Just value | Success parsed <- fromJSON value -> pure parsed
  _ -> ioError (userError ("no " ++ Text.unpack name ++ " fixture for the open-resource cases"))

-- | The ids as a set: what each case states is compared so.
agree :: Text -> String -> [Text] -> [Text] -> IO ()
agree why what got want =
  unless
    (Set.fromList got == Set.fromList want)
    (failure why (what ++ " " ++ show (Set.toList (Set.fromList got)) ++ ", not " ++ show (Set.toList (Set.fromList want))))

kbId, kbDomain :: Text
kbId = "open-resource-cases"
kbDomain = "open.example.test"

resourceOf :: Text -> Object -> IO Text
resourceOf why payload = case KM.lookup "resourceId" payload of
  Just (String resource) -> pure resource
  _ -> failure why "was asked for a resource by no id"

-- | The resources stored as open in the knowledge base.
storedOpen :: Text -> Storage.SessionStorage -> IO [Text]
storedOpen why store = do
  raw <- Storage.get store Browser.openResourcesByKbKey
  case raw >>= either (const Nothing) Just . eitherDecodeStrict' . encodeUtf8 of
    Just (Object documents) -> case KM.lookup (Key.fromText kbId) documents of
      Nothing -> pure []
      Just value | Success tabs <- fromJSON value -> pure (map (resourceIdValue . openResourceId) tabs)
      Just _ -> failure why "stored as open what are not open resources"
    _ -> failure why "stored no document of open resources"

runCase :: Map.Map Text Value -> Value -> IO ()
runCase fixtures row = do
  why <- field "a case" "why" row
  kbAnswer <- field why "kb" row :: IO Text
  open <- field why "open" row :: IO [Text]
  answers <- field why "resources" row :: IO (Map.Map Text Text)
  asked <- field why "asked" row :: IO [Text]
  stillOpen <- field why "stillOpen" row :: IO [Text]
  unless (kbAnswer `elem` ["itself", "unanswered"]) (failure why ("has the knowledge base answer " ++ show kbAnswer ++ ", which the table does not name"))
  unless (all (`elem` ["ready", "gone", "unanswered"]) (Map.elems answers)) (failure why "answers a resource as the table does not name")
  time <- Time.newTime
  ids <- newTVarIO (0 :: Integer)
  let fresh = atomically (modifyTVar' ids (+ 1) >> readTVar ids)
      clock = RetryOptions (Time.now time) (Time.waitUntil time) (pure 0)
      busOptions = Bus.BusOptions (Time.now time) (Time.waitUntil time) (Text.pack . show <$> fresh)
      unanswered name = throwIO (TransportError Code.TransportError ("the knowledge base does not answer " <> name) Nothing Nothing)
      respond _ name payload = case name of
        _
          | name == Channel.channelName Channel.BrowseKbRequested,
            kbAnswer == "itself" ->
              pure (Just (object ["name" .= ("Open" :: Text), "domain" .= kbDomain]))
          | name == Channel.channelName Channel.BrowseKbRequested -> unanswered name
          | name == Channel.channelName Channel.BrowseResourceRequested -> do
              resource <- resourceOf why payload
              case Map.lookup resource answers of
                Just "ready" ->
                  pure
                    ( Just
                        ( object
                            [ "resource" .= object ["@context" .= ("https://schema.org/" :: Text), "@id" .= resource, "name" .= resource, "representations" .= ([] :: [Value])],
                              "lastSequence" .= (1 :: Integer)
                            ]
                        )
                    )
                Just "unanswered" -> unanswered name
                _ -> failure why ("was asked for " ++ Text.unpack resource ++ ", which it gives no answer about")
        _ -> Faulty.refuseUnscriptedOperation name payload
      gone _ name payload
        | name /= Channel.channelName Channel.BrowseResourceRequested = pure Nothing
        | otherwise = do
            resource <- resourceOf why payload
            pure
              ( if Map.lookup resource answers == Just "gone"
                  then Just (KM.fromList [("message", String (resource <> " is gone")), ("code", String "not-found")])
                  else Nothing
              )
      unexpected :: IO result
      unexpected = failure why "read content"
      contents _ =
        pure
          ( Content.ContentTransport
              (\_ _ _ _ -> unexpected)
              (\_ _ -> unexpected)
              (\_ _ _ -> unexpected)
              (\_ _ -> unexpected)
              (\_ _ -> unexpected)
              (\_ _ -> unexpected)
              (pure ()),
            Nothing
          )
  scripted <- Sessions.newScriptedSessions clock busOptions Settings.protocolClientTiming Settings.protocolTransportTiming (pure 1800000000) respond contents
  Sessions.refuseWhen scripted gone
  fixture fixtures "UserResponse" >>= Sessions.saysWho scripted . Just
  grant <- fixture fixtures "StoredSession"
  store <- Storage.newMemoryStorage
  Browser.saveKnowledgeBases
    store
    [KnowledgeBase {knowledgeBaseDid = (either error userIdValue (Identity.kbDid kbDomain)), knowledgeBaseEndpoint = (KbEndpointLocalEndpoint (LocalEndpoint {localEndpointKbId = kbId, localEndpointKind = LocalEndpointKindLocal})), knowledgeBaseId = kbId, knowledgeBaseLabel = "Open", knowledgeBaseLastRead = Nothing}]
  Browser.storeSession store kbId grant {storedSessionAccess = AccessToken (jwt 3600 1)}
  tabs <- forM (zip [0 ..] open) $ \(order, resource) -> do
    identity <- either (failure why) pure (mkResourceId resource)
    pure (OpenResource {openResourceId = identity, openResourceMediaType = Nothing, openResourceName = resource, openResourceOpenedAt = 1800000000000, openResourceOrder = order, openResourceStorageUri = Nothing})
  Storage.set store Browser.openResourcesByKbKey (decodeUtf8 (Lazy.toStrict (encode (object [Key.fromText kbId .= tabs]))))
  pool <- Http.newHttpClient noProxy defaultManagerSettings
  let http =
        Http.HttpOptions
          "http://unused.test:1"
          pool
          (pure Nothing)
          (const (pure Nothing))
          clock
          Settings.protocolTransportTiming
          (UUID.fromWords 0 0 0 . fromInteger <$> fresh)
          Set.empty
          (pure Map.empty)
          (\_ _ -> pure ())
  bracket (Browser.newXynologBrowser (Browser.XynologBrowserConfig store (Sessions.factory scripted) http Settings.protocolClientTiming (pure 1800000000))) Browser.dispose $ \browser -> do
    let asks = do
          requests <- Sessions.transports scripted kbId >>= fmap concat . mapM Faulty.requestLog
          pure [entry | entry <- requests, Faulty.requestLogEntryChannel entry == Channel.channelName Channel.BrowseResourceRequested]
        -- Settled is not yet asked: a check blocked on a timer or a wakeup on its way to its ask
        -- counts as stopped. So the case waits on the asks themselves, then settles what their
        -- answers start.
        everyAsk = do
          Time.settle
          made <- asks
          unless (length made >= length asked) everyAsk
    everyAsk
    Time.settle
    askedAbout <- asks >>= mapM (resourceOf why . Faulty.requestLogEntryPayload)
    held <- map (resourceIdValue . openResourceId) <$> atomically (State.current (Browser.openResources browser))
    agree why "asked about" askedAbout asked
    agree why "kept open" held stillOpen
    storedOpen why store >>= \stored -> agree why "stored as open" stored stillOpen

openResourceCases :: FilePath -> Map.Map Text Value -> IO ()
openResourceCases root fixtures = do
  table <-
    Bytes.readFile (root </> "protocol/specs/src/session/open-resource-cases.json")
      >>= either (ioError . userError) pure . eitherDecodeStrict'
  cases <- field "the open-resource table" "cases" table :: IO [Value]
  outcome <- timeout 20000000 (mapM_ (runCase fixtures) cases)
  maybe (ioError (userError "the open-resource cases did not finish in twenty seconds")) pure outcome
  putStrLn ("PASS " ++ show (length cases) ++ " shared open-resource cases")
