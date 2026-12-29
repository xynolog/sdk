-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.StewardRules (StewardRules (..), StewardRulesRulesItem (..), StewardRulesRulesItemFor (..), StewardRulesRulesItemForWord (..), stewardRulesRulesItemForWordText, StewardRulesRulesItemHolds (..), StewardRulesRulesItemHoldsWord (..), stewardRulesRulesItemHoldsWordText, StewardRulesRulesItemMake (..), StewardRulesRulesItemRetry (..), StewardRulesRulesItemWhereItem (..), StewardRulesRulesItemWhereItemNot (..), StewardRulesRulesItemWhereItemWord (..), stewardRulesRulesItemWhereItemWordText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield

data StewardRules = StewardRules
  { stewardRulesComment :: Text,
    stewardRulesRules :: [StewardRulesRulesItem],
    stewardRulesPauseAfterCount :: Integer
  }
  deriving (Eq, Show)

instance FromJSON StewardRules where parseJSON = withObject "StewardRules" (\fields -> StewardRules <$> (fields .: "$comment") <*> (fields .: "rules") <*> (fields .: "pauseAfterCount"))

instance ToJSON StewardRules where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (stewardRulesComment value))], [("rules", toJSON (stewardRulesRules value))], [("pauseAfterCount", toJSON (stewardRulesPauseAfterCount value))]]))

data StewardRulesRulesItem = StewardRulesRulesItem
  { stewardRulesRulesItemName :: Text,
    stewardRulesRulesItemWhere :: [StewardRulesRulesItemWhereItem],
    stewardRulesRulesItemHolds :: StewardRulesRulesItemHolds,
    stewardRulesRulesItemMake :: StewardRulesRulesItemMake,
    stewardRulesRulesItemFor :: StewardRulesRulesItemFor,
    stewardRulesRulesItemRetry :: StewardRulesRulesItemRetry
  }
  deriving (Eq, Show)

instance FromJSON StewardRulesRulesItem where parseJSON = withObject "StewardRulesRulesItem" (\fields -> StewardRulesRulesItem <$> (fields .: "name") <*> (fields .: "where") <*> (fields .: "holds") <*> (fields .: "make") <*> (fields .: "for") <*> (fields .: "retry"))

instance ToJSON StewardRulesRulesItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (stewardRulesRulesItemName value))], [("where", toJSON (stewardRulesRulesItemWhere value))], [("holds", toJSON (stewardRulesRulesItemHolds value))], [("make", toJSON (stewardRulesRulesItemMake value))], [("for", toJSON (stewardRulesRulesItemFor value))], [("retry", toJSON (stewardRulesRulesItemRetry value))]]))

