// Generated from protocol/specs/src/openapi.json and the files it names; do not edit.
// Regenerate: make generate (codegen/lib/limits/limits.ml)

/** Each operation's `x-xynolog-limits`, by `METHOD path`. */
export const operationLimits = {
  'POST /api/tokens/media': {
    maxBodyBytes: 1048576,
  },
  'POST /bus/subscribe': {
    maxBodyBytes: 1048576,
    heartbeatSeconds: 15,
    replyRetentionSeconds: 60,
    pendingWriteBytes: 16777216,
    replayBufferEvents: 1000,
    streamsPerPrincipal: {
      baseline: 64,
      roles: {
        'xynolog-service': 'unlimited',
      },
    },
    streamLeaseSeconds: 30,
  },
  'POST /bus/emit': {
    maxBodyBytes: 4194304,
    claimSeconds: 900,
    idempotencySeconds: 600,
    emitsPerPrincipal: {
      baseline: {
        perSecond: 100,
        burst: 500,
      },
      roles: {
        'xynolog-service': 'unlimited',
      },
    },
  },
} as const;

/** Each schema property's `maxItems`, by `Schema.property`. */
export const itemLimits = {
  'Annotation.instrument': 16,
  'BindUpdateBodyCommand.instrument': 16,
  'BrowseProfilesRequest.dids': 500,
  'BusSubscribeRequest.pendingReplies': 256,
  'BusSubscribeRequest.scoped': 512,
  'FrameAddEntityTypeCommand.instrument': 16,
  'FrameAddTagSchemaCommand.instrument': 16,
  'JobCancelRequest.instrument': 16,
  'JobClaimCommand.instrument': 16,
  'JobCompletedPayload.instrument': 16,
  'JobFailedPayload.instrument': 16,
  'JobCancelledPayload.instrument': 16,
  'JobAssignedPayload.instrument': 16,
  'JobCancelAcceptedPayload.instrument': 16,
  'JobReleasedPayload.instrument': 16,
  'CompletedJobSettleCommand.instrument': 16,
  'FailedJobSettleCommand.instrument': 16,
  'JobRegisterWorkersCommand.workers': 256,
  'JobTakeCommand.instrument': 16,
  'JobWorker.accepts': 64,
  'JobWorkersOfAccount.workers': 256,
  'ReleasedJobSettleCommand.instrument': 16,
  'JobAppendOkResponse.events': 3,
  'KnowledgeGraph.nodes': 500,
  'KnowledgeGraph.edges': 1000,
  'MarkArchiveCommand.instrument': 16,
  'MarkCommitCommand.instrument': 16,
  'MarkCreateRequest.instrument': 16,
  'MarkDeleteCommand.instrument': 16,
  'MarkUnarchiveCommand.instrument': 16,
  'MarkUpdateEntityTypesCommand.instrument': 16,
  'Representation.instrument': 16,
  'ResourceDescriptor.instrument': 16,
  'StoredEventResponse.instrument': 16,
  'YieldCloneCreateCommand.instrument': 16,
  'YieldCreateCommand.instrument': 16,
  'YieldClonePersistCommand.instrument': 16,
  'YieldUpdateCommand.instrument': 16,
  'BrowseConversationsRequest.conversationIds': 200,
  'ConversationCallToolsCommand.instrument': 16,
  'ConversationEndRunCommand.instrument': 16,
  'ConversationReturnToolCommand.instrument': 16,
  'ConversationRun.instrument': 16,
  'ConversationStartRunCommand.instrument': 16,
  'ConversationTurn.instrument': 16,
  'MarkNameConversationCommand.instrument': 16,
  'ToolCallResult.instrument': 16,
  'ToolCallsMade.instrument': 16,
  'YieldAddTurnCommand.instrument': 16,
} as const;
