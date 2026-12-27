{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.RetryPolicy (RetryRule (..), ruleName, retryable, repeatableMethod, asksAgainAfter) where

import Control.Exception (SomeException)
import Data.Text (Text)
import Data.Text qualified as T
import Xynolog.Errors (requestFailureOf)
import Xynolog.Tables (retryRules)
import Xynolog.Types

data RetryRule = Boot | Job | Transport | Refresh | Follow deriving (Eq, Ord, Show, Enum, Bounded)

ruleName :: RetryRule -> Text
ruleName Boot = "boot"
ruleName Job = "job"
ruleName Transport = "transport"
ruleName Refresh = "refresh"
ruleName Follow = "follow"

-- | Whether a rule retries a failure, by the response's status, the request's
-- method, whether it carries an Idempotency-Key, and the code it failed with.
retryable :: RetryRule -> Maybe Int -> Maybe Text -> Bool -> Maybe RequestFailureCode -> Bool
retryable Boot status _ _ _ = maybe False (among (retryRulesBootStatuses (retryRulesBoot retryRules))) status
retryable Job status _ _ _ =
  let rule = retryRulesJob retryRules
   in maybe False (\value -> among (retryRulesJobStatuses rule) value || from (retryRulesJobStatusFrom rule) value) status
retryable Transport status method keyed _ =
  maybe False (among (retryRulesTransportStatuses (retryRulesTransport retryRules))) status
    && (keyed || maybe False repeatableMethod method)
retryable Refresh status _ _ _ =
  let rule = retryRulesRefresh retryRules
   in maybe (retryRulesRefreshNoResponse rule) (\value -> among (retryRulesRefreshStatuses rule) value || from (retryRulesRefreshStatusFrom rule) value) status
retryable Follow _ _ _ code = maybe False (`elem` retryRulesFollowCodes (retryRulesFollow retryRules)) code

repeatableMethod :: Text -> Bool
repeatableMethod method = T.toUpper method `elem` retryRulesTransportIdempotentMethods (retryRulesTransport retryRules)

among :: [HttpStatus] -> Int -> Bool
among statuses value = toInteger value `elem` map httpStatusValue statuses

from :: HttpStatus -> Int -> Bool
from bound value = toInteger value >= httpStatusValue bound

-- | Whether the follow rule makes a request again that failed so.
asksAgainAfter :: SomeException -> Bool
asksAgainAfter = retryable Follow Nothing Nothing False . requestFailureOf
