-- Generated from protocol/specs/src/service-telemetry/log-lines.json; do not edit.
-- Regenerate: make generate (codegen/lib/bus/log_lines.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.BusLogLine (BusOp (..), busOpText, BusPart (..), busPartText) where

import Data.Text (Text)

-- | What a bus log line says was done: each of the table's ops.
data BusOp = BusOpEmit | BusOpRecv | BusOpSse | BusOpPut | BusOpGet | BusOpLinger deriving (Bounded, Enum, Eq, Show)

-- | Its text, as the table writes it.
busOpText :: BusOp -> Text
busOpText BusOpEmit = "EMIT"
busOpText BusOpRecv = "RECV"
busOpText BusOpSse = "SSE"
busOpText BusOpPut = "PUT"
busOpText BusOpGet = "GET"
busOpText BusOpLinger = "LINGER"

-- | What may follow a bus log line's head, in the table's order: each part's placeholder, which the part's text holds in braces after its label.
data BusPart = BusPartScope | BusPartCorrelationId | BusPartTraceId deriving (Bounded, Enum, Eq, Show)

-- | Its text, as the table writes it.
busPartText :: BusPart -> Text
busPartText BusPartScope = "scope"
busPartText BusPartCorrelationId = "correlationId"
busPartText BusPartTraceId = "traceId"
