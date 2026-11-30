-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Delivered (Delivered (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.TraceCarrier
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data Delivered p = Delivered
  { deliveredPayload :: p,
    deliveredCorrelationId :: Maybe Text,
    deliveredScope :: Maybe ResourceId,
    deliveredUserId :: Maybe UserId,
    deliveredTrace :: Maybe TraceCarrier
  }
  deriving (Eq, Show)

instance (FromJSON p) => FromJSON (Delivered p) where parseJSON = checked "Delivered" $ withObject "Delivered" (\fields -> Delivered <$> (fields .: "payload") <*> optional fields "correlationId" <*> optional fields "scope" <*> optional fields "userId" <*> optional fields "trace")

instance (ToJSON p) => ToJSON (Delivered p) where toJSON value = Object (KM.fromList (concat [[("payload", toJSON (deliveredPayload value))], optionalPair "correlationId" (deliveredCorrelationId value), optionalPair "scope" (deliveredScope value), optionalPair "userId" (deliveredUserId value), optionalPair "trace" (deliveredTrace value)]))

instance Held (Delivered p) where heldAs _ = Component "Delivered"
