-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.StewardWords (StewardWords (..), StewardWordsPeopleItem (..), StewardWordsPeopleItemOfItem (..), stewardWordsPeopleItemOfItemText, StewardWordsPeopleItemWord (..), stewardWordsPeopleItemWordText, StewardWordsPredicatesItem (..), StewardWordsPredicatesItemMadeBy (..), StewardWordsPredicatesItemOfItem (..), stewardWordsPredicatesItemOfItemText, StewardWordsPredicatesItemWord (..), stewardWordsPredicatesItemWordText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield

data StewardWords = StewardWords
  { stewardWordsComment :: Text,
    stewardWordsPredicates :: [StewardWordsPredicatesItem],
    stewardWordsPeople :: [StewardWordsPeopleItem]
  }
  deriving (Eq, Show)

instance FromJSON StewardWords where parseJSON = withObject "StewardWords" (\fields -> StewardWords <$> (fields .: "$comment") <*> (fields .: "predicates") <*> (fields .: "people"))

instance ToJSON StewardWords where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (stewardWordsComment value))], [("predicates", toJSON (stewardWordsPredicates value))], [("people", toJSON (stewardWordsPeople value))]]))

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

data StewardWordsPredicatesItem = StewardWordsPredicatesItem
  { stewardWordsPredicatesItemWord :: StewardWordsPredicatesItemWord,
    stewardWordsPredicatesItemOf :: [StewardWordsPredicatesItemOfItem],
    stewardWordsPredicatesItemMeans :: Text,
    stewardWordsPredicatesItemMadeBy :: Maybe StewardWordsPredicatesItemMadeBy
  }
  deriving (Eq, Show)

instance FromJSON StewardWordsPredicatesItem where parseJSON = withObject "StewardWordsPredicatesItem" (\fields -> StewardWordsPredicatesItem <$> (fields .: "word") <*> (fields .: "of") <*> (fields .: "means") <*> optional fields "madeBy")

instance ToJSON StewardWordsPredicatesItem where toJSON value = Object (KM.fromList (concat [[("word", toJSON (stewardWordsPredicatesItemWord value))], [("of", toJSON (stewardWordsPredicatesItemOf value))], [("means", toJSON (stewardWordsPredicatesItemMeans value))], optionalPair "madeBy" (stewardWordsPredicatesItemMadeBy value)]))

data StewardWordsPredicatesItemMadeBy = StewardWordsPredicatesItemMadeBy
  { stewardWordsPredicatesItemMadeByJobType :: JobType,
    stewardWordsPredicatesItemMadeByYields :: Maybe JobYield
  }
  deriving (Eq, Show)

instance FromJSON StewardWordsPredicatesItemMadeBy where parseJSON = withObject "StewardWordsPredicatesItemMadeBy" (\fields -> StewardWordsPredicatesItemMadeBy <$> (fields .: "jobType") <*> optional fields "yields")

instance ToJSON StewardWordsPredicatesItemMadeBy where toJSON value = Object (KM.fromList (concat [[("jobType", toJSON (stewardWordsPredicatesItemMadeByJobType value))], optionalPair "yields" (stewardWordsPredicatesItemMadeByYields value)]))

data StewardWordsPredicatesItemOfItem = StewardWordsPredicatesItemOfItemResource | StewardWordsPredicatesItemOfItemContent deriving (Eq, Show)

instance FromJSON StewardWordsPredicatesItemOfItem where parseJSON = \value -> if value == String "resource" then pure StewardWordsPredicatesItemOfItemResource else if value == String "content" then pure StewardWordsPredicatesItemOfItemContent else fail "unknown enumeration member"

instance ToJSON StewardWordsPredicatesItemOfItem where
  toJSON StewardWordsPredicatesItemOfItemResource = String "resource"
  toJSON StewardWordsPredicatesItemOfItemContent = String "content"

stewardWordsPredicatesItemOfItemText :: StewardWordsPredicatesItemOfItem -> Text
stewardWordsPredicatesItemOfItemText StewardWordsPredicatesItemOfItemResource = "resource"
stewardWordsPredicatesItemOfItemText StewardWordsPredicatesItemOfItemContent = "content"

data StewardWordsPredicatesItemWord = StewardWordsPredicatesItemWordResource | StewardWordsPredicatesItemWordArchived | StewardWordsPredicatesItemWordContent | StewardWordsPredicatesItemWordTextual | StewardWordsPredicatesItemWordText deriving (Eq, Show)

instance FromJSON StewardWordsPredicatesItemWord where parseJSON = \value -> if value == String "resource" then pure StewardWordsPredicatesItemWordResource else if value == String "archived" then pure StewardWordsPredicatesItemWordArchived else if value == String "content" then pure StewardWordsPredicatesItemWordContent else if value == String "textual" then pure StewardWordsPredicatesItemWordTextual else if value == String "text" then pure StewardWordsPredicatesItemWordText else fail "unknown enumeration member"

instance ToJSON StewardWordsPredicatesItemWord where
  toJSON StewardWordsPredicatesItemWordResource = String "resource"
  toJSON StewardWordsPredicatesItemWordArchived = String "archived"
  toJSON StewardWordsPredicatesItemWordContent = String "content"
  toJSON StewardWordsPredicatesItemWordTextual = String "textual"
  toJSON StewardWordsPredicatesItemWordText = String "text"

stewardWordsPredicatesItemWordText :: StewardWordsPredicatesItemWord -> Text
stewardWordsPredicatesItemWordText StewardWordsPredicatesItemWordResource = "resource"
stewardWordsPredicatesItemWordText StewardWordsPredicatesItemWordArchived = "archived"
stewardWordsPredicatesItemWordText StewardWordsPredicatesItemWordContent = "content"
stewardWordsPredicatesItemWordText StewardWordsPredicatesItemWordTextual = "textual"
stewardWordsPredicatesItemWordText StewardWordsPredicatesItemWordText = "text"
