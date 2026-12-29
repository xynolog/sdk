// Generated from protocol/specs/src/openapi.json and its paths; do not edit.
// Regenerate: make generate (codegen/lib/gateway_http/typescript.ml)

/** Each operation of the gateway, by its operationId: its method, its path (a `{name}` for each parameter, which the caller fills), whether it is asked with an `Idempotency-Key`, and the media types it sends and answers with. */
export const gatewayRoutes = {
  getHealth: {
    method: 'GET',
    path: '/api/health',
    keyed: false,
    answers: 'application/json',
  },
  getHealthAtRoot: {
    method: 'GET',
    path: '/',
    keyed: false,
    answers: 'application/json',
  },
  getOpenApiDocument: {
    method: 'GET',
    path: '/api/openapi.json',
    keyed: false,
    answers: 'application/json',
  },
  getProtectedResourceMetadata: {
    method: 'GET',
    path: '/.well-known/oauth-protected-resource',
    keyed: false,
    answers: 'application/json',
  },
  createMediaToken: {
    method: 'POST',
    path: '/api/tokens/media',
    keyed: false,
    sends: 'application/json',
    answers: 'application/json',
  },
  getCurrentUser: {
    method: 'GET',
    path: '/api/users/me',
    keyed: false,
    answers: 'application/json',
  },
  getStatus: {
    method: 'GET',
    path: '/api/status',
    keyed: false,
    answers: 'application/json',
  },
  subscribeToBus: {
    method: 'POST',
    path: '/bus/subscribe',
    keyed: false,
    sends: 'application/json',
    answers: 'text/event-stream',
  },
  emitOnBus: {
    method: 'POST',
    path: '/bus/emit',
    keyed: true,
    sends: 'application/json',
    answers: 'application/json',
  },
  uploadResource: {
    method: 'POST',
    path: '/resources',
    keyed: true,
    sends: 'multipart/form-data',
    answers: 'application/json',
  },
  getResourceRepresentation: {
    method: 'GET',
    path: '/resources/{id}',
    keyed: false,
    answers: '*/*',
  },
  getResourceRepresentationAsLdJson: {
    method: 'GET',
    path: '/resources/{id}',
    keyed: false,
    answers: 'application/ld+json',
  },
  uploadRepresentation: {
    method: 'POST',
    path: '/resources/{id}/representations',
    keyed: true,
    sends: 'multipart/form-data',
    answers: 'application/json',
  },
  getResourceAnnotations: {
    method: 'GET',
    path: '/resources/{id}/annotations',
    keyed: false,
    answers: 'application/json',
  },
  getResourceRepresentationWithMediaToken: {
    method: 'GET',
    path: '/api/resources/{id}',
    keyed: false,
    answers: '*/*',
  },
  getResourceRepresentationWithMediaTokenAsLdJson: {
    method: 'GET',
    path: '/api/resources/{id}',
    keyed: false,
    answers: 'application/ld+json',
  },
  getConversation: {
    method: 'GET',
    path: '/conversations/{conversationId}',
    keyed: false,
    answers: 'application/json',
  },
  uploadMessage: {
    method: 'PUT',
    path: '/conversations/{conversationId}/turns/{turnId}',
    keyed: false,
    sends: 'multipart/form-data',
    answers: 'application/json',
  },
  getConversationRun: {
    method: 'GET',
    path: '/conversations/{conversationId}/runs/{runId}',
    keyed: false,
    answers: 'application/json',
  },
  uploadGivenText: {
    method: 'POST',
    path: '/given-texts',
    keyed: false,
    sends: 'multipart/form-data',
    answers: 'application/json',
  },
} as const;

/** Each header the gateway's operations are asked with. */
export const gatewayRequestHeaders = {
  idempotencyKey: 'Idempotency-Key',
  ifRange: 'If-Range',
  range: 'Range',
  traceparent: 'traceparent',
  tracestate: 'tracestate',
} as const;

/** Each header the gateway's operations answer with. */
export const gatewayResponseHeaders = {
  acceptRanges: 'Accept-Ranges',
  cacheControl: 'Cache-Control',
  contentLength: 'Content-Length',
  contentLocation: 'Content-Location',
  contentRange: 'Content-Range',
  retryAfter: 'Retry-After',
  vary: 'Vary',
  wwwAuthenticate: 'WWW-Authenticate',
} as const;

/** Each query parameter the gateway's operations take. */
export const gatewayQueryParameters = {
  checksum: 'checksum',
} as const;

/** Each credential the gateway takes as a key, by its security scheme: where it goes, and its name there. */
export const gatewayApiKeys = {
  mediaToken: { in: 'query', name: 'token' },
} as const;

/** The media type a text a model is given is sent as, by which text it is: what the knowledge base keeps it as. */
export const givenTextFormats = {
  instructions: 'text/plain',
  'tool-definitions': 'application/json',
} as const;
