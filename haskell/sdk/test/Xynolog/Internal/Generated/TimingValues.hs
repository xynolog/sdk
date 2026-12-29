-- Generated from protocol/specs/src/client/timing.json; do not edit.
-- Regenerate: make generate (codegen/lib/timing/haskell.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.TimingValues (timingValues) where

import Data.Aeson (Value, toJSON)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Xynolog.Internal.Generated.ClientTiming qualified as Client
import Xynolog.Internal.Generated.TransportTiming qualified as Transport
import Xynolog.Timing

timingValues :: Map.Map Text Value
timingValues = Map.fromList [("busRequestTimeoutMs", toJSON (Client.busRequestTimeoutMs Client.protocolClientTiming)), ("emitTimeoutMs", toJSON emitTimeoutMs), ("emitRetry", toJSON (Transport.emitRetry Transport.protocolTransportTiming)), ("httpRequestTimeoutMs", toJSON (Transport.httpRequestTimeoutMs Transport.protocolTransportTiming)), ("requestRetryPauseMs", toJSON requestRetryPauseMs), ("streamOpenTimeoutMs", toJSON (Transport.streamOpenTimeoutMs Transport.protocolTransportTiming)), ("reconnectMs", toJSON (Transport.reconnectMs Transport.protocolTransportTiming)), ("maxReconnectMs", toJSON maxReconnectMs), ("degradedThresholdMs", toJSON degradedThresholdMs), ("lingerMs", toJSON (Transport.lingerMs Transport.protocolTransportTiming)), ("seenEventIdsCount", toJSON (Transport.seenEventIdsCount Transport.protocolTransportTiming)), ("reconnectDebounceMs", toJSON reconnectDebounceMs), ("lazyRemoveMs", toJSON (Transport.lazyRemoveMs Transport.protocolTransportTiming)), ("refreshRetry", toJSON refreshRetry), ("refreshBeforeExpMs", toJSON refreshBeforeExpMs), ("minRefreshDelayMs", toJSON minRefreshDelayMs), ("devicePollMs", toJSON devicePollMs), ("deviceSlowDownMs", toJSON deviceSlowDownMs), ("devicePollFloorMs", toJSON devicePollFloorMs), ("invalidationWindowMs", toJSON (Client.invalidationWindowMs Client.protocolClientTiming)), ("saveDebounceMs", toJSON saveDebounceMs), ("maxStoredBytesCount", toJSON maxStoredBytesCount), ("errorsKeptForFirstReaderCount", toJSON errorsKeptForFirstReaderCount), ("jobAskAgainMs", toJSON (Client.jobAskAgainMs Client.protocolClientTiming)), ("generationTokensCount", toJSON generationTokensCount), ("jobClaimTimeoutMs", toJSON jobClaimTimeoutMs), ("heldJobStallMs", toJSON heldJobStallMs), ("heldJobStallCheckMs", toJSON heldJobStallCheckMs), ("markCommitTimeoutMs", toJSON markCommitTimeoutMs), ("markCommitAgainMs", toJSON markCommitAgainMs), ("pdfCompileTimeoutMs", toJSON pdfCompileTimeoutMs), ("readerTimeoutMs", toJSON readerTimeoutMs), ("inferenceTimeoutMs", toJSON inferenceTimeoutMs), ("inferenceHeartbeatMs", toJSON inferenceHeartbeatMs), ("hoverDelayMs", toJSON hoverDelayMs), ("searchDebounceMs", toJSON searchDebounceMs), ("checksAtOnceCount", toJSON checksAtOnceCount), ("inferenceLimitsTimeoutMs", toJSON inferenceLimitsTimeoutMs), ("inferenceSchemaTimeoutMs", toJSON inferenceSchemaTimeoutMs), ("maxGeneratedBytesCount", toJSON maxGeneratedBytesCount)]
