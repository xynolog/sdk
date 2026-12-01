-- Generated from protocol/specs/src/session/ClientSecretForm.json; do not edit.
-- Regenerate: make generate (codegen/lib/gateway_http/haskell.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.ServiceProof (secretProof) where

import Data.Text (Text)
import Xynolog.Types (ClientSecretFormGrantType (..), clientSecretFormGrantTypeText)

secretProof :: Text -> Text -> [(Text, Text)]
secretProof identity secret = [("grant_type", clientSecretFormGrantTypeText ClientSecretFormGrantTypeClientCredentials), ("client_id", identity), ("client_secret", secret)]
