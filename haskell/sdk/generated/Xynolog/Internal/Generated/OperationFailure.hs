-- Generated from protocol/specs/src/bus/registry.json and protocol/specs/src/errors/codes.json; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE KindSignatures #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.OperationFailure (message, code) where

import Data.Text (Text)
import Xynolog.Channels
import Xynolog.ErrorCodes (BusRequestCode (..))
import Xynolog.Types qualified as Types

message :: Operation input output failure -> failure -> Text
message BindUpdateBodyOperation = Types.commandErrorMessage
message BrowseResourceRequestedOperation = Types.commandErrorMessage
message BrowseResourcesRequestedOperation = Types.commandErrorMessage
message BrowseAnnotationRequestedOperation = Types.commandErrorMessage
message BrowseAnnotationHistoryRequestedOperation = Types.commandErrorMessage
message BrowseEventsRequestedOperation = Types.commandErrorMessage
message BrowseEntityTypesRequestedOperation = Types.commandErrorMessage
message BrowseTagSchemasRequestedOperation = Types.commandErrorMessage
message BrowseEnginesRequestedOperation = Types.commandErrorMessage
message BrowseProfilesRequestedOperation = Types.commandErrorMessage
message BrowseKbRequestedOperation = Types.commandErrorMessage
message BrowseDirectoryRequestedOperation = Types.browseDirectoryFailedMessage
message BrowseConversationsRequestedOperation = Types.commandErrorMessage
message FrameAddEntityTypeOperation = Types.commandErrorMessage
message FrameAddTagSchemaOperation = Types.commandErrorMessage
message GatherRequestedOperation = Types.gatherFailedMessage
message GatherResourceRequestedOperation = Types.gatherResourceFailedMessage
message GatherSummaryRequestedOperation = Types.commandErrorMessage
message GatherReferencedByRequestedOperation = Types.commandErrorMessage
message GatherLimitsRequestedOperation = Types.commandErrorMessage
message JobCreateOperation = Types.commandErrorMessage
message JobAskOperation = Types.commandErrorMessage
message JobStatusRequestedOperation = Types.commandErrorMessage
message JobListRequestedOperation = Types.commandErrorMessage
message JobTakeOperation = Types.commandErrorMessage
message JobClaimOperation = Types.commandErrorMessage
message JobSettleOperation = Types.commandErrorMessage
message JobCancelRequestedOperation = Types.commandErrorMessage
message JobRegisterWorkersOperation = Types.commandErrorMessage
message JobWorkersRequestedOperation = Types.commandErrorMessage
message JobAppendOperation = Types.commandErrorMessage
message ConversationStartRunOperation = Types.commandErrorMessage
message ConversationCallToolsOperation = Types.commandErrorMessage
message ConversationReturnToolOperation = Types.commandErrorMessage
message ConversationEndRunOperation = Types.commandErrorMessage
message MarkCreateRequestOperation = Types.commandErrorMessage
message MarkCommitOperation = Types.commandErrorMessage
message MarkDeleteOperation = Types.commandErrorMessage
message MarkArchiveOperation = Types.commandErrorMessage
message MarkUnarchiveOperation = Types.commandErrorMessage
message MarkUpdateEntityTypesOperation = Types.commandErrorMessage
message MarkNameConversationOperation = Types.commandErrorMessage
message MatchSearchRequestedOperation = Types.matchSearchFailedMessage
message MatchResourcesRequestedOperation = Types.commandErrorMessage
message MatchLimitsRequestedOperation = Types.commandErrorMessage
message WeaveRebuildOperation = Types.commandErrorMessage
message YieldCreateOperation = Types.commandErrorMessage
message YieldClonePersistOperation = Types.commandErrorMessage
message YieldUpdateOperation = Types.commandErrorMessage
message YieldCloneCreateOperation = Types.commandErrorMessage
message YieldCloneResourceRequestedOperation = Types.commandErrorMessage
message YieldCloneTokenRequestedOperation = Types.commandErrorMessage
message YieldAddTurnOperation = Types.commandErrorMessage

