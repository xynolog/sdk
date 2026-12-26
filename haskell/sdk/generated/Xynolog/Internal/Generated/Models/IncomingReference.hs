-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.IncomingReference (IncomingReference (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationReference
import Xynolog.Internal.Generated.Models.ConversationReference
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data IncomingReference = IncomingReferenceAnnotationReference AnnotationReference | IncomingReferenceConversationReference ConversationReference deriving (Eq, Show)

instance FromJSON IncomingReference where parseJSON = checked "IncomingReference" $ \value -> readMember "IncomingReference" [([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "id", "target"], signatureAllowed = Nothing, signatureFixed = [("kind", [String "annotation"])], signatureShape = Nothing, signatureValues = Nothing}], IncomingReferenceAnnotationReference <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "conversationId"], signatureAllowed = Nothing, signatureFixed = [("kind", [String "conversation"])], signatureShape = Nothing, signatureValues = Nothing}], IncomingReferenceConversationReference <$> parseJSON value)] value

instance ToJSON IncomingReference where
  toJSON (IncomingReferenceAnnotationReference value) = toJSON value
  toJSON (IncomingReferenceConversationReference value) = toJSON value

instance Held IncomingReference where heldAs _ = Component "IncomingReference"
