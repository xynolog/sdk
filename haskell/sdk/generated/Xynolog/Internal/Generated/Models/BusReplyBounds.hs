-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.BusReplyBounds (BusReplyBounds (..), BusReplyBoundsRepliesValueValue (..), BusReplyBoundsRepliesValueValueBy (..), BusReplyBoundsRepliesValueValueGrows (..), BusReplyBoundsRepliesValueValueNever (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec

data BusReplyBounds = BusReplyBounds
  { busReplyBoundsComment :: Text,
    busReplyBoundsReplies :: KM.KeyMap (KM.KeyMap BusReplyBoundsRepliesValueValue)
  }
  deriving (Eq, Show)

instance FromJSON BusReplyBounds where parseJSON = withObject "BusReplyBounds" (\fields -> BusReplyBounds <$> (fields .: "$comment") <*> (fields .: "replies"))

instance ToJSON BusReplyBounds where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (busReplyBoundsComment value))], [("replies", toJSON (busReplyBoundsReplies value))]]))

data BusReplyBoundsRepliesValueValue = BusReplyBoundsRepliesValueValueBy BusReplyBoundsRepliesValueValueBy | BusReplyBoundsRepliesValueValueNever BusReplyBoundsRepliesValueValueNever | BusReplyBoundsRepliesValueValueGrows BusReplyBoundsRepliesValueValueGrows deriving (Eq, Show)

instance FromJSON BusReplyBoundsRepliesValueValue where parseJSON = \value -> readMember "BusReplyBoundsRepliesValueValue" [([Signature {signatureKind = ObjectKind, signatureRequired = ["by"], signatureAllowed = Just ["by"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusReplyBoundsRepliesValueValueBy <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["never"], signatureAllowed = Just ["never"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusReplyBoundsRepliesValueValueNever <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["grows"], signatureAllowed = Just ["grows"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusReplyBoundsRepliesValueValueGrows <$> parseJSON value)] value

instance ToJSON BusReplyBoundsRepliesValueValue where
  toJSON (BusReplyBoundsRepliesValueValueBy value) = toJSON value
  toJSON (BusReplyBoundsRepliesValueValueNever value) = toJSON value
  toJSON (BusReplyBoundsRepliesValueValueGrows value) = toJSON value

data BusReplyBoundsRepliesValueValueBy = MkBusReplyBoundsRepliesValueValueBy
  { busReplyBoundsRepliesValueValueByBy :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusReplyBoundsRepliesValueValueBy where parseJSON = withObject "BusReplyBoundsRepliesValueValueBy" (\fields -> MkBusReplyBoundsRepliesValueValueBy <$> (fields .: "by"))

instance ToJSON BusReplyBoundsRepliesValueValueBy where toJSON value = Object (KM.fromList (concat [[("by", toJSON (busReplyBoundsRepliesValueValueByBy value))]]))

data BusReplyBoundsRepliesValueValueGrows = MkBusReplyBoundsRepliesValueValueGrows
  { busReplyBoundsRepliesValueValueGrowsGrows :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusReplyBoundsRepliesValueValueGrows where parseJSON = withObject "BusReplyBoundsRepliesValueValueGrows" (\fields -> MkBusReplyBoundsRepliesValueValueGrows <$> (fields .: "grows"))

instance ToJSON BusReplyBoundsRepliesValueValueGrows where toJSON value = Object (KM.fromList (concat [[("grows", toJSON (busReplyBoundsRepliesValueValueGrowsGrows value))]]))

data BusReplyBoundsRepliesValueValueNever = MkBusReplyBoundsRepliesValueValueNever
  { busReplyBoundsRepliesValueValueNeverNever :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusReplyBoundsRepliesValueValueNever where parseJSON = withObject "BusReplyBoundsRepliesValueValueNever" (\fields -> MkBusReplyBoundsRepliesValueValueNever <$> (fields .: "never"))

instance ToJSON BusReplyBoundsRepliesValueValueNever where toJSON value = Object (KM.fromList (concat [[("never", toJSON (busReplyBoundsRepliesValueValueNeverNever value))]]))
