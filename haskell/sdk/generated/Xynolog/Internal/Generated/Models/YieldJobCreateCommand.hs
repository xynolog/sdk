-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.YieldJobCreateCommand (YieldJobCreateCommand (..), YieldJobCreateCommandJobType (..), yieldJobCreateCommandJobTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Generated.Models.YieldJobParams
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data YieldJobCreateCommand = YieldJobCreateCommand
  { yieldJobCreateCommandUserId :: Maybe UserId,
    yieldJobCreateCommandRoles :: Maybe [Text],
    yieldJobCreateCommandJobType :: YieldJobCreateCommandJobType,
    yieldJobCreateCommandResourceId :: Maybe ResourceId,
    yieldJobCreateCommandParams :: YieldJobParams
  }
  deriving (Eq, Show)

instance FromJSON YieldJobCreateCommand where parseJSON = checked "YieldJobCreateCommand" $ withObject "YieldJobCreateCommand" (\fields -> YieldJobCreateCommand <$> optional fields "_userId" <*> optional fields "_roles" <*> (fields .: "jobType") <*> optional fields "resourceId" <*> (fields .: "params"))

instance ToJSON YieldJobCreateCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (yieldJobCreateCommandUserId value), optionalPair "_roles" (yieldJobCreateCommandRoles value), [("jobType", toJSON (yieldJobCreateCommandJobType value))], optionalPair "resourceId" (yieldJobCreateCommandResourceId value), [("params", toJSON (yieldJobCreateCommandParams value))]]))

instance Held YieldJobCreateCommand where heldAs _ = Component "YieldJobCreateCommand"

data YieldJobCreateCommandJobType = YieldJobCreateCommandJobTypeYield deriving (Eq, Show)

instance FromJSON YieldJobCreateCommandJobType where parseJSON = \value -> if value == String "yield" then pure YieldJobCreateCommandJobTypeYield else fail "unknown enumeration member"

instance ToJSON YieldJobCreateCommandJobType where toJSON YieldJobCreateCommandJobTypeYield = String "yield"

yieldJobCreateCommandJobTypeText :: YieldJobCreateCommandJobType -> Text
yieldJobCreateCommandJobTypeText YieldJobCreateCommandJobTypeYield = "yield"
