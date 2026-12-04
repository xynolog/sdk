{-# LANGUAGE OverloadedStrings #-}

-- | The launcher-compatible tokens.json store. Reads see whole documents;
-- every change holds tokens.lock through an atomic sibling-file replacement.
module Xynolog.SignInStore
  ( SignInStore,
    SignInStoreOptions (..),
    newSignInStore,
    path,
    signInFileName,
    stateDirectory,
    thisSystem,
    signIns,
    signIn,
    entry,
  )
where

import Control.Concurrent.MVar
import Control.Exception (IOException, bracketOnError, catch, finally, throwIO)
import Control.Monad (unless, when)
import Crypto.Random (getRandomBytes)
import Data.Aeson (Object, Result (..), Value (..), fromJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Base64.URL qualified as Base64
import Data.ByteString.Builder qualified as Builder
import Data.ByteString.Char8 qualified as Char8
import Data.ByteString.Lazy qualified as Lazy
import Data.Char (intToDigit, ord)
import Data.Foldable (toList)
import Data.List (intersperse, sortOn)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf16BE)
import Data.Time (UTCTime, defaultTimeLocale, formatTime)
import Data.Time.Clock.POSIX (posixSecondsToUTCTime, utcTimeToPOSIXSeconds)
import Data.Time.Format.ISO8601 (iso8601ParseM)
import System.Directory (createDirectoryIfMissing, removeFile, renameFile)
import System.FilePath (takeDirectory, takeFileName, (</>))
import System.FilePath.Posix qualified as Posix
import System.FilePath.Windows qualified as Windows
import System.IO (IOMode (WriteMode), hClose, hFlush, hIsClosed, openBinaryFile)
import System.IO.Error (isDoesNotExistError)
import System.Info qualified as System
import Xynolog.ErrorCodes (SignInCode (SignInExchange))
import Xynolog.Errors (SignInError (..))
import Xynolog.Internal.Generated.OAuth qualified as OAuth
import Xynolog.Internal.Generated.SignInStore (signInFileName)
import Xynolog.Internal.Generated.SignInStore qualified as Policy
import Xynolog.Internal.NativeStore qualified as Native
import Xynolog.Internal.ReadJson (readJson)
import Xynolog.Internal.SignIn qualified as SignIn
import Xynolog.Retry qualified as Retry
import Xynolog.Tokens qualified as Tokens
import Xynolog.Types (AccessToken (..), SignIn (..), StoredSession (..), System (..))
import Xynolog.WireJson (wireJson)

data SignInStoreOptions = SignInStoreOptions
  { signInStoreTime :: Retry.RetryOptions,
    -- | A positive interval on the caller's clock between nonblocking attempts.
    signInStoreLockRetryMs :: Integer,
    signInStoreWallNow :: IO UTCTime
  }

data SignInStore = SignInStore SignInStoreOptions FilePath (MVar ())

newSignInStore :: SignInStoreOptions -> FilePath -> IO SignInStore
newSignInStore options filename = do
  when
    (null filename || '\0' `elem` filename || takeFileName filename `elem` ["", ".", ".."])
    (ioError (userError "The sign-in store needs a named file path"))
  when (signInStoreLockRetryMs options <= 0) (ioError (userError "Sign-in lock retry interval must be positive"))
  SignInStore options filename <$> newMVar ()

path :: SignInStore -> FilePath
path (SignInStore _ filename _) = filename

-- | No environment is read: the caller supplies its standard directory values.
-- A missing home is an absence even when a platform-specific directory is set.
stateDirectory :: System -> Maybe FilePath -> Maybe FilePath -> Maybe FilePath -> Maybe FilePath
stateDirectory system home xdg local = do
  base <- nonempty home
  pure $ case system of
    SystemMacos -> foldl (Posix.</>) base ["Library", "Application Support", "xynolog"]
    SystemWindows -> maybe (foldl (Windows.</>) base ["AppData", "Local", "xynolog"]) (Windows.</> "xynolog") (nonempty local)
    SystemOther -> maybe (foldl (Posix.</>) base [".local", "state", "xynolog"]) (Posix.</> "xynolog") (nonempty xdg)
  where
    nonempty value = value >>= \text -> if null text then Nothing else Just text

thisSystem :: System
thisSystem = case System.os of "darwin" -> SystemMacos; "mingw32" -> SystemWindows; _ -> SystemOther

readDocument :: SignInStore -> IO Object
readDocument store = do
  content <-
    (Just <$> Bytes.readFile (path store)) `catch` \failure ->
      if isDoesNotExistError failure then pure Nothing else throwIO (failure :: IOException)
  case content of
    Nothing -> pure KM.empty
    Just bytes -> case readJson bytes of
      Right (Object document) -> case storeText (Object document) of
        Right _ -> pure document
        Left refused -> ioError (userError ("The sign-in store is not a JSON document: " <> Text.unpack refused <> "; it was not changed"))
      _ -> ioError (userError "The sign-in store is not a JSON object; it was not changed")

record :: Value -> Maybe SignIn
record value = case fromJSON value of
  Success parsed | validDate (signInObtainedAt parsed) && maybe True validDate (signInExpiresAt parsed) -> Just parsed
  _ -> Nothing
  where
    validDate text = case iso8601ParseM (Text.unpack text) :: Maybe UTCTime of Just _ -> True; _ -> False

signIns :: SignInStore -> IO (Map.Map Text SignIn)
signIns store = Map.fromList . map (\(key, value) -> (Key.toText key, value)) . KM.toList . KM.mapMaybe record <$> readDocument store

signIn :: SignInStore -> Text -> IO (Maybe SignIn)
signIn store key = (>>= record) . KM.lookup (Key.fromText key) <$> readDocument store

change :: SignInStore -> (Object -> IO (Maybe Object, result)) -> IO result
change store@(SignInStore options filename turn) transform = withMVar turn $ \() -> do
  let directory = takeDirectory filename
  createDirectoryIfMissing True directory
  Native.withLock (signInStoreTime options) (signInStoreLockRetryMs options) (directory </> Policy.signInLockName) $ do
    Native.ownerOnly directory
    document <- readDocument store
    (next, result) <- transform document
    mapM_ (writeDocument store) next
    pure result

writeDocument :: SignInStore -> Object -> IO ()
writeDocument store document = do
  text <- either (ioError . userError . Text.unpack) pure (storeText (Object document))
  -- Named here, not by openBinaryTempFile: on Windows that names its file with
  -- GetTempFileNameW, which refuses a directory longer than MAX_PATH.
  suffix <- Char8.unpack . Base64.encodeUnpadded <$> (getRandomBytes 16 :: IO Bytes.ByteString)
  let temporary = path store <> ".tmp" <> suffix
      cleanup handle = do
        closed <- hIsClosed handle
        (unless closed (hClose handle))
          `finally` ( removeFile temporary `catch` \failure ->
                        if isDoesNotExistError failure then pure () else throwIO (failure :: IOException)
                    )
  bracketOnError (openBinaryFile temporary WriteMode) cleanup $ \handle -> do
    Native.fileMode temporary
    Lazy.hPut handle text
    hFlush handle
    hClose handle
    renameFile temporary (path store)

-- | The store's text, as every Xynolog SDK writes it and as JavaScript's
-- @JSON.stringify(value, null, 2)@ lays it out: numbers as 'wireJson' writes
-- them; strings as 'stringText' writes them; each object's members sorted by
-- key at every depth, by UTF-16 code unit as RFC 8785 sorts them; each
-- member and item on its own line indented two spaces a level,
-- @"key": value@; and one newline at the end. A document holding a number
-- 'wireJson' refuses is refused, and nothing is written; a read of a file
-- holding one fails, as a file that is not a JSON object does.
storeText :: Value -> Either Text Lazy.ByteString
storeText value = (\written -> Builder.toLazyByteString (written <> Builder.char7 '\n')) <$> indented 0 value

indented :: Int -> Value -> Either Text Builder.Builder
indented depth (Object members)
  | not (KM.null members) =
      block depth '{' '}' <$> traverse (\(name, member) -> (\written -> stringText (Key.toText name) <> Builder.string7 ": " <> written) <$> indented (depth + 1) member) (sortOn (encodeUtf16BE . Key.toText . fst) (KM.toList members))
indented depth (Array items)
  | not (null items) = block depth '[' ']' <$> traverse (indented (depth + 1)) (toList items)
indented _ (String text) = Right (stringText text)
indented _ value = Builder.lazyByteString <$> wireJson value

-- | A string as @JSON.stringify@ writes it: only the quotation mark, the
-- backslash and the control characters escaped, each by its short escape
-- where JSON has one and otherwise in lower-case hex; DEL, U+2028 and every
-- other character raw. aeson writes a backspace and a form feed in hex.
stringText :: Text -> Builder.Builder
stringText text = Builder.char7 '"' <> foldMap escaped (Text.unpack text) <> Builder.char7 '"'
  where
    escaped '"' = Builder.string7 "\\\""
    escaped '\\' = Builder.string7 "\\\\"
    escaped '\b' = Builder.string7 "\\b"
    escaped '\f' = Builder.string7 "\\f"
    escaped '\n' = Builder.string7 "\\n"
    escaped '\r' = Builder.string7 "\\r"
    escaped '\t' = Builder.string7 "\\t"
    escaped character
      | character < ' ' = Builder.string7 ("\\u00" ++ map intToDigit [ord character `div` 16, ord character `mod` 16])
      | otherwise = Builder.charUtf8 character

block :: Int -> Char -> Char -> [Builder.Builder] -> Builder.Builder
block depth opening closing entries =
  Builder.char7 opening <> mconcat (intersperse (Builder.char7 ',') (map (newline (depth + 1) <>) entries)) <> newline depth <> Builder.char7 closing
  where
    newline level = Builder.char7 '\n' <> Builder.string7 (replicate (2 * level) ' ')

asStored :: SignIn -> Maybe StoredSession
asStored value = do
  refresh <- signInRefreshToken value
  if Text.null refresh
    then Nothing
    else
      pure
        (StoredSession {storedSessionAccess = (signInToken value), storedSessionClientId = OAuth.scriptClientId, storedSessionPersonKey = Nothing, storedSessionRefresh = refresh, storedSessionRevocationEndpoint = (signInRevocationEndpoint value), storedSessionTokenEndpoint = (signInTokenEndpoint value)})

writtenTimes :: SignInStoreOptions -> Text -> IO (Text, Maybe Text)
writtenTimes options access = do
  now <- signInStoreWallNow options
  let format = Text.pack . formatTime defaultTimeLocale "%Y-%m-%dT%H:%M:%SZ"
      expiry = format . posixSecondsToUTCTime . fromInteger . floor <$> Tokens.tokenExpiry access
      obtained = format (posixSecondsToUTCTime (fromInteger (floor (utcTimeToPOSIXSeconds now))))
  pure (obtained, expiry)

stamp :: SignInStoreOptions -> SignIn -> Text -> Text -> IO SignIn
stamp options before access refresh = do
  (obtained, expiry) <- writtenTimes options access
  pure before {signInToken = AccessToken access, signInRefreshToken = Just refresh, signInObtainedAt = obtained, signInExpiresAt = expiry}

entry :: SignInStore -> Text -> SignIn.KeptSignIn
entry store@(SignInStore options _ _) identity =
  SignIn.KeptSignIn
    (signIn store identity >>= pure . (>>= asStored))
    ( \held -> do
        unless
          (storedSessionClientId held == OAuth.scriptClientId)
          (throwIO (SignInError SignInExchange "The launcher store keeps only grants of the script client" Nothing))
        issuer <- case Tokens.textClaim (accessTokenValue (storedSessionAccess held)) "iss" of
          Just value | not (Text.null value) -> pure value
          _ -> throwIO (SignInError SignInExchange "The sign-in was not kept: its token names no issuer" Nothing)
        change store $ \document -> do
          (obtained, expiry) <- writtenTimes options (accessTokenValue (storedSessionAccess held))
          let written =
                SignIn {signInEmail = (Tokens.textClaim (accessTokenValue (storedSessionAccess held)) "email"), signInExpiresAt = expiry, signInIssuer = issuer, signInObtainedAt = obtained, signInRefreshToken = (Just (storedSessionRefresh held)), signInRevocationEndpoint = (storedSessionRevocationEndpoint held), signInToken = (storedSessionAccess held), signInTokenEndpoint = (storedSessionTokenEndpoint held)}
          pure (Just (KM.insert (Key.fromText identity) (toJSON written) document), ())
    )
    ( \before issued -> change store $ \document -> do
        let current = KM.lookup (Key.fromText identity) document >>= record
        case current of
          Nothing -> pure (Nothing, Nothing)
          Just original -> case SignIn.rotation (asStored original) before issued of
            SignIn.Gone -> pure (Nothing, Nothing)
            SignIn.AlreadyRenewed access -> pure (Nothing, Just access)
            SignIn.WriteTokens next -> do
              written <- stamp options original (accessTokenValue (storedSessionAccess next)) (storedSessionRefresh next)
              pure (Just (KM.insert (Key.fromText identity) (toJSON written) document), Just (accessTokenValue (storedSessionAccess next)))
    )
    ( change store $ \document ->
        pure
          ( if KM.member (Key.fromText identity) document
              then Just (KM.delete (Key.fromText identity) document)
              else Nothing,
            ()
          )
    )
    (const (pure Nothing))
    -- The launcher's document has no place for a person.
    (\_ _ -> pure False)
