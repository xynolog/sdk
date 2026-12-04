{-# LANGUAGE OverloadedStrings #-}

-- | protocol/specs/src/client/shape-cases.json: the table every SDK's reading
-- of a value runs. Each case's value is held to the schema it names, and its
-- first fault is the one the case states, or none.
module ShapeCases (shapeCases) where

import Control.Monad (forM, forM_, unless, when)
import Data.Aeson (Result (..), Value (..), eitherDecodeStrict', fromJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.Foldable (toList)
import Data.Text (Text)
import Data.Text qualified as Text
import System.Directory (doesDirectoryExist, listDirectory)
import System.FilePath ((</>))
import Xynolog.ErrorCodes (codeVocabularies)
import Xynolog.Internal.Required qualified as Required
import Xynolog.Types (Fault (..), FrameRefusalReason)

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

member :: Text -> Value -> Value
member name (Object fields) = maybe (error ("missing shape case member " ++ Text.unpack name)) id (KM.lookup (Key.fromText name) fields)
member _ _ = error "shape case is not an object"

text :: Value -> Text
text (String held) = held
text other = error ("shape case member is not a text: " ++ show other)

reasonNamed :: Value -> FrameRefusalReason
reasonNamed value = case fromJSON value of
  Success reason -> reason
  Error problem -> error ("unknown shape case reason: " ++ problem)

-- | Each case's value held to its schema's shape from the top: a schema the
-- table lacks fails loudly in the walker's lookup of it.
shapeCases :: FilePath -> IO ()
shapeCases root = do
  table <- Bytes.readFile (root </> "protocol/specs/src" </> "client/shape-cases.json") >>= either (ioError . userError) pure . eitherDecodeStrict'
  rows <- case member "cases" table of Array cases -> pure (toList cases); _ -> ioError (userError "shape cases is not an array")
  when (null rows) (ioError (userError "shape-cases.json states no case"))
  forM_ rows $ \row -> do
    let name = text (member "schema" row)
        value = member "value" row
        refused = case row of Object fields -> KM.lookup "refused" fields == Just (Bool True); _ -> False
        expected
          | refused = Just (Fault (text (member "member" row)) (reasonNamed (member "reason" row)))
          | otherwise = Nothing
        actual = Required.faultOf name value
    require
      (Text.unpack (text (member "why" row)) ++ ": " ++ show value ++ " as " ++ Text.unpack name ++ " has the fault " ++ show actual ++ ", not " ++ show expected)
      (actual == expected)
  putStrLn "PASS every shape case, each value's first fault as its case states"
  held <- fmap sum . forM rows $ \row -> do
    let value = member "value" row
        refusedAt = case row of
          Object fields | KM.lookup "refused" fields == Just (Bool True) -> Just (text (member "member" row))
          _ -> Nothing
    coded <- codedMembers root (text (member "schema" row))
    fmap sum . forM coded $ \(name, vocabularies) ->
      case if Text.null name then Just value else memberOf name value of
        Just (String code) -> do
          isCode <- or <$> mapM (named code) vocabularies
          require
            (Text.unpack (text (member "why" row)) ++ ": " ++ show code ++ " is a code of " ++ show vocabularies ++ ": " ++ show isCode)
            (isCode /= (refusedAt == Just name))
          pure (1 :: Int)
        _ -> pure 0
  when (held == 0) (ioError (userError "no case's schema states x-xynolog-codes"))
  putStrLn "PASS every shape case's code, one of the codes codeVocabularies gives the vocabularies its schema names"
  where
    named code vocabulary =
      maybe
        (ioError (userError ("codeVocabularies has no vocabulary " ++ Text.unpack vocabulary)))
        (pure . elem code)
        (lookup vocabulary codeVocabularies)

memberOf :: Text -> Value -> Maybe Value
memberOf name (Object fields) = KM.lookup (Key.fromText name) fields
memberOf _ _ = Nothing

-- | The files named @name@ under @directory@, and under each directory in it.
filesNamed :: FilePath -> FilePath -> IO [FilePath]
filesNamed name directory = do
  entries <- listDirectory directory
  fmap concat . forM entries $ \entry -> do
    let path = directory </> entry
    isDirectory <- doesDirectoryExist path
    if isDirectory then filesNamed name path else pure [path | entry == name]

-- | What the schema @schema@, its file under specs\/src, states is a code
-- (@x-xynolog-codes@): each vocabulary it names, by its member, which is
-- empty for the value itself.
codedMembers :: FilePath -> Text -> IO [(Text, [Text])]
codedMembers root schema = do
  files <- filesNamed (Text.unpack schema ++ ".json") (root </> "protocol/specs/src")
  file <- case files of
    [one] -> pure one
    _ -> ioError (userError ("the schema " ++ Text.unpack schema ++ " is the file of " ++ show (length files) ++ " files of specs/src, not one"))
  stated <- Bytes.readFile file >>= either (ioError . userError) pure . eitherDecodeStrict'
  let properties = case memberOf "properties" stated of
        Just (Object fields) -> [(Key.toText key, held) | (key, held) <- KM.toList fields]
        _ -> []
  pure [(name, map text (toList vocabularies)) | (name, held) <- ("", stated) : properties, Just (Array vocabularies) <- [memberOf "x-xynolog-codes" held]]
