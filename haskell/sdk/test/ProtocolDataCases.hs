{-# LANGUAGE OverloadedStrings #-}

-- | Protocol's printed tree, as "Xynolog.ProtocolData" reads it: every table
-- read as its type and written back as the tree states it, every schema by
-- its $id, both OpenAPI documents and every case of the corpus; and a table's
-- row that states a member its model does not, or a constant other than its
-- model's, refused.
module ProtocolDataCases (protocolDataCases) where

import Control.Exception (IOException, try)
import Control.Monad (forM_, unless)
import Data.Aeson (Value (..), parseJSON, toJSON)
import Data.Aeson.Key (Key)
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.Types (parseEither)
import Data.Either (isLeft)
import Xynolog.ProtocolData qualified as ProtocolData

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

member :: Key -> Value -> Maybe Value
member key (Object fields) = KM.lookup key fields
member _ _ = Nothing

-- | [value] with [change] made to each row of its member [rows].
eachRow :: Key -> (Value -> Value) -> Value -> Value
eachRow rows change = at rows within
  where
    within (Array items) = Array (fmap change items)
    within other = other

-- | [value] with [change] made to its member [key], where it is an object
-- that states one.
at :: Key -> (Value -> Value) -> Value -> Value
at key change (Object fields) = Object (KM.mapWithKey (\name stated -> if name == key then change stated else stated) fields)
at _ _ other = other

protocolDataCases :: FilePath -> IO ()
protocolDataCases protocol = do
  forM_ ProtocolData.tables $ \table -> do
    written <- ProtocolData.tableRead table protocol
    stated <- ProtocolData.tableStated table protocol
    require (ProtocolData.tablePath table ++ " is not written back as the tree states it") (written == stated)
  forM_ ProtocolData.schemaIds $ \schemaId -> do
    schema <- ProtocolData.schema protocol schemaId
    require (show schemaId ++ " is no schema of that $id") (member "$id" schema == Just (String schemaId))
  unknown <- try (ProtocolData.schema protocol "https://xynolog.org/schemas/none.json") :: IO (Either IOException Value)
  require "a schema of no $id the tree states was read" (isLeft unknown)
  documents <- traverse ($ protocol) [ProtocolData.openapi, ProtocolData.archivistOpenapi]
  forM_ documents $ \document -> require "an OpenAPI document states no paths" (member "paths" document /= Nothing)
  suites <- traverse ($ protocol) [ProtocolData.sdkSuite, ProtocolData.workerSuite]
  forM_ suites $ \suite -> require "a suite of the corpus has no case" (not (null suite))
  retry <- toJSON <$> ProtocolData.retryCases protocol
  let unstated (Object fields) = Object (KM.insert "unstated" (Bool True) fields)
      unstated other = other
  require
    "a table stating a member its model does not was read"
    (isLeft (parseEither parseJSON (unstated retry) :: Either String ProtocolData.RetryCasesTable))
  builders <- toJSON <$> ProtocolData.annotationsBuilderCases protocol
  let softwareNoMore = at "@type" (const (String "Person"))
  require
    "a table stating a constant other than its model's was read"
    (isLeft (parseEither parseJSON (eachRow "cases" (at "generator" softwareNoMore) builders) :: Either String ProtocolData.AnnotationsBuilderCasesTable))
  putStrLn
    ( "PASS ProtocolData: "
        ++ show (length ProtocolData.tables)
        ++ " tables read as their types and written back as stated, "
        ++ show (length ProtocolData.schemaIds)
        ++ " schemas, "
        ++ show (length documents)
        ++ " documents, "
        ++ show (sum (map length suites))
        ++ " corpus cases"
    )
