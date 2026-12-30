-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.StewardRules (StewardRules (..), StewardRulesDefinitionsItem (..), StewardRulesDefinitionsItemWaysItem (..), StewardRulesRulesItem (..), StewardRulesRulesItemFor (..), StewardRulesRulesItemForWord (..), stewardRulesRulesItemForWordText, StewardRulesRulesItemHolds (..), StewardRulesRulesItemMake (..), StewardRulesRulesItemRetry (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield
import Xynolog.Internal.Generated.Models.StewardRulePart

data StewardRules = StewardRules
  { stewardRulesComment :: Text,
    stewardRulesDefinitions :: [StewardRulesDefinitionsItem],
    stewardRulesRules :: [StewardRulesRulesItem],
    stewardRulesPauseAfterCount :: Integer
  }
  deriving (Eq, Show)

instance FromJSON StewardRules where parseJSON = withObject "StewardRules" (\fields -> StewardRules <$> (fields .: "$comment") <*> (fields .: "definitions") <*> (fields .: "rules") <*> (fields .: "pauseAfterCount"))

instance ToJSON StewardRules where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (stewardRulesComment value))], [("definitions", toJSON (stewardRulesDefinitions value))], [("rules", toJSON (stewardRulesRules value))], [("pauseAfterCount", toJSON (stewardRulesPauseAfterCount value))]]))

data StewardRulesDefinitionsItem = StewardRulesDefinitionsItem
  { stewardRulesDefinitionsItemWord :: Text,
    stewardRulesDefinitionsItemOf :: [Text],
    stewardRulesDefinitionsItemWays :: [StewardRulesDefinitionsItemWaysItem]
  }
  deriving (Eq, Show)

instance FromJSON StewardRulesDefinitionsItem where parseJSON = withObject "StewardRulesDefinitionsItem" (\fields -> StewardRulesDefinitionsItem <$> (fields .: "word") <*> (fields .: "of") <*> (fields .: "ways"))

instance ToJSON StewardRulesDefinitionsItem where toJSON value = Object (KM.fromList (concat [[("word", toJSON (stewardRulesDefinitionsItemWord value))], [("of", toJSON (stewardRulesDefinitionsItemOf value))], [("ways", toJSON (stewardRulesDefinitionsItemWays value))]]))

data StewardRulesDefinitionsItemWaysItem = StewardRulesDefinitionsItemWaysItem
  { stewardRulesDefinitionsItemWaysItemName :: Text,
    stewardRulesDefinitionsItemWaysItemWhere :: [StewardRulePart]
  }
  deriving (Eq, Show)

instance FromJSON StewardRulesDefinitionsItemWaysItem where parseJSON = withObject "StewardRulesDefinitionsItemWaysItem" (\fields -> StewardRulesDefinitionsItemWaysItem <$> (fields .: "name") <*> (fields .: "where"))

instance ToJSON StewardRulesDefinitionsItemWaysItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (stewardRulesDefinitionsItemWaysItemName value))], [("where", toJSON (stewardRulesDefinitionsItemWaysItemWhere value))]]))

data StewardRulesRulesItem = StewardRulesRulesItem
  { stewardRulesRulesItemName :: Text,
    stewardRulesRulesItemWhere :: [StewardRulePart],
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
  { stewardRulesRulesItemHoldsWord :: Text,
    stewardRulesRulesItemHoldsOf :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON StewardRulesRulesItemHolds where parseJSON = withObject "StewardRulesRulesItemHolds" (\fields -> StewardRulesRulesItemHolds <$> (fields .: "word") <*> (fields .: "of"))

instance ToJSON StewardRulesRulesItemHolds where toJSON value = Object (KM.fromList (concat [[("word", toJSON (stewardRulesRulesItemHoldsWord value))], [("of", toJSON (stewardRulesRulesItemHoldsOf value))]]))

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
