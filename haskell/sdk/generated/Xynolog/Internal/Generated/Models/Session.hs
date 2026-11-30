-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Session (Session (..), SessionState (..), sessionStateText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data Session = Session
  { sessionState :: SessionState,
    sessionEmail :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON Session where parseJSON = checked "Session" $ withObject "Session" (\fields -> Session <$> (fields .: "state") <*> optional fields "email")

instance ToJSON Session where toJSON value = Object (KM.fromList (concat [[("state", toJSON (sessionState value))], optionalPair "email" (sessionEmail value)]))

instance Held Session where heldAs _ = Component "Session"

data SessionState = SessionStateValid | SessionStateExpired | SessionStateUnverified | SessionStateNone deriving (Eq, Show)

instance FromJSON SessionState where parseJSON = checked "SessionState" $ \value -> if value == String "valid" then pure SessionStateValid else if value == String "expired" then pure SessionStateExpired else if value == String "unverified" then pure SessionStateUnverified else if value == String "none" then pure SessionStateNone else fail "unknown enumeration member"

instance ToJSON SessionState where
  toJSON SessionStateValid = String "valid"
  toJSON SessionStateExpired = String "expired"
  toJSON SessionStateUnverified = String "unverified"
  toJSON SessionStateNone = String "none"

sessionStateText :: SessionState -> Text
sessionStateText SessionStateValid = "valid"
sessionStateText SessionStateExpired = "expired"
sessionStateText SessionStateUnverified = "unverified"
sessionStateText SessionStateNone = "none"
