{-# LANGUAGE OverloadedStrings #-}

-- | Every case of librarian/derive-views-cases.json: the views read off the
-- case's graph, written as JSON, are the case's views, member for member, so
-- a member Protocol adds that the views do not carry fails.
module DeriveViewsCases (deriveViewsCases) where

import Control.Monad (forM, unless, when)
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON, toJSON)
import Data.Maybe (isJust, isNothing)
import Data.Text qualified as Text
import Xynolog.KnowledgeGraphViews (deriveViews)
import Xynolog.ProtocolData qualified as ProtocolData

decode :: (FromJSON value) => String -> Value -> IO value
decode why value = case fromJSON value of
  Error diagnostic -> ioError (userError (why ++ ": " ++ diagnostic))
  Success result -> pure result

deriveViewsCases :: FilePath -> IO ()
deriveViewsCases protocol = do
  table <- ProtocolData.librarianDeriveViewsCases protocol
  let cases = ProtocolData.librarianDeriveViewsCasesTableCases table
  when (null cases) (ioError (userError "librarian/derive-views-cases.json states no cases"))
  focals <- forM cases $ \row -> do
    let why = Text.unpack (ProtocolData.librarianDeriveViewsCasesCasesItemWhy row)
        expected = toJSON (ProtocolData.librarianDeriveViewsCasesCasesItemViews row)
    graph <- decode why (ProtocolData.librarianDeriveViewsCasesCasesItemGraph row)
    resource <- decode why (String (ProtocolData.librarianDeriveViewsCasesCasesItemResource row))
    focal <- traverse (decode why . String) (ProtocolData.librarianDeriveViewsCasesCasesItemAnnotation row)
    views <- either (\problem -> ioError (userError (why ++ ": " ++ problem))) pure (deriveViews graph resource focal)
    let actual = toJSON views
    unless (actual == expected) (ioError (userError (why ++ ": the views read are " ++ show actual ++ ", not " ++ show expected)))
    pure focal
  unless (any isJust focals) (ioError (userError "no derive-views case states a focal annotation"))
  unless (any isNothing focals) (ioError (userError "every derive-views case states a focal annotation"))
  putStrLn ("PASS librarian/derive-views-cases.json: " ++ show (length cases) ++ " graphs read into their connections, citers and sibling entity types")
