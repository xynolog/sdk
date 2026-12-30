-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.StewardWords (StewardWords (..), StewardWordsFactsItem (..), StewardWordsFactsItemMadeBy (..), StewardWordsFactsItemOfItem (..), stewardWordsFactsItemOfItemText, StewardWordsFactsItemWord (..), stewardWordsFactsItemWordText, StewardWordsPeopleItem (..), StewardWordsPeopleItemOfItem (..), stewardWordsPeopleItemOfItemText, StewardWordsPeopleItemWord (..), stewardWordsPeopleItemWordText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield

data StewardWords = StewardWords
  { stewardWordsComment :: Text,
    stewardWordsFacts :: [StewardWordsFactsItem],
    stewardWordsPeople :: [StewardWordsPeopleItem]
  }
  deriving (Eq, Show)

instance FromJSON StewardWords where parseJSON = withObject "StewardWords" (\fields -> StewardWords <$> (fields .: "$comment") <*> (fields .: "facts") <*> (fields .: "people"))

instance ToJSON StewardWords where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (stewardWordsComment value))], [("facts", toJSON (stewardWordsFacts value))], [("people", toJSON (stewardWordsPeople value))]]))

data StewardWordsFactsItem = StewardWordsFactsItem
  { stewardWordsFactsItemWord :: StewardWordsFactsItemWord,
    stewardWordsFactsItemOf :: [StewardWordsFactsItemOfItem],
    stewardWordsFactsItemMeans :: Text,
    stewardWordsFactsItemMadeBy :: Maybe StewardWordsFactsItemMadeBy
  }
  deriving (Eq, Show)

instance FromJSON StewardWordsFactsItem where parseJSON = withObject "StewardWordsFactsItem" (\fields -> StewardWordsFactsItem <$> (fields .: "word") <*> (fields .: "of") <*> (fields .: "means") <*> optional fields "madeBy")

instance ToJSON StewardWordsFactsItem where toJSON value = Object (KM.fromList (concat [[("word", toJSON (stewardWordsFactsItemWord value))], [("of", toJSON (stewardWordsFactsItemOf value))], [("means", toJSON (stewardWordsFactsItemMeans value))], optionalPair "madeBy" (stewardWordsFactsItemMadeBy value)]))

data StewardWordsFactsItemMadeBy = StewardWordsFactsItemMadeBy
  { stewardWordsFactsItemMadeByJobType :: JobType,
    stewardWordsFactsItemMadeByYields :: Maybe JobYield
  }
  deriving (Eq, Show)

instance FromJSON StewardWordsFactsItemMadeBy where parseJSON = withObject "StewardWordsFactsItemMadeBy" (\fields -> StewardWordsFactsItemMadeBy <$> (fields .: "jobType") <*> optional fields "yields")

instance ToJSON StewardWordsFactsItemMadeBy where toJSON value = Object (KM.fromList (concat [[("jobType", toJSON (stewardWordsFactsItemMadeByJobType value))], optionalPair "yields" (stewardWordsFactsItemMadeByYields value)]))

data StewardWordsFactsItemOfItem = StewardWordsFactsItemOfItemResource | StewardWordsFactsItemOfItemContent deriving (Eq, Show)

instance FromJSON StewardWordsFactsItemOfItem where parseJSON = \value -> if value == String "resource" then pure StewardWordsFactsItemOfItemResource else if value == String "content" then pure StewardWordsFactsItemOfItemContent else fail "unknown enumeration member"

instance ToJSON StewardWordsFactsItemOfItem where
  toJSON StewardWordsFactsItemOfItemResource = String "resource"
  toJSON StewardWordsFactsItemOfItemContent = String "content"

stewardWordsFactsItemOfItemText :: StewardWordsFactsItemOfItem -> Text
stewardWordsFactsItemOfItemText StewardWordsFactsItemOfItemResource = "resource"
stewardWordsFactsItemOfItemText StewardWordsFactsItemOfItemContent = "content"

data StewardWordsFactsItemWord = StewardWordsFactsItemWordResource | StewardWordsFactsItemWordArchived | StewardWordsFactsItemWordContent | StewardWordsFactsItemWordDecoded | StewardWordsFactsItemWordDerived | StewardWordsFactsItemWordAnchored deriving (Eq, Show)

