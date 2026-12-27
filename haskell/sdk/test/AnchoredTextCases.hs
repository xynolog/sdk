{-# LANGUAGE OverloadedStrings #-}

-- | A resource's anchored text, chosen, read and unpacked: every case of Protocol's text/anchored-text-cases.json and
-- text/unpack-cases.json, and what a read does when the file a description names is not there, or holds other bytes.
module AnchoredTextCases (anchoredTextCases) where

import Control.Concurrent.STM
import Control.Exception (bracket, throwIO, try)
import Control.Monad (forM_, unless)
import Crypto.Hash (Digest, SHA256, hash)
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON, object, toJSON, (.=))
import Data.ByteString qualified as Bytes
import Data.Maybe (maybeToList)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import System.Timeout (timeout)
import Xynolog.Browse qualified as Browse
import Xynolog.Bus qualified as Bus
import Xynolog.Channels qualified as Channel
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..))
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Resources qualified as Resources
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

decode :: (FromJSON value) => Value -> IO value
decode value = case fromJSON value of Error message -> ioError (userError message); Success result -> pure result

sumOf :: Bytes.ByteString -> Text
sumOf bytes = Text.pack (show (hash bytes :: Digest SHA256))

noTextLayer, encrypted :: Bytes.ByteString
noTextLayer = "{\"declined\":\"no-text-layer\"}"
encrypted = "{\"declined\":\"encrypted\"}"

-- | What a file that is no anchored text is refused with.
notOne :: Text -> TransportError
notOne why = TransportError Code.TransportError ("The file is not an anchored text: " <> why) Nothing Nothing

unpackCases :: FilePath -> IO ()
unpackCases protocol = do
  table <- ProtocolData.textUnpackCases protocol
  forM_ (ProtocolData.textUnpackCasesTableCases table) $ \row -> case row of
    ProtocolData.TextUnpackCasesCasesItemUnpacked stated -> do
      let found = Resources.unpackAnchoredText (encodeUtf8 (ProtocolData.textUnpackCasesUnpackedPacked stated))
      -- What the file does not say is absent from what is written.
      require ("a file was unpacked otherwise: " ++ show (row, found)) ((toJSON <$> found) == Right (ProtocolData.textUnpackCasesUnpackedUnpacked stated))
    ProtocolData.TextUnpackCasesCasesItemRefused stated -> do
      let found = Resources.unpackAnchoredText (encodeUtf8 (ProtocolData.textUnpackCasesRefusedPacked stated))
      require
        ("a file was not refused, or not as none: " ++ show (row, found))
        (either (\refused -> transportErrorCode refused == Code.TransportError && "The file is not an anchored text: " `Text.isPrefixOf` transportErrorMessage refused) (const False) found)
  forM_
    [ ("no text at all", "it is no JSON"),
      -- A byte that no UTF-8 has, inside a string of what is JSON otherwise.
      ("{\"declined\":\"" <> Bytes.pack [0xff] <> "\"}", "it is no JSON"),
      ("{\"text\":\"Ada\",\"lines\":[]}", "it has no `method`"),
      ( "{\"text\":\"Ada\",\"lines\":[{\"p\":1,\"y\":0,\"h\":1,\"words\":[[0,1,0,3]]},{\"p\":1,\"y\":0,\"h\":1,\"words\":[[0,1,0,3],[0,1,3,4]]}],\"method\":\"ocr\"}",
        "its `lines[1].words[1]` is no stretch of its text"
      )
    ]
    $ \(packed, why) -> do
      let found = Resources.unpackAnchoredText packed
      require ("a file is not refused with what is wrong with it: " ++ show (packed, found)) (found == Left (notOne why))

-- | A read of res-1's anchored text: what it gave, how often its description was asked for, and the checksum of each
-- file it read.
data TextRead = TextRead
  { gave :: Either TransportError AnchoredTextAnswer,
    described :: Int,
    files :: [Text]
  }
  deriving (Eq, Show)

