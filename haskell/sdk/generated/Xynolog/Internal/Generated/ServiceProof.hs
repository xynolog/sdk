-- Generated from protocol/specs/src/session/ClientSecretForm.json; do not edit.
-- Regenerate: make generate (codegen/lib/client_types/client_types.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.ServiceProof (secretProof) where

import Data.Text (Text)

secretProof :: Text -> Text -> [(Text, Text)]
secretProof identity secret = [("grant_type", "client_credentials"), ("client_id", identity), ("client_secret", secret)]
