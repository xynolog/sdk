{-# LANGUAGE OverloadedStrings #-}

-- | Every case of librarian/derive-views-cases.json: the views read off the
-- case's graph, written as JSON, are the case's views, member for member, so
-- a member Protocol adds that the views do not carry fails.
module DeriveViewsCases (deriveViewsCases) where

import Control.Monad (forM, unless, when)
import Data.Aeson (FromJSON, Result (..), Value (..), eitherDecodeStrict', fromJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.Foldable (toList)
import Data.Maybe (isJust, isNothing)
import Data.Text (Text)
import Data.Text qualified as Text
import System.FilePath ((</>))
import Xynolog.KnowledgeGraphViews (deriveViews)

readTable :: FilePath -> FilePath -> IO Value
readTable root name = Bytes.readFile (root </> "protocol/specs/src" </> name) >>= either (ioError . userError) pure . eitherDecodeStrict'

stated :: Text -> Value -> IO Value
stated name (Object fields) = maybe (ioError (userError ("a derive-views case states no " ++ Text.unpack name))) pure (KM.lookup (Key.fromText name) fields)
stated _ _ = ioError (userError "a derive-views case is not an object")

statedWhere :: Text -> Value -> Maybe Value
statedWhere name (Object fields) = KM.lookup (Key.fromText name) fields
statedWhere _ _ = Nothing

decode :: (FromJSON value) => String -> Value -> IO value
decode why value = case fromJSON value of
  Error diagnostic -> ioError (userError (why ++ ": " ++ diagnostic))
  Success result -> pure result

deriveViewsCases :: FilePath -> IO ()
deriveViewsCases root = do
  table <- readTable root "librarian/derive-views-cases.json"
  cases <- case statedWhere "cases" table of
    Just (Array rows) -> pure (toList rows)
    _ -> ioError (userError "librarian/derive-views-cases.json states no cases")
  when (null cases) (ioError (userError "librarian/derive-views-cases.json states no cases"))
  focals <- forM cases $ \row -> do
    why <- stated "why" row >>= decode "a derive-views case's why"
    graph <- stated "graph" row >>= decode why
    resource <- stated "resource" row >>= decode why
    focal <- traverse (decode why) (statedWhere "annotation" row)
    expected <- stated "views" row
    views <- either (\problem -> ioError (userError (why ++ ": " ++ problem))) pure (deriveViews graph resource focal)
    let actual = toJSON views
    unless (actual == expected) (ioError (userError (why ++ ": the views read are " ++ show actual ++ ", not " ++ show expected)))
    pure focal
  unless (any isJust focals) (ioError (userError "no derive-views case states a focal annotation"))
  unless (any isNothing focals) (ioError (userError "every derive-views case states a focal annotation"))
  putStrLn ("PASS librarian/derive-views-cases.json: " ++ show (length cases) ++ " graphs read into their connections, citers and sibling entity types")
