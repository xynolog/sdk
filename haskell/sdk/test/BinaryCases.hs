{-# LANGUAGE OverloadedStrings #-}

-- | Every case of json/binary-cases.json: the text a Binary is held as in
-- JSON. Each case's text is the data of a ResourceRepresentation read as the
-- SDK reads one: a case with bytes is read as them, and one without is
-- refused, its data malformed. Each case's bytes are written as its text.
module BinaryCases (binaryCases) where

import Control.Monad (forM_, unless, when)
import Data.Aeson (Result (..), Value (..), eitherDecodeStrict', fromJSON, object, toJSON, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.Foldable (toList)
import Data.Text (Text)
import Data.Text qualified as Text
import Numeric (readHex)
import System.FilePath ((</>))
import Xynolog.Internal.Required qualified as Required
import Xynolog.Types (Binary (..), Fault (..), FrameRefusalReason (..), ResourceRepresentation (..))

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

member :: Text -> Value -> Value
member name (Object fields) = maybe (error ("a binary case states no " ++ Text.unpack name)) id (KM.lookup (Key.fromText name) fields)
member _ _ = error "a binary case is not an object"

text :: Value -> Text
text (String held) = held
text other = error ("a binary case's member is not a text: " ++ show other)

-- | The bytes a case states in hexadecimal, two digits to a byte.
bytesOf :: Text -> Bytes.ByteString
bytesOf = Bytes.pack . map byte . Text.words
  where
    byte digits = case readHex (Text.unpack digits) of
      [(value, "")] -> value
      _ -> error ("a binary case's byte is not hexadecimal: " ++ Text.unpack digits)

-- | A ResourceRepresentation's JSON, whose data is @data'@.
representationOf :: Value -> Value
representationOf data' = object ["data" .= data', "contentType" .= ("application/octet-stream" :: Text)]

binaryCases :: FilePath -> IO ()
binaryCases root = do
  table <- Bytes.readFile (root </> "protocol/specs/src" </> "json/binary-cases.json") >>= either (ioError . userError) pure . eitherDecodeStrict'
  rows <- case member "cases" table of Array cases -> pure (toList cases); _ -> ioError (userError "binary cases is not an array")
  when (null rows) (ioError (userError "binary-cases.json states no case"))
  forM_ rows $ \row -> do
    let why = Text.unpack (text (member "why" row))
        written = member "text" row
        value = representationOf written
        read' = fromJSON value :: Result ResourceRepresentation
    case member "bytes" row of
      Null -> do
        let fault = Required.faultOf "ResourceRepresentation" value
        require (why ++ ": " ++ show written ++ " has the fault " ++ show fault) (fault == Just (Fault "data" FrameRefusalReasonMalformed))
        require (why ++ ": " ++ show written ++ " is read") (case read' of Error _ -> True; Success _ -> False)
      hexadecimal -> do
        let bytes = bytesOf (text hexadecimal)
        case read' of
          Error problem -> ioError (userError (why ++ ": " ++ show written ++ " is refused: " ++ problem))
          Success representation ->
            require (why ++ ": " ++ show written ++ " is read as " ++ show (binaryValue (resourceRepresentationData representation))) (binaryValue (resourceRepresentationData representation) == bytes)
        let wire = toJSON (ResourceRepresentation (Binary bytes) "application/octet-stream")
        require (why ++ ": " ++ show bytes ++ " is written " ++ show (member "data" wire)) (member "data" wire == written)
  putStrLn "PASS every binary case, each text read and each run of bytes written as its case states"
