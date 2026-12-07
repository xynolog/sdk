{-# LANGUAGE OverloadedStrings #-}

module TokenStorageCases (tokenStorageCases) where

import Control.Concurrent.Async (replicateConcurrently_)
import Control.Monad (forM_, unless)
import Data.Aeson (Value (..), encode, object, toJSON, (.=))
import Data.ByteString.Base64.URL qualified as Base64
import Data.ByteString.Lazy qualified as Lazy
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8)
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.SessionStorage qualified as Storage
import Xynolog.Tokens qualified as Tokens

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

jwt :: Value -> Text
jwt values = "e30." <> decodeUtf8 (Base64.encodeUnpadded (Lazy.toStrict (encode values))) <> "."

tokenStorageCases :: FilePath -> IO ()
tokenStorageCases protocol = do
  table <- ProtocolData.sessionCases protocol
  forM_ (ProtocolData.sessionCasesTableRefreshSchedule table) $ \row -> do
    let now = fromInteger (ProtocolData.sessionCasesRefreshScheduleItemNow row)
        expected = fromInteger <$> ProtocolData.sessionCasesRefreshScheduleItemDelay row
    token <- case (ProtocolData.sessionCasesRefreshScheduleItemClaims row, ProtocolData.sessionCasesRefreshScheduleItemToken row) of
      (Just claims, Nothing) -> pure (jwt (toJSON claims))
      (Nothing, Just value) -> pure value
      _ -> ioError (userError "schedule case needs claims or a token")
    require "token renewal schedule differs from the shared table" (Tokens.refreshDelay token now == expected)
  forM_ (ProtocolData.sessionCasesTableTokenExpiry table) $ \row -> do
    let token = ProtocolData.sessionCasesTokenExpiryItemToken row
        expiry = fromInteger <$> ProtocolData.sessionCasesTokenExpiryItemExp row
    require "token expiry differs from the shared table" (Tokens.tokenExpiry token == expiry)
    case expiry of
      Nothing -> require "an unreadable expiry was treated as usable" (Tokens.isTokenExpired token 0)
      Just instant -> do
        require "a future token was treated as expired" (not (Tokens.isTokenExpired token (instant - 1)))
        require "expiry equality differs from the shared helpers" (not (Tokens.isTokenExpired token instant))
        require "a past token was treated as usable" (Tokens.isTokenExpired token (instant + 1))
  let name = "Zoë λ O’Connor"
      custom = jwt (object ["note" .= (name :: Text), "other" .= (3 :: Integer), "exp" .= (0 :: Integer)])
  require "a Unicode textual claim did not survive base64url" (Tokens.textClaim custom "note" == Just name)
  require "a nontext claim was given words" (Tokens.textClaim custom "other" == Nothing)
  require "a missing claim was fabricated" (Tokens.textClaim custom "missing" == Nothing)
  require "zero exp was read as a time" (Tokens.tokenExpiry custom == Nothing)
  storage <- Storage.newMemoryStorage
  replicateConcurrently_ 200 (Storage.update storage "shared" (\previous -> (Just (maybe "x" (<> "x") previous), ())))
  value <- Storage.get storage "shared"
  require "atomic memory storage lost a concurrent writer" (fmap Text.length value == Just 200)
  prior <- Storage.update storage "shared" (\previous -> (Nothing, previous))
  require "atomic storage did not return the value it changed" (fmap Text.length prior == Just 200)
  Storage.set storage "another" "retained"
  Storage.delete storage "shared"
  require "memory storage removed another key" . (== Just "retained") =<< Storage.get storage "another"
  require "memory storage kept a deleted value" . (== Nothing) =<< Storage.get storage "shared"
  release <- Storage.subscribe storage (\_ _ -> ioError (userError "one-context storage reported an external write"))
  require "one-context storage claimed an external subscription" (maybe True (const False) release)
  putStrLn "PASS every token-expiry/renewal helper case, UTF-8/base64url text claims and atomic memory storage"