-- | The bus request code of an operation's failure: the one its code is read as, and for no code the
-- unrecognized failure's.
code :: Operation input output failure -> failure -> BusRequestCode
code BindUpdateBodyOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseResourceRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseResourcesRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseAnnotationRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseAnnotationHistoryRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseEventsRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseEntityTypesRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseTagSchemasRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseEnginesRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseProfilesRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseKbRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code BrowseDirectoryRequestedOperation = fromCommandErrorCode . Types.browseDirectoryFailedCode
code BrowseConversationsRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code FrameAddEntityTypeOperation = fromCommandErrorCode . Types.commandErrorCode
code FrameAddTagSchemaOperation = fromCommandErrorCode . Types.commandErrorCode
code GatherRequestedOperation = fromCommandErrorCode . Types.gatherFailedCode
code GatherResourceRequestedOperation = fromCommandErrorCode . Types.gatherResourceFailedCode
code GatherSummaryRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code GatherReferencedByRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code GatherLimitsRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code JobCreateOperation = fromCommandErrorCode . Types.commandErrorCode
code JobAskOperation = fromCommandErrorCode . Types.commandErrorCode
code JobStatusRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code JobListRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code JobTakeOperation = fromCommandErrorCode . Types.commandErrorCode
code JobClaimOperation = fromCommandErrorCode . Types.commandErrorCode
code JobSettleOperation = fromCommandErrorCode . Types.commandErrorCode
code JobCancelRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code JobRegisterWorkersOperation = fromCommandErrorCode . Types.commandErrorCode
code JobWorkersRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code JobAppendOperation = fromCommandErrorCode . Types.commandErrorCode
code ConversationStartRunOperation = fromCommandErrorCode . Types.commandErrorCode
code ConversationCallToolsOperation = fromCommandErrorCode . Types.commandErrorCode
code ConversationReturnToolOperation = fromCommandErrorCode . Types.commandErrorCode
code ConversationEndRunOperation = fromCommandErrorCode . Types.commandErrorCode
code MarkCreateRequestOperation = fromCommandErrorCode . Types.commandErrorCode
code MarkCommitOperation = fromCommandErrorCode . Types.commandErrorCode
code MarkDeleteOperation = fromCommandErrorCode . Types.commandErrorCode
code MarkArchiveOperation = fromCommandErrorCode . Types.commandErrorCode
code MarkUnarchiveOperation = fromCommandErrorCode . Types.commandErrorCode
code MarkUpdateEntityTypesOperation = fromCommandErrorCode . Types.commandErrorCode
code MarkNameConversationOperation = fromCommandErrorCode . Types.commandErrorCode
code MatchSearchRequestedOperation = fromCommandErrorCode . Types.matchSearchFailedCode
code MatchResourcesRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code MatchLimitsRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code WeaveRebuildOperation = fromCommandErrorCode . Types.commandErrorCode
code YieldCreateOperation = fromCommandErrorCode . Types.commandErrorCode
code YieldClonePersistOperation = fromCommandErrorCode . Types.commandErrorCode
code YieldUpdateOperation = fromCommandErrorCode . Types.commandErrorCode
code YieldCloneCreateOperation = fromCommandErrorCode . Types.commandErrorCode
code YieldCloneResourceRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code YieldCloneTokenRequestedOperation = fromCommandErrorCode . Types.commandErrorCode
code YieldAddTurnOperation = fromCommandErrorCode . Types.commandErrorCode

fromCommandErrorCode :: Maybe Types.CommandErrorCode -> BusRequestCode
fromCommandErrorCode value = case value of
  Nothing -> BusRequestRejected
  (Just Types.CommandErrorCodePeerUnavailable) -> BusRequestPeerUnavailable
  (Just Types.CommandErrorCodeNotFound) -> BusRequestNotFound
  (Just Types.CommandErrorCodeNotRegistered) -> BusRequestNotRegistered
  (Just Types.CommandErrorCodeNonePending) -> BusRequestNonePending
