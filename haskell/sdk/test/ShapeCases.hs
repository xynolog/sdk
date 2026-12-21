{-# LANGUAGE OverloadedStrings #-}

-- | The client shape table: the table every SDK's reading of a value runs. Each case's value is held to the schema it names, and its
-- first fault is the one the case states, or none.
module ShapeCases (shapeCases) where

import Control.Monad (forM, forM_, unless, when)
import Data.Aeson (Result (..), Value (..), fromJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Foldable (toList)
import Data.Maybe (isJust)
import Data.Text (Text)
import Data.Text qualified as Text
import Xynolog.ErrorCodes (codeVocabularies)
import Xynolog.Internal.Required qualified as Required
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Types (Fault (..), FrameRefusalReason)

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

text :: Value -> Text
text (String held) = held
text other = error ("shape case member is not a text: " ++ show other)

reasonNamed :: Value -> FrameRefusalReason
reasonNamed value = case fromJSON value of
  Success reason -> reason
  Error problem -> error ("unknown shape case reason: " ++ problem)

-- | A case's why, the schema it names, and the value it holds to it; and, for a refused case, the fault it states.
stated :: ProtocolData.ClientShapeCasesCasesItem -> (Text, Text, Value, Maybe Fault)
stated (ProtocolData.ClientShapeCasesCasesItemShapeAccepted accepted) =
  ( ProtocolData.clientShapeCasesShapeAcceptedWhy accepted,
    ProtocolData.clientShapeCasesShapeAcceptedSchema accepted,
    ProtocolData.clientShapeCasesShapeAcceptedValue accepted,
    Nothing
  )
stated (ProtocolData.ClientShapeCasesCasesItemShapeRefused refused) =
  ( ProtocolData.clientShapeCasesShapeRefusedWhy refused,
    ProtocolData.clientShapeCasesShapeRefusedSchema refused,
    ProtocolData.clientShapeCasesShapeRefusedValue refused,
    Just
      ( Fault
          (ProtocolData.clientShapeCasesShapeRefusedMember refused)
          (reasonNamed (toJSON (ProtocolData.clientShapeCasesShapeRefusedReason refused)))
      )
  )

-- | Each case's value held to its schema's shape from the top: a schema the
-- table lacks fails loudly in the walker's lookup of it.
shapeCases :: FilePath -> IO ()
shapeCases protocol = do
  rows <- ProtocolData.clientShapeCasesTableCases <$> ProtocolData.clientShapeCases protocol
  when (null rows) (ioError (userError "the shape table states no case"))
  forM_ rows $ \row -> do
    let (why, name, value, expected) = stated row
        actual = Required.faultOf name value
    require
      (Text.unpack why ++ ": " ++ show value ++ " as " ++ Text.unpack name ++ " has the fault " ++ show actual ++ ", not " ++ show expected)
      (actual == expected)
  putStrLn "PASS every shape case, each value's first fault as its case states"
  let repeated = "a" <> Text.replicate 100000 "-b"
      faulty = isJust . Required.faultOf "RunInstance" . String
  require "a text of 100000 repetitions is of its pattern" (not (faulty repeated))
  require "a text of 100000 repetitions and what its pattern refuses is not" (faulty (repeated <> "-"))
  putStrLn "PASS a text longer than a reader that calls itself for each repetition reads"
  held <- fmap sum . forM rows $ \row -> do
    let (why, schema, value, expected) = stated row
        refusedAt = faultMember <$> expected
    coded <- codedMembers protocol schema
    fmap sum . forM coded $ \(name, vocabularies) ->
      case if Text.null name then Just value else memberOf name value of
        Just (String code) -> do
          isCode <- or <$> mapM (named code) vocabularies
          require
            (Text.unpack why ++ ": " ++ show code ++ " is a code of " ++ show vocabularies ++ ": " ++ show isCode)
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

-- | What the schema @schema@, the one schema whose $id names it, states is a
-- code (@x-xynolog-codes@): each vocabulary it names, by its member, which is
-- empty for the value itself.
codedMembers :: FilePath -> Text -> IO [(Text, [Text])]
codedMembers protocol schema = do
  schemaId <- case [known | known <- ProtocolData.schemaIds, ("/" <> schema <> ".json") `Text.isSuffixOf` known] of
    [one] -> pure one
    found -> ioError (userError ("the schema " ++ Text.unpack schema ++ " is named by " ++ show (length found) ++ " schemas' $id, not one"))
  document <- ProtocolData.schema protocol schemaId
  let properties = case memberOf "properties" document of
        Just (Object fields) -> [(Key.toText key, held) | (key, held) <- KM.toList fields]
        _ -> []
  pure [(name, map text (toList vocabularies)) | (name, held) <- ("", document) : properties, Just (Array vocabularies) <- [memberOf "x-xynolog-codes" held]]
