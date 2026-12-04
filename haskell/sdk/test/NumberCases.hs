{-# LANGUAGE OverloadedStrings #-}

-- | Every case of json/number-cases.json, read as the case states it and
-- written as the wire writes it, byte for byte: as a `number` member, through
-- the model that holds it, and as a member a frame's open payload carries
-- without naming it, through the stream's reader of a frame. A number beyond
-- the greatest double has no JSON text: written as a `number` member it is
-- refused, an emit of a payload holding one fails in its call and sends
-- nothing, and the stream refuses a frame holding one.
module NumberCases (numberCases) where

import Control.Exception (bracket, try)
import Control.Monad (forM_, unless, when)
import Data.Aeson (Value (..), eitherDecodeStrict')
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Char8 qualified as Char8
import Data.ByteString.Lazy qualified as Lazy
import Data.Foldable (toList)
import Data.IORef (modifyIORef', newIORef, readIORef)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import System.FilePath ((</>))
import Xynolog.Channels (channelNames)
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..))
import Xynolog.Internal.ReadJson (readJson)
import Xynolog.Internal.StreamFrame (ReadFrame (..), readFrame)
import Xynolog.Transport qualified as Transport
import Xynolog.Types (BusFrame (..), BusFramePayload (..), FrameRefusal (..), FrameRefusalReason (..), JobProgress (..))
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
holds :: Text -> Text -> Either Text Lazy.ByteString -> Bytes.ByteString -> IO ()
holds why asRead (Left refusal) _ = ioError (userError (Text.unpack why ++ ": " ++ Text.unpack asRead ++ " was refused: " ++ Text.unpack refusal))
holds why asRead (Right written) expected =
  unless
    (wire == expected)
    (ioError (userError (Text.unpack why ++ ": " ++ Text.unpack asRead ++ " was written " ++ Char8.unpack wire ++ ", not " ++ Char8.unpack expected)))
  where
    wire = Lazy.toStrict written

-- | Fails unless what was written was refused as no JSON number.
refused :: String -> Either Text Lazy.ByteString -> IO ()
refused what (Left refusal) = unless (refusal == "1e+400 is no JSON number") (ioError (userError (what ++ " was refused as " ++ Text.unpack refusal)))
refused what (Right written) = ioError (userError (what ++ " holding 1e400 was written " ++ Char8.unpack (Lazy.toStrict written)))

-- | @1e400@, a `number` member a caller builds, is refused by the writer;
-- a frame whose payload carries it is refused by the stream, as one whose
-- exponent is past any the greatest double reaches is, which is refused
-- without being expanded, and as the least text past the greatest double
-- is. A number below the least positive double is a number, and its frame
-- is delivered.
pastTheGreatestDouble :: IO ()
pastTheGreatestDouble = do
  refused
    "a number member"
    ( wireJson
        JobProgress
          { jobProgressPercentage = 1e400,
            jobProgressMessage = Nothing,
            jobProgressAnnotationId = Nothing,
            jobProgressCurrent = Nothing,
            jobProgressProcessed = Nothing,
            jobProgressTotal = Nothing,
            jobProgressEntitiesFound = Nothing,
            jobProgressEntitiesExpected = Nothing,
            jobProgressEntitiesEmitted = Nothing,
            jobProgressCompletedItems = Nothing,
            jobProgressRequestParams = Nothing
          }
    )
  forM_ ["1e400", "-1e400", "1e1000000000", "1.7976931348623159e308"] $ \number ->
    case readFrame ("{\"channel\":\"job:report-progress\",\"payload\":" <> carriedOf number <> "}") of
      Refused refusal
        | refusal == FrameRefusal "job:report-progress" "payload.carried" FrameRefusalReasonMalformed Nothing Nothing Nothing -> pure ()
      unread -> ioError (userError ("the frame carrying " ++ Text.unpack number ++ " was not refused: " ++ show unread))
  case readFrame ("{\"channel\":\"job:report-progress\",\"payload\":" <> carriedOf "1e-400" <> "}") of
    Accepted _ -> pure ()
    unread -> ioError (userError ("the frame carrying 1e-400 was not delivered: " ++ show unread))

-- | An emit of a payload carrying @1e400@ fails in its call with the
-- transport's error, and its carrier is handed nothing.
emitPastTheGreatestDouble :: IO ()
emitPastTheGreatestDouble = do
  sent <- newIORef (0 :: Int)
  let send _ = modifyIORef' sent (+ 1) >> pure Nothing
  bracket (Transport.newTransport (Transport.TransportOptions "local://number-cases" (Set.fromList channelNames) send (pure ()))) (Transport.dispose . fst) $ \(carrier, _) -> do
    outcome <- try (Transport.emit carrier (BusFrame "job:report-progress" Nothing (BusFramePayload (KM.singleton "carried" (Number 1e400))) Nothing))
    case outcome of
      Left failure
        | failure == TransportError Code.TransportError "1e+400 is no JSON number" Nothing Nothing -> pure ()
        | otherwise -> ioError (userError ("an emit of 1e400 failed as " ++ show failure))
      Right _ -> ioError (userError "an emit of 1e400 was not refused")
    handed <- readIORef sent
    unless (handed == 0) (ioError (userError "an emit of 1e400 was handed to its carrier"))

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
    progress <- either (\problem -> ioError (userError (Text.unpack why ++ ": " ++ problem))) pure (readJson (progressOf asRead) :: Either String JobProgress)
    holds why asRead (wireJson progress) (progressOf written)
    frame <- case readFrame ("{\"channel\":\"job:report-progress\",\"payload\":" <> carriedOf asRead <> "}") of
      Accepted frame -> pure frame
      unread -> ioError (userError (Text.unpack why ++ ": the frame carrying " ++ Text.unpack asRead ++ " was not read: " ++ show unread))
    holds why asRead (wireJson (busFramePayload frame)) (encodeUtf8 (carriedOf written))
  putStrLn ("PASS json/number-cases.json: " ++ show (length cases) ++ " numbers written as ECMA-262 writes them, as a number member and as a member an open payload carries")
  pastTheGreatestDouble
  emitPastTheGreatestDouble
  putStrLn "PASS a number beyond the greatest double is refused as a number member, an emit of one sends nothing, and the stream refuses a frame holding one"
