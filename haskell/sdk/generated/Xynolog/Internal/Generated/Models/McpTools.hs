-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.McpTools (McpTools (..), McpToolsToolsItem (..), McpToolsToolsItemArgumentsItem (..), McpToolsToolsItemArgumentsItemArgumentMember (..), McpToolsToolsItemArgumentsItemComponent (..), McpToolsToolsItemArgumentsItemComponentList (..), McpToolsToolsItemArgumentsItemComponentListListOf (..), McpToolsToolsItemArgumentsItemComponentListListOfListOfMember (..), McpToolsToolsItemArgumentsItemOwn (..), McpToolsToolsItemDestructive (..), McpToolsToolsItemReadOnly (..), McpToolsToolsItemResult (..), McpToolsToolsItemResultMembers (..), McpToolsToolsItemResultMembersMembersValue (..), McpToolsToolsItemResultMembersMembersValueResultComponent (..), McpToolsToolsItemResultMembersMembersValueResultComponentList (..), McpToolsToolsItemResultMembersMembersValueResultComponentListListOf (..), McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember (..), McpToolsToolsItemResultMembersMembersValueResultMember (..), McpToolsToolsItemResultMembersMembersValueResultOwn (..), McpToolsToolsItemResultWhole (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data McpTools = McpTools
  { mcpToolsComment :: Text,
    mcpToolsKb :: Value,
    mcpToolsTools :: [McpToolsToolsItem],
    mcpToolsLeftOut :: KM.KeyMap Text
  }
  deriving (Eq, Show)

instance FromJSON McpTools where parseJSON = checked "McpTools" $ withObject "McpTools" (\fields -> McpTools <$> (fields .: "$comment") <*> (fields .: "kb") <*> (fields .: "tools") <*> (fields .: "leftOut"))

instance ToJSON McpTools where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (mcpToolsComment value))], [("kb", toJSON (mcpToolsKb value))], [("tools", toJSON (mcpToolsTools value))], [("leftOut", toJSON (mcpToolsLeftOut value))]]))

instance Held McpTools where heldAs _ = Component "McpTools"

data McpToolsToolsItem = McpToolsToolsItem
  { mcpToolsToolsItemName :: Text,
    mcpToolsToolsItemTitle :: Text,
    mcpToolsToolsItemDescription :: Text,
    mcpToolsToolsItemCalls :: [Text],
    mcpToolsToolsItemReadOnly :: Maybe McpToolsToolsItemReadOnly,
    mcpToolsToolsItemDestructive :: Maybe McpToolsToolsItemDestructive,
    mcpToolsToolsItemArguments :: [McpToolsToolsItemArgumentsItem],
    mcpToolsToolsItemResult :: Maybe McpToolsToolsItemResult
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItem where parseJSON = withObject "McpToolsToolsItem" (\fields -> McpToolsToolsItem <$> (fields .: "name") <*> (fields .: "title") <*> (fields .: "description") <*> (fields .: "calls") <*> optional fields "readOnly" <*> optional fields "destructive" <*> (fields .: "arguments") <*> optional fields "result")

instance ToJSON McpToolsToolsItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (mcpToolsToolsItemName value))], [("title", toJSON (mcpToolsToolsItemTitle value))], [("description", toJSON (mcpToolsToolsItemDescription value))], [("calls", toJSON (mcpToolsToolsItemCalls value))], optionalPair "readOnly" (mcpToolsToolsItemReadOnly value), optionalPair "destructive" (mcpToolsToolsItemDestructive value), [("arguments", toJSON (mcpToolsToolsItemArguments value))], optionalPair "result" (mcpToolsToolsItemResult value)]))

data McpToolsToolsItemArgumentsItem = McpToolsToolsItemArgumentsItemArgumentMember McpToolsToolsItemArgumentsItemArgumentMember | McpToolsToolsItemArgumentsItemComponent McpToolsToolsItemArgumentsItemComponent | McpToolsToolsItemArgumentsItemComponentList McpToolsToolsItemArgumentsItemComponentList | McpToolsToolsItemArgumentsItemOwn McpToolsToolsItemArgumentsItemOwn deriving (Eq, Show)

