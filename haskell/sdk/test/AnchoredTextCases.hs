{-# LANGUAGE OverloadedStrings #-}

-- | A resource's anchored text unpacked: every case of Protocol's text/unpack-cases.json.
module AnchoredTextCases (anchoredTextCases) where

import Control.Monad (forM_, unless)
import Data.Aeson (toJSON)
import Data.ByteString qualified as Bytes
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import System.Timeout (timeout)
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..))
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Resources qualified as Resources

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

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

anchoredTextCases :: FilePath -> IO ()
anchoredTextCases protocol = do
  outcome <- timeout 15000000 (unpackCases protocol)
  require "the unpacking of an anchored text did not end" (outcome == Just ())
  putStrLn "PASS every anchored text unpacked or refused as the table says"
