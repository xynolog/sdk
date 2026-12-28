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
  'BrowseProfilesRequest.dids': 500,
  'BusSubscribeRequest.pendingReplies': 256,
  'BusSubscribeRequest.scoped': 512,
  'JobRegisterWorkersCommand.workers': 256,
  'JobWorker.accepts': 64,
  'JobWorkersOfAccount.workers': 256,
  'JobAppendOkResponse.events': 3,
  'KnowledgeGraph.nodes': 500,
  'KnowledgeGraph.edges': 1000,
  'BrowseConversationsRequest.conversationIds': 200,
} as const;
