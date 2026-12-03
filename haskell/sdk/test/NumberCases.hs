{-# LANGUAGE OverloadedStrings #-}

-- | Every case of json/number-cases.json, read as the case states it and
-- written as the wire writes it, byte for byte: as a `number` member, through
-- the model that holds it, and as a member a frame's open payload carries
-- without naming it, through the stream's reader of a frame.
module NumberCases (numberCases) where

import Control.Monad (forM_, unless, when)
import Data.Aeson (Value (..), eitherDecodeStrict')
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Char8 qualified as Char8
import Data.ByteString.Lazy qualified as Lazy
import Data.Foldable (toList)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import System.FilePath ((</>))
import Xynolog.Internal.StreamFrame (ReadFrame (..), readFrame)
import Xynolog.Types (BusFrame (..), JobProgress)
import Xynolog.WireJson (wireJson)

readTable :: FilePath -> FilePath -> IO Value
readTable root name = Bytes.readFile (root </> "protocol/specs/src" </> name) >>= either (ioError . userError) pure . eitherDecodeStrict'

stated :: Text -> Value -> IO Text
stated name (Object fields) = case KM.lookup (Key.fromText name) fields of
  Just (String text) -> pure text
  _ -> ioError (userError ("a number case states no " ++ Text.unpack name))
stated _ _ = ioError (userError "a number case is not an object")

-- | A JobProgress whose `percentage`, its one member, is the number given.
progressOf :: Text -> Bytes.ByteString
progressOf number = "{\"percentage\":" <> encodeUtf8 number <> "}"

-- | A frame's payload whose one member, `carried`, no shape names.
carriedOf :: Text -> Text
carriedOf number = "{\"carried\":" <> number <> "}"

-- | Fails unless the number read as @asRead@ was written as @expected@.
holds :: Text -> Text -> Bytes.ByteString -> Bytes.ByteString -> IO ()
holds why asRead wire expected =
  unless
    (wire == expected)
    (ioError (userError (Text.unpack why ++ ": " ++ Text.unpack asRead ++ " was written " ++ Char8.unpack wire ++ ", not " ++ Char8.unpack expected)))

numberCases :: FilePath -> IO ()
numberCases root = do
  table <- readTable root "json/number-cases.json"
  cases <- case table of
    Object fields | Just (Array rows) <- KM.lookup "cases" fields -> pure (toList rows)
    _ -> ioError (userError "json/number-cases.json states no cases")
  when (null cases) (ioError (userError "json/number-cases.json states no cases"))
  forM_ cases $ \row -> do
    why <- stated "why" row
    asRead <- stated "read" row
    written <- stated "written" row
    progress <- either (\problem -> ioError (userError (Text.unpack why ++ ": " ++ problem))) pure (eitherDecodeStrict' (progressOf asRead) :: Either String JobProgress)
    holds why asRead (Lazy.toStrict (wireJson progress)) (progressOf written)
    frame <- case readFrame ("{\"channel\":\"job:report-progress\",\"payload\":" <> carriedOf asRead <> "}") of
      Accepted frame -> pure frame
      unread -> ioError (userError (Text.unpack why ++ ": the frame carrying " ++ Text.unpack asRead ++ " was not read: " ++ show unread))
    holds why asRead (Lazy.toStrict (wireJson (busFramePayload frame))) (encodeUtf8 (carriedOf written))
  putStrLn ("PASS json/number-cases.json: " ++ show (length cases) ++ " numbers written as ECMA-262 writes them, as a number member and as a member an open payload carries")
