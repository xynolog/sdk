{-# LANGUAGE OverloadedStrings #-}

-- | Every case of json/number-cases.json: a `number` member read as the case
-- states it, through the model that holds it, and written as the wire writes
-- it, byte for byte.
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
import Xynolog.Internal.Codec (wireJson)
import Xynolog.Types (JobProgress)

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
    let wire = Lazy.toStrict (wireJson progress)
    unless
      (wire == progressOf written)
      (ioError (userError (Text.unpack why ++ ": " ++ Text.unpack asRead ++ " was written " ++ Char8.unpack wire ++ ", not " ++ Text.unpack written)))
  putStrLn ("PASS json/number-cases.json: " ++ show (length cases) ++ " numbers written as ECMA-262 writes them")
