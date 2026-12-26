-- Generated from protocol/specs/src/client/timing.json; do not edit.
-- Regenerate: make generate (codegen/lib/timing/haskell.ml)
module Xynolog.Timing (emitTimeoutMs, requestRetryPauseMs, maxReconnectMs, degradedThresholdMs, reconnectDebounceMs, refreshRetry, refreshBeforeExpMs, minRefreshDelayMs, devicePollMs, deviceSlowDownMs, devicePollFloorMs, saveDebounceMs, maxStoredBytesCount, errorsKeptForFirstReaderCount, jobPollMs, jobPollTimeoutMs, generationStallFloorMs, generationStallPerTokenMs, generationStallAssumedTokensCount, delegateSilenceMs, jobClaimTimeoutMs, heldJobStallMs, heldJobStallCheckMs, markCommitTimeoutMs, markCommitAgainMs, generatedTextAsksCount, pdfCompileTimeoutMs, inferenceTimeoutMs, inferenceHeartbeatMs, anchoredTextReaskMs, hoverDelayMs, searchDebounceMs, discoveryIntervalMs, checksAtOnceCount, inferenceLimitsTimeoutMs, inferenceSchemaTimeoutMs) where

import Xynolog.Types (RetryBudget (..))

emitTimeoutMs :: Integer
emitTimeoutMs = 30000

requestRetryPauseMs :: Integer
requestRetryPauseMs = 300

maxReconnectMs :: Integer
maxReconnectMs = 60000

degradedThresholdMs :: Integer
degradedThresholdMs = 3000

reconnectDebounceMs :: Integer
reconnectDebounceMs = 100

refreshRetry :: RetryBudget
refreshRetry = RetryBudget {retryBudgetAttempts = 4, retryBudgetInitialDelayMs = 500, retryBudgetMaxDelayMs = 4000}

refreshBeforeExpMs :: Integer
refreshBeforeExpMs = 300000

minRefreshDelayMs :: Integer
minRefreshDelayMs = 10000

devicePollMs :: Integer
devicePollMs = 5000

deviceSlowDownMs :: Integer
deviceSlowDownMs = 5000

devicePollFloorMs :: Integer
devicePollFloorMs = 1000

saveDebounceMs :: Integer
saveDebounceMs = 50

maxStoredBytesCount :: Integer
maxStoredBytesCount = 2097152

errorsKeptForFirstReaderCount :: Integer
errorsKeptForFirstReaderCount = 100

jobPollMs :: Integer
jobPollMs = 1000

jobPollTimeoutMs :: Integer
jobPollTimeoutMs = 60000

generationStallFloorMs :: Integer
generationStallFloorMs = 120000

generationStallPerTokenMs :: Integer
generationStallPerTokenMs = 75

generationStallAssumedTokensCount :: Integer
generationStallAssumedTokensCount = 500

delegateSilenceMs :: Integer
delegateSilenceMs = 180000

jobClaimTimeoutMs :: Integer
jobClaimTimeoutMs = 10000

heldJobStallMs :: Integer
heldJobStallMs = 900000

heldJobStallCheckMs :: Integer
heldJobStallCheckMs = 60000

markCommitTimeoutMs :: Integer
markCommitTimeoutMs = 60000

markCommitAgainMs :: Integer
markCommitAgainMs = 5000

generatedTextAsksCount :: Integer
generatedTextAsksCount = 8

pdfCompileTimeoutMs :: Integer
pdfCompileTimeoutMs = 30000

inferenceTimeoutMs :: Integer
inferenceTimeoutMs = 600000

inferenceHeartbeatMs :: Integer
inferenceHeartbeatMs = 15000

anchoredTextReaskMs :: Integer
anchoredTextReaskMs = 5000

hoverDelayMs :: Integer
hoverDelayMs = 150

searchDebounceMs :: Integer
searchDebounceMs = 250

discoveryIntervalMs :: Integer
discoveryIntervalMs = 5000

checksAtOnceCount :: Integer
checksAtOnceCount = 4

inferenceLimitsTimeoutMs :: Integer
inferenceLimitsTimeoutMs = 1500

inferenceSchemaTimeoutMs :: Integer
inferenceSchemaTimeoutMs = 1500