-- | Reads res-1's anchored text where its description is each of those given, one each time it is asked for, and its
-- files are answered as the reads given.
reading :: [Value] -> [Either TransportError Bytes.ByteString] -> IO TextRead
reading descriptions answers = do
  identity <- either (ioError . userError) pure (mkResourceId "res-1")
  waiting <- newTVarIO descriptions
  unread <- newTVarIO answers
  asked <- newTVarIO 0
  readAs <- newTVarIO []
  ids <- newTVarIO (0 :: Integer)
  inputCell <- newEmptyTMVarIO
  let next what cell =
        atomically (stateTVar cell (\held -> (take 1 held, drop 1 held))) >>= \taken -> case taken of
          [first] -> pure first
          _ -> ioError (userError ("one more " ++ what ++ " was asked for"))
      unexpected :: IO value
      unexpected = ioError (userError "a read of a text asked its content for something else")
      contents =
        Content.ContentTransport
          (\_ _ -> unexpected)
          (\_ _ _ -> unexpected)
          (\_ _ _ -> unexpected)
          (\_ _ _ _ -> unexpected)
          (\_ _ -> unexpected)
          ( \_ checksum -> do
              atomically (modifyTVar' readAs (++ maybeToList checksum))
              bytes <- next "file" unread >>= either throwIO pure
              pure ResourceRepresentation {resourceRepresentationData = Binary bytes, resourceRepresentationContentType = "application/vnd.xynolog.anchored-text+json"}
          )
          (\_ _ _ -> unexpected)
          (\_ -> unexpected)
          (\_ -> unexpected)
          (\_ -> unexpected)
          (\_ _ -> unexpected)
          (pure ())
      send frame = do
        require "a read of a text asked for something else" (busFrameChannel frame == Channel.channelName Channel.BrowseResourceRequested)
        atomically (modifyTVar' asked (+ 1))
        resource <- next "description" waiting >>= decode
        input <- atomically (readTMVar inputCell)
        case Channel.encodePayload Channel.BrowseResourceResult (BrowseResourceResult (BrowseResourceResultResponse {browseResourceResultResponseResource = resource, browseResourceResultResponseLastSequence = 1})) of
          Object fields -> Transport.receive input (BusFrame (Channel.channelName Channel.BrowseResourceResult) (busFrameCorrelationId frame) (BusFramePayload fields) Nothing)
          _ -> ioError (userError "a description is no object")
        pure Nothing
      clock = Bus.BusOptions (pure 0) (\_ -> atomically retry) (atomically (modifyTVar' ids (+ 1) >> Text.pack . show <$> readTVar ids))
  (carrier, source) <- Transport.newTransport (Transport.TransportOptions "local://anchored" (Set.fromList Channel.channelNames) send (pure ()))
  atomically (putTMVar inputCell source)
  mapM_ (Transport.setState source) [Transport.ConnectionStateConnecting, Transport.ConnectionStateOpen]
  bracket (Client.newClient carrier contents Nothing clock Settings.protocolClientTiming Settings.protocolTransportTiming Nothing) Client.dispose $ \client -> do
    answer <- try (Browse.resourceAnchoredText (Client.browse client) identity)
    TextRead answer <$> readTVarIO asked <*> readTVarIO readAs

refusal, gone :: TransportError
refusal = TransportError Code.TransportForbidden "not this file" (Just 403) Nothing
gone = TransportError Code.TransportNotFound "gone" (Just 404) Nothing

absent :: AnchoredTextAbsentKind -> Either TransportError AnchoredTextAnswer
absent = Right . AnchoredTextAnswerAnchoredTextAbsent . AnchoredTextAbsent

declined :: ExtractionDeclinedReason -> Either TransportError AnchoredTextAnswer
declined = Right . AnchoredTextAnswerExtractionDeclined . ExtractionDeclined ExtractionDeclinedKindDeclined

-- | The text of a resource is the one the table says, and a read takes it by its checksum. Where there is none to take,
-- the answer says so, and no file is read.
chosenCases :: FilePath -> IO ()
chosenCases protocol = do
  table <- ProtocolData.textAnchoredTextCases protocol
  forM_ (ProtocolData.textAnchoredTextCasesTableCases table) $ \row -> do
    let (resource, expected) = case row of
          ProtocolData.TextAnchoredTextCasesCasesItemTaken stated -> (ProtocolData.textAnchoredTextCasesTakenResource stated, Right (ProtocolData.textAnchoredTextCasesTakenTaken stated))
          ProtocolData.TextAnchoredTextCasesCasesItemAbsent stated -> (ProtocolData.textAnchoredTextCasesAbsentResource stated, Left (toJSON (ProtocolData.textAnchoredTextCasesAbsentAbsent stated)))
    chosen <- Resources.anchoredTextChecksum <$> decode resource
    require ("another text is taken, or none for another reason: " ++ show (row, chosen)) (either (Left . toJSON . anchoredTextAbsentKind) Right chosen == expected)
    case chosen of
      Right checksum -> reading [resource] [Left refusal] >>= readAsSaid row (TextRead (Left refusal) 1 [checksum])
      Left none -> reading [resource] [] >>= readAsSaid row (TextRead (absent (anchoredTextAbsentKind none)) 1 [])

readAsSaid :: (Show what) => what -> TextRead -> TextRead -> IO ()
readAsSaid what expected found = require ("a text was read otherwise: " ++ show (what, expected, found)) (found == expected)

-- | A PDF's description: its anchored text is the one given, or it has none.
paper :: Maybe Bytes.ByteString -> Value
paper packed =
  object
    [ "@context" .= String "https://schema.org/",
      "@id" .= String "res-1",
      "name" .= String "A paper",
      "representations" .= (display : maybe [] (\bytes -> [text bytes]) packed)
    ]
  where
    display = object ["mediaType" .= String "application/pdf", "rel" .= String "display", "checksum" .= sumOf "a PDF"]
    text bytes = object ["mediaType" .= String "application/vnd.xynolog.anchored-text+json", "rel" .= String "anchored-text", "checksum" .= sumOf bytes, "contentChecksum" .= sumOf "a PDF"]

-- | The file may be written over between the description and the read. What is there now is what a new description
-- names, so it is asked for once more, and once only.
readCases :: IO ()
readCases = do
  let first = paper (Just noTextLayer)
      another = Right encrypted
      isAnother = TransportError Code.TransportError ("The file read as res-1's anchored text is not the one of checksum " <> sumOf noTextLayer) Nothing Nothing
      words' = "no text at all"
      cases =
        [ ("gone, then as a new description names it" :: Text, [first, paper (Just encrypted)], [Left gone, Right encrypted], TextRead (declined ExtractionDeclinedReasonEncrypted) 2 [sumOf noTextLayer, sumOf encrypted]),
          ("other bytes, then as a new description names it", [first, paper (Just encrypted)], [another, Right encrypted], TextRead (declined ExtractionDeclinedReasonEncrypted) 2 [sumOf noTextLayer, sumOf encrypted]),
          ("gone, and a new description names none", [first, paper Nothing], [Left gone], TextRead (absent AnchoredTextAbsentKindNotYet) 2 [sumOf noTextLayer]),
          ("gone twice", [first, first], [Left gone, Left gone], TextRead (Left gone) 2 (replicate 2 (sumOf noTextLayer))),
          ("other bytes, then gone", [first, first], [another, Left gone], TextRead (Left gone) 2 (replicate 2 (sumOf noTextLayer))),
          ("other bytes twice", [first, first], [another, another], TextRead (Left isAnother) 2 (replicate 2 (sumOf noTextLayer))),
          ("gone, then other bytes", [first, first], [Left gone, another], TextRead (Left isAnother) 2 (replicate 2 (sumOf noTextLayer))),
          -- A file with the checksum its description says is the file. That it is no anchored text is not put right by
          -- reading it again, and nor is a refusal.
          ("no anchored text", [paper (Just words')], [Right words'], TextRead (Left (notOne "it is no JSON")) 1 [sumOf words']),
          ("refused", [first], [Left refusal], TextRead (Left refusal) 1 [sumOf noTextLayer])
        ]
  forM_ cases $ \(why, descriptions, answers, expected) -> reading descriptions answers >>= readAsSaid why expected

anchoredTextCases :: FilePath -> IO ()
anchoredTextCases protocol = do
  outcome <- timeout 15000000 (unpackCases protocol >> chosenCases protocol >> readCases)
  require "a read of an anchored text did not end" (outcome == Just ())
  putStrLn "PASS every anchored text chosen, unpacked or refused as the tables say, and read again once where its file is gone or another"
