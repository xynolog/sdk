-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.KnowledgeBase (KnowledgeBase (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.KbDid
import Xynolog.Internal.Generated.Models.KbEndpoint
import Xynolog.Internal.Generated.Models.KbRead
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data KnowledgeBase = KnowledgeBase
  { knowledgeBaseId :: Text,
    knowledgeBaseLabel :: Text,
    knowledgeBaseEndpoint :: KbEndpoint,
    knowledgeBaseDid :: KbDid,
    knowledgeBaseLastRead :: Maybe KbRead
  }
  deriving (Eq, Show)

instance FromJSON KnowledgeBase where parseJSON = checked "KnowledgeBase" $ withObject "KnowledgeBase" (\fields -> KnowledgeBase <$> (fields .: "id") <*> (fields .: "label") <*> (fields .: "endpoint") <*> (fields .: "did") <*> optional fields "lastRead")

instance ToJSON KnowledgeBase where toJSON value = Object (KM.fromList (concat [[("id", toJSON (knowledgeBaseId value))], [("label", toJSON (knowledgeBaseLabel value))], [("endpoint", toJSON (knowledgeBaseEndpoint value))], [("did", toJSON (knowledgeBaseDid value))], optionalPair "lastRead" (knowledgeBaseLastRead value)]))

instance Held KnowledgeBase where heldAs _ = Component "KnowledgeBase"