instance FromJSON McpToolsToolsItemArgumentsItem where parseJSON = \value -> readMember "McpToolsToolsItemArgumentsItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["from", "member"], signatureAllowed = Just ["from", "member", "optional"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemArgumentsItemArgumentMember <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "required", "schema"], signatureAllowed = Just ["name", "required", "schema"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemArgumentsItemComponent <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "required", "listOf"], signatureAllowed = Just ["name", "required", "listOf"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemArgumentsItemComponentList <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "required", "own"], signatureAllowed = Just ["name", "required", "own"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemArgumentsItemOwn <$> parseJSON value)] value

instance ToJSON McpToolsToolsItemArgumentsItem where
  toJSON (McpToolsToolsItemArgumentsItemArgumentMember value) = toJSON value
  toJSON (McpToolsToolsItemArgumentsItemComponent value) = toJSON value
  toJSON (McpToolsToolsItemArgumentsItemComponentList value) = toJSON value
  toJSON (McpToolsToolsItemArgumentsItemOwn value) = toJSON value

data McpToolsToolsItemArgumentsItemArgumentMember = MkMcpToolsToolsItemArgumentsItemArgumentMember
  { mcpToolsToolsItemArgumentsItemArgumentMemberFrom :: Text,
    mcpToolsToolsItemArgumentsItemArgumentMemberMember :: Text,
    mcpToolsToolsItemArgumentsItemArgumentMemberOptional :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemArgumentsItemArgumentMember where parseJSON = withObject "McpToolsToolsItemArgumentsItemArgumentMember" (\fields -> MkMcpToolsToolsItemArgumentsItemArgumentMember <$> (fields .: "from") <*> (fields .: "member") <*> optional fields "optional")

instance ToJSON McpToolsToolsItemArgumentsItemArgumentMember where toJSON value = Object (KM.fromList (concat [[("from", toJSON (mcpToolsToolsItemArgumentsItemArgumentMemberFrom value))], [("member", toJSON (mcpToolsToolsItemArgumentsItemArgumentMemberMember value))], optionalPair "optional" (mcpToolsToolsItemArgumentsItemArgumentMemberOptional value)]))

data McpToolsToolsItemArgumentsItemComponent = MkMcpToolsToolsItemArgumentsItemComponent
  { mcpToolsToolsItemArgumentsItemComponentName :: Text,
    mcpToolsToolsItemArgumentsItemComponentRequired :: Bool,
    mcpToolsToolsItemArgumentsItemComponentSchema :: Text
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemArgumentsItemComponent where parseJSON = withObject "McpToolsToolsItemArgumentsItemComponent" (\fields -> MkMcpToolsToolsItemArgumentsItemComponent <$> (fields .: "name") <*> (fields .: "required") <*> (fields .: "schema"))

instance ToJSON McpToolsToolsItemArgumentsItemComponent where toJSON value = Object (KM.fromList (concat [[("name", toJSON (mcpToolsToolsItemArgumentsItemComponentName value))], [("required", toJSON (mcpToolsToolsItemArgumentsItemComponentRequired value))], [("schema", toJSON (mcpToolsToolsItemArgumentsItemComponentSchema value))]]))

data McpToolsToolsItemArgumentsItemComponentList = MkMcpToolsToolsItemArgumentsItemComponentList
  { mcpToolsToolsItemArgumentsItemComponentListName :: Text,
    mcpToolsToolsItemArgumentsItemComponentListRequired :: Bool,
    mcpToolsToolsItemArgumentsItemComponentListListOf :: McpToolsToolsItemArgumentsItemComponentListListOf
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemArgumentsItemComponentList where parseJSON = withObject "McpToolsToolsItemArgumentsItemComponentList" (\fields -> MkMcpToolsToolsItemArgumentsItemComponentList <$> (fields .: "name") <*> (fields .: "required") <*> (fields .: "listOf"))

instance ToJSON McpToolsToolsItemArgumentsItemComponentList where toJSON value = Object (KM.fromList (concat [[("name", toJSON (mcpToolsToolsItemArgumentsItemComponentListName value))], [("required", toJSON (mcpToolsToolsItemArgumentsItemComponentListRequired value))], [("listOf", toJSON (mcpToolsToolsItemArgumentsItemComponentListListOf value))]]))

data McpToolsToolsItemArgumentsItemComponentListListOf = McpToolsToolsItemArgumentsItemComponentListListOfText Text | McpToolsToolsItemArgumentsItemComponentListListOfListOfMember McpToolsToolsItemArgumentsItemComponentListListOfListOfMember deriving (Eq, Show)

instance FromJSON McpToolsToolsItemArgumentsItemComponentListListOf where parseJSON = \value -> readMember "McpToolsToolsItemArgumentsItemComponentListListOf" [([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemArgumentsItemComponentListListOfText <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["from", "member"], signatureAllowed = Just ["from", "member"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemArgumentsItemComponentListListOfListOfMember <$> parseJSON value)] value

instance ToJSON McpToolsToolsItemArgumentsItemComponentListListOf where
  toJSON (McpToolsToolsItemArgumentsItemComponentListListOfText value) = toJSON value
  toJSON (McpToolsToolsItemArgumentsItemComponentListListOfListOfMember value) = toJSON value

data McpToolsToolsItemArgumentsItemComponentListListOfListOfMember = MkMcpToolsToolsItemArgumentsItemComponentListListOfListOfMember
  { mcpToolsToolsItemArgumentsItemComponentListListOfListOfMemberFrom :: Text,
    mcpToolsToolsItemArgumentsItemComponentListListOfListOfMemberMember :: Text
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemArgumentsItemComponentListListOfListOfMember where parseJSON = withObject "McpToolsToolsItemArgumentsItemComponentListListOfListOfMember" (\fields -> MkMcpToolsToolsItemArgumentsItemComponentListListOfListOfMember <$> (fields .: "from") <*> (fields .: "member"))

instance ToJSON McpToolsToolsItemArgumentsItemComponentListListOfListOfMember where toJSON value = Object (KM.fromList (concat [[("from", toJSON (mcpToolsToolsItemArgumentsItemComponentListListOfListOfMemberFrom value))], [("member", toJSON (mcpToolsToolsItemArgumentsItemComponentListListOfListOfMemberMember value))]]))

data McpToolsToolsItemArgumentsItemOwn = MkMcpToolsToolsItemArgumentsItemOwn
  { mcpToolsToolsItemArgumentsItemOwnName :: Text,
    mcpToolsToolsItemArgumentsItemOwnRequired :: Bool,
    mcpToolsToolsItemArgumentsItemOwnOwn :: Value
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemArgumentsItemOwn where parseJSON = withObject "McpToolsToolsItemArgumentsItemOwn" (\fields -> MkMcpToolsToolsItemArgumentsItemOwn <$> (fields .: "name") <*> (fields .: "required") <*> (fields .: "own"))

instance ToJSON McpToolsToolsItemArgumentsItemOwn where toJSON value = Object (KM.fromList (concat [[("name", toJSON (mcpToolsToolsItemArgumentsItemOwnName value))], [("required", toJSON (mcpToolsToolsItemArgumentsItemOwnRequired value))], [("own", toJSON (mcpToolsToolsItemArgumentsItemOwnOwn value))]]))

data McpToolsToolsItemDestructive = McpToolsToolsItemDestructiveTrue deriving (Eq, Show)

instance FromJSON McpToolsToolsItemDestructive where parseJSON = \value -> if value == Bool True then pure McpToolsToolsItemDestructiveTrue else fail "unknown enumeration member"

instance ToJSON McpToolsToolsItemDestructive where toJSON McpToolsToolsItemDestructiveTrue = Bool True

data McpToolsToolsItemReadOnly = McpToolsToolsItemReadOnlyTrue deriving (Eq, Show)

instance FromJSON McpToolsToolsItemReadOnly where parseJSON = \value -> if value == Bool True then pure McpToolsToolsItemReadOnlyTrue else fail "unknown enumeration member"

instance ToJSON McpToolsToolsItemReadOnly where toJSON McpToolsToolsItemReadOnlyTrue = Bool True

data McpToolsToolsItemResult = McpToolsToolsItemResultWhole McpToolsToolsItemResultWhole | McpToolsToolsItemResultMembers McpToolsToolsItemResultMembers deriving (Eq, Show)

instance FromJSON McpToolsToolsItemResult where parseJSON = \value -> readMember "McpToolsToolsItemResult" [([Signature {signatureKind = ObjectKind, signatureRequired = ["component"], signatureAllowed = Just ["component"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemResultWhole <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["members"], signatureAllowed = Just ["members"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemResultMembers <$> parseJSON value)] value

instance ToJSON McpToolsToolsItemResult where
  toJSON (McpToolsToolsItemResultWhole value) = toJSON value
  toJSON (McpToolsToolsItemResultMembers value) = toJSON value

data McpToolsToolsItemResultMembers = MkMcpToolsToolsItemResultMembers
  { mcpToolsToolsItemResultMembersMembers :: KM.KeyMap McpToolsToolsItemResultMembersMembersValue
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemResultMembers where parseJSON = withObject "McpToolsToolsItemResultMembers" (\fields -> MkMcpToolsToolsItemResultMembers <$> (fields .: "members"))

instance ToJSON McpToolsToolsItemResultMembers where toJSON value = Object (KM.fromList (concat [[("members", toJSON (mcpToolsToolsItemResultMembersMembers value))]]))

data McpToolsToolsItemResultMembersMembersValue = McpToolsToolsItemResultMembersMembersValueResultMember McpToolsToolsItemResultMembersMembersValueResultMember | McpToolsToolsItemResultMembersMembersValueResultComponent McpToolsToolsItemResultMembersMembersValueResultComponent | McpToolsToolsItemResultMembersMembersValueResultComponentList McpToolsToolsItemResultMembersMembersValueResultComponentList | McpToolsToolsItemResultMembersMembersValueResultOwn McpToolsToolsItemResultMembersMembersValueResultOwn deriving (Eq, Show)

instance FromJSON McpToolsToolsItemResultMembersMembersValue where parseJSON = \value -> readMember "McpToolsToolsItemResultMembersMembersValue" [([Signature {signatureKind = ObjectKind, signatureRequired = ["from", "member", "required"], signatureAllowed = Just ["from", "member", "required"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemResultMembersMembersValueResultMember <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["required", "schema"], signatureAllowed = Just ["required", "schema"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemResultMembersMembersValueResultComponent <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["required", "listOf"], signatureAllowed = Just ["required", "listOf"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemResultMembersMembersValueResultComponentList <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["required", "own"], signatureAllowed = Just ["required", "own"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemResultMembersMembersValueResultOwn <$> parseJSON value)] value

instance ToJSON McpToolsToolsItemResultMembersMembersValue where
  toJSON (McpToolsToolsItemResultMembersMembersValueResultMember value) = toJSON value
  toJSON (McpToolsToolsItemResultMembersMembersValueResultComponent value) = toJSON value
  toJSON (McpToolsToolsItemResultMembersMembersValueResultComponentList value) = toJSON value
  toJSON (McpToolsToolsItemResultMembersMembersValueResultOwn value) = toJSON value

data McpToolsToolsItemResultMembersMembersValueResultComponent = MkMcpToolsToolsItemResultMembersMembersValueResultComponent
  { mcpToolsToolsItemResultMembersMembersValueResultComponentRequired :: Bool,
    mcpToolsToolsItemResultMembersMembersValueResultComponentSchema :: Text
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemResultMembersMembersValueResultComponent where parseJSON = withObject "McpToolsToolsItemResultMembersMembersValueResultComponent" (\fields -> MkMcpToolsToolsItemResultMembersMembersValueResultComponent <$> (fields .: "required") <*> (fields .: "schema"))

instance ToJSON McpToolsToolsItemResultMembersMembersValueResultComponent where toJSON value = Object (KM.fromList (concat [[("required", toJSON (mcpToolsToolsItemResultMembersMembersValueResultComponentRequired value))], [("schema", toJSON (mcpToolsToolsItemResultMembersMembersValueResultComponentSchema value))]]))

data McpToolsToolsItemResultMembersMembersValueResultComponentList = MkMcpToolsToolsItemResultMembersMembersValueResultComponentList
  { mcpToolsToolsItemResultMembersMembersValueResultComponentListRequired :: Bool,
    mcpToolsToolsItemResultMembersMembersValueResultComponentListListOf :: McpToolsToolsItemResultMembersMembersValueResultComponentListListOf
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemResultMembersMembersValueResultComponentList where parseJSON = withObject "McpToolsToolsItemResultMembersMembersValueResultComponentList" (\fields -> MkMcpToolsToolsItemResultMembersMembersValueResultComponentList <$> (fields .: "required") <*> (fields .: "listOf"))

instance ToJSON McpToolsToolsItemResultMembersMembersValueResultComponentList where toJSON value = Object (KM.fromList (concat [[("required", toJSON (mcpToolsToolsItemResultMembersMembersValueResultComponentListRequired value))], [("listOf", toJSON (mcpToolsToolsItemResultMembersMembersValueResultComponentListListOf value))]]))

data McpToolsToolsItemResultMembersMembersValueResultComponentListListOf = McpToolsToolsItemResultMembersMembersValueResultComponentListListOfText Text | McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember deriving (Eq, Show)

instance FromJSON McpToolsToolsItemResultMembersMembersValueResultComponentListListOf where parseJSON = \value -> readMember "McpToolsToolsItemResultMembersMembersValueResultComponentListListOf" [([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemResultMembersMembersValueResultComponentListListOfText <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["from", "member"], signatureAllowed = Just ["from", "member"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember <$> parseJSON value)] value

instance ToJSON McpToolsToolsItemResultMembersMembersValueResultComponentListListOf where
  toJSON (McpToolsToolsItemResultMembersMembersValueResultComponentListListOfText value) = toJSON value
  toJSON (McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember value) = toJSON value

data McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember = MkMcpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember
  { mcpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMemberFrom :: Text,
    mcpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMemberMember :: Text
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember where parseJSON = withObject "McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember" (\fields -> MkMcpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember <$> (fields .: "from") <*> (fields .: "member"))

instance ToJSON McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember where toJSON value = Object (KM.fromList (concat [[("from", toJSON (mcpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMemberFrom value))], [("member", toJSON (mcpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMemberMember value))]]))

data McpToolsToolsItemResultMembersMembersValueResultMember = MkMcpToolsToolsItemResultMembersMembersValueResultMember
  { mcpToolsToolsItemResultMembersMembersValueResultMemberFrom :: Text,
    mcpToolsToolsItemResultMembersMembersValueResultMemberMember :: Text,
    mcpToolsToolsItemResultMembersMembersValueResultMemberRequired :: Bool
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemResultMembersMembersValueResultMember where parseJSON = withObject "McpToolsToolsItemResultMembersMembersValueResultMember" (\fields -> MkMcpToolsToolsItemResultMembersMembersValueResultMember <$> (fields .: "from") <*> (fields .: "member") <*> (fields .: "required"))

instance ToJSON McpToolsToolsItemResultMembersMembersValueResultMember where toJSON value = Object (KM.fromList (concat [[("from", toJSON (mcpToolsToolsItemResultMembersMembersValueResultMemberFrom value))], [("member", toJSON (mcpToolsToolsItemResultMembersMembersValueResultMemberMember value))], [("required", toJSON (mcpToolsToolsItemResultMembersMembersValueResultMemberRequired value))]]))

data McpToolsToolsItemResultMembersMembersValueResultOwn = MkMcpToolsToolsItemResultMembersMembersValueResultOwn
  { mcpToolsToolsItemResultMembersMembersValueResultOwnRequired :: Bool,
    mcpToolsToolsItemResultMembersMembersValueResultOwnOwn :: Value
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemResultMembersMembersValueResultOwn where parseJSON = withObject "McpToolsToolsItemResultMembersMembersValueResultOwn" (\fields -> MkMcpToolsToolsItemResultMembersMembersValueResultOwn <$> (fields .: "required") <*> (fields .: "own"))

instance ToJSON McpToolsToolsItemResultMembersMembersValueResultOwn where toJSON value = Object (KM.fromList (concat [[("required", toJSON (mcpToolsToolsItemResultMembersMembersValueResultOwnRequired value))], [("own", toJSON (mcpToolsToolsItemResultMembersMembersValueResultOwnOwn value))]]))

data McpToolsToolsItemResultWhole = MkMcpToolsToolsItemResultWhole
  { mcpToolsToolsItemResultWholeComponent :: Text
  }
  deriving (Eq, Show)

instance FromJSON McpToolsToolsItemResultWhole where parseJSON = withObject "McpToolsToolsItemResultWhole" (\fields -> MkMcpToolsToolsItemResultWhole <$> (fields .: "component"))

instance ToJSON McpToolsToolsItemResultWhole where toJSON value = Object (KM.fromList (concat [[("component", toJSON (mcpToolsToolsItemResultWholeComponent value))]]))
