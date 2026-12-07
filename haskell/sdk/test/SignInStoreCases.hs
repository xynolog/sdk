{-# LANGUAGE OverloadedStrings #-}

module SignInStoreCases (signInStoreCases, storeWriter) where

import Control.Concurrent (threadDelay)
import Control.Concurrent.Async (async, cancel, mapConcurrently_, poll)
import Control.Concurrent.STM
import Control.Exception (IOException, bracket, try)
import Control.Monad (forM_, unless, void, when)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), eitherDecodeStrict', encode, fromJSON, object, toJSON, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Base64.URL qualified as Base64
import Data.ByteString.Lazy qualified as Lazy
import Data.Either (isLeft, isRight)
import Data.List (isPrefixOf)
import Data.Map.Strict qualified as Map
import Data.Scientific (Scientific)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Data.Time (getCurrentTime)
import Data.Time.Clock.POSIX (getPOSIXTime, posixSecondsToUTCTime)
import GHC.Clock (getMonotonicTimeNSec)
import IssuerCases (form, peer, route)
import System.Directory (createDirectory, getTemporaryDirectory, listDirectory, removeFile, removePathForcibly)
import System.Environment (getEnvironment, getExecutablePath)
import System.Exit (ExitCode (..))
import System.FilePath (takeDirectory, (</>))
import System.IO (hClose, hFlush, hGetLine, hPutStrLn, openBinaryTempFile)
import System.Process
import TestProcess (python)
import Xynolog.Errors (SignInError)
import Xynolog.Issuer qualified as Issuer
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Registry.Stored qualified as Stored
import Xynolog.Retry qualified as Retry
import Xynolog.SessionStorage qualified as Storage
import Xynolog.SignIn qualified as SignIn
import Xynolog.SignInStore qualified as Store
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

member :: Text -> Value -> Value
member name (Object fields) = maybe (error ("the store's file holds no " ++ Text.unpack name)) Prelude.id (KM.lookup (Key.fromText name) fields)
member _ _ = error "a member of the store's file is not an object"

optional :: Text -> Value -> Value
optional name (Object fields) = maybe Null Prelude.id (KM.lookup (Key.fromText name) fields)
optional _ _ = error "a member of the store's file is not an object"

decode :: (FromJSON value) => Value -> IO value
decode value = case fromJSON value of Error message -> ioError (userError message); Success parsed -> pure parsed

readStoreFile :: FilePath -> IO Value
readStoreFile filename = Bytes.readFile filename >>= either (ioError . userError) pure . eitherDecodeStrict'

withDirectory :: (FilePath -> IO result) -> IO result
withDirectory = bracket make removePathForcibly
  where
    make = do
      parent <- getTemporaryDirectory
      (name, handle) <- openBinaryTempFile parent "xynolog-haskell-sign-ins"
      hClose handle
      removeFile name
      createDirectory name
      pure name

now :: Scientific
now = 1800000000

jwt :: Scientific -> Text -> Bool -> Text
jwt instant name expired =
  "e30."
    <> decodeUtf8
      ( Base64.encodeUnpadded
          ( Lazy.toStrict
              ( encode
                  ( object
                      [ "iss" .= String "http://issuer.test",
                        "email" .= String "account@example.test",
                        "caseName" .= name,
                        "iat" .= (instant - 7200),
                        "exp" .= (instant + if expired then -3600 else 3600)
                      ]
                  )
              )
          )
      )
    <> "."

held :: Text -> Text -> StoredSession
held access refresh = StoredSession {storedSessionAccess = AccessToken access, storedSessionClientId = Issuer.scriptClientId, storedSessionPersonKey = Nothing, storedSessionRefresh = refresh, storedSessionRevocationEndpoint = Nothing, storedSessionTokenEndpoint = "http://issuer.test/token"}

clockOptions :: Time.ControlledTime -> Retry.RetryOptions
clockOptions time = Retry.RetryOptions (Time.now time) (Time.waitUntil time) (pure 0)

storeOptions :: Time.ControlledTime -> Store.SignInStoreOptions
storeOptions time = Store.SignInStoreOptions (clockOptions time) 10 (pure (posixSecondsToUTCTime (fromInteger (floor now))))

