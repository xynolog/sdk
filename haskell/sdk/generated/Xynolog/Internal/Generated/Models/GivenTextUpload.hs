-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.GivenTextUpload (GivenTextUpload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Binary
import Xynolog.Internal.Generated.Models.GivenTextKind
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data GivenTextUpload = GivenTextUpload
  { givenTextUploadMadeAs :: GivenTextKind,
    givenTextUploadFile :: Binary
  }
  deriving (Eq, Show)

instance FromJSON GivenTextUpload where parseJSON = checked "GivenTextUpload" $ withObject "GivenTextUpload" (\fields -> GivenTextUpload <$> (fields .: "madeAs") <*> (fields .: "file"))

instance ToJSON GivenTextUpload where toJSON value = Object (KM.fromList (concat [[("madeAs", toJSON (givenTextUploadMadeAs value))], [("file", toJSON (givenTextUploadFile value))]]))

instance Held GivenTextUpload where heldAs _ = Component "GivenTextUpload"