instance FromJSON StewardWordsFactsItemWord where parseJSON = \value -> if value == String "resource" then pure StewardWordsFactsItemWordResource else if value == String "archived" then pure StewardWordsFactsItemWordArchived else if value == String "content" then pure StewardWordsFactsItemWordContent else if value == String "decoded" then pure StewardWordsFactsItemWordDecoded else if value == String "derived" then pure StewardWordsFactsItemWordDerived else if value == String "anchored" then pure StewardWordsFactsItemWordAnchored else fail "unknown enumeration member"

instance ToJSON StewardWordsFactsItemWord where
  toJSON StewardWordsFactsItemWordResource = String "resource"
  toJSON StewardWordsFactsItemWordArchived = String "archived"
  toJSON StewardWordsFactsItemWordContent = String "content"
  toJSON StewardWordsFactsItemWordDecoded = String "decoded"
  toJSON StewardWordsFactsItemWordDerived = String "derived"
  toJSON StewardWordsFactsItemWordAnchored = String "anchored"

stewardWordsFactsItemWordText :: StewardWordsFactsItemWord -> Text
stewardWordsFactsItemWordText StewardWordsFactsItemWordResource = "resource"
stewardWordsFactsItemWordText StewardWordsFactsItemWordArchived = "archived"
stewardWordsFactsItemWordText StewardWordsFactsItemWordContent = "content"
stewardWordsFactsItemWordText StewardWordsFactsItemWordDecoded = "decoded"
stewardWordsFactsItemWordText StewardWordsFactsItemWordDerived = "derived"
stewardWordsFactsItemWordText StewardWordsFactsItemWordAnchored = "anchored"

data StewardWordsPeopleItem = StewardWordsPeopleItem
  { stewardWordsPeopleItemWord :: StewardWordsPeopleItemWord,
    stewardWordsPeopleItemOf :: [StewardWordsPeopleItemOfItem],
    stewardWordsPeopleItemMeans :: Text
  }
  deriving (Eq, Show)

instance FromJSON StewardWordsPeopleItem where parseJSON = withObject "StewardWordsPeopleItem" (\fields -> StewardWordsPeopleItem <$> (fields .: "word") <*> (fields .: "of") <*> (fields .: "means"))

instance ToJSON StewardWordsPeopleItem where toJSON value = Object (KM.fromList (concat [[("word", toJSON (stewardWordsPeopleItemWord value))], [("of", toJSON (stewardWordsPeopleItemOf value))], [("means", toJSON (stewardWordsPeopleItemMeans value))]]))

data StewardWordsPeopleItemOfItem = StewardWordsPeopleItemOfItemResource | StewardWordsPeopleItemOfItemContent deriving (Eq, Show)

instance FromJSON StewardWordsPeopleItemOfItem where parseJSON = \value -> if value == String "resource" then pure StewardWordsPeopleItemOfItemResource else if value == String "content" then pure StewardWordsPeopleItemOfItemContent else fail "unknown enumeration member"

instance ToJSON StewardWordsPeopleItemOfItem where
  toJSON StewardWordsPeopleItemOfItemResource = String "resource"
  toJSON StewardWordsPeopleItemOfItemContent = String "content"

stewardWordsPeopleItemOfItemText :: StewardWordsPeopleItemOfItem -> Text
stewardWordsPeopleItemOfItemText StewardWordsPeopleItemOfItemResource = "resource"
stewardWordsPeopleItemOfItemText StewardWordsPeopleItemOfItemContent = "content"

data StewardWordsPeopleItemWord = StewardWordsPeopleItemWordCreator deriving (Eq, Show)

instance FromJSON StewardWordsPeopleItemWord where parseJSON = \value -> if value == String "creator" then pure StewardWordsPeopleItemWordCreator else fail "unknown enumeration member"

instance ToJSON StewardWordsPeopleItemWord where toJSON StewardWordsPeopleItemWordCreator = String "creator"

stewardWordsPeopleItemWordText :: StewardWordsPeopleItemWord -> Text
stewardWordsPeopleItemWordText StewardWordsPeopleItemWordCreator = "creator"