data StewardRulesRulesItemFor = StewardRulesRulesItemFor
  { stewardRulesRulesItemForWord :: StewardRulesRulesItemForWord,
    stewardRulesRulesItemForOf :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON StewardRulesRulesItemFor where parseJSON = withObject "StewardRulesRulesItemFor" (\fields -> StewardRulesRulesItemFor <$> (fields .: "word") <*> (fields .: "of"))

instance ToJSON StewardRulesRulesItemFor where toJSON value = Object (KM.fromList (concat [[("word", toJSON (stewardRulesRulesItemForWord value))], [("of", toJSON (stewardRulesRulesItemForOf value))]]))

data StewardRulesRulesItemForWord = StewardRulesRulesItemForWordCreator deriving (Eq, Show)

instance FromJSON StewardRulesRulesItemForWord where parseJSON = \value -> if value == String "creator" then pure StewardRulesRulesItemForWordCreator else fail "unknown enumeration member"

instance ToJSON StewardRulesRulesItemForWord where toJSON StewardRulesRulesItemForWordCreator = String "creator"

stewardRulesRulesItemForWordText :: StewardRulesRulesItemForWord -> Text
stewardRulesRulesItemForWordText StewardRulesRulesItemForWordCreator = "creator"

data StewardRulesRulesItemHolds = StewardRulesRulesItemHolds
  { stewardRulesRulesItemHoldsWord :: StewardRulesRulesItemHoldsWord,
    stewardRulesRulesItemHoldsOf :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON StewardRulesRulesItemHolds where parseJSON = withObject "StewardRulesRulesItemHolds" (\fields -> StewardRulesRulesItemHolds <$> (fields .: "word") <*> (fields .: "of"))

instance ToJSON StewardRulesRulesItemHolds where toJSON value = Object (KM.fromList (concat [[("word", toJSON (stewardRulesRulesItemHoldsWord value))], [("of", toJSON (stewardRulesRulesItemHoldsOf value))]]))

data StewardRulesRulesItemHoldsWord = StewardRulesRulesItemHoldsWordResource | StewardRulesRulesItemHoldsWordArchived | StewardRulesRulesItemHoldsWordContent | StewardRulesRulesItemHoldsWordTextual | StewardRulesRulesItemHoldsWordText deriving (Eq, Show)

instance FromJSON StewardRulesRulesItemHoldsWord where parseJSON = \value -> if value == String "resource" then pure StewardRulesRulesItemHoldsWordResource else if value == String "archived" then pure StewardRulesRulesItemHoldsWordArchived else if value == String "content" then pure StewardRulesRulesItemHoldsWordContent else if value == String "textual" then pure StewardRulesRulesItemHoldsWordTextual else if value == String "text" then pure StewardRulesRulesItemHoldsWordText else fail "unknown enumeration member"

instance ToJSON StewardRulesRulesItemHoldsWord where
  toJSON StewardRulesRulesItemHoldsWordResource = String "resource"
  toJSON StewardRulesRulesItemHoldsWordArchived = String "archived"
  toJSON StewardRulesRulesItemHoldsWordContent = String "content"
  toJSON StewardRulesRulesItemHoldsWordTextual = String "textual"
  toJSON StewardRulesRulesItemHoldsWordText = String "text"

stewardRulesRulesItemHoldsWordText :: StewardRulesRulesItemHoldsWord -> Text
stewardRulesRulesItemHoldsWordText StewardRulesRulesItemHoldsWordResource = "resource"
stewardRulesRulesItemHoldsWordText StewardRulesRulesItemHoldsWordArchived = "archived"
stewardRulesRulesItemHoldsWordText StewardRulesRulesItemHoldsWordContent = "content"
stewardRulesRulesItemHoldsWordText StewardRulesRulesItemHoldsWordTextual = "textual"
stewardRulesRulesItemHoldsWordText StewardRulesRulesItemHoldsWordText = "text"

data StewardRulesRulesItemMake = StewardRulesRulesItemMake
  { stewardRulesRulesItemMakeJobType :: JobType,
    stewardRulesRulesItemMakeYields :: Maybe JobYield,
    stewardRulesRulesItemMakeOf :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON StewardRulesRulesItemMake where parseJSON = withObject "StewardRulesRulesItemMake" (\fields -> StewardRulesRulesItemMake <$> (fields .: "jobType") <*> optional fields "yields" <*> (fields .: "of"))

instance ToJSON StewardRulesRulesItemMake where toJSON value = Object (KM.fromList (concat [[("jobType", toJSON (stewardRulesRulesItemMakeJobType value))], optionalPair "yields" (stewardRulesRulesItemMakeYields value), [("of", toJSON (stewardRulesRulesItemMakeOf value))]]))

data StewardRulesRulesItemRetry = StewardRulesRulesItemRetry
  { stewardRulesRulesItemRetryCount :: Integer,
    stewardRulesRulesItemRetryEveryMs :: Integer
  }
  deriving (Eq, Show)

instance FromJSON StewardRulesRulesItemRetry where parseJSON = withObject "StewardRulesRulesItemRetry" (\fields -> StewardRulesRulesItemRetry <$> (fields .: "count") <*> (fields .: "everyMs"))

instance ToJSON StewardRulesRulesItemRetry where toJSON value = Object (KM.fromList (concat [[("count", toJSON (stewardRulesRulesItemRetryCount value))], [("everyMs", toJSON (stewardRulesRulesItemRetryEveryMs value))]]))

data StewardRulesRulesItemWhereItem = StewardRulesRulesItemWhereItem
  { stewardRulesRulesItemWhereItemNot :: Maybe StewardRulesRulesItemWhereItemNot,
    stewardRulesRulesItemWhereItemWord :: StewardRulesRulesItemWhereItemWord,
    stewardRulesRulesItemWhereItemOf :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON StewardRulesRulesItemWhereItem where parseJSON = withObject "StewardRulesRulesItemWhereItem" (\fields -> StewardRulesRulesItemWhereItem <$> optional fields "not" <*> (fields .: "word") <*> (fields .: "of"))

instance ToJSON StewardRulesRulesItemWhereItem where toJSON value = Object (KM.fromList (concat [optionalPair "not" (stewardRulesRulesItemWhereItemNot value), [("word", toJSON (stewardRulesRulesItemWhereItemWord value))], [("of", toJSON (stewardRulesRulesItemWhereItemOf value))]]))

data StewardRulesRulesItemWhereItemNot = StewardRulesRulesItemWhereItemNotTrue deriving (Eq, Show)

instance FromJSON StewardRulesRulesItemWhereItemNot where parseJSON = \value -> if value == Bool True then pure StewardRulesRulesItemWhereItemNotTrue else fail "unknown enumeration member"

instance ToJSON StewardRulesRulesItemWhereItemNot where toJSON StewardRulesRulesItemWhereItemNotTrue = Bool True

data StewardRulesRulesItemWhereItemWord = StewardRulesRulesItemWhereItemWordResource | StewardRulesRulesItemWhereItemWordArchived | StewardRulesRulesItemWhereItemWordContent | StewardRulesRulesItemWhereItemWordTextual | StewardRulesRulesItemWhereItemWordText deriving (Eq, Show)

instance FromJSON StewardRulesRulesItemWhereItemWord where parseJSON = \value -> if value == String "resource" then pure StewardRulesRulesItemWhereItemWordResource else if value == String "archived" then pure StewardRulesRulesItemWhereItemWordArchived else if value == String "content" then pure StewardRulesRulesItemWhereItemWordContent else if value == String "textual" then pure StewardRulesRulesItemWhereItemWordTextual else if value == String "text" then pure StewardRulesRulesItemWhereItemWordText else fail "unknown enumeration member"

instance ToJSON StewardRulesRulesItemWhereItemWord where
  toJSON StewardRulesRulesItemWhereItemWordResource = String "resource"
  toJSON StewardRulesRulesItemWhereItemWordArchived = String "archived"
  toJSON StewardRulesRulesItemWhereItemWordContent = String "content"
  toJSON StewardRulesRulesItemWhereItemWordTextual = String "textual"
  toJSON StewardRulesRulesItemWhereItemWordText = String "text"

stewardRulesRulesItemWhereItemWordText :: StewardRulesRulesItemWhereItemWord -> Text
stewardRulesRulesItemWhereItemWordText StewardRulesRulesItemWhereItemWordResource = "resource"
stewardRulesRulesItemWhereItemWordText StewardRulesRulesItemWhereItemWordArchived = "archived"
stewardRulesRulesItemWhereItemWordText StewardRulesRulesItemWhereItemWordContent = "content"
stewardRulesRulesItemWhereItemWordText StewardRulesRulesItemWhereItemWordTextual = "textual"
stewardRulesRulesItemWhereItemWordText StewardRulesRulesItemWhereItemWordText = "text"
