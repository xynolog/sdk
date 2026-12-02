-- Generated from protocol/specs/src/service-telemetry/log-lines.json; do not edit.
-- Regenerate: make generate (codegen/lib/bus/log_lines.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.BusLogLine (BusPart (..), busPartText) where

import Data.Text (Text)

-- | What may follow a bus log line's head, in the table's order: each part's placeholder, which the part's text holds in braces after its label.
data BusPart = BusPartScope | BusPartCorrelationId | BusPartTraceId deriving (Bounded, Enum, Eq, Show)

-- | Its text, as the table writes it.
busPartText :: BusPart -> Text
busPartText BusPartScope = "scope"
busPartText BusPartCorrelationId = "correlationId"
busPartText BusPartTraceId = "traceId"
