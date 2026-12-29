-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RepresentationAddedPayload (RepresentationAddedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.Representation
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RepresentationAddedPayload = RepresentationAddedPayload
  { representationAddedPayloadRepresentation :: Representation,
    representationAddedPayloadJobId :: Maybe JobId
  }
  deriving (Eq, Show)

instance FromJSON RepresentationAddedPayload where parseJSON = checked "RepresentationAddedPayload" $ withObject "RepresentationAddedPayload" (\fields -> RepresentationAddedPayload <$> (fields .: "representation") <*> optional fields "jobId")

instance ToJSON RepresentationAddedPayload where toJSON value = Object (KM.fromList (concat [[("representation", toJSON (representationAddedPayloadRepresentation value))], optionalPair "jobId" (representationAddedPayloadJobId value)]))

instance Held RepresentationAddedPayload where heldAs _ = Component "RepresentationAddedPayload"
