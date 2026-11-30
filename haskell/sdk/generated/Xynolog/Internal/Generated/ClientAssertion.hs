-- Generated from session/client-assertion-cases.json; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/constants.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.ClientAssertion (assertionType, lifetimeSeconds) where

import Data.Text (Text)

assertionType :: Text
assertionType = "urn:ietf:params:oauth:client-assertion-type:jwt-bearer"

lifetimeSeconds :: Integer
lifetimeSeconds = 60