signInStoreCases :: FilePath -> FilePath -> IO ()
signInStoreCases root protocol = do
  table <- ProtocolData.signInStoreCases protocol
  let cases = ProtocolData.signInStoreCasesTableCases table
      renewals = ProtocolData.signInStoreCasesTableRenewals table
  require "sign-in store authority has no path or renewal cases" (not (null cases) && not (null renewals))
  forM_ cases $ \row -> do
    platform <- decode (toJSON (ProtocolData.signInStoreCasesCasesItemOs row))
    let path stated = Text.unpack <$> stated row
    require
      "state directory differs from its platform authority"
      ( Store.stateDirectory platform (path ProtocolData.signInStoreCasesCasesItemHome) (path ProtocolData.signInStoreCasesCasesItemXdgStateHome) (path ProtocolData.signInStoreCasesCasesItemLocalAppData)
          == path ProtocolData.signInStoreCasesCasesItemDir
      )
  forM_ ["memory", "registry", "file"] $ \kind -> forM_ renewals $ \row -> withDirectory $ \directory -> do
    time <- Time.newTime
    backend <- case kind :: Text of
      "memory" -> SignIn.newMemorySignIn
      "registry" -> Stored.keptIn <$> Storage.newMemoryStorage <*> pure "local:cases"
      "file" -> do
        store <- Store.newSignInStore (storeOptions time) (directory </> Store.signInFileName)
        pure (Store.entry store "local:cases")
      _ -> ioError (userError "unhandled native store kind")
    let mint name = jwt now name (name `elem` ProtocolData.signInStoreCasesRenewalsItemExpired row)
        pair kept = held (mint (ProtocolData.signInStoreCasesKeptToken kept)) (ProtocolData.signInStoreCasesKeptRefreshToken kept)
        meanwhile event = case ProtocolData.signInStoreCasesMeanwhileDoes event of
          ProtocolData.SignInStoreCasesDoesSignsOut -> SignIn.forget backend
          ProtocolData.SignInStoreCasesDoesRenews -> do
            theirs <- maybe (ioError (userError "another renewal states no sign-in")) (pure . pair) (ProtocolData.signInStoreCasesMeanwhileTheirs event)
            current <- SignIn.held backend >>= maybe (ioError (userError "another renewal found no sign-in")) pure
            void (SignIn.renewed backend current (IssuedTokens (accessTokenValue (storedSessionAccess theirs)) (storedSessionRefresh theirs)))
        at phase = forM_ (ProtocolData.signInStoreCasesRenewalsItemMeanwhile row) $ \event ->
          when (ProtocolData.signInStoreCasesMeanwhileWhen event == phase) (meanwhile event)
    SignIn.keep backend (pair (ProtocolData.signInStoreCasesRenewalsItemKept row))
    at ProtocolData.SignInStoreCasesWhenBefore
    spends <- newTVarIO []
    options <- peer time $ \request -> do
      require "a kept renewal rediscovered its learned endpoint" (route request == "/token")
      spent <- case lookup "refresh_token" (form request) of
        Just (Just bytes) -> pure (decodeUtf8 bytes)
        _ -> ioError (userError "renewal presented no refresh token")
      atomically (modifyTVar' spends (<> [spent]))
      at ProtocolData.SignInStoreCasesWhenDuring
      let issues = ProtocolData.signInStoreCasesRenewalsItemIssues row
          rotation = [("refresh_token", String value) | Just value <- [ProtocolData.signInStoreCasesIssuesRefreshToken issues]]
      pure (200, Object (KM.fromList (("access_token", String (mint (ProtocolData.signInStoreCasesIssuesToken issues))) : rotation)))
    actual <- Issuer.refreshSession options backend (mint <$> ProtocolData.signInStoreCasesRenewalsItemHolding row) (pure now)
    require ("kept renewal gave the wrong token: " ++ show (kind, row)) (actual == (mint <$> ProtocolData.signInStoreCasesRenewalsItemGives row))
    require "kept renewal spent the wrong token or made extra grants" . (== maybe [] (: []) (ProtocolData.signInStoreCasesRenewalsItemSpends row)) =<< readTVarIO spends
    remains <- SignIn.held backend
    require "kept renewal overwrote a competing renewal/sign-out" (remains == (pair <$> ProtocolData.signInStoreCasesRenewalsItemLeaves row))
  ownerOnly <- toJSON <$> ProtocolData.signInStoreOwnerOnly protocol
  names <- toJSON <$> ProtocolData.signInStoreNames protocol
  nativeFileCases root ownerOnly names
  storeLayout (ProtocolData.signInStoreCasesTableLayout table)
  putStrLn "PASS every state-home and kept-renewal case over memory, registry and native file stores"

nativeFileCases :: FilePath -> Value -> Value -> IO ()
nativeFileCases root ownerOnly names = withDirectory $ \directory -> do
  time <- Time.newTime
  store <- Store.newSignInStore (storeOptions time) (directory </> Store.signInFileName)
  let first = held (jwt now "initial" False) "first-refresh"
      kept = Store.entry store "local:main"
  SignIn.keep kept first
  initial <- Store.signIn store "local:main" >>= maybe (ioError (userError "file store lost the sign-in")) pure
  require
    "file store lost issuer/email learned at sign-in"
    (signInIssuer initial == "http://issuer.test" && signInEmail initial == Just "account@example.test")
  let future = object ["futureVersion" .= (3 :: Integer)]
      original = toJSON initial
      extend (Object fields) = Object (KM.insert "futureProperty" future fields)
      extend _ = error "generated SignIn is not an object"
  Bytes.writeFile (Store.path store) (Lazy.toStrict (encode (object ["local:main" .= extend original, "futureEntry" .= future])))
  current <- SignIn.held kept >>= maybe (ioError (userError "extended sign-in was unreadable")) pure
  void (SignIn.renewed kept current (IssuedTokens (jwt now "rotated" False) "rotated-refresh"))
  written <- readStoreFile (Store.path store)
  require "file renewal erased an unknown document member" (member "futureEntry" written == future)
  require "file renewal kept a member SignIn does not name" (optional "futureProperty" (member "local:main" written) == Null)
  renewed <- Store.signIn store "local:main" >>= maybe (ioError (userError "renewal was not kept")) pure
  require "renewal replaced the identity learned at sign-in" (signInEmail renewed == signInEmail initial && signInIssuer renewed == signInIssuer initial)
  noIssuer <- try (SignIn.keep kept (held "not-a-token" "refresh")) :: IO (Either SignInError ())
  require "file store kept an issuerless token" (case noIssuer of Left _ -> True; _ -> False)
  wrongClient <- try (SignIn.keep kept first {storedSessionClientId = "another-client"}) :: IO (Either SignInError ())
  require "file store kept a grant of a different client" (case wrongClient of Left _ -> True; _ -> False)
  nativeOwnerPolicy root ownerOnly store
  nativeLockCases root ownerOnly names store first time
  crossProcessWriters store
  forM_ ["", ".", "..", directory <> "\0bad"] $ \invalid -> do
    refused <- try (Store.newSignInStore (storeOptions time) invalid) :: IO (Either IOException Store.SignInStore)
    require "store accepted a path that names no file" (case refused of Left _ -> True; _ -> False)
  let longDirectory = foldl (</>) (directory </> "Unicode λ 🍎") (replicate 4 (replicate 70 'a'))
  long <- Store.newSignInStore (storeOptions time) (longDirectory </> Store.signInFileName)
  SignIn.keep (Store.entry long "local:long-path") first
  require "native store could not read a long Unicode path" . (== Just first) =<< SignIn.held (Store.entry long "local:long-path")
  files <- listDirectory directory
  require "sign-in writer left a temporary credential file" (not (any (isPrefixOf (Store.signInFileName <> ".tmp")) files))

storeLayout :: [ProtocolData.SignInStoreCasesLayoutItem] -> IO ()
storeLayout layout = do
  require "sign-in store authority has no layout rows" (not (null layout))
  forM_ layout $ \row -> withDirectory $ \directory -> do
    let why = Text.unpack (ProtocolData.signInStoreCasesLayoutItemWhy row)
        original = encodeUtf8 (ProtocolData.signInStoreCasesLayoutItemRead row)
        written = encodeUtf8 <$> ProtocolData.signInStoreCasesLayoutItemWritten row
    time <- Time.newTime
    store <- Store.newSignInStore (storeOptions time) (directory </> Store.signInFileName)
    Bytes.writeFile (Store.path store) original
    forgotten <- try (SignIn.forget (Store.entry store "local:gone")) :: IO (Either IOException ())
    after <- Bytes.readFile (Store.path store)
    files <- listDirectory directory
    case written of
      Just expected -> do
        require ("layout row failed (" ++ why ++ "): " ++ show forgotten) (isRight forgotten)
        require ("layout row wrote another text (" ++ why ++ "): " ++ show after) (after == expected)
      Nothing -> do
        kept <- try (SignIn.keep (Store.entry store "local:gone") (held (jwt now "layout" False) "layout-refresh")) :: IO (Either IOException ())
        afterKeep <- Bytes.readFile (Store.path store)
        filesAfterKeep <- listDirectory directory
        forM_ [("forget", forgotten, after, files), ("keep", kept, afterKeep, filesAfterKeep)] $ \(change, outcome, text, names) -> do
          require ("layout row's " ++ change ++ " was not refused (" ++ why ++ ")") (isLeft outcome)
          require ("layout row's " ++ change ++ " wrote over its file (" ++ why ++ "): " ++ show text) (text == original)
          require ("layout row's " ++ change ++ " left a temporary file (" ++ why ++ "): " ++ show names) (not (any (isPrefixOf (Store.signInFileName <> ".tmp")) names))
        readBack <- try (SignIn.held (Store.entry store "local:gone")) :: IO (Either IOException (Maybe StoredSession))
        require ("layout row's read was not refused (" ++ why ++ "): " ++ show readBack) (isLeft readBack)

-- | [act] given a file that holds [table]'s JSON: how a peer is given a table.
withTableFile :: Value -> (FilePath -> IO result) -> IO result
withTableFile table = bracket make removeFile
  where
    make = do
      parent <- getTemporaryDirectory
      (name, handle) <- openBinaryTempFile parent "xynolog-haskell-table.json"
      Lazy.hPut handle (encode table)
      hClose handle
      pure name

nativeOwnerPolicy :: FilePath -> Value -> Store.SignInStore -> IO ()
nativeOwnerPolicy root ownerOnly store = withTableFile ownerOnly $ \ownerOnlyFile -> do
  (exit, _, failure) <-
    readProcessWithExitCode
      python
      [ root </> "haskell/sdk/test/store-owner-policy.py",
        ownerOnlyFile,
        takeDirectory (Store.path store),
        Store.path store
      ]
      ""
  require ("native owner policy differs: " ++ failure) (exit == ExitSuccess)

nativeLockCases :: FilePath -> Value -> Value -> Store.SignInStore -> StoredSession -> Time.ControlledTime -> IO ()
nativeLockCases root ownerOnly names store credential time = withTableFile ownerOnly $ \ownerOnlyFile -> withTableFile names $ \namesFile -> do
  let command =
        ( proc
            python
            [ "-u",
              root </> "haskell/sdk/test/store-lock-peer.py",
              takeDirectory (Store.path store),
              ownerOnlyFile,
              namesFile
            ]
        )
          { std_in = CreatePipe,
            std_out = CreatePipe
          }
  withCreateProcess command $ \input output _ process -> case (input, output) of
    (Just send, Just receive) -> do
      hGetLine receive >>= require "native lock peer could not acquire the protocol lock" . (== "held")
      blocked <- async (SignIn.keep (Store.entry store "local:blocked") credential)
      Time.settle
      state <- poll blocked
      require "native writer did not respect another process's lock" (case state of Nothing -> True; _ -> False)
      cancel blocked
      Time.advance time 1000000000
      require "cancelled lock waiter wrote a credential" . (== Nothing) =<< Store.signIn store "local:blocked"
      hPutStrLn send "release"
      hFlush send
      waitForProcess process >>= require "native lock peer failed" . (== ExitSuccess)
      SignIn.keep (Store.entry store "local:after-lock") credential
    _ -> ioError (userError "native peer pipes were not created")

crossProcessWriters :: Store.SignInStore -> IO ()
crossProcessWriters store = do
  executable <- getExecutablePath
  environment <- getEnvironment
  let start index = do
        let key = "local:writer-" <> show index
            child =
              (proc executable ["--store-writer", Store.path store, key])
                { env =
                    Just
                      ( ("HPCTIXFILE", takeDirectory (Store.path store) </> ("writer-" <> show index <> ".tix"))
                          : filter ((/= "HPCTIXFILE") . fst) environment
                      )
                }
        withCreateProcess child $ \_ _ _ process -> waitForProcess process >>= require "native writer process failed" . (== ExitSuccess)
  mapConcurrently_ start [1 :: Integer .. 4]
  values <- Store.signIns store
  forM_ [1 :: Integer .. 4] $ \index -> require "a process lost another stack's stored grant" (Map.member ("local:writer-" <> Text.pack (show index)) values)

-- The integration peer supplies a real interruptible clock at its application
-- boundary; it exercises native process exclusion rather than a timing table.
storeWriter :: FilePath -> Text -> IO ()
storeWriter filename key = do
  let clock =
        Retry.RetryOptions
          (fromIntegral <$> getMonotonicTimeNSec)
          (\due -> do current <- fromIntegral <$> getMonotonicTimeNSec; when (due > current) (threadDelay (fromInteger ((due - current + 999) `div` 1000))))
          (pure 0)
  store <- Store.newSignInStore (Store.SignInStoreOptions clock 10 getCurrentTime) filename
  instant <- realToFrac <$> getPOSIXTime
  SignIn.keep (Store.entry store key) (held (jwt instant key False) ("refresh-" <> key))
