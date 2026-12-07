{-# LANGUAGE OverloadedStrings #-}

module TextCases (textCases) where

import Control.Exception (try)
import Control.Monad (forM_, unless)
import Data.Aeson (Value (..), toJSON)
import Data.ByteString qualified as Bytes
import Data.Char (digitToInt)
import Data.Text (Text)
import Data.Text qualified as Text
import Xynolog.Errors (TransportError (..))
import Xynolog.MediaTypes qualified as Media
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Resources qualified as Resources

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

hex :: Text -> Bytes.ByteString
hex = Bytes.pack . map (\digits -> case Text.unpack digits of [high, low] -> fromIntegral (digitToInt high * 16 + digitToInt low); _ -> error "invalid text case byte") . Text.words

textCases :: FilePath -> IO ()
textCases protocol = do
  media <- ProtocolData.mediaTypesCases protocol
  forM_ (ProtocolData.mediaTypesCasesTableCloneFormat media) $ \row ->
    require "clone format differs from registry" (Media.cloneFormat (ProtocolData.mediaTypesCasesCloneFormatItemSource row) == ProtocolData.mediaTypesCasesCloneFormatItemFormat row)
  forM_ (ProtocolData.mediaTypesCasesTableStorageFileName media) $ \row -> do
    file <- either (ioError . userError . Text.unpack) pure (Media.storageFileName (ProtocolData.mediaTypesCasesStorageFileNameItemName row) (ProtocolData.mediaTypesCasesStorageFileNameItemFormat row))
    require "storage filename differs from registry" (file == ProtocolData.mediaTypesCasesStorageFileNameItemFileName row)
  forM_ (ProtocolData.mediaTypesCasesTableTextSource media) $ \row -> do
    let format = ProtocolData.mediaTypesCasesTextSourceItemFormat row
    require "text source differs from registry" (toJSON (Media.textSourceOf format) == String (ProtocolData.mediaTypesCasesTextSourceItemTextSource row))
    require "geometry capability differs from registry" (Media.yieldsGeometry format == ProtocolData.mediaTypesCasesTextSourceItemYieldsGeometry row)
    require "derived-text capability differs from registry" (Media.derivesTextOf format == ProtocolData.mediaTypesCasesTextSourceItemDerivesText row)
  table <- ProtocolData.textDecodeCases protocol
  forM_ (ProtocolData.textDecodeCasesTableCases table) $ \row -> case row of
    ProtocolData.TextDecodeCasesCasesItemRefused refusal -> do
      outcome <- try (Resources.decodeRepresentation (hex (ProtocolData.textDecodeCasesRefusedBytes refusal)) (ProtocolData.textDecodeCasesRefusedContentType refusal)) :: IO (Either TransportError Text)
      require
        ("text refusal differs: " ++ show row ++ " got " ++ show outcome)
        (either (Text.isInfixOf (ProtocolData.textDecodeCasesRefusedRefused refusal) . transportErrorMessage) (const False) outcome)
    ProtocolData.TextDecodeCasesCasesItemText decoded -> do
      outcome <- try (Resources.decodeRepresentation (hex (ProtocolData.textDecodeCasesTextBytes decoded)) (ProtocolData.textDecodeCasesTextContentType decoded)) :: IO (Either TransportError Text)
      require
        ("decoded text differs: " ++ show row ++ " got " ++ show outcome)
        (either (const False) (== ProtocolData.textDecodeCasesTextText decoded) outcome)
  encodings <- ProtocolData.textEncodingCases protocol
  let fullBytes = Bytes.pack [0 .. 255]
      mediaTypeOf label = "text/plain; charset=" <> label
  forM_ (ProtocolData.textEncodingCasesTableCases encodings) $ \row -> case row of
    ProtocolData.TextEncodingCasesCasesItemEveryByte mapping -> forM_ (ProtocolData.textEncodingCasesEveryByteLabels mapping) $ \label -> do
      actual <- Resources.decodeRepresentation fullBytes (mediaTypeOf label)
      require ("single-byte mapping differs: " ++ Text.unpack (ProtocolData.textEncodingCasesEveryByteEncoding mapping)) (actual == ProtocolData.textEncodingCasesEveryByteEveryByte mapping)
    ProtocolData.TextEncodingCasesCasesItemRefused refusal -> forM_ (ProtocolData.textEncodingCasesRefusedLabels refusal) $ \label -> do
      outcome <- try (Resources.decodeRepresentation Bytes.empty (mediaTypeOf label)) :: IO (Either TransportError Text)
      require "a refused standard label was accepted" (either (const True) (const False) outcome)
    ProtocolData.TextEncodingCasesCasesItemBytes decoded -> forM_ (ProtocolData.textEncodingCasesBytesLabels decoded) $ \label -> do
      actual <- Resources.decodeRepresentation (hex (ProtocolData.textEncodingCasesBytesBytes decoded)) (mediaTypeOf label)
      require ("encoding label differs: " ++ Text.unpack label ++ " got " ++ show actual) (actual == ProtocolData.textEncodingCasesBytesText decoded)
  putStrLn "PASS every media capability, MIME decoding, encoding label and single-byte code point case"
